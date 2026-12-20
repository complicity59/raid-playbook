-- Inline markup for content text: **bold**, {marker} raid target icons and [Name] references to the boss's
-- `spells` or `items` list (name -> in-game ID, or false while the ID is unknown). Everything else is literal.
-- Rendering happens at build time for every target, so the addon never parses markup in game.
local _, ns = ...
ns = ns or {}

local Markup = {}

-- WoW raid target index, display label, and the glyph (CSS escape) the web uses in place of the icon.
Markup.markers = {
  star = { index = 1, label = "Star", glyph = "2605" },
  circle = { index = 2, label = "Circle", glyph = "25CF" },
  diamond = { index = 3, label = "Diamond", glyph = "25C6" },
  triangle = { index = 4, label = "Triangle", glyph = "25B2" },
  moon = { index = 5, label = "Moon", glyph = "263E" },
  square = { index = 6, label = "Square", glyph = "25A0" },
  cross = { index = 7, label = "Cross", glyph = "2716" },
  skull = { index = 8, label = "Skull", glyph = "2620" },
}

-- Marker names in index order, for deterministic iteration.
Markup.markerNames = { "star", "circle", "diamond", "triangle", "moon", "square", "cross", "skull" }

-- Where the website links spells and items that have an ID.
Markup.SPELL_URL = "https://www.wowhead.com/forever/spell="
Markup.ITEM_URL = "https://www.wowhead.com/forever/item="

