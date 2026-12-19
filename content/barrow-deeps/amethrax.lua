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
  phases = {
    {
      name = "Loop: Geode Pulse x2, Unstable Amethyst, Crystal Breaker x3",
      notes = {
        { text = "Only the tank faces him. [Crystal Breaker] is a frontal cone that knocks everyone in it back." },
        { text = "When he drops a big [Unstable Amethyst], walk away from it." },
        {
          roles = { "tank" },
          text = "[Crystal Breaker] wipes threat and leaves [Jagged Wounds]. Taunt right after each one: "
            .. "one tank takes two, the other takes one.",
        },
        { roles = { "tank" }, text = "Walk him clockwise along the wall." },
        { roles = { "healer" }, text = "Top everyone up between the two [Geode Pulse] casts." },
      },
    },
  },
}
