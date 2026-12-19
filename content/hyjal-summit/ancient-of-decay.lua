return {
  id = "ancient-of-decay",
  name = "Ancient of Decay",
  icon = "ancient-of-decay.png",
  summary = "Save floor space. Mushroom debuffs go **out** before they're dispelled, and the raid moves "
    .. "together on [Putrefaction].",
  spells = {
    ["Putrefaction"] = 1258974,
  },
  phases = {
    {
      name = "Before the pull",
      notes = {
        { text = "Clear the trash pack left of the boss for more usable room." },
      },
    },
    {
      name = "Whole fight",
      notes = {
        { text = "Mushroom debuff: move away from the raid, **then** get dispelled; that spawns mushrooms there." },
        {
          text = "Walking through mushroom patches spreads the debuff. One bad dispel in melee can cover the floor fast.",
        },
        {
          text = "[Putrefaction]: the whole raid moves together to a clean area as mushrooms spawn where players stood.",
        },
        {
          roles = { "tank" },
          text = "Move the boss with the group onto clean space. Swap on the tank debuff as needed (threshold unknown).",
        },
        {
          roles = { "healer" },
          text = "Dispel only at the designated drop spots outside melee. Never cleanse blindly.",
        },
      },
    },
  },
}
