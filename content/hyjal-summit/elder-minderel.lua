return {
  id = "elder-minderel",
  name = "Elder Minderel",
  icon = "elder-minderel.png",
  summary = "Kill the two Huntresses while keeping the friendly bear **Ala'ro** alive, switching targets on "
    .. "[Lunar Rage]. Then heal **Ala'ro** to full and kill Minderel.",
  spells = {
    ["Berserk"] = 1331089,
    ["Bloom"] = 1288559,
    ["Crystallize"] = 1293889,
    ["Cyclone"] = 1289916,
    ["Enfeeble"] = 1288558,
    ["Faerie Fire"] = 1288561,
    ["Glaive"] = 1288471,
    ["Lucent Beam"] = 1300821,
    ["Lunar Rage"] = 1306794,
    ["Moonfire"] = 1331079,
  },
  phases = {
    {
      name = "Phase 1: Huntresses",
      notes = {
        {
          text = "A tank on each Huntress below **Ala'ro**, melee on **Sylandris**, ranged spread behind and healers "
            .. "at the back. **Druids of the Talon** stand on the icebergs to the sides.",
          image = "elder-minderel-positions.png",
          alt = "Ala'ro the bear at the north. Below it the two Huntresses stand side by side, each with a "
            .. "tank. Melee are on the left Huntress, three ranged spread out behind them and two healers at "
            .. "the back. Two Druids of the Talon stand on icebergs to the far west and east.",
        },
        { text = "Burn **Sylandris** first." },
        { roles = { "tank" }, text = "One tank on each Huntress." },
        { roles = { "healer" }, text = "Keep **Ala'ro** (the friendly bear) healed at all times." },
        { roles = { "ranged", "healer" }, text = "Spread out to avoid extra [Glaive] damage." },
        {
          roles = { "ranged", "healer" },
          text = "[Lucent Beam]: walk out of where you were hit. It bursts after that.",
        },
      },
    },
    {
      name = "Phase 2: 50% switches",
      notes = {
        { text = "At **50%** **Sylandris** casts [Lunar Rage]: switch to **Aelandra**." },
        { text = "**Aelandra** does the same at **50%**: switch back to **Sylandris**." },
        {
          text = "**Druid of the Claw** joins and goes [Berserk]: it one-shots anything. A hunter keeps a slow "
            .. "on it while the rest of the raid burns it.",
        },
        { text = "Once both Huntresses are dead, heal **Ala'ro** to full and Elder Minderel joins." },
        {
          roles = { "tank" },
          text = "**Free tank:** pick up the adds as they come in and bring them to the active boss.",
        },
        { roles = { "melee" }, text = "Cleave down the adds." },
        {
          roles = { "ranged" },
          text = "**Druids of the Talon** show up on the icebergs: burn them one at a time, then go back to the boss.",
        },
      },
    },
    {
      name = "Phase 3: Elder Minderel",
      notes = {
        { text = "When he casts [Crystallize] he takes **25%** more fire damage: burn him." },
        { text = "[Bloom] poison: **druids, shamans and paladins** cure it." },
        { roles = { "tank" }, text = "Swap tanks on [Faerie Fire]: it crushes the tank's armor." },
        { roles = { "healer" }, text = "[Moonfire] hits **7** players: heal through it." },
        { roles = { "ranged" }, text = "**Mages:** decurse [Enfeeble] asap." },
        {
          roles = { "ranged", "healer" },
          text = "[Cyclone] shoots back toward ranged and healers: move out of its path.",
        },
      },
    },
  },
}
