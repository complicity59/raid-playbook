-- The build: load content/ in a sandbox, validate it, then write the addon folder and the static site.
-- tools/build.lua is the command-line wrapper; tests call Build.run directly.
local lfs = require("lfs")
local serialize = require("tools.lib.serialize")
local html = require("tools.lib.html")
local Images = require("tools.lib.images")

local Build = {}

-- Shared modules the build itself uses, in dependency order.
local SHARED = { "Roles.lua", "Strings.lua", "Theme.lua", "Markup.lua", "Filter.lua", "Schema.lua" }

local ADDON = "RaidPlaybook"
local TEXTURE_ROOT = "Interface\\AddOns\\" .. ADDON .. "\\images\\"

local function readFile(path)
  local f, err = io.open(path, "rb")
  if not f then
    return nil, err
  end
  local s = f:read("*a")
  f:close()
  return s
end

local function writeFile(path, contents)
  local f = assert(io.open(path, "wb"))
  f:write(contents)
  f:close()
end

local function mkdirp(path)
  local sofar = path:sub(1, 1) == "/" and "" or nil
  for part in path:gmatch("[^/]+") do
    sofar = sofar and (sofar .. "/" .. part) or part
    if lfs.attributes(sofar, "mode") == nil then
      assert(lfs.mkdir(sofar))
    end
  end
end

