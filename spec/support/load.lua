-- Load addon-style files the way the WoW client does: each chunk is called with (addonName, ns).
local M = {}

M.SHARED = {
  "src/shared/Roles.lua",
  "src/shared/Strings.lua",
  "src/shared/Theme.lua",
  "src/shared/Markup.lua",
  "src/shared/Filter.lua",
  "src/shared/Schema.lua",
}

function M.files(paths, ns)
  ns = ns or {}
  for _, path in ipairs(paths) do
    local chunk = assert(loadfile(path))
    chunk("RaidPlaybook", ns)
  end
  return ns
end

-- A fresh namespace with every shared module loaded.
function M.shared(ns)
  return M.files(M.SHARED, ns)
end

return M
