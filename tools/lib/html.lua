-- Static site generation. Pages mirror the addon window: title bar, sidebar (raid list or boss list),
-- content pane with role tabs. Filtering is pure CSS (see src/web/style.css and M.css below).
local M = {}

-- Remembers the role tab across pages and mirrors it to the URL hash so a link can open on a role.
-- Optional enhancement: with JavaScript off the tabs still work, they just reset per page.
local ROLE_SCRIPT = [[
<script>
(function () {
  var key = "raid-playbook-role";
  var initial = location.hash.slice(1);
  try { initial = initial || localStorage.getItem(key); } catch (e) {}
  var input = initial && document.getElementById("role-" + initial);
  if (input) input.checked = true;
  document.addEventListener("change", function (event) {
    if (event.target.name !== "role") return;
    try { localStorage.setItem(key, event.target.value); } catch (e) {}
    history.replaceState(null, "", "#" + event.target.value);
  });
})();
</script>]]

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
  local spells = boss.spells or {}

  local icons = hasIcons(raid)
  local sidebar = {
    '<a class="back" href="../index.html">' .. Markup.escapeHtml(Strings.allRaids) .. "</a>",
    icons and '<ol class="list with-icons">' or '<ol class="list">',
  }
  for _, b in ipairs(raid.bosses) do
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

  local main = {
    "<h1>" .. Markup.render(boss.name, "html") .. "</h1>",
    '<p class="summary">' .. Markup.render(boss.summary, "html", spells) .. "</p>",
    '<fieldset class="roles">',
    '<legend class="visually-hidden">Show notes for</legend>',
  }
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

  -- Roles that see nothing on this boss get an explanatory line instead of a blank pane.
  local emptyFor = {}
  for _, role in ipairs(Roles.list) do
    if role.id ~= Roles.ALL and #Filter.notesFor(boss, role.id) == 0 then
      emptyFor[#emptyFor + 1] = role.id
    end
  end
  if #emptyFor > 0 then
    main[#main + 1] = '<p class="empty" data-empty-for="'
      .. table.concat(emptyFor, " ")
      .. '">'
      .. Markup.escapeHtml(Strings.noNotesForRole)
      .. "</p>"
  end

  for _, phase in ipairs(boss.phases) do
    main[#main + 1] = '<section class="phase"' .. dataRoles(Filter.rolesSeeing(phase.notes)) .. ">"
    main[#main + 1] = "<h2>" .. Markup.render(phase.name, "html", spells) .. "</h2>"
    main[#main + 1] = '<ul class="notes">'
    for _, note in ipairs(phase.notes) do
      if note.roles then
        main[#main + 1] = '<li class="note role-'
          .. note.roles[1]
          .. '"'
          .. dataRoles(note.roles)
          .. '><span class="tag">'
          .. Roles.labelFor(note.roles)
          .. '</span><span class="text">'
          .. Markup.render(note.text, "html", spells)
          .. "</span>"
          .. diagramImg(ns, raid, note)
          .. "</li>"
      else
        main[#main + 1] = '<li class="note"><span class="bullet">'
          .. Strings.everyoneBullet
          .. '</span><span class="text">'
          .. Markup.render(note.text, "html", spells)
          .. "</span>"
          .. diagramImg(ns, raid, note)
          .. "</li>"
      end
    end
    main[#main + 1] = "</ul>"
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
  for _, k in ipairs(sorted(Theme.space)) do
    out[#out + 1] = "  --space-" .. k .. ": " .. Theme.space[k] .. "px;"
  end
  out[#out + 1] = "  --page-width: " .. Theme.size.pageWidth .. "px;"
  out[#out + 1] = "  --sidebar-width: " .. Theme.size.sidebarWidth .. "px;"
  out[#out + 1] = "  --row-height: " .. Theme.size.rowHeight .. "px;"
  out[#out + 1] = "  --edge-width: " .. Theme.size.edgeWidth .. "px;"
  out[#out + 1] = "  --icon-size: " .. Theme.size.iconSize .. "px;"
  out[#out + 1] = "  --boss-row-height: " .. Theme.size.bossRowHeight .. "px;"
  out[#out + 1] = "}"
  out[#out + 1] = ""
  out[#out + 1] = "/* Role filter: mirrors Filter.isVisible (a role sees only notes tagged with it). */"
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
  out[#out + 1] = ""
  for _, role in ipairs(Roles.list) do
    if role.id ~= Roles.ALL then
      out[#out + 1] = ".note.role-" .. role.id .. " { border-left-color: var(--role-" .. role.id .. "); }"
      out[#out + 1] = ".note.role-" .. role.id .. " .tag { color: var(--role-" .. role.id .. "); }"
    end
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