local function listDir(path)
  local entries = {}
  for name in lfs.dir(path) do
    if name ~= "." and name ~= ".." then
      entries[#entries + 1] = name
    end
  end
  table.sort(entries)
  return entries
end

local function isDir(path)
  return lfs.attributes(path, "mode") == "directory"
end

-- Content files are data: they run with an empty environment and cannot call anything.
local function loadData(path)
  local src, readErr = readFile(path)
  if not src then
    return nil, readErr
  end
  if src:byte(1) == 27 then
    return nil, "precompiled chunks are not allowed"
  end
  local chunk, syntaxErr = loadstring(src, "@" .. path)
  if not chunk then
    return nil, syntaxErr
  end
  setfenv(chunk, {})
  local ok, result = pcall(chunk)
  if not ok then
    return nil, result
  end
  return result
end

function Build.loadShared(root)
  local ns = {}
  for _, file in ipairs(SHARED) do
    local chunk = assert(loadfile(root .. "/src/shared/" .. file))
    chunk(ADDON, ns)
  end
  return ns
end

-- Check the PNGs a valid boss references and record their sizes (and diagram plans) in `images`.
local function loadImages(ns, raidDir, boss, images, report, bossPath)
  local function use(file, kind, path)
    local info, problem = Images.inspectPng(raidDir .. "/images/" .. file)
    if not info then
      report(bossPath, { path .. ": images/" .. file .. ": " .. problem })
      return
    end
    for _, p in ipairs(Images.check(info, kind)) do
      report(bossPath, { path .. ": images/" .. file .. " " .. p })
    end
    info = images[file] or info
    images[file] = info
    if kind == "diagram" then
      local size = ns.Theme.size
      info.plan = Images.planDiagram(info, size.imageMaxWidth, size.imageMaxHeight)
    end
  end
  if boss.icon then
    use(boss.icon, "icon", "icon")
  end
  for i, phase in ipairs(boss.phases) do
    for j, note in ipairs(phase.notes) do
      if note.image then
        use(note.image, "diagram", "phases[" .. i .. "].notes[" .. j .. "].image")
      end
    end
  end
end

-- Load and validate every raid. Returns raids (sorted, each with a .bosses list of boss tables), errors.
function Build.loadContent(ns, contentDir, includeExamples)
  local raids, errors = {}, {}
  local function report(path, list)
    for _, e in ipairs(list) do
      errors[#errors + 1] = path .. ": " .. e
    end
  end

  for _, dir in ipairs(listDir(contentDir)) do
    local raidDir = contentDir .. "/" .. dir
    local publish = dir:sub(1, 1) ~= "_" or includeExamples
    if isDir(raidDir) and dir:sub(1, 1) ~= "." then
      local raidPath = raidDir .. "/raid.lua"
      local raid, loadErr = loadData(raidPath)
      if loadErr then
        report(raidPath, { loadErr })
      else
        local raidErrors = ns.Schema.validateRaid(raid, dir)
        report(raidPath, raidErrors)
        if #raidErrors == 0 then
          local fileIds = {}
          for _, name in ipairs(listDir(raidDir)) do
            if name ~= "raid.lua" and name:find("%.lua$") then
              fileIds[#fileIds + 1] = name:sub(1, -5)
            end
          end
          report(raidPath, ns.Schema.checkBossFiles(raid, fileIds))

          local bosses, images = {}, {}
          for _, entry in ipairs(ns.Schema.bossEntries(raid)) do
            local id = entry.id
            local bossPath = raidDir .. "/" .. id .. ".lua"
            if lfs.attributes(bossPath, "mode") == "file" then
              local boss, bossErr = loadData(bossPath)
              if bossErr then
                report(bossPath, { bossErr })
              else
                local bossErrors = ns.Schema.validateBoss(boss, id)
                report(bossPath, bossErrors)
                if #bossErrors == 0 then
                  loadImages(ns, raidDir, boss, images, report, bossPath)
                  boss.wing = entry.wing -- set after validation: it comes from raid.lua, not the boss file
                end
                bosses[#bosses + 1] = boss
              end
            end
          end
          if publish then
            raids[#raids + 1] = {
              id = raid.id,
              name = raid.name,
              order = raid.order,
              bosses = bosses,
              dir = raidDir,
              images = images,
            }
          end
        end
      end
    end
  end

  table.sort(raids, function(a, b)
    if a.order ~= b.order then
      return a.order > b.order
    end
    return a.id < b.id
  end)
  return raids, errors
end

-- The addon's view of the content: same shape, text pre-rendered with WoW escapes.
-- The home screen card (the website's link preview image, also on its home page). Planned like a diagram, but
-- kept at most 256 tall so the texture canvas is 512x256 rather than 512x512.
local function homeImagePlan()
  return Images.planDiagram(html.PREVIEW_IMAGE, 512, 256)
end

function Build.addonData(ns, raids, version)
  local function wow(text, spells, items)
    return ns.Markup.render(text, "wow", spells, items)
  end
  local home = homeImagePlan()
  local data = {
    version = version,
    raids = {},
    home = {
      image = {
        path = TEXTURE_ROOT .. "home",
        width = home.width,
        height = home.height,
        right = home.right,
        bottom = home.bottom,
      },
    },
  }
  for _, raid in ipairs(raids) do
    local r = { id = raid.id, name = wow(raid.name), bosses = {} }
    local textures = TEXTURE_ROOT .. raid.id .. "\\"
    for _, boss in ipairs(raid.bosses) do
      -- Spell and item references become real |Hspell:ID|h / |Hitem:ID|h links in the text, so the addon
      -- needs no lookup tables.
      local spells, items = boss.spells or {}, boss.items or {}
      local b = { id = boss.id, name = wow(boss.name), summary = wow(boss.summary, spells, items), phases = {} }
      if boss.icon then
        b.icon = textures .. "icon-" .. boss.icon:gsub("%.png$", "")
      end
      if boss.wing then
        b.wing = wow(boss.wing)
      end
      if boss.consumes then
        b.consumes = {}
        for i, name in ipairs(boss.consumes) do
          b.consumes[i] = wow("[" .. name .. "]", spells, items)
        end
      end
      for _, phase in ipairs(boss.phases) do
        local p = { name = wow(phase.name, spells, items), notes = {} }
        for _, note in ipairs(phase.notes) do
          local n = { text = wow(note.text, spells, items) }
          if note.image then
            local plan = raid.images[note.image].plan
            n.image = {
              path = textures .. note.image:gsub("%.png$", ""),
              width = plan.width,
              height = plan.height,
              right = plan.right,
              bottom = plan.bottom,
            }
          end
          if note.roles then
            n.roles = {}
            for i, role in ipairs(note.roles) do
              n.roles[i] = role
            end
          end
          p.notes[#p.notes + 1] = n
        end
        if phase.calls then
          p.calls = {}
          for i, call in ipairs(phase.calls) do
            p.calls[i] = wow(call, spells, items)
          end
        end
        b.phases[#b.phases + 1] = p
      end
      r.bosses[#r.bosses + 1] = b
    end
    data.raids[#data.raids + 1] = r
  end
  return data
end

-- Files listed in the TOC template, in load order.
local function tocFiles(toc)
  local files = {}
  for line in toc:gmatch("[^\n]+") do
    line = line:gsub("%s+$", "")
    if line ~= "" and line:sub(1, 1) ~= "#" then
      files[#files + 1] = line
    end
  end
  return files
end

function Build.writeAddon(ns, raids, opts)
  local root, outDir = opts.root, opts.out .. "/" .. ADDON
  mkdirp(outDir)
  local toc = assert(readFile(root .. "/src/addon/" .. ADDON .. ".toc"))
  for _, file in ipairs(tocFiles(toc)) do
    if file == "Data.lua" then
      writeFile(
        outDir .. "/Data.lua",
        "-- GENERATED by tools/build.lua from content/ - do not edit.\nlocal _, ns = ...\nns.Data = "
          .. serialize.serialize(Build.addonData(ns, raids, opts.version))
          .. "\n"
      )
    else
      local src = readFile(root .. "/src/shared/" .. file) or readFile(root .. "/src/addon/" .. file)
      if not src then
        error("TOC lists " .. file .. " but it is in neither src/shared/ nor src/addon/")
      end
      writeFile(outDir .. "/" .. file, src)
    end
  end
  for _, raid in ipairs(raids) do
    local dir = outDir .. "/images/" .. raid.id .. "/"
    for _, boss in ipairs(raid.bosses) do
      if boss.icon then
        mkdirp(dir)
        local dest = dir .. "icon-" .. boss.icon:gsub("%.png$", ".tga")
        assert(
          Images.writeIconTga(raid.dir .. "/images/" .. boss.icon, dest, ns.Theme.size.iconTexture),
          "ImageMagick failed on " .. boss.icon
        )
      end
      for _, phase in ipairs(boss.phases) do
        for _, note in ipairs(phase.notes) do
          if note.image then
            mkdirp(dir)
            local dest = dir .. note.image:gsub("%.png$", ".tga")
            assert(
              Images.writeDiagramTga(raid.dir .. "/images/" .. note.image, dest, raid.images[note.image].plan),
              "ImageMagick failed on " .. note.image
            )
          end
        end
      end
    end
  end
  -- The logo for the minimap button and the addon list (TOC IconTexture).
  mkdirp(outDir .. "/images")
  assert(
    Images.writeDiagramTga(
      root .. "/src/web/" .. html.PREVIEW_IMAGE.file,
      outDir .. "/images/home.tga",
      homeImagePlan()
    ),
    "ImageMagick failed on src/web/" .. html.PREVIEW_IMAGE.file
  )
  assert(
    Images.writeIconTga(
      root .. "/assets/raid-playbook-logo.png",
      outDir .. "/images/logo.tga",
      ns.Theme.size.iconTexture
    ),
    "ImageMagick failed on assets/raid-playbook-logo.png"
  )
  toc = toc:gsub("@VERSION@", opts.version):gsub("@INTERFACE@", opts.interface)
  writeFile(outDir .. "/" .. ADDON .. ".toc", toc)
end

function Build.writeWeb(ns, raids, opts)
  local outDir = opts.out .. "/web"
  mkdirp(outDir)
  local css = assert(readFile(opts.root .. "/src/web/style.css"))
  local generated = html.css(ns)
  css = css:gsub("/%* @GENERATED@ %*/\n", function()
    return generated
  end)
  writeFile(outDir .. "/style.css", css)
  writeFile(outDir .. "/index.html", html.indexPage(ns, raids, opts.version))
  writeFile(outDir .. "/" .. html.INSTALL_PAGE, html.installPage(ns, raids, opts.version))
  -- The link preview card (also on the home page) and the install page screenshot, copied unchanged.
  for _, file in ipairs({ html.PREVIEW_IMAGE.file, html.ADDON_SCREENSHOT.file }) do
    writeFile(outDir .. "/" .. file, assert(readFile(opts.root .. "/src/web/" .. file)))
  end
  for _, raid in ipairs(raids) do
    mkdirp(outDir .. "/" .. raid.id)
    -- The site serves the original PNGs; html.lua sizes them with the same plan as the addon.
    local names = {}
    for name in pairs(raid.images) do
      names[#names + 1] = name
    end
    table.sort(names)
    for _, name in ipairs(names) do
      mkdirp(outDir .. "/" .. raid.id .. "/images")
      writeFile(outDir .. "/" .. raid.id .. "/images/" .. name, assert(readFile(raid.dir .. "/images/" .. name)))
    end
    for _, boss in ipairs(raid.bosses) do
      writeFile(outDir .. "/" .. raid.id .. "/" .. boss.id .. ".html", html.bossPage(ns, raid, boss, opts.version))
    end
  end
end

-- opts: root (repo root), content, out, version, interface, examples (bool).
-- Returns true, or false plus the list of validation errors (nothing is written then).
function Build.run(opts)
  opts.root = opts.root or "."
  local ns = Build.loadShared(opts.root)
  local raids, errors = Build.loadContent(ns, opts.content, opts.examples)
  if #errors > 0 then
    return false, errors
  end
  if not Images.haveConverter() then
    return false, { "ImageMagick (magick) not found; run the build through make or nix develop" }
  end
  Build.writeAddon(ns, raids, opts)
  Build.writeWeb(ns, raids, opts)
  return true, raids
end

return Build
