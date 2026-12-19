return {
  id = "anara-chillwind",
  name = "Anara Chillwind",
  icon = "anara-chillwind.png",
  summary = "Marked players go to the outer edge **before** they're dispelled; the raid rotates "
    .. "counterclockwise on [Starfall].",
  spells = {
    ["Lunar Mark"] = 1271351,
    ["Starfall"] = 1286114,
    ["Umbral Mark"] = 1294874,
  },
  phases = {
    {
      name = "Whole fight",
      notes = {
        { text = "She resets if the raid leaves the encounter space (Dec 17 hotfix)." },
        {
          text = "[Lunar Mark] (now **3** players): go to the outer edge, then get dispelled. "
            .. "The dispel creates a damaging star.",
        },
        { text = "[Starfall] hits where players stood: everyone shifts a short distance counterclockwise together." },
        { text = "Lunar ultimate: she teleports to the center; survive three knockbacks in a row." },
        {
          text = "[Umbral Mark] (about 3 players): move out before the dispel. Its gravity hazards pull nearby players in.",
        },
        { text = "Umbral ultimate: expected to pull inward. Progress killed her before seeing it." },
        { roles = { "tank" }, text = "Walk her counterclockwise along the inner ring." },
        {
          roles = { "healer" },
          text = "Dispel marks only once the player reaches the edge. An instant dispel in melee damages the group.",
        },
        { roles = { "healer" }, text = "Heal through the three knockbacks of the lunar ultimate." },
        { roles = { "melee" }, text = "Move with the boss." },
        { roles = { "ranged" }, text = "Stand on the outer ring." },
      },
    },
  },
}
