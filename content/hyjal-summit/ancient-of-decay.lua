return {
  id = "ancient-of-decay",
  name = "Ancient of Decay",
  icon = "ancient-of-decay.png",
  summary = "Save floor space. Mushroom debuffs go **out** before they're dispelled, and the raid moves "
    .. "together on [Putrefaction].",
  spells = {
    -- IDs from Method's Ancient of Decay guide (its Putrefaction ID matches ours). Mycosis also has a second
    -- ID there (1258747, on the mechanic icon); the text links use this one.
    ["Mycosis"] = 1258971,
    ["Putrefaction"] = 1258974,
    ["Putrid Strike"] = 1258277,
    ["Rotting Breath"] = 1258572,
  },
  items = { -- Classic item ID; confirm on wowhead.com/forever
    ["Greater Nature Protection Potion"] = 13458,
  },
  consumes = { "Greater Nature Protection Potion" },
  phases = {
    {
      name = "Before the pull",
      calls = {
        "Clear the pack left of the boss.",
      },
      notes = {
        { text = "Clear the trash pack left of the boss for more usable room." },
      },
    },
    {
      name = "Whole fight",
      calls = {
        "[Greater Nature Protection Potion] now.",
        "Tank: drag him along the edge to fresh ground.",
        "[Mycosis]: run out, call for a cleanse.",
        "[Putrefaction]: walk back slowly. Don't step on mushrooms.",
        "Tanks swap every [Rotting Breath].",
      },
      notes = {
        {
          text = "Tank drags the boss along the edge to fresh ground. [Mycosis] targets run out of the group "
            .. "and call for a cleanse.",
          image = "ancient-of-decay-positions.png",
          alt = "Grassy arena: the boss at the north with the tank beside it; melee, ranged and healers grouped "
            .. "west of it. Players with Mycosis run northwest out of the group. Arrows show the tank pulling the "
            .. "boss down the east side to the south.",
        },
        {
          text = "[Mycosis]: run out and call (or ping) for a cleanse / cure disease. Once you're cleansed, "
            .. "mushrooms fall on the ground: don't run through them.",
        },
        {
          text = "[Putrefaction]: while he channels, walk slowly backwards away from him. Let the mushrooms "
            .. "spawn in front of you, and don't step on them.",
        },
        { roles = { "tank" }, text = "Tank swap on every [Rotting Breath]: each stack cuts healing taken by **25%**." },
        { roles = { "healer" }, text = "[Putrid Strike] hits the tank for **3k+**: keep the tank topped." },
        {
          roles = { "healer" },
          text = "**Paladins, priests, shamans:** listen for the cleanse call and remove [Mycosis].",
        },
      },
    },
  },
}
