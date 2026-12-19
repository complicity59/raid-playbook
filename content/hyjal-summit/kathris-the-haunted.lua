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
  },
  phases = {
    {
      name = "Before the pull",
      notes = {
        { text = "Clear the pack by the exit bird. Skipping it left Progress stuck in combat." },
      },
    },
    {
      name = "Whole fight",
      notes = {
        {
          text = "Interrupt every [Shriek]. A missed one silences the raid and applies a curse. "
            .. "(Hotfixed Dec 16: it now comes about 5 sec less often.)",
        },
        {
          text = "[Soul Rip] targets run out in the same direction, loosely grouped, drop their clones, and move out of pools.",
        },
        {
          text = "Kill **every** ghost clone (**Fragmented Soul**) before it reaches her and before her channel ends. "
            .. "Misses cause severe raid damage.",
        },
        { roles = { "tank" }, text = "Swap tanks on [Shrouding Bolt]." },
        { roles = { "tank" }, text = "Assign a reliable [Shriek] interrupt, e.g. Shield Bash." },
        { roles = { "healer" }, text = "Heal the raid through [Haunt]. Dispel the curse if a [Shriek] gets through." },
        {
          roles = { "melee" },
          text = "During [Soul Tether] (about **30 sec** channel) stay at max melee range to avoid the fear.",
        },
        {
          roles = { "melee", "ranged" },
          text = "AoE the clones (Holy Wrath works well on undead). Waves grow about **5, 8, then 11-12** ghosts; "
            .. "kill her before the third.",
        },
      },
    },
  },
}
