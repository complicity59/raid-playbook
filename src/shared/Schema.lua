-- Validation for content files. Every function returns a list of "path: problem" strings, empty when valid,
-- so the build can report every mistake at once.
local _, ns = ...
ns = ns or {}

local Schema = {}

local RAID_KEYS = { id = true, name = true, order = true, bosses = true }
local BOSS_KEYS = { id = true, name = true, icon = true, summary = true, spells = true, phases = true }
local PHASE_KEYS = { name = true, notes = true }
local NOTE_KEYS = { text = true, roles = true, image = true, alt = true }

-- Image files live in content/<raid>/images/ and are referenced by bare file name.
local IMAGE_PATTERN = "^[%w_%-]+%.png$"

-- Lowercase kebab-case; a leading "_" marks an unpublished example.
local ID_PATTERN = "^_?[a-z0-9]+[a-z0-9%-]*$"

local function isArray(t)
  if type(t) ~= "table" then
    return false
  end
  local count = 0
  for _ in pairs(t) do
    count = count + 1
  end
  for i = 1, count do
    if t[i] == nil then
      return false
    end
  end
  return true
end

local function sortedKeys(t)
  local keys = {}
  for k in pairs(t) do
    keys[#keys + 1] = tostring(k)
  end
  table.sort(keys)
  return keys
end

local function join(path, key)
  if path == "" then
    return key
  end
  return path .. "." .. key
end

local function checkKeys(t, allowed, path, err)
  for _, k in ipairs(sortedKeys(t)) do
    if not allowed[k] then
      err(join(path, k), "unknown field")
    end
  end
end

local function checkId(value, path, err)
  if type(value) ~= "string" or not value:find(ID_PATTERN) or value:find("%-$") then
    err(path, 'must be lowercase kebab-case, e.g. "onyxias-lair"')
    return false
  end
  return true
end

local function checkText(value, path, err, spells)
  if type(value) ~= "string" or not value:find("%S") then
    err(path, "must be a non-empty string")
    return
  end
  for _, problem in ipairs(ns.Markup.validate(value, spells and spells.defined)) do
    err(path, problem)
  end
  if spells then
    for _, name in ipairs(ns.Markup.spellsUsed(value, spells.defined)) do
      spells.used[name] = true
    end
  end
end

local function checkImage(value, path, err)
  if type(value) ~= "string" or not value:find(IMAGE_PATTERN) then
    err(path, "must be a PNG file name in this raid's images/ folder, e.g. chillhowl.png")
  end
end

local function collector()
  local errors = {}
  return errors, function(path, message)
    errors[#errors + 1] = path .. ": " .. message
  end
end

function Schema.validateRaid(raid, dirName)
  local errors, err = collector()
  if type(raid) ~= "table" then
    err("raid.lua", "must return a table")
    return errors
  end
  checkKeys(raid, RAID_KEYS, "", err)
  if checkId(raid.id, "id", err) and dirName and raid.id ~= dirName then
    err("id", 'must match the directory name "' .. dirName .. '"')
  end
  checkText(raid.name, "name", err)
  if type(raid.order) ~= "number" then
    err("order", "must be a number")
  end
  if not isArray(raid.bosses) or #raid.bosses == 0 then
    err("bosses", "must be a non-empty list of boss ids")
  else
    local seen = {}
    for i, id in ipairs(raid.bosses) do
      local path = "bosses[" .. i .. "]"
      if checkId(id, path, err) then
        if seen[id] then
          err(path, 'duplicate boss "' .. id .. '"')
        end
        seen[id] = true
      end
    end
  end
  return errors
end

local function validateNote(note, path, err, spells)
  if type(note) ~= "table" then
    err(path, 'must be a table like { text = "..." }')
    return
  end
  checkKeys(note, NOTE_KEYS, path, err)
  checkText(note.text, join(path, "text"), err, spells)
  if note.image ~= nil then
    checkImage(note.image, join(path, "image"), err)
    if type(note.alt) ~= "string" or not note.alt:find("%S") then
      err(join(path, "alt"), "is required with an image: describe what the diagram shows")
    end
  elseif note.alt ~= nil then
    err(join(path, "alt"), "only goes with an image")
  end
  if note.roles ~= nil then
    local rolesPath = join(path, "roles")
    if not isArray(note.roles) or #note.roles == 0 then
      err(rolesPath, "must be a non-empty list, or left out for everyone")
      return
    end
    local seen = {}
    for i, role in ipairs(note.roles) do
      local rolePath = rolesPath .. "[" .. i .. "]"
      if not ns.Roles.isTaggable(role) then
        err(rolePath, 'unknown role "' .. tostring(role) .. '" (use tank, healer, melee or ranged)')
      elseif seen[role] then
        err(rolePath, 'duplicate role "' .. role .. '"')
      end
      seen[role] = true
    end
  end
end

-- Validate boss.spells and return { defined = name -> id or false, used = {} } for checking references.
local function validateSpells(spells, err)
  local result = { defined = {}, used = {} }
  if spells == nil then
    return result
  end
  if type(spells) ~= "table" or isArray(spells) and #spells > 0 then
    err("spells", 'must be a table like { ["Spell Name"] = 1234567 }')
    return result
  end
  for _, name in ipairs(sortedKeys(spells)) do
    local id, path = spells[name], 'spells["' .. name .. '"]'
    if not name:find("%S") or name:find("[%[%]|]") then
      err(path, "spell names must be non-empty and cannot contain [ ] or |")
    elseif id ~= false and (type(id) ~= "number" or id < 1 or id ~= math.floor(id)) then
      err(path, "must be the in-game spell ID (a positive whole number), or false while it is unknown")
    else
      result.defined[name] = id
    end
  end
  return result
end

function Schema.validateBoss(boss, fileId)
  local errors, err = collector()
  if type(boss) ~= "table" then
    err("boss", "file must return a table")
    return errors
  end
  checkKeys(boss, BOSS_KEYS, "", err)
  if checkId(boss.id, "id", err) and fileId and boss.id ~= fileId then
    err("id", 'must match the file name "' .. fileId .. '.lua"')
  end
  checkText(boss.name, "name", err)
  if boss.icon ~= nil then
    checkImage(boss.icon, "icon", err)
  end
  local spells = validateSpells(boss.spells, err)
  checkText(boss.summary, "summary", err, spells)
  if not isArray(boss.phases) or #boss.phases == 0 then
    err("phases", "must be a non-empty list")
    return errors
  end
  for i, phase in ipairs(boss.phases) do
    local path = "phases[" .. i .. "]"
    if type(phase) ~= "table" then
      err(path, 'must be a table like { name = "...", notes = { ... } }')
    else
      checkKeys(phase, PHASE_KEYS, path, err)
      checkText(phase.name, join(path, "name"), err, spells)
      if not isArray(phase.notes) or #phase.notes == 0 then
        err(join(path, "notes"), "must be a non-empty list")
      else
        for j, note in ipairs(phase.notes) do
          validateNote(note, join(path, "notes[" .. j .. "]"), err, spells)
        end
      end
    end
  end
  for _, name in ipairs(sortedKeys(spells.defined)) do
    if not spells.used[name] then
      err('spells["' .. name .. '"]', "never used; reference it as [" .. name .. "] or remove it")
    end
  end
  return errors
end

-- Every boss listed in raid.lua needs a file, and every boss file must be listed.
-- `fileIds` are the boss file names in the raid directory, without ".lua" and excluding raid.lua.
function Schema.checkBossFiles(raid, fileIds)
  local errors, err = collector()
  local listed, present = {}, {}
  for _, id in ipairs(raid.bosses or {}) do
    listed[id] = true
  end
  for _, id in ipairs(fileIds) do
    present[id] = true
  end
  for i, id in ipairs(raid.bosses or {}) do
    if not present[id] then
      err("bosses[" .. i .. "]", "no file " .. id .. ".lua")
    end
  end
  for _, id in ipairs(fileIds) do
    if not listed[id] then
      err(id .. ".lua", "not listed in raid.lua bosses")
    end
  end
  return errors
end

ns.Schema = Schema
return Schema
