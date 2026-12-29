return {
  id = "old-gloomlurker",
  name = "Old Gloomlurker",
  icon = "old-gloomlurker.png",
  summary = "Fog hides the other half of the raid. Split into a boss group and an add group, "
    .. "each with its own healers.",
  spells = {
    ["Beseech the Mists"] = 1315307,
    ["Mournful Blow"] = 1306438,
  },
  phases = {
    {
      name = "Before the pull",
      calls = {
        "Stay together until we find the boss.",
      },
      notes = {
        { text = "STAY TOGETHER until invisible boss is found." },
      },
    },
    {
      name = "Whole fight",
      calls = {
        "Off-tank on **Fog Lurker**. Don't DPS it.",
        "[Beseech the Mists]: off-tank finds the **Forgotten Horror**.",
        "Horror up: all DPS on it, then back to boss.",
        "Keep Horrors away from the boss.",
        "Two healers stay with the main tank.",
      },
      notes = {
        {
          text = "Positions: MT moves boss between ({diamond} {circle} {triangle}) when needed to distance boss from **Forgotten Horror**. "
            .. "DPS and **2** healers run to each **Forgotten Horror** when the OT calls it.",
          image = "old-gloomlurker-positions.png",
          alt = "Three trees marked diamond, circle and triangle. The main tank holds the boss at the diamond "
            .. "tree with two healers. The off-tank holds a Forgotten Horror near the circle tree, and the "
            .. "DPS and the other two healers run over to it.",
        },
        {
          text = "Boss casts [Beseech the Mists] a new **Forgotten Horror** is spawned. It must be found and killed asap.",
        },
        { text = "Keep **Forgotten Horrors** and boss seperated at all times." },
        { text = "[Mournful Blow] knocks the MT back. If needed, run to tank." },
        { roles = { "tank" }, text = "**MT:** hold boss at 1 of 3 marked trees." },
        { roles = { "tank" }, text = "**OT:** Pick up **Fog Lurker** asap. Keep him tanked all fight." },
        {
          roles = { "tank" },
          text = "**OT:** When [Beseech the Mists] is cast, go find the **Forgotten Horror**. Ping it & Mark it, let DPS know to switch.",
        },
        {
          roles = { "melee", "ranged" },
          text = "When forgotten horror is up, run to it and burn it. Then back to boss.",
        },
        { roles = { "melee", "ranged" }, text = "Do not DPS **Fog Lurker** add, only **Forgotten Horror** add." },
        {
          roles = { "healer" },
          text = "2 stay with MT always; Other 2 move with dps when attacking a **Forgotten Horror**",
        },
      },
    },
  },
}
