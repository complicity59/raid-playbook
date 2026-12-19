return {
  id = "old-gloomlurker",
  name = "Old Gloomlurker",
  icon = "old-gloomlurker.png",
  summary = "Fog hides the other half of the raid. Split into a boss group and an add group, "
    .. "each with its own healers.",
  phases = {
    {
      name = "Before the pull",
      notes = {
        { text = "He patrols the swamp. Clear trash without pulling him by accident." },
      },
    },
    {
      name = "Whole fight",
      notes = {
        { text = "Stay with your assigned group. You can't reliably see the other group through the fog." },
        {
          text = "Keep the adds (**Mist-Forgotten Horrors**) away from the boss; adds near him may heal or empower him (unconfirmed).",
        },
        { text = "There may be a knockback (unconfirmed)." },
        { roles = { "tank" }, text = "Main tank holds the boss; off-tank holds the adds in the second group." },
        {
          roles = { "healer" },
          text = "Each group needs its own healers. With enough DPS on the boss, 1-2 add healers can be enough.",
        },
      },
    },
  },
}
