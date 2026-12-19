return {
  id = "elder-tangleclaw",
  name = "Elder Tangleclaw",
  icon = "elder-tangleclaw.png",
  summary = "Furbolg shaman with elemental totems. Kill totems **Fire, Wind, Water, Earth**, "
    .. "then push through **30%** with cooldowns.",
  spells = {
    ["Chain Lightning"] = 1302131,
    ["Crushing Waters"] = 1301177,
    ["Flame Nova"] = 1298920,
    ["Totemic Resurgence"] = 1302496,
  },
  phases = {
    {
      name = "Phase 1 (100-30%)",
      notes = {
        {
          text = "He drops two random totems at a time. Kill order: **Fire**, **Wind**, **Water**, **Earth**. "
            .. "(One guide puts Water before Wind.)",
        },
        { text = "**Fire Totem** pulses [Flame Nova] on the raid, each pulse **20%** harder. Always kill it first." },
        { text = "**Earth Totem** calls Raging Rumblers. They vanish when the totem dies." },
        { roles = { "tank" }, text = "Use a defensive while the **Wind Totem** is up. It speeds up his attacks." },
        { roles = { "melee", "ranged" }, text = "Single-target the totems. Never use area damage on them." },
        {
          roles = { "ranged" },
          text = "The **Water Totem**'s [Crushing Waters] traps players in a bubble. Break trapped healers out first.",
        },
        { roles = { "healer" }, text = "[Chain Lightning] and totem pulses hit the raid. Keep everyone topped." },
      },
    },
    {
      name = "Phase 2 (below 30%)",
      notes = {
        {
          text = "[Totemic Resurgence]: all four totems return at once and any still up are healed. Burn him fast.",
        },
        { roles = { "healer" }, text = "Save healing cooldowns for this phase." },
      },
    },
  },
}
