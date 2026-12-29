return {
  id = "nythus-the-dreambound",
  name = "Nythus the Dreambound",
  icon = "nythus-the-dreambound.png",
  summary = "Talk to him to start. Swap tanks every **2** stacks, keep **3** ranged at max range to absorb "
    .. "[Emerald Lightning], break out [Crushing Brambles] fast, then burn during the stun. He dies at **10%**.",
  spells = {
    ["Breath of Decay"] = 1315237,
    ["Crushing Brambles"] = 1271000,
    ["Dreamless Waking"] = 1270648,
    ["Emerald Lightning"] = 1270262,
    ["Rootbound Agony"] = 1270260,
    -- Method.gg lists two IDs under this name (1270810 and 1270643).
    ["Unstable Dream"] = 1270810,
  },
  phases = {
    {
      name = "Whole fight",
      calls = {
        "Talk to him to start. He dies at **10%**.",
      },
      notes = {
        {
          text = "Tanks on the boss, the raid grouped close on his southeast side, and **3** ranged out at max "
            .. "range to the south.",
          image = "nythus-the-dreambound-positions.png",
          alt = "Nythus at the top with a tank on each side of him. Melee, ranged and a healer group close to his "
            .. "southeast. Three ranged stand spread out far to the south, with arrows and the label 3 ranged "
            .. "stand out",
        },
        { text = "Roster: **2 tanks, 6 healers, 12 DPS**." },
        {
          text = "He starts friendly: speak to him to begin. He dies at **10%** health.",
        },
        { text = "[Rootbound Agony] hits the whole raid every **2 sec**, all fight." },
        { roles = { "healer" }, text = "Keep the raid topped through [Rootbound Agony]." },
      },
    },
    {
      name = "Normal phase",
      calls = {
        "**3** ranged at max range: [Emerald Lightning].",
        "Pairs or trios, **12 yd** apart.",
        "[Crushing Brambles]: break them out fast.",
        "Tanks swap every **2** [Breath of Decay].",
      },
      notes = {
        {
          text = "[Emerald Lightning] hits the player furthest from him and bounces (**12 yd**) to up to **20** "
            .. "players. Stand in pairs or trios more than **12 yd** apart, and don't bridge groups when moving.",
        },
        {
          text = "**3** ranged stand at max range at all times, spread apart, to absorb [Emerald Lightning]. "
            .. "Nobody else goes further out than them.",
        },
        {
          text = "[Crushing Brambles] roots **5** players (tanks too). Break them out before the cast ends or they "
            .. "die. They can't be stunned.",
        },
        {
          roles = { "tank" },
          text = "Face him away from the raid: [Breath of Decay] is a **40 yd** frontal cone.",
        },
        {
          roles = { "tank" },
          text = "Swap every **2** stacks of [Breath of Decay]: each stack adds **60%** nature damage taken.",
        },
        { roles = { "tank" }, text = "Rooted by [Crushing Brambles]? Attack your own roots to break free." },
        {
          roles = { "healer" },
          text = "Heal players caught in [Crushing Brambles] and those hit by [Emerald Lightning].",
        },
        { roles = { "melee" }, text = "Jump on [Crushing Brambles] as soon as they appear." },
      },
    },
    {
      name = "Unstable Dream (full mana)",
      calls = {
        "[Unstable Dream]: save cooldowns for the burn.",
      },
      notes = {
        {
          text = "[Unstable Dream]: the raid gets huge mana regen and **15%** haste for **30 sec**. All mechanics "
            .. "continue.",
        },
        { roles = { "healer" }, text = "Mana is effectively unlimited: use your highest-throughput heals." },
        { roles = { "melee", "ranged" }, text = "Save offensive cooldowns for the burn window." },
      },
    },
    {
      name = "Burn window",
      calls = {
        "[Dreamless Waking]: all cooldowns.",
      },
      notes = {
        { text = "[Dreamless Waking]: he's stunned **10 sec** and takes **100%** more damage." },
        { text = "[Crushing Brambles] still happen: don't abandon a rescue for the burn." },
        { text = "So far he has cast the dream only once; after the burn it's the normal phase until he dies." },
        { roles = { "melee", "ranged" }, text = "All damage cooldowns now." },
      },
    },
  },
}
