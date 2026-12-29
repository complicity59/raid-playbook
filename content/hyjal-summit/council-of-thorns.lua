return {
  id = "council-of-thorns",
  name = "Council of Thorns",
  icon = "council-of-thorns.png",
  summary = "Four druids on one shared health pool. **Baelin**, **Mave** and **Sendariel** are tanked together with "
    .. "the raid on them; a warlock tanks **Lady Starsong** alone. Focus any boss without [Barkskin] and kick every "
    .. "[Tranquility].",
  spells = {
    ["Barkskin"] = 1289128,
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
      calls = {
        "{skull} {cross} {triangle} stacked together. Warlock takes {diamond} north.",
        "DPS any boss without [Barkskin].",
      },
      notes = {
        {
          text = "**Baelin** {skull}, **Mave** {cross} and **Sendariel** {triangle} tanked together, with the "
            .. "raid around them. A warlock tanks **Lady Starsong** {diamond} alone to the north. Focus any boss "
            .. "without [Barkskin].",
          image = "council-of-thorns-positions.png",
          alt = "Skull, cross and triangle druids stacked together in the southeast of the platform, each with "
            .. "a tank, a starburst around triangle, and the melee, ranged and healers grouped around them. The "
            .. "diamond druid stands alone to the north with a tank labelled warlock. A label over the raid reads "
            .. "focus any boss without barkskin.",
        },
        { text = "Roster: **3 tanks, 5 healers, 12 DPS**, including the warlock who tanks Starsong." },
        { text = "All four druids share one health pool, so damage on any of them counts." },
        {
          text = "[Barkskin] (**75%** less damage) can land on any boss (or a treant): switch to a boss "
            .. "without it until it fades.",
        },
        { roles = { "tank" }, text = "One tank each on Baelin, Mave and Sendariel, stacked together." },
      },
    },
    {
      name = "Baelin Ashleaf (feral)",
      calls = {
        "Baelin stunned after bear: burn him.",
        "Hunters: Tranquilizing Shot on [Tiger's Fury].",
      },
      notes = {
        {
          text = "After bear form he's stunned for **10 sec** and takes **25%** more damage: burn him.",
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
      calls = {
        "Kick every [Tranquility].",
      },
      notes = {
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
      calls = {
        "Cure [Mass Insect Swarm].",
      },
      notes = {
        { text = "[Mass Insect Swarm] poisons about **10** players: **druids, shamans and paladins** cure it asap." },
        { text = "A warlock tanks Starsong alone at {diamond}, away from the stack." },
        {
          text = "Dispelling [Moonfire] leaves a pool under you: step out of it. Line of sight doesn't stop her casts.",
        },
        {
          roles = { "healer" },
          text = "Dedicated healer on the warlock: [Starsurge] hits for about **4k** arcane.",
        },
      },
    },
    {
      name = "Elder Sendariel",
      calls = {
        "Out of [Hurricane].",
        "Kite [Force of Nature] treants, AoE them.",
      },
      notes = {
        {
          text = "[Hurricane] targets a random player: everyone near it, ranged or melee, moves out of it.",
        },
        {
          text = "Kite [Force of Nature] treants with slows, roots and stuns, and AoE them down when they're "
            .. "grouped.",
        },
        { roles = { "tank" }, text = "A paladin's Consecration picks up the treants." },
        { roles = { "healer" }, text = "Sendariel's aura cuts healing by **15%** near him." },
        { roles = { "ranged" }, text = "**Hunters** (and possibly a mage) handle the treants." },
      },
    },
  },
}
