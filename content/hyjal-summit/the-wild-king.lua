return {
  id = "the-wild-king",
  name = "The Wild King",
  icon = "the-wild-king.png",
  summary = "**Valdrus Blackthorne**, the last boss. Animal forms, then wisps that must die before they arrive, "
    .. "then a final phase where the tank stands alone.",
  spells = {
    ["Convoke the Spirits"] = 1269047,
  },
  phases = {
    {
      name = "Phase 1 (100-60%): animal forms",
      notes = {
        {
          text = "Dread Raven fears several players. Rhino charges a random player. Spider webs incapacitate about **5** players.",
        },
        { text = "Move out of melee for the Rhino's Savage Slam." },
        { text = "Nature resistance helps (Dreamfall and Cosmic Wrath are believed to be nature damage)." },
        {
          roles = { "tank" },
          text = "Swap on the tank bleed during Dread Raven. Warriors and Tremor Totem handle the fear.",
        },
        { roles = { "healer" }, text = "Heal the raid through Dreamfall." },
        { roles = { "melee", "ranged" }, text = "Stack and AoE the webs to free players." },
      },
    },
    {
      name = "Phase 2 (60-45%): Convoke the Spirits",
      notes = {
        {
          text = "[Convoke the Spirits] (guides say 60-65%): Wild Spirits fixate players. Kill them before they arrive; "
            .. "the explosion can kill anyone within about **20 yd**.",
        },
        { text = "Kite spirits through the boss for cleave when it's safe. Give extra distance during fears." },
        {
          roles = { "melee", "ranged" },
          text = "Spirits are top priority. Save Sapper Charges for webs plus spirits.",
        },
      },
    },
    {
      name = "Phase 3 (45-0%): Wild Form",
      notes = {
        { text = "No more charges or webs. Fears, spirits, green pools and raid damage continue. Stay out of pools." },
        { roles = { "tank" }, text = "Chain Lightning always hits the active tank: stand away from **everyone**." },
        { roles = { "tank" }, text = "Shamans in the tank's party rotate Grounding Totem (Tremor can stay down too)." },
        {
          roles = { "healer" },
          text = "Dispel the suspected poison quickly (type unconfirmed). Finish before mana runs out.",
        },
      },
    },
  },
}
