-- Design tokens shared by both UIs. The build emits them as CSS custom properties; the addon reads them
-- directly. No color literal belongs anywhere else.
local _, ns = ...
ns = ns or {}

local Theme = {
  colors = {
    bg = "#0b0b0d", -- page background (web only; the addon floats over the game)
    panel = "#16161a", -- window background
    sidebar = "#111114",
    border = "#3a3a44",
    text = "#e8e6e3",
    white = "#ffffff", -- the home page join line; the title on hover
    muted = "#9a978f",
    accent = "#ffd100", -- WoW gold
    hover = "#24242b",
    selected = "#2e2a14",
    spell = "#71d5ff", -- spell references; the color WoW uses for spell links
  },

  -- Keyed by Roles ids (except "all").
  roles = {
    tank = "#c69b6d",
    healer = "#4cc76a",
    melee = "#e8554e",
    ranged = "#4dabf7",
  },

  -- The note classes that aren't roles (Filter.RAID, Filter.POSITIONING).
  tags = {
    raid = "#c8c4bb",
    positioning = "#b48cff",
  },

  -- Raid target marker colors, used by the web glyphs (the addon uses the game's own icons).
  markers = {
    star = "#ffe14d",
    circle = "#ff9a2e",
    diamond = "#c86cff",
    triangle = "#5fd35f",
    moon = "#cfd8ff",
    square = "#3fa3ff",
    cross = "#ff4d4d",
    skull = "#f2f2f2",
  },

  space = { xs = 4, sm = 8, md = 12, lg = 16 },

  size = {
    consumesWidth = 190, -- the "Helpful consumes" box at the top right of a boss
    windowWidth = 800, -- addon window
    windowHeight = 600, -- shows 10 bosses in tall icon rows; longer lists scroll (mouse wheel)
    -- Resize bounds for the addon window's grip. The minimum width fits the sidebar and all six tabs.
    windowMinWidth = 730,
    windowMinHeight = 400,
    windowMaxWidth = 1400,
    windowMaxHeight = 1000,
    pageWidth = 960, -- web max width
    sidebarWidth = 220,
    rowHeight = 22, -- sidebar entries and role tabs
    edgeWidth = 3, -- colored bar on role-specific notes
    callNumberWidth = 24, -- the "1." column of the Raid Lead calls
    iconSize = 40, -- boss icons in the sidebar, both UIs
    bossRowHeight = 48, -- boss rows in a raid that has icons (names may wrap to two lines)
    iconTexture = 64, -- boss icons are resized to this square for the addon
    imageMaxWidth = 512, -- diagrams are shown at most this big in both UIs (also the addon texture limit)
    imageMaxHeight = 512,
  },
}

-- "#rrggbb" -> r, g, b in 0..1, the form WoW's SetTextColor / SetColorTexture take.
function Theme.rgb(hex)
  return tonumber(hex:sub(2, 3), 16) / 255, tonumber(hex:sub(4, 5), 16) / 255, tonumber(hex:sub(6, 7), 16) / 255
end

-- Edge and label color for a note, from the color key Filter.tagFor returns (a role id, "raid" or "positioning").
function Theme.tagColor(key)
  return Theme.roles[key] or Theme.tags[key]
end

-- Wrap text in a WoW color escape.
function Theme.colorize(hex, text)
  return "|cff" .. hex:sub(2) .. text .. "|r"
end

ns.Theme = Theme
return Theme
