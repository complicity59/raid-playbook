return {
  id = "anara-chillwind",
  name = "Anara Chillwind",
  icon = "anara-chillwind.png",
  summary = "Stay tight as a group and move her clockwise around the platform. Marked players step out "
    .. "before they're dispelled. Lunar phase, then Umbral, then Singularity, then back to Lunar.",
  spells = {
    ["Astral Bulwark"] = false, -- spell ID not found yet
    ["Lunar Cascade"] = 1288388, -- Method also links 1294848
    ["Lunar Fire"] = 1270650,
    ["Lunar Mark"] = 1271351,
    ["Singularity"] = 1293991,
    ["Starfall"] = 1286114,
    ["Umbral Fire"] = 1270651,
    ["Umbral Mark"] = 1294874,
  },
  phases = {
    {
      name = "Whole fight",
      notes = {
        {
          text = "Stack tight with the boss and move her clockwise around the platform. Marked players step "
            .. "out to be dispelled; on [Lunar Fire] the tanks swap and the old tank runs out.",
          image = "anara-chillwind-positions.png",
          alt = "Anara on the inner edge of the ring with both tanks beside her and the raid stacked tight "
            .. "behind. Lunar Mark players step out to the northwest to be dispelled, the tank with Lunar "
            .. "Fire runs out west, and arrows show the group moving clockwise along the platform.",
        },
        { text = "Stay tight in a circle: we move her around the circle." },
      },
    },
    {
      name = "Phase 1: Lunar",
      notes = {
        {
          text = "[Lunar Mark]: step out, close to the group but not stacked with others, and call for a dispel.",
        },
        {
          text = "[Starfall] locks onto where you stand. While she casts, move clockwise to a **new** spot "
            .. "no one else has used.",
        },
        {
          text = "[Astral Bulwark]: she jumps to the middle. Everyone go to **one** side of her: she then casts "
            .. "[Lunar Cascade], which knocks everyone back together and keeps us in range of the healers.",
        },
        {
          roles = { "tank" },
          text = "[Lunar Fire]: the free tank taunts. The old tank walks out and calls for a dispel.",
        },
        { roles = { "healer" }, text = "Dispel [Lunar Mark] once the marked players are out." },
        { roles = { "healer" }, text = "Dispel [Lunar Fire] when the tank calls for it." },
        { roles = { "healer" }, text = "Heal through the [Lunar Cascade] knockback." },
      },
    },
    {
      name = "Phase 2: Umbral",
      notes = {
        {
          text = "[Umbral Mark] (**3** players): leave the circle and call for a dispel. The dispel drops a black "
            .. "hole below you: avoid it.",
        },
        {
          roles = { "tank" },
          text = "[Umbral Fire] goes on the tank: the free tank picks her up. The tank with the debuff runs out "
            .. "and gets a dispel.",
        },
        { roles = { "healer" }, text = "Dispel [Umbral Mark] once the marked players are out." },
        { roles = { "healer" }, text = "Dispel [Umbral Fire] when the tank calls for it." },
      },
    },
    {
      name = "Phase 3: Singularity",
      notes = {
        {
          text = "[Singularity]: she channels in the middle and pulls everyone in for about **15 sec**. "
            .. "Don't touch the shadow mass: it kills.",
        },
        { roles = { "healer" }, text = "Use healing cooldowns during [Singularity]." },
        { text = "Afterwards she goes back to the **Lunar** phase." },
      },
    },
  },
}
