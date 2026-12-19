-- The one definition of what each role filter shows. The addon calls this directly; the web output encodes
-- the same decision in data-roles attributes, and spec/build_spec.lua proves the two agree.
local _, ns = ...
ns = ns or {}

local Filter = {}

-- A note without roles is for everyone. "all" shows every note.
function Filter.isVisible(note, role)
  if role == "all" or note.roles == nil then
    return true
  end
  for _, r in ipairs(note.roles) do
    if r == role then
      return true
    end
  end
  return false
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

-- Roles (excluding "all") that would see at least one note in `notes`; nil if an everyone-note is present,
-- meaning every role sees it. Used by the web generator to hide empty phases with CSS.
function Filter.rolesSeeing(notes)
  local seen, list = {}, {}
  for _, note in ipairs(notes) do
    if note.roles == nil then
      return nil
    end
    for _, r in ipairs(note.roles) do
      if not seen[r] then
        seen[r] = true
        list[#list + 1] = r
      end
    end
  end
  return list
end

ns.Filter = Filter
return Filter
