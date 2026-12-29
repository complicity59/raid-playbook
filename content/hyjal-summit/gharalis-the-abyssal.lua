return {
  id = "gharalis-the-abyssal",
  name = "Gharalis the Abyssal",
  icon = "gharalis-the-abyssal.png",
  summary = "Bring back three pearls to summon the crocodile, kill it, then burn the ghost of Kathris "
    .. "to **40%** in about 30 sec or the croc revives.",
  spells = {
    ["Boiling Scream"] = 1263086, -- ID from Method's Gharalis guide (its Reeking Miasma ID matches ours)
    ["Reeking Miasma"] = 1298627,
    ["Vicious Bite"] = 1263129, -- same source
  },
  items = { -- Classic item ID; confirm on wowhead.com/forever
    ["Nature Protection Potion"] = 6052,
  },
  consumes = { "Nature Protection Potion" },
  phases = {
    {
      name = "Summoning",
      calls = {
        "Everyone on the platform edge.",
        "Hunter pet pulls the fish. Druid gets the pearl.",
        "Pearls on the pedestals: **1 min** each.",
      },
      notes = {
        { text = "Raid: stand on the edge of the platform so the boss doesn't aggro when it's summoned." },
        {
          roles = { "ranged" },
          text = "**Hunter:** send your pet into the fish to pull their aggro, then recall it.",
        },
        {
          text = "**Druid:** in aquatic form, swim down and bring back the pearl while the fish chase the pet.",
        },
        {
          text = "Place pearls on the empty pedestals (one is already filled). Each pearl lasts about **1 min**.",
        },
      },
    },
    {
      name = "Crocodile",
      calls = {
        "[Nature Protection Potion] now.",
        "Croc clockwise around the edge.",
        "[Reeking Miasma]: into the water, unless [Boiling Scream] is being cast.",
        "Tanks swap on [Vicious Bite].",
        "Save cooldowns for the ghost.",
      },
      notes = {
        {
          text = "Tanks drag the croc clockwise around the platform edge. Cleanse [Reeking Miasma] in the water, "
            .. "but never enter the water during [Boiling Scream]. Don't stand in the purple spit.",
          image = "gharalis-the-abyssal-positions.png",
          alt = "Circular platform: two tanks hold the croc on the west edge and drag it clockwise along the rim. "
            .. "Melee and ranged stack behind it, healers sit inside the ring, and players with Reeking Miasma "
            .. "step west into the water to cleanse it. Purple spit pools mark ground to avoid.",
        },
        {
          text = "[Reeking Miasma] (green debuff): also damages players near you. Go into the water to cleanse it, "
            .. "then come back.",
        },
        { roles = { "tank" }, text = "Tank swap on [Vicious Bite]." },
        { roles = { "tank" }, text = "Tank swap to cleanse [Reeking Miasma] if needed." },
        { roles = { "healer" }, text = "Heal through the [Boiling Scream] DoT; it can't be dispelled." },
        { roles = { "melee", "ranged" }, text = "Save offensive cooldowns for the ghost." },
      },
    },
    {
      name = "Kathris apparition",
      calls = {
        "Ghost to **40%** in **30 sec**. All cooldowns.",
      },
      notes = {
        {
          text = "When the croc dies, burn the ghost to **40%** in about **30 sec**. If it's above 40%, the croc revives at full health.",
        },
        {
          roles = { "melee", "ranged" },
          text = "All damage cooldowns here. Progress needed two cycles; one may be possible.",
        },
      },
    },
  },
}
