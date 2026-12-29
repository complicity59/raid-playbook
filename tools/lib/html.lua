-- Static site generation. Pages mirror the addon window: title bar, sidebar (raid list or boss list),
-- content pane with role tabs. Filtering is pure CSS (see src/web/style.css and M.css below).
local M = {}

-- Mirrors the role tab to the URL hash, so a link or a reload can open on a role. Each boss page otherwise opens
-- on All, like the addon. Optional enhancement: with JavaScript off the tabs still work.
local ROLE_SCRIPT = [[
<script>
(function () {
  var initial = location.hash.slice(1);
  var input = initial && document.getElementById("role-" + initial);
  if (input) input.checked = true;
  document.addEventListener("change", function (event) {
    if (event.target.name !== "role") return;
    history.replaceState(null, "", "#" + event.target.value);
  });
})();
</script>]]

-- The install page and where the addon zip for this exact version is downloaded from. `make package` names the
-- zip; `make deploy` uploads it to the server's downloads folder (served at /downloads/ by nginx).
M.INSTALL_PAGE = "install.html"
M.SOURCE_URL = "https://github.com/complicity59/raid-playbook"
M.CURSEFORGE_URL = "https://www.curseforge.com/wow/addons/raid-playbook-forever"
-- Link previews (Open Graph / Twitter cards) when the site is shared: the image is copied from src/web/ by the
-- build. Crawlers need an absolute image URL, so it points at the live site.
M.SITE_URL = "https://raidplaybook.com/"
M.PREVIEW_IMAGE = { file = "og-image.jpg", width = 1200, height = 630 }
-- Install page screenshot of the addon in game: copied from src/web/ by the build (web only).
M.ADDON_SCREENSHOT = { file = "addon-screenshot.jpg", width = 1024, height = 586 }
-- The home page shows the same card under "Brought to you by <stay inside>" (web only).
M.GUILD_PHOTO = M.PREVIEW_IMAGE
function M.addonZip(version)
  return "RaidPlaybook-" .. version .. ".zip"
end
function M.addonDownloadHref(version)
  return "downloads/" .. M.addonZip(version)
end

local function bossHref(raid, boss)
  return raid.id .. "/" .. boss.id .. ".html"
end

