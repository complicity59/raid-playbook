return {
  id = "elder-tangleclaw",
  name = "Elder Tangleclaw",
  icon = "elder-tangleclaw.png",
  summary = "Furbolg shaman with elemental totems. Kill totems **Fire, Water, Earth, Wind**, "
    .. "then push through **30%** with cooldowns.",
  spells = {
    ["Chain Lightning"] = 1302131,
    ["Crushing Waters"] = 1301177,
    ["Flame Nova"] = 1298920,
    -- Method.gg lists two IDs under this name (1298962 and 1299004).
    ["Furious Assault"] = 1298962,
    ["Kindling Flame"] = 1298921,
    ["Totemic Resurgence"] = 1302496,
  },
  items = { -- Classic item ID; confirm on wowhead.com/forever
    ["Greater Fire Protection Potion"] = 13457,
  },
  consumes = { "Greater Fire Protection Potion" },
  phases = {
    {
      name = "Totem Priority",
      notes = {
        {
          text = "**Fire Totem**: pulses [Flame Nova] on the raid. Each pulse adds a [Kindling Flame] stack: "
            .. "**20%** more damage.",
        },
        { text = "**Water Totem**: traps a random player in a [Crushing Waters] bubble until it's broken." },
        { text = "**Earth Totem**: calls **Raging Rumblers**. They vanish when the totem dies." },
        { text = "**Wind Totem**: gives him [Furious Assault], stacking attack speed on the tank." },
      },
    },
    {
      name = "Phase 1 (100-30%)",
      calls = {
        "[Greater Fire Protection Potion] now.",
        "One tank.",
        "Totems: **Fire**, **Water**, **Earth**, **Wind**. Single target only.",
        "Ranged: break [Crushing Waters].",
        "Spread for [Chain Lightning].",
      },
      notes = {
        {
          text = "Tank north with melee on the boss, ranged and healers spread behind. Melee prioritize totems; "
            .. "ranged break [Crushing Waters].",
          image = "elder-tangleclaw-positions.png",
          alt = "The tank holds Elder Tangleclaw at the north with melee around him and a totem to the east. "
            .. "Ranged and healers spread out to the south and west. Labels say melee prioritize totems and "
            .. "ranged handle Crushing Waters, with an arrow to a healer trapped in a bubble.",
        },
        {
          text = "He drops two random totems at a time. Kill order: **Fire**, **Water**, **Earth**, **Wind**.",
        },
        {
          text = "If the totems don't die fast enough, the tank may not survive the **Wind Totem**: move it "
            .. "up the order.",
        },
        { roles = { "tank" }, text = "Run only **1** tank: the totems need all the DPS you can get." },
        { roles = { "tank" }, text = "Use a defensive while the **Wind Totem** is up. It speeds up his attacks." },
        { roles = { "ranged", "healer" }, text = "Spread out for [Chain Lightning]." },
        { roles = { "melee" }, text = "Stay on the totems." },
        { roles = { "ranged" }, text = "Break players out of [Crushing Waters] as soon as it spawns." },
        { roles = { "melee", "ranged" }, text = "Single-target the totems. Never use area damage on them." },
        { roles = { "healer" }, text = "[Chain Lightning] and totem pulses hit the raid. Keep everyone topped." },
      },
    },
    {
      name = "Phase 2 (below 30%)",
      calls = {
        "**30%**: all totems back. Cooldowns, burn him.",
      },
      notes = {
        {
          text = "[Totemic Resurgence]: all four totems return at once and any still up are healed. Burn him fast.",
        },
        { roles = { "healer" }, text = "Save healing cooldowns for this phase." },
      },
    },
  },
}
