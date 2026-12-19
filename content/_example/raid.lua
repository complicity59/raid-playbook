-- Example raid. Directories starting with "_" are validated but never published.
-- Copy this directory to start a real raid: content/<raid-id>/
return {
  id = "_example",
  name = "Example Raid",
  -- Raid lists are sorted by `order`, highest first, so the newest tier gets the biggest number.
  order = 0,
  -- Boss order as shown in both UIs. Each id maps to content/<raid-id>/<boss-id>.lua
  bosses = {
    "example-boss",
  },
}
