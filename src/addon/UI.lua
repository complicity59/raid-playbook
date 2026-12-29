-- The addon window. Mirrors the web page: title bar, sidebar (raid list or boss list), content pane with
-- role tabs. Frame code only: every decision comes from ns.State and ns.Filter.
local _, ns = ...

local Theme, Roles, Strings, Filter, State = ns.Theme, ns.Roles, ns.Strings, ns.Filter, ns.State

local UI = {}
ns.UI = UI

local C = Theme.colors
local PAD = Theme.space.md
local GAP = Theme.space.sm
local TITLE_H = 36
local SCROLLBAR_W = 28
local WIDTH, HEIGHT = Theme.size.windowWidth, Theme.size.windowHeight
local SIDEBAR_W, ROW_H = Theme.size.sidebarWidth, Theme.size.rowHeight
-- Width of the content pane for a window width; it follows the window as the grip resizes it.
local function contentWidth(windowWidth)
  return windowWidth - SIDEBAR_W - 2 - PAD * 2 - SCROLLBAR_W
end
local contentW = contentWidth(WIDTH)
local GRIP = 16
local NOTE_INSET = Theme.space.md
local TAB_W = 72
local ICON = Theme.size.iconSize
local BOSS_ROW_H = Theme.size.bossRowHeight

local WHITE = "Interface\\Buttons\\WHITE8x8"
local BACKDROP = { bgFile = WHITE, edgeFile = WHITE, edgeSize = 1 }

local frame -- created on first open
local sidebarButtons = {}
local roleTabs = {}
local pool = { strings = {}, textures = {}, usedStrings = 0, usedTextures = 0 }
local shownBoss
local shownList -- which sidebar list is showing ("" = raid list, else a raid id), to reset its scroll

local function setColor(region, hex)
  local r, g, b = Theme.rgb(hex)
  if region.SetTextColor then
    region:SetTextColor(r, g, b)
  else
    region:SetColorTexture(r, g, b)
  end
end

local function applyBackdrop(f, bg, border)
  f:SetBackdrop(BACKDROP)
  f:SetBackdropColor(Theme.rgb(bg))
  f:SetBackdropBorderColor(Theme.rgb(border))
end

-- Pooled regions inside the scroll child, released and reused on every render.

local function acquireString(font)
  pool.usedStrings = pool.usedStrings + 1
  local fs = pool.strings[pool.usedStrings]
  if not fs then
    fs = frame.child:CreateFontString(nil, "OVERLAY")
    fs:SetJustifyV("TOP")
    fs:SetWordWrap(true)
    pool.strings[pool.usedStrings] = fs
  end
  fs:SetFontObject(font)
  fs:SetJustifyH("LEFT") -- a previous user may have been a right-aligned call number
  fs:ClearAllPoints()
  fs:Show()
  return fs
end

local function acquireTexture()
  pool.usedTextures = pool.usedTextures + 1
  local tex = pool.textures[pool.usedTextures]
  if not tex then
    tex = frame.child:CreateTexture(nil, "ARTWORK")
    pool.textures[pool.usedTextures] = tex
  end
  tex:ClearAllPoints()
  tex:SetTexCoord(0, 1, 0, 1) -- a previous user may have been a cropped diagram
  tex:SetDrawLayer("ARTWORK") -- or the consumes box background
  tex:Show()
  return tex
end

local function releaseAll()
  for i = 1, pool.usedStrings do
    pool.strings[i]:Hide()
  end
  for i = 1, pool.usedTextures do
    pool.textures[i]:Hide()
  end
  pool.usedStrings, pool.usedTextures = 0, 0
end

-- Place a wrapped string at (x, y) in the scroll child and return its height.
local function placeText(font, hex, x, y, width, text)
  local fs = acquireString(font)
  fs:SetPoint("TOPLEFT", x, y)
  fs:SetWidth(width)
  fs:SetText(text)
  setColor(fs, hex)
  return fs:GetStringHeight()
end

