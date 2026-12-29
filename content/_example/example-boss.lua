-- One file per boss. This file pins the content schema; see
-- .claude/skills/content-pipeline/SKILL.md for every field and the markup rules.
return {
  id = "example-boss",
  name = "Example Boss",
  -- Optional: a PNG in this raid's images/ folder, shown next to the boss in the sidebar.
  icon = "example-boss.png",
  -- One or two sentences. Shown at the top under every filter.
  summary = "Tank-swap at 3 stacks of **Crushing Grip**. Ranged spread for {circle} soaks.",

  phases = {
    {
      name = "Phase 1",
      -- Optional: the Raid Lead tab's calls for this phase, in the order they're said out loud. Shown only
      -- under that tab, numbered. One short line each.
      calls = {
        "Stack on {skull}. Bloodlust on pull.",
        "Tanks swap at **3** Crushing Grip.",
      },
      notes = {
        -- No `roles` = applies to everyone; visible under every filter.
        { text = "Stack {skull} on pull. Bloodlust on pull." },
        -- A note can carry a diagram (PNG in images/); alt describes it for screen readers.
        {
          text = "Starting positions.",
          image = "example-boss-positions.png",
          alt = "Tank north of the boss, melee behind it, ranged in the four corners, healers along the south wall.",
        },
        { roles = { "tank" }, text = "Taunt at **3 stacks** of Crushing Grip. Face boss away from the raid." },
        { roles = { "melee" }, text = "Stay behind the boss; frontal cleave every ~20s." },
        { roles = { "ranged" }, text = "Spread 8 yd. Two ranged soak each {circle} puddle." },
        { roles = { "healer" }, text = "Heavy raid damage at **50%** energy; cooldown rotation in the raid note." },
        { roles = { "melee", "ranged" }, text = "Interrupt **Dark Mending** - kick order is in the raid note." },
      },
    },
    {
      name = "Phase 2 (40%)",
      notes = {
        { text = "Boss jumps to the platform at {star}. Everyone follows; healing cooldowns here." },
        { roles = { "tank" }, text = "Pick up adds immediately; drag them into the boss for cleave." },
      },
    },
  },
}
