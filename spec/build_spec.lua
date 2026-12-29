local Build = require("tools.lib.build")
local load = require("spec.support.load")

local FIXTURES = "spec/fixtures/content"
local EXPECTED = "spec/fixtures/expected"
local OPTS = { content = FIXTURES, version = "test", interface = "16001" }

local function tmpdir()
  local path = os.tmpname()
  os.remove(path)
  return path
end

local function build(out, extra)
  local opts = {}
  for k, v in pairs(OPTS) do
    opts[k] = v
  end
  for k, v in pairs(extra or {}) do
    opts[k] = v
  end
  opts.out = out
  return Build.run(opts)
end

local function sh(cmd)
  local p = io.popen(cmd .. " 2>&1")
  local output = p:read("*a")
  p:close()
  return output
end

local function read(path)
  local f = assert(io.open(path, "rb"))
  local s = f:read("*a")
  f:close()
  return s
end

-- Addon files the build copies verbatim from src/ (everything in the TOC except the generated Data.lua).
local function copiedSources(out)
  local files = {}
  for line in io.lines(out .. "/RaidPlaybook/RaidPlaybook.toc") do
    if line ~= "" and line:sub(1, 1) ~= "#" and line ~= "Data.lua" then
      files[#files + 1] = line
    end
  end
  return files
end

describe("build", function()
  local out

  before_each(function()
    out = tmpdir()
  end)

  after_each(function()
    os.execute("rm -rf '" .. out .. "'")
  end)

  it("matches the golden files", function()
    assert(build(out))
    -- Only generated files are golden; copied sources are checked by the next test.
    for _, file in ipairs(copiedSources(out)) do
      os.remove(out .. "/RaidPlaybook/" .. file)
    end
    os.remove(out .. "/web/og-image.jpg") -- copied unchanged; checked below
    os.remove(out .. "/web/addon-screenshot.jpg")
    -- Addon TGAs are binary ImageMagick output; "converts images for the addon" checks them instead.
    os.execute("rm -rf '" .. out .. "/RaidPlaybook/images'")
    if os.getenv("UPDATE_GOLDEN") then
      os.execute("rm -rf '" .. EXPECTED .. "' && cp -r '" .. out .. "' '" .. EXPECTED .. "'")
    end
    local diff = sh("diff -ru '" .. EXPECTED .. "' '" .. out .. "'")
    assert(diff == "", "output differs from " .. EXPECTED .. " (run `make golden` if intended):\n" .. diff)
  end)

  it("shows the addon screenshot on the install page", function()
    assert(build(out))
    assert.equal(read("src/web/addon-screenshot.jpg"), read(out .. "/web/addon-screenshot.jpg"))
    assert.truthy(read(out .. "/web/install.html"):find('src="addon-screenshot.jpg"', 1, true))
  end)

  it("shows the preview card on the home page", function()
    assert(build(out))
    assert.truthy(read(out .. "/web/index.html"):find('src="og-image.jpg"', 1, true))
  end)

  it("adds a link preview to every page", function()
    assert(build(out))
    assert.equal(read("src/web/og-image.jpg"), read(out .. "/web/og-image.jpg"))
    for _, page in ipairs({ "index.html", "install.html", "molten-test/flame-lord.html" }) do
      local html = read(out .. "/web/" .. page)
      assert.truthy(html:find('<meta property="og:image" content="https://raidplaybook.com/og-image.jpg">', 1, true))
      assert.truthy(html:find("&lt;stay inside&gt;'s raid playbook", 1, true))
    end
  end)

  it("copies addon sources unchanged", function()
    assert(build(out))
    for _, file in ipairs(copiedSources(out)) do
      local src = require("lfs").attributes("src/shared/" .. file) and "src/shared/" or "src/addon/"
      assert.equal(read(src .. file), read(out .. "/RaidPlaybook/" .. file), file)
    end
  end)

  it("converts images for the addon: square icons, power-of-two diagrams with the picture top-left", function()
    assert(build(out))
    local Images = require("tools.lib.images")
    local dir = out .. "/RaidPlaybook/images/molten-test/"
    assert.same({ width = 64, height = 64, bpp = 32 }, Images.inspectTga(dir .. "icon-flame-lord.tga"))
    -- A 2:1 icon is fitted (64x32 centered), not cropped: the bottom row is transparent padding.
    local wideIcon = assert(io.open(dir .. "icon-wide-icon.tga", "rb")):read("*a")
    assert.same({ width = 64, height = 64, bpp = 32 }, Images.inspectTga(dir .. "icon-wide-icon.tga"))
    assert.equal(0, wideIcon:byte(18 + 4))
    assert.same({ width = 512, height = 256, bpp = 32 }, Images.inspectTga(dir .. "positions.tga"))
    assert.same({ width = 512, height = 256, bpp = 32 }, Images.inspectTga(dir .. "wide.tga"))

    -- Bottom-up rows (header byte 18 = 8): the first stored row is the bottom of the canvas, which is the
    -- transparent padding; the last stored row is the top of the picture. Catches an upside-down diagram.
    local f = assert(io.open(dir .. "wide.tga", "rb"))
    local data = f:read("*a")
    f:close()
    assert.equal(8, data:byte(18))
    local firstAlpha, lastAlpha = data:byte(18 + 4), data:byte(#data)
    assert.equal(0, firstAlpha)
    assert.equal(255, lastAlpha)
  end)

  it("plans diagrams: shrink to fit, never enlarge, pad to powers of two", function()
    local Images = require("tools.lib.images")
    assert.same(
      { width = 512, height = 219, canvasWidth = 512, canvasHeight = 256, right = 1, bottom = 219 / 256 },
      Images.planDiagram({ width = 700, height = 300 }, 512, 512)
    )
    assert.same(
      { width = 300, height = 200, canvasWidth = 512, canvasHeight = 256, right = 300 / 512, bottom = 200 / 256 },
      Images.planDiagram({ width = 300, height = 200 }, 512, 512)
    )
  end)

  it("is deterministic", function()
    local second = tmpdir()
    assert(build(out))
    assert(build(second))
    local diff = sh("diff -r '" .. out .. "' '" .. second .. "'")
    os.execute("rm -rf '" .. second .. "'")
    assert.equal("", diff)
  end)

  it("sorts raids by order, highest first, and skips _ directories", function()
    local _, raids = build(out)
    assert.equal(2, #raids)
    assert.equal("molten-test", raids[1].id)
    assert.equal("older-raid", raids[2].id)
  end)

  it("publishes _ directories with examples = true", function()
    local _, raids = build(out, { examples = true })
    assert.equal("_hidden", raids[1].id)
    assert.truthy(read(out .. "/web/_hidden/secret.html"))
  end)

  it("puts the version in the TOC, the addon data and every page's title bar", function()
    assert(build(out, { version = "v1.2.3", interface = "16002" }))
    local toc = read(out .. "/RaidPlaybook/RaidPlaybook.toc")
    assert.truthy(toc:find("## Interface: 16002", 1, true))
    assert.truthy(toc:find("## Version: v1.2.3", 1, true))
    -- Shown in both title bars: the addon reads it from Data.lua, the site has it on every page.
    assert.truthy(read(out .. "/RaidPlaybook/Data.lua"):find('version = "v1.2.3"', 1, true))
    for _, page in ipairs({ "/web/index.html", "/web/molten-test/flame-lord.html" }) do
      assert.truthy(read(out .. page):find('<span class="version">v1.2.3</span>', 1, true), page)
    end
  end)

  it("links every page to the install page, which downloads the zip of this exact version", function()
    assert(build(out, { version = "v1.2.3" }))
    assert.truthy(read(out .. "/web/index.html"):find('href="install.html"', 1, true))
    assert.truthy(read(out .. "/web/molten-test/flame-lord.html"):find('href="../install.html"', 1, true))
    -- Same name `make package` gives the zip and `make deploy` uploads to the downloads folder.
    assert.truthy(read(out .. "/web/install.html"):find('href="downloads/RaidPlaybook-v1.2.3.zip"', 1, true))
    assert.truthy(
      read(out .. "/web/install.html"):find(
        'href="https://www.curseforge.com/wow/addons/raid-playbook-forever"',
        1,
        true
      )
    )
  end)

  it("reports every content problem with its file and writes nothing", function()
    local ok, errors = build(out, { content = "spec/fixtures/bad-content" })
    assert.is_false(ok)
    local raidFile = "spec/fixtures/bad-content/broken-raid/raid.lua: "
    local bossFile = "spec/fixtures/bad-content/broken-raid/typo.lua: "
    local pics = "spec/fixtures/bad-content/broken-raid/pictures.lua: "
    assert.same({
      raidFile .. "bosses[2]: no file missing.lua",
      raidFile .. "orphan.lua: not listed in raid.lua bosses or wings",
      bossFile .. "summary: unknown marker {skul}",
      bossFile .. "phases[1].notes[1].role: unknown field",
      bossFile .. 'phases[1].notes[2].roles[1]: unknown role "healers" (use tank, healer, melee or ranged)',
      bossFile .. "phases[1].notes[3].alt: is required with an image: describe what the diagram shows",
      pics .. "icon: images/tiny.png is too small for an icon; use at least 32x32",
      pics .. "phases[1].notes[1].image: images/huge.png is 1100x10; the limit is 1024x1024",
      pics .. "phases[1].notes[2].image: images/fake.png: not a PNG file",
      pics .. "phases[1].notes[3].image: images/missing.png: file not found",
    }, errors)
    assert.is_nil(io.open(out .. "/web/index.html"))
  end)

  it("loads content in a sandbox", function()
    local dir = tmpdir()
    os.execute("mkdir -p '" .. dir .. "/evil'")
    local f = assert(io.open(dir .. "/evil/raid.lua", "w"))
    f:write("os.exit(3)\nreturn {}")
    f:close()
    local ok, errors = build(out, { content = dir })
    os.execute("rm -rf '" .. dir .. "'")
    assert.is_false(ok)
    assert.truthy(errors[1]:find("attempt to index global 'os'", 1, true))
  end)

  -- The web filter is CSS and the addon filter is Lua. This applies the CSS rule, as documented in
  -- tools/lib/html.lua, to the generated HTML and requires the same notes as Filter.notesFor.
  it("web and addon filters show the same notes for every role", function()
    assert(build(out))
    local ns = load.shared()
    local raids = select(1, Build.loadContent(ns, FIXTURES, false))
    for _, raid in ipairs(raids) do
      for _, boss in ipairs(raid.bosses) do
        local page = read(out .. "/web/" .. raid.id .. "/" .. boss.id .. ".html")
        for _, role in ipairs(ns.Roles.list) do
          local cssVisible = {}
          for li in page:gmatch('<li class="note.-</li>') do
            local attrs = li:match('^<li class="note[^"]*"([^>]*)>')
            local text = li:match('<span class="text">(.*)</span>')
            local roles = attrs:match('data%-roles="([^"]*)"')
            local shown = role.id == "all" or (roles and (" " .. roles .. " "):find(" " .. role.id .. " ", 1, true))
            if shown then
              cssVisible[#cssVisible + 1] = text
            end
          end
          local luaVisible, spells, items = {}, boss.spells or {}, boss.items or {}
          for i, note in ipairs(ns.Filter.notesFor(boss, role.id)) do
            luaVisible[i] = ns.Markup.render(note.text, "html", spells, items)
          end
          assert.same(luaVisible, cssVisible, raid.id .. "/" .. boss.id .. " as " .. role.id)

          -- Calls: CSS shows .calls only under the Raid Lead tab, inside phases whose data-roles include it.
          local cssCalls = {}
          if role.id == "lead" then
            for section in page:gmatch('<section class="phase".-</section>') do
              local roles = section:match('^<section class="phase" data%-roles="([^"]*)"')
              if roles and (" " .. roles .. " "):find(" lead ", 1, true) then
                for li in (section:match('<ol class="calls">(.-)</ol>') or ""):gmatch("<li>(.-)</li>") do
                  cssCalls[#cssCalls + 1] = li
                end
              end
            end
          end
          local luaCalls = {}
          for _, phase in ipairs(ns.Filter.phasesFor(boss, role.id)) do
            for _, call in ipairs(phase.calls or {}) do
              luaCalls[#luaCalls + 1] = ns.Markup.render(call, "html", spells, items)
            end
          end
          assert.same(luaCalls, cssCalls, raid.id .. "/" .. boss.id .. " calls as " .. role.id)
        end
      end
    end
  end)
end)
