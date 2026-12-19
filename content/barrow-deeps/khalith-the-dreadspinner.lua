return {
  id = "khalith-the-dreadspinner",
  name = "Khalith the Dreadspinner",
  icon = "khalith-the-dreadspinner.png",
  summary = "Two spiders at once. Tank **Broodweaver Arrax** in the middle, kite Khalith past the melee "
    .. "with a slow on it, and kill both at about the same time.",
  spells = {
    ["Dreadful Pierce"] = 1292327,
    ["Ruinous Blight"] = 1292328,
  },
  phases = {
    {
      name = "Whole fight",
      notes = {
        { text = "Khalith chases one player at a time. Lead it past the melee so they keep hitting it." },
        { text = "Bring both spiders down evenly and kill them close together." },
        { roles = { "tank" }, text = "Hold **Broodweaver Arrax** in the middle of the room." },
        {
          roles = { "tank" },
          text = "[Dreadful Pierce] hits very hard. Use a defensive or get a shield for every one.",
        },
        {
          roles = { "healer" },
          text = "[Ruinous Blight] hits the raid with Nature damage and leaves a poison. Heal first, then cure.",
        },
        {
          roles = { "melee", "ranged" },
          text = "Keep a slow on Khalith the whole fight: Hamstring, Crippling Poison, Frost Shock.",
        },
      },
    },
  },
}
