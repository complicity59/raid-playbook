return {
  id = "chillhowl",
  name = "Chillhowl",
  icon = "chillhowl.png",
  summary = "Frost yeti and the easiest boss. Spread **5 yd**, walk him along the wall after each smash, "
    .. "and swap tanks on [Bitter Cold] stacks.",
  spells = {
    ["Bitter Cold"] = 1302609,
    ["Rime Slam"] = 1302623,
    ["Snowlder Toss"] = 1302770,
    ["Stalagmite Upheaval"] = 1305105,
  },
  phases = {
    {
      name = "Whole fight",
      notes = {
        { text = "He drags the raid in, then smashes everything within **20 yd**. Run out against the pull." },
        { text = "Spread **5 yd**: [Snowlder Toss] and [Stalagmite Upheaval] hit everyone within 5 yd." },
        { text = "Move off **Snowdrift** patches. They deal Frost damage every **2 sec**." },
        {
          roles = { "tank" },
          text = "[Bitter Cold] never drops and makes [Rime Slam] hit harder. Swap at **10-15 stacks** "
            .. "and save big cooldowns for when you're above 10.",
        },
        { roles = { "tank" }, text = "After each smash, walk him **30-50 yd** along the wall to clean ground." },
        {
          roles = { "healer" },
          text = "Keep the active tank topped up. Heal the raid after each [Stalagmite Upheaval].",
        },
        {
          roles = { "melee", "ranged" },
          text = "Push damage. The longer he lives, the higher the tank stacks climb.",
        },
      },
    },
  },
}
