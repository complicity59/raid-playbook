return {
  id = "amethrax",
  name = "Amethrax",
  icon = "amethrax.png",
  summary = "Crystal giant on one fixed loop. Taunt after every [Crystal Breaker] and walk him clockwise "
    .. "along the wall.",
  spells = {
    ["Crystal Breaker"] = 1322304,
    ["Geode Pulse"] = 1305867,
    ["Jagged Wounds"] = 1303673,
    ["Unstable Amethyst"] = 1306262,
  },
  items = { -- Classic item ID; confirm on wowhead.com/forever
    ["Shadow Protection Potion"] = 6048,
  },
  consumes = { "Shadow Protection Potion" },
  phases = {
    {
      name = "Loop: Geode Pulse x2, Unstable Amethyst, Crystal Breaker x3",
      calls = {
        "[Shadow Protection Potion] now.",
        "Only the tank in front.",
        "Tanks swap after every [Crystal Breaker].",
        "[Unstable Amethyst]: everyone clockwise with the tank.",
        "Healers: top up between [Geode Pulse].",
      },
      notes = {
        {
          text = "Tank on the west side with the raid grouped behind the boss. On each [Unstable Amethyst], "
            .. "everyone moves clockwise along the wall to the next spot.",
          image = "amethrax-positions.png",
          alt = "The tank holds Amethrax against the west wall, facing away from the raid. Melee, ranged and "
            .. "healers group up east of the boss. Arrows show the path north and then east along the wall, "
            .. "clockwise.",
        },
        { text = "Only the tank faces him. [Crystal Breaker] is a frontal cone that knocks everyone in it back." },
        {
          roles = { "tank" },
          text = "[Crystal Breaker] wipes threat and leaves [Jagged Wounds]. Tank swap.",
        },
        { roles = { "tank" }, text = "Walk him clockwise along the wall." },
        {
          roles = { "tank" },
          text = "While [Unstable Amethyst] is casting, move to the next position: he drops the crystal "
            .. "and runs to you.",
        },
        { text = "During [Unstable Amethyst], move with the tank." },
        { roles = { "healer" }, text = "Top everyone up between the two [Geode Pulse] casts." },
      },
    },
  },
}
