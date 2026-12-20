-- Lifecycle and entry points: SavedVariables, slash commands, the addon compartment.
local addonName, ns = ...

local Strings, State = ns.Strings, ns.State

local events = CreateFrame("Frame")
events:RegisterEvent("ADDON_LOADED")
events:RegisterEvent("PLAYER_LOGIN")
events:SetScript("OnEvent", function(self, event, name)
  if event == "PLAYER_LOGIN" then
    -- The minimap has its final size and position now; place the button again.
    if ns.db then
      ns.MinimapButton.Init()
    end
    return
  end
  if name ~= addonName then
    return
  end
  self:UnregisterEvent("ADDON_LOADED")
  RaidPlaybookDB = RaidPlaybookDB or {}
  ns.db = RaidPlaybookDB
  ns.state = State.resolve(ns.Data, ns.db)
  ns.MinimapButton.Init()
end)

local function say(text)
  print(ns.Theme.colorize(ns.Theme.colors.accent, Strings.appName) .. ": " .. text)
end

local function help()
  say("/rpb - toggle the window")
  say("/rpb <raid-id> [boss-id] - open a raid or boss, e.g. /rpb onyxias-lair")
  say("/rpb reset - move the window back to the center at its default size")
  say("/rpb minimap - hide or show the minimap button")
end

SLASH_RAIDPLAYBOOK1 = "/rpb"
SLASH_RAIDPLAYBOOK2 = "/playbook"
local function runCommand(msg)
  local command = State.parseCommand(msg)
  if command.cmd == "toggle" then
    ns.UI.Toggle()
  elseif command.cmd == "reset" then
    ns.UI.ResetPosition()
  elseif command.cmd == "minimap" then
    say(ns.MinimapButton.Toggle() and "minimap button shown" or "minimap button hidden (/rpb minimap brings it back)")
  elseif command.cmd == "open" then
    if not State.selectRaid(ns.Data, ns.state, command.raid) then
      say('no raid "' .. command.raid .. '"')
      return
    end
    if command.boss and not State.selectBoss(ns.Data, ns.state, command.boss) then
      say('no boss "' .. command.boss .. '" in ' .. command.raid)
    end
    ns.UI.Show()
  else
    help()
  end
end

-- Errors are caught so the chat box always closes: an error escaping a slash handler leaves the typed command
-- stuck in the edit box, and with script errors hidden (the default) the player sees nothing at all.
local function safely(fn, ...)
  local ok, err = pcall(fn, ...)
  if not ok then
    say("|cffff5555error:|r " .. tostring(err))
    say("Please report this message. /console scriptErrors 1 shows full details.")
    geterrorhandler()(err)
  end
end

SlashCmdList.RAIDPLAYBOOK = function(msg)
  safely(runCommand, msg)
end

-- Named in the TOC (## AddonCompartmentFunc): the entry in the minimap addon dropdown.
function RaidPlaybook_OnAddonCompartmentClick()
  safely(ns.UI.Toggle)
end
