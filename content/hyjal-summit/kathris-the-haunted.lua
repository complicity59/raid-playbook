return {
  id = "kathris-the-haunted",
  name = "Kathris the Haunted",
  icon = "kathris-the-haunted.png",
  summary = "Interrupt every [Shriek], stay at max melee range during [Soul Tether], and kill every ghost "
    .. "before it reaches her. Aim to kill her before the third ghost wave.",
  spells = {
    ["Haunt"] = 1269554,
    ["Shriek"] = 1269546,
    ["Shrouding Bolt"] = 1269404,
    ["Soul Rip"] = 1269555,
    ["Soul Tether"] = 1270498,
    ["Tortured Mind"] = 1289435, -- ID from Method's Kathris guide (its other Kathris IDs match ours)
  },
  items = { -- Classic item ID; confirm on wowhead.com/forever
    ["Greater Shadow Protection Potion"] = 13459,
  },
  consumes = { "Greater Shadow Protection Potion" },
  phases = {
    {
      name = "Before the pull",
      calls = {
        "Clear the pack by the exit bird.",
      },
      notes = {
        { text = "Clear the pack by the exit bird." },
      },
    },
    {
      name = "Whole fight",
      calls = {
        "[Greater Shadow Protection Potion] now.",
        "Kick every [Shriek].",
        "Mages: decurse [Tortured Mind].",
        "Tanks swap on [Shrouding Bolt].",
        "[Soul Tether]: max melee range.",
      },
      notes = {
        {
          text = "[Soul Rip] targets run outside to their wave's marker and spread out. "
            .. "Ghosts spawn when it pops: kill them before they reach her.",
          image = "kathris-the-haunted-positions.png",
          alt = "Kathris at the north of the room with the tank behind her and melee, ranged and healers around "
            .. "her. Soul Rip targets run southwest and spread out around the circle marker; the diamond marker "
            .. "is to the south and the triangle to the northeast.",
        },
        {
          roles = { "melee" },
          text = "Kick every [Shriek] (**2** kick groups). A missed kick silences the raid and curses it with "
            .. "[Tortured Mind].",
        },
        { roles = { "ranged" }, text = "**Mages:** decurse [Tortured Mind] asap." },
        { roles = { "tank" }, text = "Swap tanks on [Shrouding Bolt]." },
        { roles = { "healer" }, text = "[Shrouding Bolt] hits the tank and **2** players near them: heal through it." },
        {
          roles = { "healer" },
          text = "[Haunt]: raid-wide damage. Heal through it; a healing cooldown is recommended.",
        },
        {
          roles = { "melee" },
          text = "During [Soul Tether] (about **30 sec** channel), stay at max melee range to avoid the fear.",
        },
      },
    },
    {
      name = "30%: 5 Soul Rips",
      calls = {
        "**30%**: **5** [Soul Rip] to {circle}. Spread.",
        "Stun and burn the souls.",
      },
      notes = {
        {
          text = "**5** players get [Soul Rip]: run to {circle} and spread out. **Don't stack.** "
            .. "Run out of void pools, not through others.",
        },
        { text = "Burn all **5** **Fragmented Souls** before they reach her. Stun them." },
      },
    },
    {
      name = "20%: 8 Soul Rips",
      calls = {
        "**20%**: **8** [Soul Rip] to {diamond}. Spread.",
        "Stun and burn the souls.",
      },
      notes = {
        {
          text = "**8** players get [Soul Rip]: run to {diamond} and spread out. **Don't stack.** "
            .. "Run out of void pools, not through others.",
        },
        { text = "Burn all **8** **Fragmented Souls** before they reach her. Stun them." },
      },
    },
    {
      name = "10%: 10 Soul Rips",
      calls = {
        "**10%**: **10** [Soul Rip] to {triangle}. Spread.",
        "Stun and burn the souls.",
      },
      notes = {
        {
          text = "**10** players get [Soul Rip]: run to {triangle} and spread out. **Don't stack.** "
            .. "Run out of void pools, not through others.",
        },
        { text = "Burn all **10** **Fragmented Souls** before they reach her. Stun them." },
      },
    },
  },
}
