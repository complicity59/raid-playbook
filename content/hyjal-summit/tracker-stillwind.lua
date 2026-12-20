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
    ["Pierce Armor"] = 1288908,
    ["Serrated Barb"] = 1287976,
  },
  phases = {
    {
      name = "Whole fight",
      notes = {
        {
          text = "Tank faces him away from the raid, melee behind him, ranged and healers **15 yd** back.",
          image = "tracker-stillwind-positions.png",
          alt = "The tank north of Tracker Stillwind with the boss facing them. Melee stand behind the boss, "
            .. "and ranged and healers spread out further back to the south.",
        },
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
        { roles = { "tank" }, text = "When [Pierce Armor] lands, the free tank swaps in." },
        { roles = { "tank" }, text = "Swap tanks at **2** [Chilling Blade] stacks." },
        {
          roles = { "ranged", "healer" },
          text = "[Freezing Arrow] drops a trap under you: move out within **3 sec** or you're frozen.",
        },
        { text = "Watch for untouched [Freezing Arrow] traps: they can still go off." },
        {
          text = "[Howling Wind] comes from the north, east or west: walk toward the push.",
        },
        { roles = { "ranged" }, text = "**Hunters:** put down a frost trap to slow the group during the wind pushes." },
        {
          text = "He then goes back to [Burning Blade], [Multi-Shot] and [Chilling Blade]: same mechanics.",
        },
      },
    },
    {
      name = "Last phase: 15%",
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
