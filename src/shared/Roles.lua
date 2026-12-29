-- Canonical role list. The order here is the order of the filter tabs in both UIs.
-- Adding a role is a one-line change here plus a color in Theme.lua.
-- "all" and "lead" are tabs, not roles a note can be tagged with. The Raid Lead tab shows only each phase's
-- `calls` (see Filter.lua).
local _, ns = ...
ns = ns or {}

local Roles = {}

Roles.ALL = "all"
Roles.LEAD = "lead"

Roles.list = {
  { id = "all", label = "All" },
  { id = "tank", label = "Tank" },
  { id = "healer", label = "Healer" },
  { id = "melee", label = "Melee" },
  { id = "ranged", label = "Ranged" },
  { id = "lead", label = "Raid Lead" },
}

Roles.byId = {}
for _, role in ipairs(Roles.list) do
  Roles.byId[role.id] = role
end

-- True for roles a note may be tagged with ("all" and "lead" are tabs, not tags).
function Roles.isTaggable(id)
  return Roles.byId[id] ~= nil and id ~= Roles.ALL and id ~= Roles.LEAD
end

-- "Tank · Melee" for a note's roles, in the order the note lists them.
function Roles.labelFor(ids)
  local labels = {}
  for i, id in ipairs(ids) do
    labels[i] = Roles.byId[id].label
  end
  return table.concat(labels, " · ")
end

ns.Roles = Roles
return Roles
