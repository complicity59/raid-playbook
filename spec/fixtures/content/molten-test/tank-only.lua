return {
  id = "tank-only",
  name = "Tank Only",
  icon = "wide-icon.png", -- non-square: fitted with padding, not cropped
  summary = "Only tanks have anything to do here.",
  phases = {
    { name = "Phase 1", notes = { { roles = { "tank" }, text = "Hold the boss in the corner." } } },
  },
}
