return {
  id = "tracker-stillwind",
  name = "Tracker Stillwind",
  icon = "tracker-stillwind.png",
  summary = "Dodge [Multi-Shot], avoid [Freezing Arrow] traps, and walk into the [Howling Wind] push. "
    .. "At **15%** he enrages: kill him before his berserk at **4:30**.",
  spells = {
    ["Burning Blade"] = 1294269,
    ["Chilling Blade"] = 1294273,
    ["Freezing Arrow"] = 1288847,
    ["Howling Wind"] = 1285990,
    ["Multi-Shot"] = 1288961,
    ["Serrated Barb"] = 1287976,
  },
  phases = {
    {
      name = "Whole fight",
      calls = {
        "Boss on {circle}. Nobody in front.",
        "Edge and entrance are lethal.",
        "Out of [Multi-Shot] and [Freezing Arrow].",
        "Tanks swap at **3** [Chilling Blade].",
        "[Howling Wind]: walk into the push.",
      },
      notes = {
        {
          text = "Boss on {circle}, facing the tanks to the west: the area in front of him is dangerous. Raid "
            .. "behind and beside him. During [Howling Wind], run toward the bird.",
          image = "tracker-stillwind-positions.png",
          alt = "Tracker Stillwind on the circle marker facing west toward two tanks, with a red danger zone "
            .. "in front of him. Melee, ranged and healers grouped behind and beside him to the east, and an "
            .. "arrow pointing northeast to the bird for Howling Wind.",
        },
        { text = "Don't get in front of the boss." },
        { text = "The platform edge **and the entrance** are lethal, even where there's no visible cliff." },
        { roles = { "tank" }, text = "Face him away from the raid." },
        { roles = { "melee" }, text = "Stand behind him." },
        {
          roles = { "ranged", "healer" },
          text = "Stand **15 yd** away from him. Don't get too close to the edge.",
        },
        { roles = { "healer" }, text = "[Serrated Barb] hits **5** players: heal through it." },
        {
          roles = { "ranged", "healer" },
          text = "[Multi-Shot] aims a cone at a player: if you're in it, step outside.",
        },
        { roles = { "tank" }, text = "Swap tanks at **3** [Chilling Blade] stacks." },
        {
          roles = { "ranged", "healer" },
          text = "[Freezing Arrow] drops a trap under you: move out within **3 sec** or you're frozen.",
        },
        { text = "Watch for untouched [Freezing Arrow] traps: they can still go off." },
        {
          text = "[Howling Wind] comes from the north, east or west: walk toward the push. Standing in an "
            .. "exploded [Freezing Arrow] trap (the ice) slows the push on you.",
        },
        { roles = { "tank" }, text = "After the wind push, try to bring him back to {circle}." },
        { roles = { "ranged" }, text = "**Hunters:** put down a frost trap to slow the group during the wind pushes." },
        {
          text = "He then goes back to [Burning Blade], [Multi-Shot] and [Chilling Blade]: same mechanics.",
        },
      },
    },
    {
      name = "Last phase: 15%",
      calls = {
        "**15%**: all cooldowns. Berserk at **4:30**.",
      },
      notes = {
        {
          roles = { "melee", "ranged" },
          text = "He enrages: pop all DPS cooldowns. If he's still alive **4:30** into the fight, his berserk "
            .. "kills everyone.",
        },
      },
    },
  },
}
