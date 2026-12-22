return {
  id = "council-of-thorns",
  name = "Council of Thorns",
  icon = "council-of-thorns.png",
  summary = "Four druids on one shared health pool, each tanked apart: **Elder Sendariel** alone at the bottom "
    .. "of the ramp, the other three up top. Kick every [Tranquility] and focus **Baelin Ashleaf**.",
  spells = {
    ["Barkskin"] = 1289128,
    ["Empowering Roar"] = 1289145,
    ["Force of Nature"] = 1281765,
    ["Hurricane"] = 1289130,
    ["Mass Insect Swarm"] = 1289133,
    ["Maul"] = 1289144,
    ["Moonfire"] = 1280468,
    ["Starsurge"] = 1280472,
    ["Tiger's Fury"] = 1289238,
    ["Tranquility"] = 1280634,
  },
  phases = {
    {
      name = "Whole fight",
      notes = {
        {
          text = "Each druid tanked apart around the platform, each with its own tank. Ranged on **Baelin** {skull}, "
            .. "melee on **Mave** {cross}. Switch to **Mave** {cross} when [Barkskin] is active. {triangle} is tanked "
            .. "off to the side.",
          image = "council-of-thorns-positions.png",
          alt = "Four druids around the edge of the platform, each with a tank: skull and cross on the west "
            .. "edge, diamond in the northeast and triangle in the southeast with a starburst around it. Ranged "
            .. "and two healers in the middle, melee on cross, and an arrow from skull to cross reading switch "
            .. "to Mave when Barkskin is active.",
        },
        { text = "Roster: **4 tanks, 5 healers, 11 DPS**." },
        {
          text = "All four druids share one health pool. Keep them apart: each has a **20 yd** aura that buffs "
            .. "the others.",
        },
        {
          text = "Lower area: **Elder Sendariel**. Upper area: **Baelin Ashleaf**, **Mave Whisperwind** and "
            .. "**Lady Starsong**.",
        },
        {
          text = "[Barkskin] (**75%** less damage) can land on any boss (or a treant): DPS move focus to a "
            .. "different boss until it fades.",
        },
        { roles = { "tank" }, text = "One tank per druid. Pick yours up and take it to its spot." },
      },
    },
    {
      name = "Baelin Ashleaf (feral)",
      notes = {
        {
          roles = { "ranged" },
          text = "Ranged DPS on **Baelin**. When [Barkskin] is up on him, swap to **Mave**.",
        },
        {
          text = "After bear form he's stunned for **10 sec** and takes **25%** more damage: burn him.",
        },
        {
          roles = { "tank" },
          text = "Tank him behind a pillar so his [Empowering Roar] can't reach the other druids.",
        },
        { roles = { "tank" }, text = "[Maul] hits for **7,591**: be near full health for each one." },
        { roles = { "healer" }, text = "Dedicated healer on Baelin's tank: keep them topped for [Maul]." },
        {
          text = "Keep **Baelin** in a frost trap the entire time and kite his adds around. Assigned ranged AoE "
            .. "the adds down.",
        },
        { roles = { "ranged" }, text = "**Hunters:** Tranquilizing Shot every [Tiger's Fury]." },
      },
    },
    {
      name = "Mave Whisperwind (resto)",
      notes = {
        { roles = { "melee" }, text = "Melee DPS on **Mave**." },
        { text = "Interrupt **every** [Tranquility] (about every **20 sec**)." },
        {
          roles = { "tank" },
          text = "Mave's tank kicks [Tranquility] **before** the channel starts. A warrior can solo-kick it; "
            .. "otherwise assign **1-2** kickers.",
        },
      },
    },
    {
      name = "Lady Starsong (balance)",
      notes = {
        { text = "[Mass Insect Swarm] poisons about **10** players: **druids, shamans and paladins** cure it asap." },
        {
          roles = { "tank" },
          text = "Position Starsong slightly off to the side, away from the others, because of [Moonfire].",
        },
        {
          roles = { "tank" },
          text = "Dispelling [Moonfire] leaves a pool under you: step out of it. Line of sight doesn't stop her casts.",
        },
        {
          roles = { "healer" },
          text = "Dedicated healer on Starsong's tank: [Starsurge] hits for about **4k** arcane.",
        },
      },
    },
    {
      name = "Elder Sendariel (lower area)",
      notes = {
        {
          text = "[Hurricane] targets a random player: everyone near it, ranged or melee, moves out of it.",
        },
        {
          text = "Kite [Force of Nature] treants with slows, roots and stuns, and AoE them down when they're "
            .. "grouped.",
        },
        {
          roles = { "tank" },
          text = "Hold Sendariel at the bottom of the ramp. A paladin's Consecration picks up the treants.",
        },
        {
          roles = { "healer" },
          text = "Dedicated healers stay with the Sendariel group. His aura cuts healing by **15%**.",
        },
        {
          roles = { "ranged" },
          text = "**Hunters** (and possibly a mage) go down with Sendariel and handle the treants.",
        },
      },
    },
  },
}
