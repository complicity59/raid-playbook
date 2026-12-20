-- Lua 5.1 is what the WoW client runs.
std = "lua51"
max_line_length = 120
codes = true

exclude_files = { "dist/", ".direnv/", "spec/fixtures/expected/" }

-- Globals the addon creates. Keep this list short: every entry is shared with every other addon.
local ADDON_GLOBALS = {
  "RaidPlaybookDB", -- SavedVariables
  "SLASH_RAIDPLAYBOOK1",
  "SLASH_RAIDPLAYBOOK2",
  "RaidPlaybook_OnAddonCompartmentClick", -- ## AddonCompartmentFunc
  "SlashCmdList", -- Blizzard-owned; we add our RAIDPLAYBOOK entry
}

-- WoW API the addon reads. Add to this list deliberately, not reflexively.
local WOW_API = {
  "CreateFrame",
  "UIParent",
  "UISpecialFrames",
  "GameFontNormal",
  "GameFontNormalLarge",
  "GameFontHighlight",
  "GameFontHighlightSmall",
  "tinsert",
  "GameTooltip",
  "SetItemRef",
  "IsModifiedClick",
  "ChatEdit_InsertLink",
  "C_Spell",
  "C_Item",
  "Minimap",
  "GetCursorPosition",
  "geterrorhandler",
}

-- Shared modules also run in the build, so they get plain Lua 5.1 and nothing else.
files["src/shared/"] = { std = "lua51" }

files["src/addon/"] = { globals = ADDON_GLOBALS, read_globals = WOW_API }

files["tools/"] = { std = "lua51" }

-- Content is prose that officers edit; long note strings are clearer unbroken than split with "..".
files["content/"] = { max_line_length = false }

-- The smoke test installs fake WoW globals and reads the ones the addon sets.
files["spec/"] = { std = "+busted", globals = ADDON_GLOBALS }
