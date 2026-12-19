-- The one definition of what each role filter shows and how a note is labelled. The addon calls this directly;
-- the web output encodes the same decision in data-roles attributes, and spec/build_spec.lua proves the two agree.
--
-- Every note belongs to one class:
--   Raid         no roles, no image: for everyone, shown under every tab.
--   role         roles, no image: shown under "all" and under each listed role.
--   Positioning  has an image: shown under "all", plus each listed role (none = "all" only).
local _, ns = ...
ns = ns or {}

local Filter = {}

Filter.RAID = "raid"
Filter.POSITIONING = "positioning"

local function hasRole(note, role)
  for _, r in ipairs(note.roles or {}) do
    if r == role then
      return true
    end
  end
  return false
end

function Filter.isVisible(note, role)
  if role == ns.Roles.ALL then
    return true
  end
  if note.roles == nil and not note.image then
    return true -- a Raid note
  end
  return hasRole(note, role)
end

-- The boss's phases with only the notes visible to `role`. Phases left empty are dropped.
function Filter.phasesFor(boss, role)
  local phases = {}
  for _, phase in ipairs(boss.phases) do
    local notes = {}
    for _, note in ipairs(phase.notes) do
      if Filter.isVisible(note, role) then
        notes[#notes + 1] = note
      end
    end
    if #notes > 0 then
      phases[#phases + 1] = { name = phase.name, notes = notes }
    end
  end
  return phases
end

-- Flat list of visible notes, in display order.
function Filter.notesFor(boss, role)
  local notes = {}
  for _, phase in ipairs(Filter.phasesFor(boss, role)) do
    for _, note in ipairs(phase.notes) do
      notes[#notes + 1] = note
    end
  end
  return notes
end

-- Role tabs (excluding "all") that show at least one note in `notes`, in Roles.list order. The web generator
-- writes this into data-roles so CSS can hide notes and phases a tab doesn't show.
function Filter.rolesSeeing(notes)
  local list = {}
  for _, role in ipairs(ns.Roles.list) do
    if role.id ~= ns.Roles.ALL then
      for _, note in ipairs(notes) do
        if Filter.isVisible(note, role.id) then
          list[#list + 1] = role.id
          break
        end
      end
    end
  end
  return list
end

-- A note's label and the key of its edge color (Theme.tagColor): "Raid", "Tank · Melee", "Positioning",
-- "Positioning · Tank". A role note or a role's positioning note takes its first role's color.
function Filter.tagFor(note)
  local roles = note.roles and ns.Roles.labelFor(note.roles)
  if note.image then
    local label = ns.Strings.positioningTag
    return roles and (label .. " · " .. roles) or label, note.roles and note.roles[1] or Filter.POSITIONING
  end
  if roles then
    return roles, note.roles[1]
  end
  return ns.Strings.raidTag, Filter.RAID
end

ns.Filter = Filter
return Filter
