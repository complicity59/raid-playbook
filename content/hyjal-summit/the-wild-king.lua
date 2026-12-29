return {
  id = "the-wild-king",
  name = "The Wild King",
  icon = "the-wild-king.png",
  summary = "**Valdrus Blackthorne**, the last boss. Rotating animal forms, then [Convoke the Spirits] spirits that must "
    .. "die before they arrive, then [Wild Form] with every mechanic at once. Most damage is nature.",
  spells = {
    ["Assimilation"] = 1269532,
    ["Chain Lightning"] = 1269904,
    ["Convoke the Spirits"] = 1269047,
    ["Cosmic Wrath"] = 1270178,
    ["Crown of the Heavens"] = 1269934,
    ["Dire Laceration"] = 1269603,
    ["Dreadful Screech"] = 1269585,
    ["Dreamfall"] = 1269045,
    ["Malignancy"] = 1269624,
    ["Savage Slam"] = 1269877,
    ["Wild Form"] = 1269150,
  },
  phases = {
    {
      name = "Whole fight",
      calls = {
        "Boss in the center. Healers **12 yd** back, ranged **18 yd**.",
        "Tanks swap every [Dire Laceration].",
      },
      notes = {
        {
          text = "Pull him to the center. MT in front, OT and melee behind him, healers about **12 yd** back, "
            .. "ranged about **18 yd** back.",
          image = "the-wild-king-positions.png",
          alt = "The Wild King in the center of the platform facing north, with the main tank in front of him. "
            .. "The off-tank and two melee stand just behind him, two healers a little further back, and five "
            .. "ranged in a wider arc to the south.",
        },
        {
          text = "[Dreamfall] from **85%**: nature damage to the whole raid every **2 sec**, for the rest of the "
            .. "fight. Nature resistance helps: **shamans** drop Nature Resistance Totem, **hunters** use Aspect "
            .. "of the Wild.",
        },
        { roles = { "tank" }, text = "MT faces him away from the raid and takes [Cosmic Wrath] between forms." },
        {
          roles = { "tank" },
          text = "Swap after every [Dire Laceration]: a **30 sec** bleed that halves healing taken. Use a defensive.",
        },
        { roles = { "healer" }, text = "Keep the bleeding tank topped and heal the raid through [Dreamfall]." },
      },
    },
    {
      name = "Phase 1 (100-65%): animal forms",
      calls = {
        "Forms rotate in random order, about **30 sec** each.",
      },
      notes = {
        {
          text = "He rotates **Dread Raven**, **Thunder Lizard** and **Spider** forms in random order, about "
            .. "**30 sec** each. Each form below has its own positions.",
        },
      },
    },
    {
      name = "Dread Raven form",
      calls = {
        "**Raven**: medium spread. Tremor Totem down.",
        "Dispel [Dreadful Screech].",
      },
      notes = {
        {
          text = "Medium spread: melee on the boss, healers and ranged in an arc behind. Tanks swap on "
            .. "[Dire Laceration].",
          image = "the-wild-king-raven.png",
          alt = "The boss in raven form in the center with both tanks beside him and two melee behind him. Two "
            .. "healers and five ranged spread out in a medium arc to the south. A label with an arrow to a tank "
            .. "reads tank swap on dire laceration.",
        },
        {
          text = "[Dreadful Screech] fears up to **5** players. **Shamans:** drop Tremor Totem before it.",
        },
        { roles = { "healer" }, text = "Dispel [Dreadful Screech] (magic)." },
      },
    },
    {
      name = "Thunder Lizard form",
      calls = {
        "**Lizard**: spread max. Grounding Totem by the tank.",
        "Out of [Savage Slam]. **10 yd** from the tank.",
      },
      notes = {
        {
          text = "Spread as far as you can. A shaman puts Grounding Totem next to the main tank.",
          image = "the-wild-king-lizard.png",
          alt = "The boss in thunder lizard form in the center with both tanks and two melee close to him and a "
            .. "Grounding Totem beside the main tank. Two healers and five ranged spread out wide to the south. "
            .. "The label reads thunder lizard: spread max.",
        },
        {
          text = "[Savage Slam]: he leaps onto a player. Everyone within **15 yd** of the landing moves out "
            .. "within **3 sec**. Melee, don't chase him.",
        },
        {
          text = "[Chain Lightning] hits the tank and jumps **10 yd**, growing with each jump. Stay **10 yd** "
            .. "from the tank; ranged spread **5 yd** apart.",
        },
        {
          roles = { "tank" },
          text = "**OT:** stay **10 yd** from the MT and re-taunt after each [Savage Slam].",
        },
      },
    },
    {
      name = "Spider form",
      calls = {
        "**Spider**: stack tight. AoE the cocoons.",
        "Cure [Malignancy].",
      },
      notes = {
        {
          text = "Stack tight on the boss, everyone within **10 yd**.",
          image = "the-wild-king-spider.png",
          alt = "The boss in spider form in the center with the whole raid stacked tightly just south of him: "
            .. "both tanks, two melee, two healers and five ranged. The label reads spider: stack tight.",
        },
        {
          text = "Cocoons wrap **5** players: AoE them free. [Malignancy] poisons up to **5** players: "
            .. "**druids, shamans and paladins** cure it asap.",
        },
      },
    },
    {
      name = "Phase 2 (65-45%): Convoke the Spirits",
      calls = {
        "Kill every spirit fast. Walk it past the boss.",
      },
      notes = {
        {
          text = "[Convoke the Spirits]: a Wild Spirit spawns every **8 sec**, drifts toward a random player and "
            .. "explodes within **10 yd** when it arrives. Kill it before it gets there.",
        },
        {
          text = "Targeted by a spirit? Walk it past the boss so melee can hit it, and keep moving. Give extra "
            .. "distance during fears.",
        },
        { roles = { "ranged" }, text = "Kill each spirit as soon as it spawns." },
        {
          roles = { "melee", "ranged" },
          text = "Spirits are top priority. Save Sapper Charges for Spider cocoons plus spirits.",
        },
      },
    },
    {
      name = "Phase 3 (45-0%): Wild Form",
      calls = {
        "Medium spread. All ranged on spirits when up.",
        "[Wild Form] done: all cooldowns.",
        "Out of [Assimilation] pools.",
      },
      notes = {
        {
          text = "Medium spread. All ranged focus the spirits whenever one is up.",
          image = "the-wild-king-wild-form.png",
          alt = "The boss in wild form in the center with both tanks beside him and two melee behind him. Two "
            .. "healers and five ranged spread out in a medium arc to the south. Arrows from every ranged point "
            .. "to a spirit at the southwest edge. Labels read wild form and spirits: medium spread, and all "
            .. "ranged focus spirits when up.",
        },
        {
          text = "[Wild Form] (**15 sec** cast): he keeps parts of every form until he dies. Spirits, fears, "
            .. "poison and raid damage continue.",
        },
        { text = "[Assimilation] drops a pool every **10 sec**: step out immediately. It heals him." },
        { text = "[Crown of the Heavens]: spirits, pools and [Dreamfall] are all active until he dies." },
        {
          roles = { "tank" },
          text = "[Chain Lightning] hits the active tank every **13 sec**: stand away from **everyone**.",
        },
        { roles = { "tank" }, text = "Shamans in the tank's party rotate Grounding Totem (Tremor can stay down too)." },
        { roles = { "healer" }, text = "Save mana for this phase. Cure [Malignancy] quickly." },
        { roles = { "melee", "ranged" }, text = "Pop all DPS cooldowns when the [Wild Form] cast ends." },
      },
    },
  },
}
