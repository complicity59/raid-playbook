return {
  id = "council-of-thorns",
  name = "Council of Thorns",
  icon = "council-of-thorns.png",
  summary = "Four tanks, four druids kept apart: Sendariel alone at the bottom of the ramp, the other three "
    .. "up top. Kick Tranquility, kite treants.",
  spells = {
    ["Force of Nature"] = 1281765,
    ["Hurricane"] = 1289130,
    ["Tranquility"] = 1280634,
  },
  phases = {
    {
      name = "Setup",
      notes = {
        { text = "Roster: **4 tanks, 5 healers, 11 DPS**." },
        { text = "The encounter resets if you leave the Emerald Antechamber (Dec 17 hotfix)." },
        {
          text = "They share one health pool, so don't stack them. Lower area: **Elder Sendariel**. "
            .. "Upper area: **Baelin Ashleaf** (feral), **Mave Whisperwind** (resto), **Lady Starsong**.",
        },
      },
    },
    {
      name = "Lower area: Elder Sendariel",
      notes = {
        { text = "[Hurricane] hits players within about **40 yd**. Keep the main raid out of range." },
        {
          text = "Kite [Force of Nature] treants for as long as needed with slows, roots and stuns. "
            .. "Kiting worked; the intended ground-effect trick is unconfirmed.",
        },
        { roles = { "tank" }, text = "One tank holds Sendariel at the bottom of the ramp." },
        { roles = { "healer" }, text = "Dedicated healers stay with the Sendariel group." },
        { roles = { "ranged" }, text = "Hunters (and possibly a Mage) go down with Sendariel and handle the treants." },
      },
    },
    {
      name = "Upper area: three druids",
      notes = {
        { text = "Most DPS focus **Baelin Ashleaf** (feral)." },
        {
          roles = { "tank" },
          text = "Three tanks, one per boss, kept apart. Heavy tank damage: plan cooldowns with healers.",
        },
        {
          roles = { "tank" },
          text = "Mave's tank interrupts [Tranquility] **before** the channel starts. A Warrior can solo-kick it.",
        },
        {
          roles = { "tank" },
          text = "Lady Starsong: line of sight **no longer** avoids her casts (Dec 16 hotfix). Plan healing for her tank.",
        },
        { roles = { "ranged" }, text = "Hunters: Tranquilizing Shot on Baelin's enrage." },
      },
    },
  },
}
