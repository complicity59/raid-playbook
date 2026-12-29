-- The one definition of what each role filter shows and how a note is labelled. The addon calls this directly;
-- the web output encodes the same decision in data-roles attributes, and spec/build_spec.lua proves the two agree.
--
-- Every note belongs to one class:
--   Raid         no roles, no image: for everyone, shown under every role tab.
--   role         roles, no image: shown under "all" and under each listed role.
--   Positioning  has an image: shown under "all", plus each listed role (none = "all" only).
--
-- The Raid Lead tab ("lead") is different: it shows no notes and no summary, only each phase's `calls`, the
-- ordered lines a raid leader says out loud. Calls show under no other tab.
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
  if role == ns.Roles.LEAD then
    return false
  end
  if note.roles == nil and not note.image then
    return true -- a Raid note
  end
  return hasRole(note, role)
end

-- False on the Raid Lead tab, which shows only the calls: no summary and no "Helpful consumes" box.
function Filter.showsSummary(role)
  return role ~= ns.Roles.LEAD
end

-- The boss's phases with only the notes visible to `role`. Phases left empty are dropped. Under the Raid Lead
-- tab each phase with calls is returned as { name, notes = {}, calls }.
function Filter.phasesFor(boss, role)
  local phases = {}
  for _, phase in ipairs(boss.phases) do
    if role == ns.Roles.LEAD then
      if phase.calls and #phase.calls > 0 then
        phases[#phases + 1] = { name = phase.name, notes = {}, calls = phase.calls }
      end
    else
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

-- Flat list of the Raid Lead calls, in display order.
function Filter.callsFor(boss)
  local calls = {}
  for _, phase in ipairs(Filter.phasesFor(boss, ns.Roles.LEAD)) do
    for _, call in ipairs(phase.calls) do
      calls[#calls + 1] = call
    end
  end
  return calls
end

-- What a tab says when it shows nothing on a boss.
function Filter.emptyMessage(role)
  if role == ns.Roles.LEAD then
    return ns.Strings.noCallsForLead
  end
  return ns.Strings.noNotesForRole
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

-- Tabs (excluding "all") that show the phase: those that see any of its notes, plus "lead" if it has calls.
function Filter.rolesSeeingPhase(phase)
  local list = Filter.rolesSeeing(phase.notes)
  if phase.calls and #phase.calls > 0 then
    list[#list + 1] = ns.Roles.LEAD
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