-- Hover feedback drawn *behind* the label and icon, like the web's :hover background. (A texture in the
-- HIGHLIGHT layer would sit above the text and, being opaque, blank the row out.) Skipped on the selected
-- item, as on the web where the selected style wins over :hover.
local function addHover(button, inset)
  button.hover = button:CreateTexture(nil, "BACKGROUND", nil, 1)
  button.hover:SetPoint("TOPLEFT", inset, -inset)
  button.hover:SetPoint("BOTTOMRIGHT", -inset, inset)
  setColor(button.hover, C.hover)
  button.hover:Hide()
  button:SetScript("OnEnter", function(self)
    self.hover:SetShown(not self.selected)
  end)
  button:SetScript("OnLeave", function(self)
    self.hover:Hide()
  end)
end

-- Re-apply hover after a re-render: the item under the mouse may have just become the selected one.
local function refreshHover(button)
  button.hover:SetShown(not button.selected and button:IsMouseOver())
end

-- Sidebar

local function sidebarButton(i)
  local b = sidebarButtons[i]
  if not b then
    b = CreateFrame("Button", nil, frame.nav)
    b:SetSize(SIDEBAR_W - GAP * 2, ROW_H)
    b.bg = b:CreateTexture(nil, "BACKGROUND")
    b.bg:SetAllPoints()
    addHover(b, 0)
    b.icon = b:CreateTexture(nil, "ARTWORK")
    b.icon:SetSize(ICON, ICON)
    b.icon:SetPoint("LEFT", GAP, 0)
    b.label = b:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    b.label:SetPoint("RIGHT", -Theme.space.xs, 0)
    b.label:SetJustifyH("LEFT")
    b.label:SetJustifyV("MIDDLE")
    b:SetScript("OnClick", function(self)
      self.onClick()
    end)
    sidebarButtons[i] = b
  end
  return b
end

