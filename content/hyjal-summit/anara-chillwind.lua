return {
  id = "anara-chillwind",
  name = "Anara Chillwind",
  icon = "anara-chillwind.png",
  summary = "Stack her outside the circle and move clockwise from raid marker to raid marker. Marked players step out "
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
      calls = {
        "Stack on her outside the circle.",
        "After each [Starfall], move clockwise to the next marker.",
      },
      notes = {
        {
          text = "Raid stacked on her outside the circle. After each [Starfall] cast, move to the next marker "
            .. "clockwise. Marked players (Lunar and Umbral) step just outside the stack to be dispelled; a tank "
            .. "with [Lunar Fire] goes into the circle.",
          image = "anara-chillwind-positions.png",
          alt = "Anara at start position 1, outside the central ring at the top right, with a tank and the raid "
            .. "stacked on her and raid markers placed around the ring. Arrows send Lunar and Umbral marked players "
            .. "just outside the stack, up and to the right, to be dispelled",
        },
        { text = "Stack her outside the circle, progressing clockwise around the raid markers." },
      },
    },
    {
      name = "Phase 1: Lunar",
      calls = {
        "[Lunar Mark]: step out, call for a dispel.",
        "[Lunar Cascade]: back to the marker you'll be knocked into.",
        "[Lunar Fire]: tank runs out, calls for a dispel.",
      },
      notes = {
        {
          text = "[Lunar Mark]: step out, close to the group but not stacked with others, and call for a dispel.",
        },
        {
          text = "[Starfall] locks onto where you stand. While she casts, move clockwise to a **new** spot "
            .. "no one else has used.",
        },
        {
          text = "[Astral Bulwark]: she jumps to the middle, then casts [Lunar Cascade], which knocks everyone "
            .. "back. Position yourself with the raid marker you should be pushed back into at your back.",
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
      calls = {
        "[Umbral Mark]: leave the circle, call for a dispel. Avoid the black hole.",
        "[Umbral Fire]: tank runs out, calls for a dispel.",
      },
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
      calls = {
        "[Singularity]: don't touch the shadow mass. Healing cooldowns.",
      },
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
