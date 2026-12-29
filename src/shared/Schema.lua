-- Validation for content files. Every function returns a list of "path: problem" strings, empty when valid,
-- so the build can report every mistake at once.
local _, ns = ...
ns = ns or {}

local Schema = {}

local RAID_KEYS = { id = true, name = true, order = true, bosses = true, wings = true }
local WING_KEYS = { name = true, bosses = true }
local BOSS_KEYS =
  { id = true, name = true, icon = true, summary = true, spells = true, items = true, consumes = true, phases = true }
local PHASE_KEYS = { name = true, notes = true, calls = true }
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

-- `refs` (optional) is { spell = { defined, used }, item = { defined, used } } from validateReferences.
local function checkText(value, path, err, refs)
  if type(value) ~= "string" or not value:find("%S") then
    err(path, "must be a non-empty string")
    return
  end
  local spells, items = refs and refs.spell.defined, refs and refs.item.defined
  for _, problem in ipairs(ns.Markup.validate(value, spells, items)) do
    err(path, problem)
  end
  if refs then
    for _, kind in ipairs({ "spell", "item" }) do
      for _, name in ipairs(ns.Markup.referencesUsed(value, kind, spells, items)) do
        refs[kind].used[name] = true
      end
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
  local seen = {}
  local function checkBossList(list, path)
    if not isArray(list) or #list == 0 then
      err(path, "must be a non-empty list of boss ids")
      return
    end
    for i, id in ipairs(list) do
      local p = path .. "[" .. i .. "]"
      if checkId(id, p, err) then
        if seen[id] then
          err(p, 'duplicate boss "' .. id .. '"')
        end
        seen[id] = true
      end
    end
  end
  if raid.bosses ~= nil and raid.wings ~= nil then
    err("wings", "use either bosses or wings, not both")
  elseif raid.wings ~= nil then
    if not isArray(raid.wings) or #raid.wings == 0 then
      err("wings", 'must be a non-empty list like { { name = "...", bosses = { ... } } }')
    else
      for i, wing in ipairs(raid.wings) do
        local path = "wings[" .. i .. "]"
        if type(wing) ~= "table" then
          err(path, 'must be a table like { name = "...", bosses = { ... } }')
        else
          checkKeys(wing, WING_KEYS, path, err)
          checkText(wing.name, join(path, "name"), err)
          checkBossList(wing.bosses, join(path, "bosses"))
        end
      end
    end
  else
    checkBossList(raid.bosses, "bosses")
  end
  return errors
end

-- A valid raid's bosses in display order, as { id =, wing =, path = } (wing is nil for a raid without wings;
-- path is where the id is written in raid.lua, for error messages).
function Schema.bossEntries(raid)
  local entries = {}
  if raid.wings then
    for w, wing in ipairs(raid.wings) do
      for i, id in ipairs(wing.bosses) do
        entries[#entries + 1] = { id = id, wing = wing.name, path = "wings[" .. w .. "].bosses[" .. i .. "]" }
      end
    end
  else
    for i, id in ipairs(raid.bosses or {}) do
      entries[#entries + 1] = { id = id, path = "bosses[" .. i .. "]" }
    end
  end
  return entries
end

local function validateNote(note, path, err, refs)
  if type(note) ~= "table" then
    err(path, 'must be a table like { text = "..." }')
    return
  end
  checkKeys(note, NOTE_KEYS, path, err)
  checkText(note.text, join(path, "text"), err, refs)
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

-- Validate boss.spells or boss.items (`key`, for `kind` "spell" or "item") and return
-- { defined = name -> id or false, used = {} } for checking references.
local function validateReferenceTable(tbl, key, kind, err)
  local result = { defined = {}, used = {} }
  if tbl == nil then
    return result
  end
  local Kind = kind:sub(1, 1):upper() .. kind:sub(2)
  if type(tbl) ~= "table" or isArray(tbl) and #tbl > 0 then
    err(key, 'must be a table like { ["' .. Kind .. ' Name"] = 1234567 }')
    return result
  end
  for _, name in ipairs(sortedKeys(tbl)) do
    local id, path = tbl[name], key .. '["' .. name .. '"]'
    if not name:find("%S") or name:find("[%[%]|]") then
      err(path, kind .. " names must be non-empty and cannot contain [ ] or |")
    elseif id ~= false and (type(id) ~= "number" or id < 1 or id ~= math.floor(id)) then
      err(path, "must be the in-game " .. kind .. " ID (a positive whole number), or false while it is unknown")
    else
      result.defined[name] = id
    end
  end
  return result
end

local function validateReferences(boss, err)
  local refs = {
    spell = validateReferenceTable(boss.spells, "spells", "spell", err),
    item = validateReferenceTable(boss.items, "items", "item", err),
  }
  for _, name in ipairs(sortedKeys(refs.item.defined)) do
    if refs.spell.defined[name] ~= nil then
      err('items["' .. name .. '"]', "is also in spells; a name can only be one of them")
      refs.item.defined[name] = nil
    end
  end
  return refs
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
  local refs = validateReferences(boss, err)
  checkText(boss.summary, "summary", err, refs)
  if boss.consumes ~= nil then
    if not isArray(boss.consumes) or #boss.consumes == 0 then
      err("consumes", 'must be a non-empty list of item names, like { "Greater Fire Protection Potion" }')
    else
      for i, name in ipairs(boss.consumes) do
        local path = "consumes[" .. i .. "]"
        if type(name) ~= "string" or refs.item.defined[name] == nil then
          err(path, "must name an item from this boss's items (" .. tostring(name) .. ")")
        else
          refs.item.used[name] = true
        end
      end
    end
  end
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
      checkText(phase.name, join(path, "name"), err, refs)
      if not isArray(phase.notes) or #phase.notes == 0 then
        err(join(path, "notes"), "must be a non-empty list")
      else
        for j, note in ipairs(phase.notes) do
          validateNote(note, join(path, "notes[" .. j .. "]"), err, refs)
        end
      end
      -- Optional: the Raid Lead tab's lines for this phase, in the order they're said.
      if phase.calls ~= nil then
        local callsPath = join(path, "calls")
        if not isArray(phase.calls) or #phase.calls == 0 then
          err(callsPath, 'must be a non-empty list of lines, like { "Stack on {skull}." }, or left out')
        else
          for j, call in ipairs(phase.calls) do
            checkText(call, callsPath .. "[" .. j .. "]", err, refs)
          end
        end
      end
    end
  end
  for _, kind in ipairs({ "spell", "item" }) do
    for _, name in ipairs(sortedKeys(refs[kind].defined)) do
      if not refs[kind].used[name] then
        err(kind .. 's["' .. name .. '"]', "never used; reference it as [" .. name .. "] or remove it")
      end
    end
  end
  return errors
end

-- Every boss listed in raid.lua needs a file, and every boss file must be listed.
-- `fileIds` are the boss file names in the raid directory, without ".lua" and excluding raid.lua.
function Schema.checkBossFiles(raid, fileIds)
  local errors, err = collector()
  local listed, present = {}, {}
  local entries = Schema.bossEntries(raid)
  for _, e in ipairs(entries) do
    listed[e.id] = true
  end
  for _, id in ipairs(fileIds) do
    present[id] = true
  end
  for _, e in ipairs(entries) do
    if not present[e.id] then
      err(e.path, "no file " .. e.id .. ".lua")
    end
  end
  for _, id in ipairs(fileIds) do
    if not listed[id] then
      err(id .. ".lua", "not listed in raid.lua bosses or wings")
    end
  end
  return errors
end

ns.Schema = Schema
return Schema
