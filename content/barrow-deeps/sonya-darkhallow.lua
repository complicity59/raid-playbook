-- Behind the Vord'anaar Prison door. Early information only; few groups had killed this boss when written.
return {
  id = "sonya-darkhallow",
  name = "Sonya Darkhallow",
  icon = "sonya-darkhallow.png",
  summary = "Shadow fight in three parts and the hardest boss. Swap on every [Shadow Strike], move together "
    .. "through the darkness, then kill her Avatar fast.",
  spells = {
    -- Unconfirmed: Method.gg links 1292387; Wowhead also has a Forever Shadow Strike at 1285503.
    ["Shadow Strike"] = 1292387,
  },
  phases = {
    {
      name = "Phase 1",
      notes = {
        { roles = { "tank" }, text = "Swap tanks on every [Shadow Strike]." },
      },
    },
    {
      name = "Darkness",
      notes = {
        { text = "Three spells of darkness: stack, then step out together each time." },
      },
    },
    {
      name = "Avatar",
      notes = {
        { text = "Kill her Avatar fast. Save damage cooldowns for it." },
        { text = "A hidden ninth boss, **Umbrinoth**, is reported to rise after she dies." },
      },
    },
  },
}
