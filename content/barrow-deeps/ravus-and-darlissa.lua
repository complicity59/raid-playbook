-- Behind the Vord'anaar Prison door. Early information only; few groups had killed this boss when written.
return {
  id = "ravus-and-darlissa",
  name = "Ravus and Darlissa",
  icon = "ravus-and-darlissa.png",
  summary = "Two demons on one health bar. Tank them far apart, heal through [Passion Nova] and [Ravish], "
    .. "and break charms before players walk back to their boss.",
  spells = {
    ["Passion Nova"] = 1293180,
    ["Ravish"] = 1292465,
  },
  phases = {
    {
      name = "Whole fight",
      notes = {
        { text = "Break every charmed player before they walk back to their boss." },
        { roles = { "tank" }, text = "Tank Ravus and Darlissa far apart." },
        { roles = { "healer" }, text = "Heal through [Passion Nova] and [Ravish]." },
        { roles = { "melee", "ranged" }, text = "They share one health bar, so damage on either one counts." },
      },
    },
  },
}
