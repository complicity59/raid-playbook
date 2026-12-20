-- The round logo button on the minimap edge: click toggles the window, drag moves it around the minimap.
-- Frame code only: the angle and offset math lives in State (minimapAngle, minimapOffset, angleFromCursor).
local _, ns = ...

local State, Strings = ns.State, ns.Strings

local MinimapButton = {}
ns.MinimapButton = MinimapButton

local SIZE = 31
local LOGO = "Interface\\AddOns\\RaidPlaybook\\images\\logo"
local button

-- Distance from the minimap center to the button center: just outside the minimap's edge.
local function radius()
  return Minimap:GetWidth() / 2 + 5
end

local function place()
  local x, y = State.minimapOffset(State.minimapAngle(ns.db.minimapAngle), radius())
  button:ClearAllPoints()
  button:SetPoint("CENTER", Minimap, "CENTER", x, y)
end

local function followCursor()
  local mx, my = Minimap:GetCenter()
  local cx, cy = GetCursorPosition()
  local scale = Minimap:GetEffectiveScale()
  ns.db.minimapAngle = State.angleFromCursor(mx, my, cx / scale, cy / scale)
  place()
end

local function create()
  -- Named so minimap button collectors (and /dump, /fstack) can find it.
  button = CreateFrame("Button", "RaidPlaybookMinimapButton", Minimap)
  button:SetSize(SIZE, SIZE)
  button:SetFrameStrata("MEDIUM")
  button:SetFrameLevel(8)
  button:RegisterForClicks("LeftButtonUp")
  button:RegisterForDrag("LeftButton")

  -- The usual minimap button look: dark disc, the logo masked to a circle, the gold tracking ring on top.
  local background = button:CreateTexture(nil, "BACKGROUND")
  background:SetTexture("Interface\\Minimap\\UI-Minimap-Background")
  background:SetSize(24, 24)
  background:SetPoint("CENTER")
  local logo = button:CreateTexture(nil, "ARTWORK")
  logo:SetTexture(LOGO)
  logo:SetSize(20, 20)
  logo:SetPoint("CENTER")
  if logo.SetMask then -- round crop where the client supports it; a square logo otherwise
    logo:SetMask("Interface\\CharacterFrame\\TempPortraitAlphaMask")
  end
  local ring = button:CreateTexture(nil, "OVERLAY")
  ring:SetTexture("Interface\\Minimap\\MiniMap-TrackingBorder")
  ring:SetSize(53, 53)
  ring:SetPoint("TOPLEFT")

  button:SetScript("OnClick", function()
    ns.UI.Toggle()
  end)
  button:SetScript("OnDragStart", function(self)
    self:SetScript("OnUpdate", followCursor)
  end)
  button:SetScript("OnDragStop", function(self)
    self:SetScript("OnUpdate", nil)
  end)
  button:SetScript("OnEnter", function(self)
    GameTooltip:SetOwner(self, "ANCHOR_LEFT")
    GameTooltip:SetText(Strings.appName)
    GameTooltip:AddLine(Strings.minimapHint, 1, 1, 1)
    GameTooltip:Show()
  end)
  button:SetScript("OnLeave", function()
    GameTooltip:Hide()
  end)
end

-- Called once SavedVariables are loaded, and again at PLAYER_LOGIN when the minimap has its final size.
-- Shows the button unless the player hid it with /rpb minimap.
function MinimapButton.Init()
  if not button then
    create()
  end
  place()
  button:SetShown(not ns.db.minimapHidden)
end

-- /rpb minimap: hide or show the button. Returns true when it is now shown.
function MinimapButton.Toggle()
  ns.db.minimapHidden = not ns.db.minimapHidden
  MinimapButton.Init()
  return not ns.db.minimapHidden
end
