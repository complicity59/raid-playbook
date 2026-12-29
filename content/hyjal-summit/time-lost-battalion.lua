return {
  id = "time-lost-battalion",
  name = "Time-Lost Battalion",
  icon = "time-lost-battalion.png",
  summary = "Three commanders in sequence: **Vaelorian** (demon hunter), **Basaltus** and **Astraea** (dragon). "
    .. "Each goes immune at **35%**; a second cycle finishes them all.",
  spells = {
    ["Arcane Bloom"] = 1313330, -- Chaos Brand, Arcane Bloom and Phasic Rend IDs from Method's guide
    ["Avalanche Wave"] = 1291107,
    ["Boulder Toss"] = 1291080,
    ["Chaos Brand"] = 1290793,
    ["Metamorphosis"] = 1291019,
    ["Phasic Rend"] = 1291146,
    ["Prismatic Aegis"] = 1291152,
  },
  phases = {
    {
      name = "Whole fight",
      calls = {
        "Ranged spread wide.",
        "Off-tank picks up each new commander.",
        "Melee on adds.",
      },
      notes = {
        {
          text = "Ranged spread as wide as possible all fight. The off-tank picks up each new commander and its "
            .. "adds as they come in; melee switch to the adds.",
          image = "time-lost-battalion-positions.png",
          alt = "Forest clearing: Astraea at the north entrance, Basaltus in the west and Vaelorian in the south. "
            .. "Healers and ranged spread across the middle; melee stack on Vaelorian. Arrows show the off-tank "
            .. "bringing Basaltus and the huntress adds in the southeast to the main tank in the south.",
        },
        {
          text = "Three commanders rotate in one by one: **Vaelorian**, **Basaltus**, then **Astraea**. The next "
            .. "one joins at about **40-50%**, and the current one goes immune at **35%**. The commander phases below "
            .. "can repeat.",
        },
        {
          text = "Second cycle: Vaelorian returns when Astraea is at about **45%**, then kill each commander from "
            .. "35% to 0.",
        },
        { roles = { "melee" }, text = "Focus the adds whenever they're up." },
      },
    },
    {
      name = "Vaelorian",
      calls = {
        "[Chaos Brand]: tanks swap, old tank walks out.",
        "[Metamorphosis]: ranged stay spread.",
      },
      notes = {
        { roles = { "tank" }, text = "Pick up Vaelorian and tank him toward the opening." },
        { roles = { "tank" }, text = "**Free tank:** pick up the adds if they spawn." },
        {
          roles = { "tank" },
          text = "[Chaos Brand] (green felfire): swap tanks. The old tank walks out slowly to take the green "
            .. "away from the group.",
        },
        {
          roles = { "tank" },
          text = "**Free tank:** pick up Basaltus when he runs in and tank him where Vaelorian was.",
        },
        {
          roles = { "tank" },
          text = "Second cycle: Vaelorian keeps his old threat table and can go straight for healers.",
        },
        { roles = { "healer" }, text = "When Vaelorian returns, your healing threat can pull him onto you." },
        {
          roles = { "ranged" },
          text = "[Metamorphosis] turns him into a demon that chains through a few ranged: stay spread.",
        },
      },
    },
    {
      name = "Basaltus",
      calls = {
        "[Boulder Toss]: out of the path, then spread.",
      },
      notes = {
        { roles = { "tank" }, text = "**Free tank:** pick him up." },
        {
          text = "[Boulder Toss] rolls a boulder in front of him. Keep him on camera so you can see where he's "
            .. "facing: run out of its path, then come back and spread.",
        },
        { roles = { "healer" }, text = "Heal the [Avalanche Wave] knock-up." },
      },
    },
    {
      name = "Astraea",
      calls = {
        "Dispel [Arcane Bloom].",
        "[Prismatic Aegis]: everyone on the shield.",
      },
      notes = {
        {
          roles = { "tank" },
          text = "**Free tank:** pick up the **Dryad**, **Archer** and **Sapling** adds when they spawn.",
        },
        { roles = { "healer" }, text = "Dispel [Arcane Bloom] from its random target asap." },
        { roles = { "healer" }, text = "[Phasic Rend] hits the tank and keeps ticking: keep them up." },
        { roles = { "melee", "ranged" }, text = "Focus the adds." },
        { text = "[Prismatic Aegis]: everyone fully focus the shield, and stay spread (chain lightning)." },
      },
    },
  },
}
