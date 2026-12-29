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
    ["Glaive"] = 1288471,
    ["Lucent Beam"] = 1300821,
    ["Lunar Rage"] = 1306794,
    ["Moonfire"] = 1331079,
  },
  phases = {
    {
      name = "Phase 1: Huntresses",
      calls = {
        "One tank per Huntress. Burn **Aelandra** {skull}.",
        "Ranged and healers spread.",
      },
      notes = {
        {
          text = "A tank on each Huntress below **Ala'ro**, melee on **Aelandra** {skull}, ranged spread behind "
            .. "and healers at the back. Numbers show the add kill order: **Druid of the Claw** (1), then the "
            .. "**Druids of the Talon** on {diamond} (2) and {triangle} (3).",
          image = "elder-minderel-positions.png",
          alt = "Ala'ro the bear at the north. Below it the two Huntresses, each with a tank: Sylandris marked "
            .. "with a cross on the left, Aelandra marked with a skull on the right with melee and small adds "
            .. "beside her. Ranged spread behind and two healers at the back. Druid of the Claw is numbered 1 "
            .. "at the top right, the Druid of the Talon on the diamond iceberg 2 and on the triangle iceberg 3.",
        },
        { text = "Burn **Aelandra** first {skull}." },
        { roles = { "tank" }, text = "One tank on each Huntress." },
        { roles = { "ranged", "healer" }, text = "Spread out to avoid extra [Glaive] damage." },
        {
          roles = { "ranged", "healer" },
          text = "[Lucent Beam]: walk out of where you were hit. It bursts after that.",
        },
      },
    },
    {
      name = "Phase 2: 50% switches",
      calls = {
        "**Druid of the Claw** up: all melee on him. Keep him stunned.",
        "Ranged: **Druids of the Talon**, {diamond} then {triangle}.",
        "**Aelandra** [Lunar Rage]: switch to **Sylandris**.",
        "**Sylandris** [Lunar Rage]: back to **Aelandra**.",
        "Both dead: heal **Ala'ro** to full.",
      },
      notes = {
        {
          roles = { "melee" },
          text = "When **Druid of the Claw** (bear) is up, all melee on him. Stun him and burn him: once he goes "
            .. "[Berserk] he one-shots anyone he gets to.",
        },
        { text = "At **50%** **Aelandra** casts [Lunar Rage]: switch to **Sylandris**." },
        { text = "Stay on **Sylandris** until her [Lunar Rage] at **50%**, then switch back to **Aelandra**." },
        { text = "Once both Huntresses are dead, heal **Ala'ro** to full and Elder Minderel joins." },
        {
          roles = { "tank" },
          text = "**Free tank:** pick up the adds as they come in and bring them to the active boss.",
        },
        { roles = { "melee" }, text = "Cleave down the adds." },
        {
          roles = { "ranged" },
          text = "**Druids of the Talon** on the icebergs are your #1 focus: {diamond} first, then {triangle}. Then "
            .. "go back to the boss.",
        },
      },
    },
    {
      name = "Phase 3: Elder Minderel",
      calls = {
        "[Crystallize]: burn him.",
        "Cure [Bloom]. Mages decurse [Enfeeble].",
      },
      notes = {
        { text = "When he casts [Crystallize] he takes **25%** more fire damage: burn him." },
        { text = "[Bloom] poison: **druids, shamans and paladins** cure it." },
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
