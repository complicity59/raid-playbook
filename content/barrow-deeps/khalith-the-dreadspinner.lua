return {
  id = "khalith-the-dreadspinner",
  name = "Khalith the Dreadspinner",
  icon = "khalith-the-dreadspinner.png",
  summary = "Two spiders at once. Tank **Broodweaver Arrax** in the middle, kite **Khalith** with a slow on it, "
    .. "and kill both together.",
  spells = {
    ["Coiled Gallows"] = 1308194,
    ["Dreadful Pierce"] = 1292327,
    ["Ruinous Blight"] = 1292328,
  },
  items = { -- Classic item IDs; confirm on wowhead.com/forever
    ["Nature Protection Potion"] = 6052,
    ["Strong Anti-Venom"] = 6453,
  },
  consumes = { "Strong Anti-Venom", "Nature Protection Potion" },
  phases = {
    {
      name = "Whole fight",
      calls = {
        "[Nature Protection Potion] now.",
        "**Arrax** in the middle. Rogue keeps **Khalith** slowed.",
        "Focus **Khalith**. If it's on you, kite it.",
        "[Strong Anti-Venom] on the [Ruinous Blight] poison.",
        "Kill both spiders together.",
      },
      notes = {
        {
          text = "Tank **Broodweaver Arrax** in the middle with the raid behind it. A rogue keeps Crippling "
            .. "Poison on **Khalith** while it chases its target.",
          image = "khalith-the-dreadspinner-positions.png",
          alt = "The tank north of Broodweaver Arrax in the middle of the web, with melee, ranged and healers "
            .. "grouped to the southeast. Khalith is off to the west with a rogue on it, labelled crippling "
            .. "poison.",
        },
        {
          text = "If **Khalith** is targeting you, kite it and stay away from it, or you'll get [Coiled Gallows].",
        },
        {
          text = "Set **Khalith** as your focus (/focus) so its frame stays up whoever you're targeting: "
            .. "you'll see who it's moving toward.",
        },
        { text = "Kill both spiders together: the survivor gets much stronger when the other dies." },
        {
          text = "[Ruinous Blight] is most of the damage: raid-wide nature damage plus a poison. Use "
            .. "[Strong Anti-Venom] to clear the poison.",
        },
        { text = "Use a [Nature Protection Potion] (it doesn't need to be Greater)." },
        { roles = { "tank" }, text = "Hold **Broodweaver Arrax** in the middle of the room." },
        {
          roles = { "tank" },
          text = "[Dreadful Pierce] is a **2 sec** cast: Shield Block or use a defensive cooldown.",
        },
        { roles = { "healer" }, text = "[Dreadful Pierce] hits the tank massively: heal through it." },
        {
          roles = { "melee" },
          text = "**Rogues:** stay on **Khalith** and keep Crippling Poison on it so it's always slowed.",
        },
      },
    },
  },
}
