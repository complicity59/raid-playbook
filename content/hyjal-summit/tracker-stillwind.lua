return {
  id = "tracker-stillwind",
  name = "Tracker Stillwind",
  icon = "tracker-stillwind.png",
  summary = "Dodge [Multi-Shot], avoid frost traps (they stay all fight), and run **against** [Howling Wind]. "
    .. "Leaving the platform or the entrance is instant death.",
  spells = {
    ["Freezing Arrow"] = 1288847,
    ["Howling Wind"] = 1285990,
    ["Multi-Shot"] = 1288961,
    ["Serrated Barb"] = 1287976,
  },
  phases = {
    {
      name = "Whole fight",
      notes = {
        { text = "The platform edge **and the entrance** are lethal, even where there's no visible cliff." },
        { text = "[Multi-Shot]: he turns toward a random player; sidestep the frontal cone. Stay fairly close." },
        { text = "[Freezing Arrow] traps persist for the whole fight. Don't step in them." },
        { text = "[Howling Wind]: a light push comes before the strong knockback. Run against the wind." },
        { roles = { "tank" }, text = "Keep him in the center, leaving room to move against the wind." },
        { roles = { "healer" }, text = "Heal [Serrated Barb] targets through the bleed." },
      },
    },
  },
}
