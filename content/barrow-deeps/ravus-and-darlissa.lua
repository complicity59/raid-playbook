-- Behind the Vord'anaar Prison door. Early information only; few groups had killed this boss when written.
return {
  id = "ravus-and-darlissa",
  name = "Ravus and Darlissa",
  icon = "ravus-and-darlissa.png",
  summary = "Two demons on one health bar. Tank them at opposite walls so they never get [Love Crazed], take "
    .. "[Out With a Bang] orbs to the edges, and break every [Primal Attraction] charm fast.",
  spells = {
    ["Love Crazed"] = 1309016,
    ["Out With a Bang"] = 1292406,
    ["Passion Nova"] = 1293180,
    ["Primal Attraction"] = 1292375,
    ["Ravish"] = 1292465,
    ["Wicked Discharge"] = 1292412,
  },
  phases = {
    {
      name = "Whole fight",
      calls = {
        "Bosses at opposite walls. Melee one, ranged the other, healers middle.",
      },
      notes = {
        {
          text = "One boss at each wall with its tank. Melee on one boss, ranged on the other, healers in the "
            .. "middle covering both.",
          image = "ravus-and-darlissa-positions.png",
          alt = "The two bosses at the west and east walls, each with a tank behind it. Three melee stand on "
            .. "the west boss and three ranged on the east boss. Two healers stand in the middle to the south, "
            .. "with arrows pointing to each group.",
        },
        { text = "They share one health bar, so damage on either one counts." },
      },
    },
    {
      name = "Love Crazed: keep them apart",
      notes = {
        {
          text = "[Love Crazed] (**50%** attack speed and much harder hits) triggers if the bosses get close to "
            .. "each other, or if a [Primal Attraction] target reaches a boss.",
        },
        { roles = { "tank" }, text = "Hold your boss at its end of the room, far from the other one." },
      },
    },
    {
      name = "Ravish: tank damage",
      calls = {
        "Tanks: defensive for [Ravish].",
      },
      notes = {
        { roles = { "tank" }, text = "[Ravish] hits both tanks massively: use a defensive for each one." },
        {
          roles = { "healer" },
          text = "Spot-heal the tanks through [Ravish]. Use a cooldown if a tank has no defensive up.",
        },
      },
    },
    {
      name = "Passion Nova: raid damage",
      calls = {
        "[Passion Nova]: never in range of both.",
      },
      notes = {
        {
          text = "[Passion Nova] hits everyone within **30 yd** of each boss. Avoid being in range of both at "
            .. "once; use a Health Potion or a defensive if you're low.",
        },
        { roles = { "healer" }, text = "Top the raid up before the [Passion Nova] cast finishes." },
      },
    },
    {
      name = "Out With a Bang: orbs to the walls",
      calls = {
        "[Out With a Bang]: orb to the edge, then back to your spot.",
        "Out of [Wicked Discharge]. Keep the middle clear.",
      },
      notes = {
        {
          text = "[Out With a Bang] puts an orb on **2** players. Within **6 sec**, take it to the edge of the "
            .. "room, near the other puddles: it explodes (**15 yd**) and leaves a [Wicked Discharge] puddle.",
        },
        { text = "Don't stand in [Wicked Discharge], and keep the middle of the room clear." },
        { text = "Go back to your spot after the orb, so [Primal Attraction] picks the right targets." },
      },
    },
    {
      name = "Primal Attraction: break the charm",
      calls = {
        "[Primal Attraction]: charmed player to **50%**. Stun and slow them.",
        "Free? Stop DoTs on them.",
      },
      notes = {
        {
          text = "[Primal Attraction] (about every **40 sec**, from both bosses) charms the player furthest from "
            .. "each boss and walks them to it. If they arrive, the boss gets [Love Crazed].",
        },
        {
          roles = { "melee", "ranged" },
          text = "Switch to the charmed player: bring them to **50%** health to break it. Stun and slow them "
            .. "on the way.",
        },
        { roles = { "melee", "ranged" }, text = "Once they're free, stop DoTs and slows on them." },
      },
    },
  },
}
