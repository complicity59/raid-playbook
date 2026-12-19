return {
  id = "elder-minderel",
  name = "Elder Minderel",
  icon = "elder-minderel.png",
  summary = "Heal the friendly bear **Ala'ro** to full to break Minderel's shield, alternate the two Huntresses, "
    .. "and stun-chain every Druid of the Claw.",
  spells = {
    ["Cyclone"] = 1289916,
    ["Faerie Fire"] = 1288561,
    ["Lucent Beam"] = 1300821,
    ["Lunar Rage"] = 1306794,
    ["Moonfire"] = 1331079,
  },
  phases = {
    {
      name = "Phase 1: bear and Huntresses",
      notes = {
        {
          text = "Huntresses **Sylandris** and **Aelandra**: tank them apart, and switch to the other at **50%** [Lunar Rage].",
        },
        {
          text = "**Druid of the Claw** hits tanks extremely hard. Stun-chain and kill it (or kite); don't try to soak it.",
        },
        { roles = { "tank" }, text = "Tank the Huntresses separately; tank and cleave the small adds." },
        { roles = { "healer" }, text = "Heal **Ala'ro** (the friendly bear) to full to remove Minderel's shield." },
        { roles = { "melee" }, text = "Step out of [Lucent Beam]." },
        { roles = { "ranged" }, text = "Kill the casters on the ice platforms. Mobs near the water may reset." },
        {
          roles = { "melee", "ranged" },
          text = "Stun chain on Druid of the Claw: Concussion Blow, Kidney Shot and any other stuns, in turn.",
        },
      },
    },
    {
      name = "Phase 2: Minderel",
      notes = {
        { text = "DPS Minderel once the shield drops; keep handling adds, especially Druid of the Claw." },
        { text = "Watch his facing and dodge [Cyclone]." },
        { roles = { "tank" }, text = "Tanks swapped on [Faerie Fire]; the exact stack count is unconfirmed." },
        { roles = { "healer" }, text = "Heal through the raid-wide [Moonfire]." },
      },
    },
  },
}
