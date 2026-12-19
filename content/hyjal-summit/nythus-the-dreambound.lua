return {
  id = "nythus-the-dreambound",
  name = "Nythus the Dreambound",
  icon = "nythus-the-dreambound.png",
  summary = "Talk to him to start. Swap tanks every **2** stacks, spread in small groups for [Emerald Lightning], "
    .. "kill brambles immediately, then burn during the stun.",
  spells = {
    ["Breath of Decay"] = 1315237,
    ["Crushing Brambles"] = 1271000,
    ["Emerald Lightning"] = 1270262,
    -- Method.gg lists two IDs under this name (1270810 and 1270643).
    ["Unstable Dream"] = 1270810,
  },
  phases = {
    {
      name = "Setup",
      notes = {
        { text = "Roster: **2 tanks, 6 healers, 12 DPS**. He starts friendly: speak to him to begin." },
      },
    },
    {
      name = "Normal phase",
      notes = {
        {
          text = "[Emerald Lightning] grows with each bounce: pairs or trios about **15 yd** apart "
            .. "(exact range unconfirmed). Don't bridge groups when moving.",
        },
        {
          text = "Kill [Crushing Brambles] immediately; they can kill trapped players. "
            .. "They can **no longer be stunned** (Dec 16 hotfix).",
        },
        { roles = { "tank" }, text = "Face him away from the raid. Swap every **2** stacks of [Breath of Decay]." },
      },
    },
    {
      name = "Unstable Dream (100 energy)",
      notes = {
        { text = "[Unstable Dream]: all mechanics continue, plus heavy raid damage." },
        { roles = { "healer" }, text = "Healer mana is effectively unlimited: use your highest-throughput heals." },
        { roles = { "melee", "ranged" }, text = "Save offensive cooldowns for the burn window." },
      },
    },
    {
      name = "Burn window",
      notes = {
        { text = "After the dream he's stunned **10 sec** and takes **100%** more damage. Brambles still happen." },
        { text = "Don't abandon a bramble rescue for the burn." },
        {
          roles = { "melee", "ranged" },
          text = "All damage cooldowns now. Progress saw the dream once, then the normal phase until he died.",
        },
      },
    },
  },
}
