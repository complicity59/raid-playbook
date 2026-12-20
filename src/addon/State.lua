-- Navigation state (which raid, boss and role are shown) and slash-command parsing. Pure Lua with no WoW
-- API, so all of it is unit-tested in spec/addon/state_spec.lua.
local _, ns = ...

local State = {}

local function findById(list, id)
  if id == nil then
    return nil
  end
  for _, item in ipairs(list) do
    if item.id == id then
      return item
    end
  end
  return nil
end

-- A state whose ids all exist in `data`, built from saved values that may be stale (a raid or boss removed
-- since the last session). raid == nil means the raid list is showing.
function State.resolve(data, saved)
  saved = saved or {}
  local state = { role = "all" }
  if saved.role and ns.Roles.byId[saved.role] then
    state.role = saved.role
  end
  local raid = findById(data.raids, saved.raid)
  if raid then
    state.raid = raid.id
    local boss = findById(raid.bosses, saved.boss) or raid.bosses[1]
    state.boss = boss and boss.id
  end
  return state
end

-- The raid and boss tables for a state (both nil on the raid list).
function State.current(data, state)
  local raid = findById(data.raids, state.raid)
  return raid, raid and findById(raid.bosses, state.boss)
end

function State.showRaidList(state)
  state.raid, state.boss = nil, nil
end

-- Show a boss. A different boss opens on the All tab; the same boss keeps the current tab.
local function showBoss(state, bossId)
  if bossId ~= state.boss then
    state.role = ns.Roles.ALL
  end
  state.boss = bossId
end

-- Select a raid and its first boss. Returns false if the raid does not exist.
function State.selectRaid(data, state, raidId)
  local raid = findById(data.raids, raidId)
  if not raid then
    return false
  end
  state.raid = raid.id
  showBoss(state, raid.bosses[1] and raid.bosses[1].id)
  return true
end

-- Select a boss of the current raid. Returns false if it does not exist.
function State.selectBoss(data, state, bossId)
  local raid = findById(data.raids, state.raid)
  if not (raid and findById(raid.bosses, bossId)) then
    return false
  end
  showBoss(state, bossId)
  return true
end

function State.selectRole(state, roleId)
  if not ns.Roles.byId[roleId] then
    return false
  end
  state.role = roleId
  return true
end

-- What a game link from our text points at: "spell", id for "spell:1302623:0" and "item", id for
-- "item:6453"; nil for any other link type.
function State.linkTarget(link)
  local kind, id = (link or ""):match("^(%a+):(%d+)")
  if kind == "spell" or kind == "item" then
    return kind, tonumber(id)
  end
end

-- Keep a scroll offset within 0..(content - view).
function State.clampScroll(offset, viewHeight, contentHeight)
  return math.max(0, math.min(offset, math.max(0, contentHeight - viewHeight)))
end

-- The scroll offset that keeps the selected row (top/bottom measured from the top of the list) in view,
-- moving as little as possible from `offset`. With no selected row, just clamps.
function State.scrollToShow(offset, viewHeight, contentHeight, top, bottom)
  if top and top < offset then
    offset = top
  elseif bottom and bottom > offset + viewHeight then
    offset = bottom - viewHeight
  end
  return State.clampScroll(offset, viewHeight, contentHeight)
end

-- The window size to use: the saved { width, height } kept within the resize bounds, else the default.
function State.windowSize(saved)
  local size = ns.Theme.size
  if type(saved) ~= "table" or type(saved[1]) ~= "number" or type(saved[2]) ~= "number" then
    return size.windowWidth, size.windowHeight
  end
  local function clamp(v, lo, hi)
    return math.max(lo, math.min(hi, math.floor(v + 0.5)))
  end
  return clamp(saved[1], size.windowMinWidth, size.windowMaxWidth),
    clamp(saved[2], size.windowMinHeight, size.windowMaxHeight)
end

-- The window position to save and restore: { point, relativePoint, x, y } with x and y rounded to whole
-- pixels, or nil if `saved` isn't a valid position. A fractional offset (what GetPoint reports after a drag)
-- puts every FontString between screen pixels and the text renders blurry.
function State.windowPoint(saved)
  if type(saved) ~= "table" or type(saved[1]) ~= "string" or type(saved[2]) ~= "string" then
    return nil
  end
  if type(saved[3]) ~= "number" or type(saved[4]) ~= "number" then
    return nil
  end
  return { saved[1], saved[2], math.floor(saved[3] + 0.5), math.floor(saved[4] + 0.5) }
end

-- Copy the parts of the state worth remembering into SavedVariables.
function State.persist(state, db)
  db.raid, db.boss, db.role = state.raid, state.boss, state.role
end

-- "/rpb"                 -> { cmd = "toggle" }
-- "/rpb help"            -> { cmd = "help" }
-- "/rpb reset"           -> { cmd = "reset" }   (window position and size)
-- "/rpb <raid> [boss]"   -> { cmd = "open", raid = ..., boss = ... }
-- Minimap button position as an angle in degrees: 0 = east (right), counterclockwise. Default bottom-left.
State.MINIMAP_DEFAULT_ANGLE = 225

-- A saved angle if it is a usable number (normalized to 0..360), else the default.
function State.minimapAngle(saved)
  if type(saved) ~= "number" or saved ~= saved or saved == math.huge or saved == -math.huge then
    return State.MINIMAP_DEFAULT_ANGLE
  end
  return saved % 360
end

-- Offset from the minimap center for an angle and radius, on whole pixels (fractions blur the icon).
function State.minimapOffset(angle, radius)
  local a = math.rad(angle)
  return math.floor(math.cos(a) * radius + 0.5), math.floor(math.sin(a) * radius + 0.5)
end

-- The angle (0..360) of a cursor at (px, py) around a center at (cx, cy), all in the same coordinates.
function State.angleFromCursor(cx, cy, px, py)
  return math.deg(math.atan2(py - cy, px - cx)) % 360
end

function State.parseCommand(msg)
  local words = {}
  for word in (msg or ""):lower():gmatch("%S+") do
    words[#words + 1] = word
  end
  local first = words[1]
  if first == nil then
    return { cmd = "toggle" }
  elseif first == "help" or first == "reset" or first == "minimap" then
    return { cmd = first }
  end
  return { cmd = "open", raid = first, boss = words[2] }
end

ns.State = State
