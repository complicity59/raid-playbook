return {
  id = "chillhowl",
  name = "Chillhowl",
  icon = "chillhowl.png",
  summary = "Frost yeti and the easiest boss. Spread **5 yd**, walk him along the wall after each smash, "
    .. "and swap tanks on [Bitter Cold] stacks.",
  spells = {
    ["Bitter Cold"] = 1302609,
    ["Frigid Squall"] = 1302882,
    ["Rime Slam"] = 1302623,
    ["Snowlder Toss"] = 1302770,
    ["Stalagmite Upheaval"] = 1305105,
  },
  phases = {
    {
      name = "Whole fight",
      calls = {
        "Spread **5 yd**.",
        "Out of **Snowdrift** and the ice.",
        "[Frigid Squall]: run to where the tank goes next.",
        "Tanks swap at **10-15** [Bitter Cold].",
        "Tank: walk him along the wall after each smash.",
      },
      notes = {
        {
          text = "Tank and melee on the boss; healers and ranged spread out beside them. Walk him along the "
            .. "wall to clean ground after each smash.",
          image = "chillhowl-positions.png",
          alt = "The tank holds Chillhowl near the southwest wall with three melee beside him. Healers and "
            .. "ranged spread out in a box to the east. Arrows show the tank walking him northeast along the "
            .. "wall.",
        },
        {
          text = "[Frigid Squall]: run away from it, ideally toward where the tank pulls him next (see the "
            .. "arrows above). Don't stand in the ice after he slams.",
        },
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
          roles = { "healer", "melee", "ranged" },
          text = "When targeted with [Snowlder Toss], move away.",
        },
      },
    },
  },
}