local function page(ns, opts)
  local Markup, Strings = ns.Markup, ns.Strings
  local out = {}
  local function add(s)
    out[#out + 1] = s
  end
  add("<!doctype html>")
  add('<html lang="en">')
  add("<head>")
  add('<meta charset="utf-8">')
  add('<meta name="viewport" content="width=device-width, initial-scale=1">')
  add("<title>" .. Markup.escapeHtml(opts.title) .. "</title>")
  local title, description = Markup.escapeHtml(opts.title), Markup.escapeHtml(Strings.siteDescription)
  local image = M.SITE_URL .. M.PREVIEW_IMAGE.file
  add('<meta name="description" content="' .. description .. '">')
  add('<meta property="og:type" content="website">')
  add('<meta property="og:site_name" content="' .. Strings.appName .. '">')
  add('<meta property="og:title" content="' .. title .. '">')
  add('<meta property="og:description" content="' .. description .. '">')
  add('<meta property="og:image" content="' .. image .. '">')
  add('<meta property="og:image:width" content="' .. M.PREVIEW_IMAGE.width .. '">')
  add('<meta property="og:image:height" content="' .. M.PREVIEW_IMAGE.height .. '">')
  add('<meta name="twitter:card" content="summary_large_image">')
  add('<meta name="twitter:image" content="' .. image .. '">')
  add('<link rel="stylesheet" href="' .. opts.root .. 'style.css">')
  add("</head>")
  add("<body>")
  add('<div class="window">')
  add('<header class="titlebar">')
  add('<a class="brand" href="' .. opts.root .. 'index.html">' .. Strings.appName .. "</a>")
  -- Always visible: the git tag (v1.2.3) or commit this site was built from, same as the addon's title bar.
  add('<span class="version">' .. ns.Markup.escapeHtml(opts.version) .. "</span>")
  if opts.crumb then
    add('<span class="crumb">' .. opts.crumb .. "</span>")
  end
  -- Web only (the addon is already installed): how to get the addon.
  add('<a class="install" href="' .. opts.root .. M.INSTALL_PAGE .. '">' .. Strings.installAddon .. "</a>")
  add("</header>")
  add('<nav class="sidebar">')
  for _, line in ipairs(opts.sidebar) do
    add(line)
  end
  add("</nav>")
  add('<main class="content">')
  for _, line in ipairs(opts.main) do
    add(line)
  end
  add("</main>")
  add("</div>")
  -- Web only, below the window: where the source lives.
  add('<footer class="source"><a href="' .. M.SOURCE_URL .. '">' .. Strings.sourceCode .. "</a></footer>")
  if opts.script then
    add(ROLE_SCRIPT)
  end
  add("</body>")
  add("</html>")
  return table.concat(out, "\n") .. "\n"
end

function M.indexPage(ns, raids, version)
  local Markup, Strings = ns.Markup, ns.Strings
  local sidebar = { '<ol class="list">' }
  for _, raid in ipairs(raids) do
    sidebar[#sidebar + 1] = '<li><a href="'
      .. bossHref(raid, raid.bosses[1])
      .. '">'
      .. Markup.render(raid.name, "html")
      .. "</a></li>"
  end
  sidebar[#sidebar + 1] = "</ol>"
  local title, body = Strings.pickRaidTitle, Strings.pickRaidBody
  if #raids == 0 then
    title, body = Strings.noRaids, Strings.noRaidsBody
  end
  return page(ns, {
    title = Strings.appName,
    root = "",
    version = version,
    sidebar = sidebar,
    main = {
      "<h1>" .. Markup.escapeHtml(title) .. "</h1>",
      '<p class="summary">' .. Markup.escapeHtml(body) .. "</p>",
      '<section class="credits">',
      "<h2>" .. Markup.escapeHtml(Strings.broughtBy) .. "</h2>",
      '<img class="guild-photo" src="'
        .. M.GUILD_PHOTO.file
        .. '" alt="'
        .. Markup.escapeHtml(Strings.guildPhotoAlt)
        .. '" width="'
        .. M.GUILD_PHOTO.width
        .. '" height="'
        .. M.GUILD_PHOTO.height
        .. '" loading="lazy">',
      '<p class="join">' .. Markup.escapeHtml(Strings.joinUs) .. "</p>",
      "</section>",
    },
  })
end

-- How to install the addon, with a download link for the zip of this exact version.
function M.installPage(ns, raids, version)
  local Markup, Strings = ns.Markup, ns.Strings
  local esc = Markup.escapeHtml
  local sidebar = { '<ol class="list">' }
  for _, raid in ipairs(raids) do
    sidebar[#sidebar + 1] = '<li><a href="'
      .. bossHref(raid, raid.bosses[1])
      .. '">'
      .. Markup.render(raid.name, "html")
      .. "</a></li>"
  end
  sidebar[#sidebar + 1] = "</ol>"
  local zip = M.addonZip(version)
  return page(ns, {
    title = Strings.installAddon .. " · " .. Strings.appName,
    root = "",
    version = version,
    crumb = esc(Strings.installAddon),
    sidebar = sidebar,
    main = {
      "<h1>" .. esc(Strings.installAddon) .. "</h1>",
      '<p class="summary">Install Raid Playbook with <strong>CurseForge</strong>, or download the zip and install '
        .. "it by hand.</p>",
      "<h2>Install with CurseForge</h2>",
      '<p><a class="download" href="' .. M.CURSEFORGE_URL .. '">Get Raid Playbook on CurseForge</a></p>',
      '<ol class="steps">',
      "<li>Open the CurseForge app and choose <strong>World of Warcraft</strong>.</li>",
      "<li>Pick the <strong>WoW Forever</strong> install, search for <strong>Raid Playbook</strong> and click "
        .. "<strong>Install</strong>. Or open the link above and click <strong>Install</strong>.</li>",
      "<li>Restart WoW, then type <code>/rpb</code> in game.</li>",
      "<li>CurseForge keeps it up to date for you.</li>",
      "</ol>",
      '<img class="screenshot" src="'
        .. M.ADDON_SCREENSHOT.file
        .. '" alt="'
        .. esc(Strings.addonScreenshotAlt)
        .. '" width="'
        .. M.ADDON_SCREENSHOT.width
        .. '" height="'
        .. M.ADDON_SCREENSHOT.height
        .. '" loading="lazy">',
      "<h2>Manual install</h2>",
      '<p><a class="download" href="'
        .. M.addonDownloadHref(version)
        .. '" download>Download '
        .. esc(zip)
        .. "</a></p>",
      '<ol class="steps">',
      "<li>Download the zip above.</li>",
      "<li>Open your WoW Forever AddOns folder:<br>"
        .. "Windows: <code>C:\\Program Files (x86)\\World of Warcraft\\_forever_\\Interface\\AddOns</code><br>"
        .. "Mac: <code>/Applications/World of Warcraft/_forever_/Interface/AddOns</code></li>",
      "<li>Extract the zip there. You should end up with <code>AddOns/RaidPlaybook/RaidPlaybook.toc</code>, "
        .. "not <code>AddOns/RaidPlaybook/RaidPlaybook/…</code></li>",
      "<li>Restart WoW (a <code>/reload</code> isn't enough for a new addon).</li>",
      "<li>On the character screen, click <strong>AddOns</strong> and make sure <strong>Raid Playbook</strong> "
        .. "is enabled. If it says out of date, tick <strong>Load out of date AddOns</strong>.</li>",
      "<li>In game, type <code>/rpb</code> or <code>/playbook</code>, or open it from the minimap addon menu.</li>",
      "</ol>",
      "<h2>Manual update</h2>",
      "<p>Delete the old <code>RaidPlaybook</code> folder from <code>AddOns</code>, extract the new zip in its "
        .. "place, and restart WoW.</p>",
    },
  })
end

-- True when any boss in the raid has an icon: its boss list then uses tall rows with an icon slot on every
-- row (empty for bosses without one) so the names line up. The addon applies the same rule.
local function hasIcons(raid)
  for _, b in ipairs(raid.bosses) do
    if b.icon then
      return true
    end
  end
  return false
end

local function iconImg(ns, b)
  if not b.icon then
    return '<span class="icon"></span>'
  end
  local size = ns.Theme.size.iconSize
  return '<img class="icon" src="images/' .. b.icon .. '" alt="" width="' .. size .. '" height="' .. size .. '">'
end

-- A diagram at the same display size the addon uses (Images.planDiagram), so both show the same picture.
local function diagramImg(ns, raid, note)
  if not note.image then
    return ""
  end
  local plan = raid.images[note.image].plan
  return '<img class="diagram" src="images/'
    .. note.image
    .. '" alt="'
    .. ns.Markup.escapeHtml(note.alt)
    .. '" width="'
    .. plan.width
    .. '" height="'
    .. plan.height
    .. '" loading="lazy">'
end

local function dataRoles(roles)
  if roles == nil or #roles == 0 then
    return ""
  end
  return ' data-roles="' .. table.concat(roles, " ") .. '"'
end

function M.bossPage(ns, raid, boss, version)
  local Markup, Strings, Roles, Filter = ns.Markup, ns.Strings, ns.Roles, ns.Filter
  local spells, items = boss.spells or {}, boss.items or {}

  local icons = hasIcons(raid)
  local listOpen = icons and '<ol class="list with-icons">' or '<ol class="list">'
  local sidebar = {
    '<a class="back" href="../index.html">' .. Markup.escapeHtml(Strings.allRaids) .. "</a>",
  }
  local wing -- a raid with wings gets a heading and its own list per wing
  for i, b in ipairs(raid.bosses) do
    if i == 1 or b.wing ~= wing then
      if i > 1 then
        sidebar[#sidebar + 1] = "</ol>"
      end
      wing = b.wing
      if wing then
        sidebar[#sidebar + 1] = '<h2 class="wing">' .. Markup.render(wing, "html") .. "</h2>"
      end
      sidebar[#sidebar + 1] = listOpen
    end
    local current = (b.id == boss.id) and ' aria-current="page"' or ""
    sidebar[#sidebar + 1] = '<li><a href="'
      .. b.id
      .. '.html"'
      .. current
      .. ">"
      .. (icons and (iconImg(ns, b) .. '<span class="name">') or "")
      .. Markup.render(b.name, "html")
      .. (icons and "</span>" or "")
      .. "</a></li>"
  end
  sidebar[#sidebar + 1] = "</ol>"

  local main = {}
  if boss.consumes then
    -- Floats at the top right, beside the title and summary (the addon draws the same box).
    main[#main + 1] = '<aside class="consumes">'
    main[#main + 1] = "<h2>" .. Markup.escapeHtml(Strings.consumesTitle) .. "</h2>"
    main[#main + 1] = "<ul>"
    for _, name in ipairs(boss.consumes) do
      main[#main + 1] = "<li>" .. Markup.render("[" .. name .. "]", "html", spells, items) .. "</li>"
    end
    main[#main + 1] = "</ul>"
    main[#main + 1] = "</aside>"
  end
  for _, line in ipairs({
    "<h1>" .. Markup.render(boss.name, "html") .. "</h1>",
    '<p class="summary">' .. Markup.render(boss.summary, "html", spells, items) .. "</p>",
    '<fieldset class="roles">',
    '<legend class="visually-hidden">Show notes for</legend>',
  }) do
    main[#main + 1] = line
  end
  for i, role in ipairs(Roles.list) do
    main[#main + 1] = '<input type="radio" name="role" id="role-'
      .. role.id
      .. '" value="'
      .. role.id
      .. '"'
      .. (i == 1 and " checked" or "")
      .. '><label for="role-'
      .. role.id
      .. '">'
      .. role.label
      .. "</label>"
  end
  main[#main + 1] = "</fieldset>"

  -- Tabs that show nothing on this boss get an explanatory line instead of a blank pane, one line per message
  -- (Filter.emptyMessage), in the order the messages first appear.
  local emptyFor, messages = {}, {}
  for _, role in ipairs(Roles.list) do
    if role.id ~= Roles.ALL and #Filter.phasesFor(boss, role.id) == 0 then
      local message = Filter.emptyMessage(role.id)
      if not emptyFor[message] then
        emptyFor[message] = {}
        messages[#messages + 1] = message
      end
      table.insert(emptyFor[message], role.id)
    end
  end
  for _, message in ipairs(messages) do
    main[#main + 1] = '<p class="empty" data-empty-for="'
      .. table.concat(emptyFor[message], " ")
      .. '">'
      .. Markup.escapeHtml(message)
      .. "</p>"
  end

  for _, phase in ipairs(boss.phases) do
    main[#main + 1] = '<section class="phase"' .. dataRoles(Filter.rolesSeeingPhase(phase)) .. ">"
    main[#main + 1] = "<h2>" .. Markup.render(phase.name, "html", spells, items) .. "</h2>"
    main[#main + 1] = '<ul class="notes">'
    for _, note in ipairs(phase.notes) do
      local label, colorKey = Filter.tagFor(note)
      main[#main + 1] = '<li class="note tag-'
        .. colorKey
        .. '"'
        .. dataRoles(Filter.rolesSeeing({ note }))
        .. '><span class="tag">'
        .. Markup.escapeHtml(label)
        .. '</span><span class="text">'
        .. Markup.render(note.text, "html", spells, items)
        .. "</span>"
        .. diagramImg(ns, raid, note)
        .. "</li>"
    end
    main[#main + 1] = "</ul>"
    if phase.calls then
      -- The Raid Lead tab's numbered calls; CSS shows them only under that tab (and hides the notes there).
      main[#main + 1] = '<ol class="calls">'
      for _, call in ipairs(phase.calls) do
        main[#main + 1] = "<li>" .. Markup.render(call, "html", spells, items) .. "</li>"
      end
      main[#main + 1] = "</ol>"
    end
    main[#main + 1] = "</section>"
  end

  return page(ns, {
    title = Markup.render(boss.name, "plain")
      .. " · "
      .. Markup.render(raid.name, "plain")
      .. " · "
      .. Strings.appName,
    root = "../",
    version = version,
    crumb = Markup.render(raid.name, "html"),
    sidebar = sidebar,
    main = main,
    script = true,
  })
end

-- CSS generated from shared tokens: custom properties, per-role filter rules, role colors, marker glyphs.
function M.css(ns)
  local Theme, Roles, Markup = ns.Theme, ns.Roles, ns.Markup
  local out = { ":root {" }
  local function sorted(t)
    local keys = {}
    for k in pairs(t) do
      keys[#keys + 1] = k
    end
    table.sort(keys)
    return keys
  end
  for _, k in ipairs(sorted(Theme.colors)) do
    out[#out + 1] = "  --" .. k .. ": " .. Theme.colors[k] .. ";"
  end
  for _, k in ipairs(sorted(Theme.roles)) do
    out[#out + 1] = "  --role-" .. k .. ": " .. Theme.roles[k] .. ";"
  end
  for _, k in ipairs(sorted(Theme.tags)) do
    out[#out + 1] = "  --tag-" .. k .. ": " .. Theme.tags[k] .. ";"
  end
  for _, k in ipairs(sorted(Theme.space)) do
    out[#out + 1] = "  --space-" .. k .. ": " .. Theme.space[k] .. "px;"
  end
  out[#out + 1] = "  --page-width: " .. Theme.size.pageWidth .. "px;"
  out[#out + 1] = "  --sidebar-width: " .. Theme.size.sidebarWidth .. "px;"
  out[#out + 1] = "  --row-height: " .. Theme.size.rowHeight .. "px;"
  out[#out + 1] = "  --edge-width: " .. Theme.size.edgeWidth .. "px;"
  out[#out + 1] = "  --icon-size: " .. Theme.size.iconSize .. "px;"
  out[#out + 1] = "  --boss-row-height: " .. Theme.size.bossRowHeight .. "px;"
  out[#out + 1] = "  --consumes-width: " .. Theme.size.consumesWidth .. "px;"
  out[#out + 1] = "  --call-number-width: " .. Theme.size.callNumberWidth .. "px;"
  out[#out + 1] = "}"
  out[#out + 1] = ""
  out[#out + 1] = "/* Role filter: mirrors Filter.isVisible via data-roles (the tabs that show a note or phase). */"
  for _, role in ipairs(Roles.list) do
    if role.id ~= Roles.ALL then
      local checked = "body:has(#role-" .. role.id .. ":checked)"
      out[#out + 1] = checked
        .. ' .note:not([data-roles~="'
        .. role.id
        .. '"]),\n'
        .. checked
        .. ' .phase:not([data-roles~="'
        .. role.id
        .. '"]) { display: none; }'
      out[#out + 1] = checked .. ' .empty[data-empty-for~="' .. role.id .. '"] { display: block; }'
    end
  end
  -- The Raid Lead tab shows only the calls (Filter.showsSummary); no other tab shows them.
  local lead = "body:has(#role-" .. Roles.LEAD .. ":checked)"
  out[#out + 1] = lead .. " .summary,\n" .. lead .. " .consumes { display: none; }"
  out[#out + 1] = lead .. " .calls { display: block; }"
  out[#out + 1] = ""
  -- Edge and label color per note class (Filter.tagFor's color key, Theme.tagColor).
  local function tagRule(key, var)
    out[#out + 1] = ".note.tag-" .. key .. " { border-left-color: var(" .. var .. "); }"
    out[#out + 1] = ".note.tag-" .. key .. " .tag { color: var(" .. var .. "); }"
  end
  for _, role in ipairs(Roles.list) do
    if Roles.isTaggable(role.id) then
      tagRule(role.id, "--role-" .. role.id)
    end
  end
  for _, k in ipairs(sorted(Theme.tags)) do
    tagRule(k, "--tag-" .. k)
  end
  out[#out + 1] = ""
  for _, name in ipairs(Markup.markerNames) do
    local m = Markup.markers[name]
    out[#out + 1] = ".marker-"
      .. name
      .. '::before { content: "\\'
      .. m.glyph
      .. '"; color: '
      .. Theme.markers[name]
      .. "; }"
  end
  return table.concat(out, "\n") .. "\n"
end

return M
