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
      notes = {
        {
          text = "Pull him to the center. MT in front, OT and melee behind him, healers about **12 yd** back, "
            .. "ranged about **18 yd** back.",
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
      notes = {
        {
          text = "He rotates **Spider**, **Dread Raven** and **Thunder Lizard** forms in random order, about **30 sec** each.",
        },
        {
          text = "**Spider:** everyone moves within **10 yd**. Cocoons wrap **5** players: AoE them free. "
            .. "[Malignancy] poisons up to **5** players: **druids, shamans and paladins** cure it asap.",
        },
        {
          text = "**Dread Raven:** [Dreadful Screech] fears up to **5** players. **Shamans:** drop Tremor Totem "
            .. "before it.",
        },
        {
          text = "**Thunder Lizard:** [Savage Slam]: he leaps onto a player. Everyone within **15 yd** of the "
            .. "landing moves out within **3 sec**. Melee, don't chase him.",
        },
        {
          text = "**Thunder Lizard:** [Chain Lightning] hits the tank and jumps **10 yd**, growing with each jump. "
            .. "Stay **10 yd** from the tank; ranged spread **5 yd** apart.",
        },
        {
          roles = { "tank" },
          text = "**OT:** in Thunder Lizard, stay **10 yd** from the MT and re-taunt after each [Savage Slam].",
        },
        { roles = { "healer" }, text = "Dispel [Dreadful Screech] (magic)." },
      },
    },
    {
      name = "Phase 2 (65-45%): Convoke the Spirits",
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
      notes = {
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
