return {
  id = "well-of-sorrow",
  name = "Well of Sorrow",
  icon = "well-of-sorrow.png",
  summary = "Damage race against a **4 min** hard enrage (one guide says 5). Kill it last of the first five, "
    .. "with consumables and every upgrade.",
  spells = {
    ["Merciless Flood"] = 1293569,
    -- Wowhead also lists 1293537 under this name; 1311134 is the one Method.gg's guide links.
    ["Power Overwhelming"] = 1311134,
  },
  phases = {
    {
      name = "Phase 1 (100-30%)",
      notes = {
        { text = "Spread **5 yd**, or **8 yd** while you carry [Power Overwhelming]." },
        {
          text = "[Power Overwhelming] stacks on three players. Clear at about **18 stacks** "
            .. "by stepping into a **Corrupted Tears** puddle.",
        },
        { roles = { "tank" }, text = "Keep it in melee range the whole fight." },
        {
          roles = { "healer" },
          text = "Top the raid up before every [Merciless Flood]. Call it when someone needs to clear.",
        },
        {
          roles = { "melee", "ranged" },
          text = "Hold your stacks as long as healers can keep you up. You need the damage to beat the enrage.",
        },
      },
    },
    {
      name = "Phase 2 (below 30%)",
      notes = {
        { text = "Burn phase. Use every damage cooldown and potion." },
      },
    },
  },
}
