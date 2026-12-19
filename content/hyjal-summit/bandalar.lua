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
  phases = {
    {
      name = "Whole fight",
      notes = {
        { text = "[Heaven's Wrath] marks **3** players: move to the end of the ring and let it explode." },
        {
          roles = { "tank" },
          text = "Main tank: keep Bandalar still and facing away from the raid ([Wild Slash] is a frontal).",
        },
        {
          roles = { "tank" },
          text = "Off-tank: pick up every [Force of Nature] treant and bring it into cleave range on the boss.",
        },
        { roles = { "healer" }, text = "Dispel [Entangling Roots] immediately." },
        { roles = { "melee", "ranged" }, text = "Cleave the treants stacked on the boss." },
      },
    },
  },
}