-- Split text into { type = "text" | "bold" | "marker" | "spell" | "item", value = ... } tokens. "bold" tokens
-- toggle. `spells` and `items` are the boss's tables (name -> id or false); `spells` is nil where references
-- aren't allowed. A name is looked up in spells first. Returns tokens, errors (empty when well-formed).
function Markup.tokenize(text, spells, items)
  local tokens, errors = {}, {}
  local i, n, bold = 1, #text, false
  local function push(kind, value)
    tokens[#tokens + 1] = { type = kind, value = value }
  end
  while i <= n do
    local s = text:find("[%*{%[]", i)
    if not s then
      push("text", text:sub(i))
      break
    end
    if s > i then
      push("text", text:sub(i, s - 1))
    end
    local c = text:sub(s, s)
    if text:sub(s, s + 1) == "**" then
      bold = not bold
      push("bold", bold)
      i = s + 2
    elseif c == "{" then
      local e = text:find("}", s, true)
      local name = e and text:sub(s + 1, e - 1)
      if name and Markup.markers[name] then
        push("marker", name)
        i = e + 1
      else
        errors[#errors + 1] = e and ("unknown marker {" .. name .. "}") or "unclosed {"
        push("text", "{")
        i = s + 1
      end
    elseif c == "[" then
      local e = text:find("]", s, true)
      local name = e and text:sub(s + 1, e - 1)
      if name and spells and spells[name] ~= nil then
        push("spell", name)
        i = e + 1
      elseif name and spells and items and items[name] ~= nil then
        push("item", name)
        i = e + 1
      else
        if not e then
          errors[#errors + 1] = "unclosed ["
        elseif spells then
          errors[#errors + 1] = "unknown spell or item [" .. name .. "] (add it to this boss's spells or items)"
        else
          errors[#errors + 1] = "spell references are not allowed here: [" .. name .. "]"
        end
        push("text", "[")
        i = s + 1
      end
    else
      push("text", "*")
      i = s + 1
    end
  end
  if bold then
    errors[#errors + 1] = "unclosed **"
  end
  return tokens, errors
end

function Markup.validate(text, spells, items)
  local _, errors = Markup.tokenize(text, spells, items)
  return errors
end

-- Names of the given kind ("spell" or "item") referenced by `text`, in order of appearance (may repeat).
function Markup.referencesUsed(text, kind, spells, items)
  local names = {}
  for _, token in ipairs((Markup.tokenize(text, spells, items))) do
    if token.type == kind then
      names[#names + 1] = token.value
    end
  end
  return names
end

function Markup.spellsUsed(text, spells, items)
  return Markup.referencesUsed(text, "spell", spells, items)
end

local function escapeHtml(s)
  return (s:gsub("&", "&amp;"):gsub("<", "&lt;"):gsub(">", "&gt;"):gsub('"', "&quot;"))
end
Markup.escapeHtml = escapeHtml

local function htmlReference(name, id, url, class)
  if not id then
    return '<span class="' .. class .. '">' .. escapeHtml(name) .. "</span>"
  end
  return '<a class="'
    .. class
    .. '" href="'
    .. url
    .. id
    .. '" target="_blank" rel="noopener">'
    .. escapeHtml(name)
    .. "</a>"
end

local function wowColor(name)
  return "|cff" .. ns.Theme.colors[name]:sub(2)
end

-- Renderers take (value, spells, state); state.bold tells whether bold is open.
local renderers = {
  wow = {
    text = function(s)
      return (s:gsub("|", "||"))
    end,
    bold = function(open)
      return open and wowColor("accent") or "|r"
    end,
    marker = function(name)
      return "|TInterface\\TargetingFrame\\UI-RaidTargetingIcon_" .. Markup.markers[name].index .. ":0|t"
    end,
    -- A real game spell link when the ID is known (hover, click and shift-click work like any spell link),
    -- plain spell-colored text otherwise. Colors don't nest, so reopen bold afterwards if it was open.
    spell = function(name, spells, state)
      local id, shown = spells[name], name:gsub("|", "||")
      local out = id and (wowColor("spell") .. "|Hspell:" .. id .. ":0|h" .. shown .. "|h|r")
        or (wowColor("spell") .. shown .. "|r")
      return state.bold and (out .. wowColor("accent")) or out
    end,
    -- Items work the same way, with a game item link (the game's item tooltip on hover).
    item = function(name, items, state)
      local id, shown = items[name], name:gsub("|", "||")
      local out = id and (wowColor("spell") .. "|Hitem:" .. id .. "|h" .. shown .. "|h|r")
        or (wowColor("spell") .. shown .. "|r")
      return state.bold and (out .. wowColor("accent")) or out
    end,
  },
  html = {
    text = escapeHtml,
    bold = function(open)
      return open and "<strong>" or "</strong>"
    end,
    marker = function(name)
      local label = Markup.markers[name].label
      return '<span class="marker marker-' .. name .. '" role="img" aria-label="' .. label .. '"></span>'
    end,
    -- Links to the spell's or item's Wowhead page when the ID is known.
    spell = function(name, spells)
      return htmlReference(name, spells[name], Markup.SPELL_URL, "spell")
    end,
    item = function(name, items)
      return htmlReference(name, items[name], Markup.ITEM_URL, "spell item")
    end,
  },
  -- For places that cannot hold markup: <title>, aria labels.
  plain = {
    text = function(s)
      return s
    end,
    bold = function()
      return ""
    end,
    marker = function(name)
      return Markup.markers[name].label
    end,
    spell = function(name)
      return name
    end,
    item = function(name)
      return name
    end,
  },
}

-- Render text for "wow", "html" or "plain". `spells` and `items` are the boss's tables, needed only when the
-- text references them. Malformed markup renders literally (validation reports it).
function Markup.render(text, target, spells, items)
  local r = assert(renderers[target], "unknown markup target")
  local tokens = Markup.tokenize(text, spells, items)
  local out, state = {}, { bold = false }
  for _, token in ipairs(tokens) do
    if token.type == "bold" then
      state.bold = token.value
    end
    out[#out + 1] = r[token.type](token.value, token.type == "item" and items or spells, state)
  end
  if state.bold then
    out[#out + 1] = r.bold(false)
  end
  return table.concat(out)
end

ns.Markup = Markup
return Markup
