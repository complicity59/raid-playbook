-- Behind the Vord'anaar Prison door. Early information only; few groups had killed this boss when written.
return {
  id = "sonya-darkhallow",
  name = "Sonya Darkhallow",
  icon = "sonya-darkhallow.png",
  summary = "The hardest boss: four phases split by **22 sec** intermissions at **75%**, **50%** and **25%**. "
    .. "Swap on every [Shadow Strike], move together around the room in intermissions, then kill her Avatar fast.",
  spells = {
    ["Avatar of Vengeance"] = 1285610,
    ["Blink"] = 1292467,
    ["Enveloping Shadows"] = 1292989,
    ["Fan of Knives"] = 1292396,
    ["Forceful Kick"] = 1292753,
    ["Mark of the Raven"] = 1310753,
    ["Shadow Barrage"] = 1305053,
    ["Shadow Pool"] = 1305343,
    ["Shadow Sphere"] = 1292604,
    -- Method.gg links 1292387; Wowhead also has a Forever Shadow Strike at 1285503.
    ["Shadow Strike"] = 1292387,
    ["Trap of Night"] = 1305350,
  },
  phases = {
    {
      name = "Phase 1 (100-75%)",
      calls = {
        "West wall. Two ranged spread north and south.",
        "Tanks swap every [Shadow Strike].",
        "Stay spread for [Blink].",
      },
      notes = {
        {
          text = "Tank her near the west wall with melee, healers and one ranged close. The other ranged spread "
            .. "far out to the north and south.",
          image = "sonya-darkhallow-positions.png",
          alt = "Sonya near the west wall with the tank behind her against the wall. Three melee, two healers "
            .. "and one ranged stand close around her. Two more ranged stand far away, one at the north edge "
            .. "and one at the south edge.",
        },
        {
          text = "[Blink]: she jumps to a random player (usually one out of melee) and casts [Fan of Knives]: "
            .. "big area damage plus a bleed. Stay spread outside melee.",
        },
        {
          roles = { "tank" },
          text = "Stand with your back to the wall a short distance from her, so [Forceful Kick] knocks you "
            .. "into the wall.",
        },
        {
          roles = { "tank" },
          text = "Swap on every [Shadow Strike] (right after [Forceful Kick]): it strips **95%** armor for "
            .. "**14 sec**. Taunt immediately.",
        },
        { roles = { "healer" }, text = "Spot-heal everyone hit by [Fan of Knives]: the bleed hurts." },
      },
    },
    {
      name = "Intermissions (75%, 50%, 25%)",
      calls = {
        "Intermission: {star}, then {moon}, then {cross}.",
        "[Shadow Barrage]: move counterclockwise, regroup.",
        "New ground each time. Avoid [Trap of Night].",
      },
      notes = {
        { text = "[Enveloping Shadows] hits everyone for the whole **22 sec**." },
        {
          text = "Group up on your marker at the outer edge: {star} first, then {moon}, then {cross}.",
        },
        {
          text = "[Shadow Barrage] (**3** per intermission): she teleports to a player and blasts the area. "
            .. "As soon as she blinks, move counterclockwise out of range, then regroup to bait the next one.",
        },
        {
          text = "Each barrage leaves a [Shadow Pool] for the rest of the fight: use a new part of the room "
            .. "each time. Avoid the [Trap of Night] runes: they root you and anyone near you for **6 sec**.",
        },
      },
    },
    {
      name = "Phases 2 and 3 (75-25%)",
      calls = {
        "[Mark of the Raven]: kite the beam away from people.",
      },
      notes = {
        { text = "Phase 1 mechanics continue." },
        {
          text = "[Mark of the Raven]: a **Guardian Effigy** beams a player (one in phase 2, two at once in "
            .. "phase 3). Kite the beam until it ends, and never run it through other players.",
        },
      },
    },
    {
      name = "Phase 4 (25-0%): Avatar",
      calls = {
        "Avatar up: everyone on the Avatar. Cooldowns.",
        "Healers: [Shadow Sphere] targets.",
      },
      notes = {
        {
          text = "[Avatar of Vengeance]: she spawns an **Avatar**. While it lives she takes **99%** less "
            .. "damage: everyone swap to the Avatar.",
        },
        {
          text = "Unkillable **Spirits of Vengeance** cast [Shadow Sphere], which ramps up over time. They "
            .. "vanish when the Avatar dies.",
        },
        { text = "After the Avatar dies, it's phase 3 again until she dies." },
        { text = "A hidden ninth boss, **Umbrinoth**, is reported to rise after she dies." },
        {
          roles = { "tank" },
          text = "One tank on Sonya, one on the Avatar, close together. Swap targets on each "
            .. "[Forceful Kick] and [Shadow Strike].",
        },
        { roles = { "healer" }, text = "Focus healing on [Shadow Sphere] targets." },
        { roles = { "melee", "ranged" }, text = "Save your damage cooldowns for the Avatar." },
      },
    },
  },
}
