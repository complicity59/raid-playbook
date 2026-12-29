return {
  id = "well-of-sorrow",
  name = "Well of Sorrow",
  icon = "well-of-sorrow.png",
  summary = "Damage race against a **5 min** hard enrage. Spread out, pump with [Power Overwhelming], and kill the "
    .. "**Corrupted Tears** apart. Kill it last of the first five, with consumables and every upgrade.",
  spells = {
    ["Merciless Flood"] = 1293569,
    -- Wowhead also lists 1293537 under this name; 1311134 is the one Method.gg's guide links.
    ["Power Overwhelming"] = 1311134,
  },
  phases = {
    {
      name = "Positions",
      calls = {
        "One tank. Everyone spread wide.",
      },
      notes = {
        {
          text = "Melee spread around the well, ranged and healers spread wide behind.",
          image = "well-of-sorrow-positions.png",
          alt = "The Well of Sorrow at the north with four melee spread around its rim and the tank on the "
            .. "east side. Three ranged and two healers spread out wide to the south.",
        },
        { roles = { "melee" }, text = "Spread out as far as you can around the boss's circle." },
        { roles = { "ranged", "healer" }, text = "Spread out as far as you can on the boss." },
        {
          roles = { "tank" },
          text = "We need to maximize DPS: ideally only **1** tank. Keep it in melee range the whole fight.",
        },
      },
    },
    {
      name = "Phase 1 (100-30%)",
      calls = {
        "**5 min** enrage: pump.",
        "[Power Overwhelming]: pump, away from others.",
        "Taking too much? Step in a **Corrupted Tears** puddle.",
        "Kill **Corrupted Tears** apart.",
      },
      notes = {
        {
          text = "**3** players get [Power Overwhelming]: unlimited resources, so pump. You pulse damage, so make "
            .. "sure you're not hitting anyone else.",
        },
        {
          text = "Anyone taking too much damage steps into a **Corrupted Tears** puddle to clear "
            .. "[Power Overwhelming].",
        },
        { text = "Kill the boss before the **5 min** enrage." },
        {
          roles = { "tank" },
          text = "Pick up the **Corrupted Tears**, focus DPS on them and kill them apart, so the puddles don't "
            .. "overlap and get used up by one person.",
        },
        { roles = { "healer" }, text = "Top the raid up before every [Merciless Flood]." },
      },
    },
    {
      name = "Phase 2 (below 30%)",
      calls = {
        "**30%**: every cooldown and potion.",
      },
      notes = {
        { text = "Burn phase. Use every damage cooldown and potion." },
      },
    },
  },
}