local function renderSidebar(raid, boss)
  local count, y = 0, -GAP
  -- Same rule as the web (html.lua hasIcons): if any boss in the raid has an icon, every boss row is tall with
  -- an icon slot, so names line up, and names may wrap to two lines.
  local tall = false
  for _, b in ipairs(raid and raid.bosses or {}) do
    tall = tall or b.icon ~= nil
  end
  local selectedTop, selectedBottom
  -- A row without onClick is a wing heading: small muted text, not clickable, no hover.
  local function add(text, hex, selected, onClick, icon, isBoss)
    local heading = onClick == nil
    local rowTall = (isBoss and tall) == true -- WoW setters want real booleans, not nil
    local height = rowTall and BOSS_ROW_H or ROW_H
    count = count + 1
    local b = sidebarButton(count)
    b:ClearAllPoints()
    b:SetPoint("TOPLEFT", GAP, y)
    b:SetHeight(height)
    b.label:SetPoint("LEFT", rowTall and (GAP + ICON + GAP) or GAP, 0)
    b.label:SetWordWrap(rowTall)
    b.label:SetMaxLines(rowTall and 2 or 1)
    if icon then
      b.icon:SetTexture(icon)
      b.icon:Show()
    else
      b.icon:Hide()
    end
    b.label:SetFontObject(heading and GameFontHighlightSmall or GameFontHighlight)
    b.label:SetText(text)
    setColor(b.label, hex)
    b:EnableMouse(not heading)
    if selected then
      setColor(b.bg, C.selected)
      b.bg:Show()
    else
      b.bg:Hide()
    end
    b.selected = selected == true or heading
    refreshHover(b)
    b.onClick = onClick
    b:Show()
    if selected then
      selectedTop, selectedBottom = -y, -y + height
    end
    y = y - height - 2
  end

  if raid then
    add(Strings.allRaids, C.muted, false, function()
      State.showRaidList(ns.state)
      UI.Refresh()
    end)
    y = y - GAP
    local wing -- same as the web: a heading above each wing's bosses (raid.lua wings)
    for i, b in ipairs(raid.bosses) do
      if b.wing and (i == 1 or b.wing ~= wing) then
        if i > 1 then
          y = y - GAP
        end
        add(b.wing:find("|", 1, true) and b.wing or b.wing:upper(), C.muted, false, nil)
      end
      wing = b.wing
      local isCurrent = boss and b.id == boss.id
      add(b.name, isCurrent and C.accent or C.text, isCurrent, function()
        State.selectBoss(ns.Data, ns.state, b.id)
        UI.Refresh()
      end, b.icon, true)
    end
  else
    for _, r in ipairs(ns.Data.raids) do
      add(r.name, C.text, false, function()
        State.selectRaid(ns.Data, ns.state, r.id)
        UI.Refresh()
      end)
    end
  end

  for i = count + 1, #sidebarButtons do
    sidebarButtons[i]:Hide()
  end

  -- The list scrolls (mouse wheel) when it's taller than the window: start at the top when the list changes
  -- (raid list <-> a raid's bosses), and keep the selected boss in view.
  local contentHeight = -y + GAP
  frame.nav:SetHeight(contentHeight)
  local listKey = raid and raid.id or ""
  local offset = (listKey == shownList) and frame.navScroll:GetVerticalScroll() or 0
  shownList = listKey
  frame.navScroll:SetVerticalScroll(
    State.scrollToShow(offset, frame.navScroll:GetHeight(), contentHeight, selectedTop, selectedBottom)
  )
end

-- Role tabs

local function createRoleTabs()
  for i, role in ipairs(Roles.list) do
    local tab = CreateFrame("Button", nil, frame.child, "BackdropTemplate")
    tab:SetSize(TAB_W, ROW_H)
    tab.label = tab:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    tab.label:SetPoint("CENTER")
    tab.label:SetText(role.label)
    addHover(tab, 1)
    tab:SetScript("OnClick", function()
      State.selectRole(ns.state, role.id)
      UI.Refresh()
    end)
    roleTabs[i] = tab
  end
end

local function renderRoleTabs(y)
  for i, role in ipairs(Roles.list) do
    local tab = roleTabs[i]
    tab:ClearAllPoints()
    tab:SetPoint("TOPLEFT", (i - 1) * (TAB_W + Theme.space.xs), y)
    local selected = role.id == ns.state.role
    applyBackdrop(tab, selected and C.selected or C.panel, selected and C.accent or C.border)
    setColor(tab.label, selected and C.accent or C.muted)
    tab.selected = selected
    refreshHover(tab)
    tab:Show()
  end
end

local function hideRoleTabs()
  for _, tab in ipairs(roleTabs) do
    tab:Hide()
  end
end

-- Content pane

local function renderNote(note, y)
  local label, colorKey = Filter.tagFor(note)
  local color = Theme.tagColor(colorKey)
  local text = Theme.colorize(color, label:upper()) .. "  " .. note.text
  local h = placeText(GameFontHighlight, C.text, NOTE_INSET, y, contentW - NOTE_INSET, text)
  if note.image then
    -- Same display size as the web page (the build plans both); shrink only if the pane is narrower.
    local img = note.image
    local scale = math.min(1, (contentW - NOTE_INSET) / img.width)
    local tex = acquireTexture()
    tex:SetTexture(img.path)
    tex:SetTexCoord(0, img.right, 0, img.bottom)
    tex:SetSize(img.width * scale, img.height * scale)
    tex:SetPoint("TOPLEFT", NOTE_INSET, y - h - GAP)
    h = h + GAP + img.height * scale
  end
  local edge = acquireTexture()
  edge:SetPoint("TOPLEFT", 0, y + 2)
  edge:SetSize(Theme.size.edgeWidth, h + 4)
  setColor(edge, color)
  return h
end

-- One Raid Lead call: the number right-aligned in its column, then the wrapped text, like the web's <ol>.
local CALL_NUMBER_W = Theme.size.callNumberWidth
local function renderCall(i, text, y)
  local x = NOTE_INSET + CALL_NUMBER_W + Theme.space.xs
  local number = acquireString(GameFontHighlight)
  number:SetPoint("TOPLEFT", NOTE_INSET, y)
  number:SetWidth(CALL_NUMBER_W)
  number:SetJustifyH("RIGHT")
  number:SetText(i .. ".")
  setColor(number, C.muted)
  return placeText(GameFontHighlight, C.text, x, y, contentW - x, text)
end

local function renderContent(boss)
  releaseAll()
  local y = 0

  if not boss then
    hideRoleTabs()
    local empty = #ns.Data.raids == 0
    y = y - placeText(GameFontNormalLarge, C.accent, 0, y, contentW, empty and Strings.noRaids or Strings.pickRaidTitle)
    y = y - GAP
    y = y - placeText(GameFontHighlight, C.text, 0, y, contentW, empty and Strings.noRaidsBody or Strings.pickRaidBody)
    -- Same as the website's home page: "Brought to you by <stay inside>", the card, and the join line.
    local img = ns.Data.home and ns.Data.home.image
    if img then
      y = y - Theme.space.lg
      y = y - placeText(GameFontNormal, C.accent, 0, y, contentW, Strings.broughtBy)
      y = y - GAP
      local scale = math.min(1, contentW / img.width)
      local w, h = math.floor(img.width * scale + 0.5), math.floor(img.height * scale + 0.5)
      local tex = acquireTexture()
      tex:SetTexture(img.path)
      tex:SetTexCoord(0, img.right, 0, img.bottom)
      tex:SetSize(w, h)
      tex:SetPoint("TOPLEFT", 0, y)
      y = y - h - GAP
      y = y - placeText(GameFontHighlight, C.white, 0, y, contentW, Strings.joinUs)
    end
    frame.child:SetHeight(-y + PAD)
    return
  end

  -- "Helpful consumes" box at the top right; the title and summary wrap beside it, like the web's float.
  -- The Raid Lead tab shows neither the box nor the summary (Filter.showsSummary).
  local role = ns.state.role
  local showSummary = Filter.showsSummary(role)
  local textW, boxBottom = contentW, 0
  if boss.consumes and showSummary then
    local boxW = Theme.size.consumesWidth
    local boxX, inner = contentW - boxW, GAP
    local by = -inner
    by = by
      - placeText(GameFontHighlightSmall, C.muted, boxX + inner, by, boxW - inner * 2, Strings.consumesTitle:upper())
    by = by - Theme.space.xs
    for _, link in ipairs(boss.consumes) do
      by = by - placeText(GameFontHighlightSmall, C.text, boxX + inner, by, boxW - inner * 2, link)
    end
    boxBottom = by - inner
    local box = acquireTexture()
    box:SetDrawLayer("BACKGROUND")
    box:SetPoint("TOPLEFT", boxX, 0)
    box:SetSize(boxW, -boxBottom)
    setColor(box, C.sidebar)
    textW = contentW - boxW - PAD
  end
  y = y - placeText(GameFontNormalLarge, C.accent, 0, y, textW, boss.name)
  if showSummary then
    y = y - GAP
    y = y - placeText(GameFontHighlight, C.text, 0, y, textW, boss.summary)
  end
  y = math.min(y, boxBottom) - PAD
  renderRoleTabs(y)
  y = y - ROW_H - Theme.space.lg

  local phases = Filter.phasesFor(boss, role)
  if #phases == 0 then
    y = y - placeText(GameFontHighlight, C.muted, 0, y, contentW, Filter.emptyMessage(role))
  end
  for i, phase in ipairs(phases) do
    if i > 1 then
      y = y - Theme.space.lg
    end
    y = y - placeText(GameFontNormal, C.accent, 0, y, contentW, phase.name)
    y = y - GAP
    for _, note in ipairs(phase.notes) do
      y = y - renderNote(note, y) - GAP
    end
    for n, call in ipairs(phase.calls or {}) do
      y = y - renderCall(n, call, y) - GAP
    end
  end
  frame.child:SetHeight(-y + PAD)
end

-- Window

-- Apply the saved (or default) position and size.
-- Apply the saved (or default) position and size, on whole pixels so the text stays sharp. Positions saved by
-- older versions may be fractional; they're rounded here too.
local function restoreGeometry()
  frame:ClearAllPoints()
  local p = State.windowPoint(ns.db.point)
  ns.db.point = p
  if p then
    frame:SetPoint(p[1], UIParent, p[2], p[3], p[4])
  else
    frame:SetPoint("CENTER")
  end
  frame:SetSize(State.windowSize(ns.db.size))
end

-- Moving and sizing both end here: remember where the window is and how big, then snap the window onto those
-- whole-pixel values (a drag leaves it at a fractional offset).
local function saveGeometry(self)
  self:StopMovingOrSizing()
  local point, _, relativePoint, x, y = self:GetPoint()
  ns.db.point = State.windowPoint({ point, relativePoint, x, y })
  ns.db.size = { State.windowSize({ self:GetWidth(), self:GetHeight() }) }
  restoreGeometry()
end

local function createWindow()
  frame = CreateFrame("Frame", "RaidPlaybookFrame", UIParent, "BackdropTemplate")
  frame:SetSize(WIDTH, HEIGHT)
  frame:SetFrameStrata("HIGH")
  frame:SetToplevel(true)
  frame:SetClampedToScreen(true)
  frame:SetMovable(true)
  frame:SetResizable(true)
  local size = Theme.size
  frame:SetResizeBounds(size.windowMinWidth, size.windowMinHeight, size.windowMaxWidth, size.windowMaxHeight)
  frame:EnableMouse(true)
  frame:RegisterForDrag("LeftButton")
  frame:SetScript("OnDragStart", frame.StartMoving)
  frame:SetScript("OnDragStop", saveGeometry)
  applyBackdrop(frame, C.panel, C.border)
  frame:Hide()
  tinsert(UISpecialFrames, "RaidPlaybookFrame")

  local title = frame:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
  title:SetPoint("TOPLEFT", PAD, -10)
  title:SetText(Strings.appName)
  setColor(title, C.accent)
  -- Like the website's brand link: clicking the title goes home (the raid list). Brightens on hover.
  local home = CreateFrame("Button", nil, frame)
  home:SetAllPoints(title)
  home:SetScript("OnClick", function()
    State.showRaidList(ns.state)
    UI.Refresh()
  end)
  home:SetScript("OnEnter", function()
    setColor(title, C.white)
  end)
  home:SetScript("OnLeave", function()
    setColor(title, C.accent)
  end)

  -- Always visible: the git tag (v1.2.3) or commit this build came from, same as the website's title bar.
  local version = frame:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
  version:SetPoint("LEFT", title, "RIGHT", PAD, 0)
  version:SetText(ns.Data.version)
  setColor(version, C.muted)

  frame.crumb = frame:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
  frame.crumb:SetPoint("LEFT", version, "RIGHT", PAD, 0)
  setColor(frame.crumb, C.muted)

  local close = CreateFrame("Button", nil, frame, "UIPanelCloseButton")
  close:SetPoint("TOPRIGHT", 0, 0)

  local divider = frame:CreateTexture(nil, "ARTWORK")
  divider:SetPoint("TOPLEFT", 1, -TITLE_H)
  divider:SetPoint("TOPRIGHT", -1, -TITLE_H)
  divider:SetHeight(1)
  setColor(divider, C.border)

  frame.sidebar = CreateFrame("Frame", nil, frame)
  frame.sidebar:SetPoint("TOPLEFT", 1, -TITLE_H - 1)
  frame.sidebar:SetPoint("BOTTOMLEFT", 1, 1)
  frame.sidebar:SetWidth(SIDEBAR_W)
  local sidebarBg = frame.sidebar:CreateTexture(nil, "BACKGROUND")
  sidebarBg:SetAllPoints()
  setColor(sidebarBg, C.sidebar)
  local sidebarEdge = frame.sidebar:CreateTexture(nil, "ARTWORK")
  sidebarEdge:SetPoint("TOPRIGHT")
  sidebarEdge:SetPoint("BOTTOMRIGHT")
  sidebarEdge:SetWidth(1)
  setColor(sidebarEdge, C.border)

  -- Sidebar entries live in a scroll child so long boss lists (Hyjal has 13) scroll with the mouse wheel.
  frame.navScroll = CreateFrame("ScrollFrame", nil, frame.sidebar)
  frame.navScroll:SetPoint("TOPLEFT")
  frame.navScroll:SetPoint("BOTTOMRIGHT", -1, 0)
  frame.nav = CreateFrame("Frame", nil, frame.navScroll)
  frame.nav:SetSize(SIDEBAR_W - 1, 1)
  frame.navScroll:SetScrollChild(frame.nav)
  frame.navScroll:EnableMouseWheel(true)
  frame.navScroll:SetScript("OnMouseWheel", function(self, delta)
    local step = BOSS_ROW_H + 2
    self:SetVerticalScroll(
      State.clampScroll(self:GetVerticalScroll() - delta * step, self:GetHeight(), frame.nav:GetHeight())
    )
  end)

  frame.scroll = CreateFrame("ScrollFrame", "RaidPlaybookScrollFrame", frame, "UIPanelScrollFrameTemplate")
  frame.scroll:SetPoint("TOPLEFT", frame.sidebar, "TOPRIGHT", PAD, -PAD)
  frame.scroll:SetPoint("BOTTOMRIGHT", -SCROLLBAR_W, PAD + GRIP) -- keep the scroll bar clear of the grip
  frame.child = CreateFrame("Frame", nil, frame.scroll)
  frame.child:SetSize(contentW, 1)
  frame.scroll:SetScrollChild(frame.child)

  -- Spell and item references in the text are real game links (see Markup.lua): hover shows the game's
  -- tooltip, click pins it like a chat link, and shift-click puts the link in the chat box.
  frame.child:SetHyperlinksEnabled(true)
  frame.child:SetScript("OnHyperlinkEnter", function(self, link)
    local kind, id = State.linkTarget(link)
    if kind then
      GameTooltip:SetOwner(self, "ANCHOR_CURSOR")
      if kind == "spell" then
        GameTooltip:SetSpellByID(id)
      else
        GameTooltip:SetItemByID(id)
      end
      GameTooltip:Show()
    end
  end)
  frame.child:SetScript("OnHyperlinkLeave", function()
    GameTooltip:Hide()
  end)
  frame.child:SetScript("OnHyperlinkClick", function(_, link, text, button)
    local kind, id = State.linkTarget(link)
    if not kind then
      return
    end
    if IsModifiedClick("CHATLINK") then
      -- Insert the game's own link (correct name, quality color and brackets) rather than our display text.
      -- An item the client hasn't cached yet has no link; the click then does nothing.
      local gameLink
      if kind == "spell" then
        gameLink = C_Spell.GetSpellLink(id)
      else
        gameLink = select(2, C_Item.GetItemInfo(id))
      end
      if gameLink then
        ChatEdit_InsertLink(gameLink)
      end
    else
      SetItemRef(link, text, button)
    end
  end)

  -- Resize grip in the bottom-right corner (the chat window's art). The text re-wraps as the window changes.
  local grip = CreateFrame("Button", nil, frame)
  grip:SetSize(GRIP, GRIP)
  grip:SetPoint("BOTTOMRIGHT", -2, 2)
  grip:SetNormalTexture("Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-Up")
  grip:SetPushedTexture("Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-Down")
  grip:SetScript("OnMouseDown", function()
    frame:StartSizing("BOTTOMRIGHT")
  end)
  grip:SetScript("OnMouseUp", function()
    saveGeometry(frame)
  end)
  frame:SetScript("OnSizeChanged", function(self, width)
    contentW = contentWidth(width)
    self.child:SetWidth(contentW)
    if self:IsShown() then
      UI.Refresh()
    end
  end)

  createRoleTabs()
  restoreGeometry()
end

function UI.Refresh()
  if not frame then
    return
  end
  State.persist(ns.state, ns.db)
  local raid, boss = State.current(ns.Data, ns.state)
  frame.crumb:SetText(raid and raid.name or "")
  renderSidebar(raid, boss)
  renderContent(boss)
  local bossKey = boss and (raid.id .. "/" .. boss.id)
  if bossKey ~= shownBoss then
    frame.scroll:SetVerticalScroll(0)
    shownBoss = bossKey
  end
end

-- Forget a window whose creation failed part-way, so the next attempt starts clean instead of reusing it.
local function discardWindow()
  if frame then
    frame:Hide()
  end
  frame, shownBoss, shownList = nil, nil, nil
  sidebarButtons, roleTabs = {}, {}
  pool = { strings = {}, textures = {}, usedStrings = 0, usedTextures = 0 }
end

function UI.Show()
  if not frame then
    local ok, err = pcall(createWindow)
    if not ok then
      discardWindow()
      error(err, 0)
    end
  end
  UI.Refresh()
  frame:Show()
end

function UI.Toggle()
  if frame and frame:IsShown() then
    frame:Hide()
  else
    UI.Show()
  end
end

-- Back to the center at the default size.
function UI.ResetPosition()
  ns.db.point, ns.db.size = nil, nil
  if frame then
    restoreGeometry()
  end
end
