return {
  id = "bandalar",
  name = "Bandalar",
  icon = "bandalar.png",
  summary = "Treants and lightning. Off-tank cleaves treants on the boss, dispel roots, "
    .. "and lightning targets get out of the raid.",
  spells = {
    ["Entangling Roots"] = 1250381,
    ["Force of Nature"] = 1281782,
    ["Heaven's Wrath"] = 1250387,
    ["Wild Slash"] = 1250494,
  },
  items = { -- Classic item ID; confirm on wowhead.com/forever
    ["Nature Protection Potion"] = 6052,
  },
  consumes = { "Nature Protection Potion" },
  phases = {
    {
      name = "Whole fight",
      calls = {
        "[Nature Protection Potion] now.",
        "Tank faces him away: [Wild Slash].",
        "Off-tank: treants behind the boss. Cleave them.",
        "[Heaven's Wrath]: run to the ring edge.",
        "Dispel [Entangling Roots].",
      },
      notes = {
        {
          text = "Positions: tank north on the edge, melee behind the boss, ranged and healers spread in the middle.",
          image = "bandalar-positions.png",
          alt = "Ring arena: tank at the north edge with Bandalar facing them, melee stacked behind the boss, "
            .. "ranged spread through the center, healers across the south half. Players with Heaven's Wrath "
            .. "run out past the ring's edge.",
        },
        { text = "[Heaven's Wrath] marks **3** players: move to the end of the ring and let it explode." },
        {
          roles = { "tank" },
          text = "**Main tank**: keep Bandalar facing away from the raid ([Wild Slash] is a frontal).",
        },
        {
          roles = { "tank" },
          text = "Off-tank: pick [Force of Nature] adds and bring them behind boss for melee cleave.",
        },
        { roles = { "healer" }, text = "Dispel [Entangling Roots] immediately." },
        { roles = { "melee", "ranged" }, text = "Cleave the treants stacked on the boss." },
      },
    },
  },
}
