-- Minimal stand-ins for the WoW API, for smoke-testing addon files outside the client. They make frame
-- code runnable, not verifiable: layout is checked in game (see the lua-testing skill).
local M = {}

-- Setters the real client rejects unless given an actual boolean (nil errors with "bad argument #1").
local BOOLEAN_SETTERS = {
  SetWordWrap = true,
  SetToplevel = true,
  SetClampedToScreen = true,
  SetMovable = true,
  SetResizable = true,
  EnableMouse = true,
  SetHyperlinksEnabled = true,
  SetShown = true,
  EnableMouseWheel = true,
}

-- A frame/region whose every method exists. Get* returns 0, Is* returns false, Create* returns another
-- fake, and SetScript/HookScript record handlers so tests can fire them.
local function fake(name)
  local obj = { scripts = {}, shown = false, name = name }
  return setmetatable(obj, {
    __index = function(_, key)
      if BOOLEAN_SETTERS[key] then
        return function(self, value)
          if type(value) ~= "boolean" then
            error("bad argument #1 to '" .. key .. "' (Usage: self:" .. key .. "(boolean))", 2)
          end
          if key == "SetShown" then
            self.shown = value
          end
        end
      end
      if key == "SetScript" then
        return function(self, event, fn)
          self.scripts[event] = fn
        end
      elseif key == "Show" then
        return function(self)
          self.shown = true
        end
      elseif key == "Hide" then
        return function(self)
          self.shown = false
        end
      elseif key == "IsShown" then
        return function(self)
          return self.shown
        end
      elseif key == "GetPoint" then
        return function()
          return "CENTER", nil, "CENTER", 10, -20
        end
      elseif key == "CreateTexture" then
        return function(_, _, layer)
          M.textureLayers[#M.textureLayers + 1] = layer
          return fake()
        end
      elseif key:find("^Create") then
        return function()
          return fake()
        end
      elseif key:find("^Get") then
        return function()
          return 0
        end
      elseif key:find("^Is") then
        return function()
          return false
        end
      end
      return function() end
    end,
  })
end
M.fake = fake

local GLOBALS = {
  "CreateFrame",
  "UIParent",
  "UISpecialFrames",
  "SlashCmdList",
  "tinsert",
  "print",
  "GameFontNormal",
  "GameFontNormalLarge",
  "GameFontHighlight",
  "GameFontHighlightSmall",
  "GameTooltip",
  "SetItemRef",
  "IsModifiedClick",
  "ChatEdit_InsertLink",
  "C_Spell",
  "C_Item",
  "Minimap",
  "GetCursorPosition",
  "geterrorhandler",
  "RaidPlaybookDB",
  "SLASH_RAIDPLAYBOOK1",
  "SLASH_RAIDPLAYBOOK2",
  "RaidPlaybook_OnAddonCompartmentClick",
}

function M.install()
  M.saved = {}
  for _, k in ipairs(GLOBALS) do
    M.saved[k] = _G[k]
  end
  M.frames = {}
  M.textureLayers = {}
  M.printed = {}
  _G.CreateFrame = function(_, name, parent)
    local f = fake(name)
    f.parent = parent
    M.frames[#M.frames + 1] = f
    return f
  end
  _G.UIParent = fake("UIParent")
  _G.Minimap = fake("Minimap")
  _G.Minimap.GetCenter = function()
    return 100, 100
  end
  _G.Minimap.GetWidth = function()
    return 140
  end
  _G.Minimap.GetEffectiveScale = function()
    return 1
  end
  M.cursor = { 0, 0 }
  _G.GetCursorPosition = function()
    return M.cursor[1], M.cursor[2]
  end
  _G.UISpecialFrames = {}
  _G.SlashCmdList = {}
  _G.tinsert = table.insert
  _G.print = function(...)
    M.printed[#M.printed + 1] = table.concat({ ... }, " ")
  end
  _G.GameFontNormal, _G.GameFontNormalLarge, _G.GameFontHighlight, _G.GameFontHighlightSmall = {}, {}, {}, {}
  _G.GameTooltip = fake("GameTooltip")
  M.modified = false -- what IsModifiedClick("CHATLINK") returns
  M.chat, M.itemRefs = {}, {}
  _G.IsModifiedClick = function()
    return M.modified
  end
  _G.ChatEdit_InsertLink = function(link)
    M.chat[#M.chat + 1] = link
  end
  _G.SetItemRef = function(link)
    M.itemRefs[#M.itemRefs + 1] = link
  end
  M.errors = {}
  _G.geterrorhandler = function()
    return function(err)
      M.errors[#M.errors + 1] = err
    end
  end
  _G.C_Spell = {
    GetSpellLink = function(id)
      return "|cff71d5ff|Hspell:" .. id .. ":0|h[Spell " .. id .. "]|h|r"
    end,
  }
  M.cachedItems = { [6453] = true } -- items GetItemInfo knows; others return nil like an uncached item
  _G.C_Item = {
    GetItemInfo = function(id)
      if M.cachedItems[id] then
        return "Item " .. id, "|cffffffff|Hitem:" .. id .. "::::::::|h[Item " .. id .. "]|h|r"
      end
    end,
  }
  _G.RaidPlaybookDB = nil
end

function M.uninstall()
  for _, k in ipairs(GLOBALS) do
    _G[k] = M.saved[k]
  end
end

-- Fire an event at every frame that registered an OnEvent handler.
function M.fire(event, ...)
  for _, f in ipairs(M.frames) do
    if f.scripts.OnEvent then
      f.scripts.OnEvent(f, event, ...)
    end
  end
end

return M
