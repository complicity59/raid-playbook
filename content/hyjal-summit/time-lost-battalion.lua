return {
  id = "time-lost-battalion",
  name = "Time-Lost Battalion",
  icon = "time-lost-battalion.png",
  summary = "Three commanders in sequence: **Vaelorian** (demon hunter), **Basaltus** and **Astraea** (dragon). "
    .. "Each goes immune at **35%**; a second cycle finishes them all.",
  spells = {
    ["Avalanche Wave"] = 1291107,
    ["Boulder Toss"] = 1291080,
    ["Metamorphosis"] = 1291019,
    ["Prismatic Aegis"] = 1291152,
  },
  phases = {
    {
      name = "First cycle",
      notes = {
        {
          text = "The next commander activates at about **40-50%**; the current one goes immune at **35%**. "
            .. "Finish the current one to 35% before switching.",
        },
        { text = "Vaelorian: move him out of fire and spread loosely during [Metamorphosis]." },
        { text = "Basaltus: dodge [Boulder Toss] in the direction he faces." },
        { text = "Astraea: drop the bomb outside the raid (it leaves a big puddle), and dodge the slow orbs." },
        { roles = { "tank" }, text = "Off-tank picks up each incoming commander and its adds; stack adds for cleave." },
        { roles = { "healer" }, text = "Heal the [Avalanche Wave] knock-up." },
        {
          roles = { "melee", "ranged" },
          text = "Break Astraea's [Prismatic Aegis] fast: the raid takes pulses while it holds.",
        },
      },
    },
    {
      name = "Second cycle",
      notes = {
        { text = "Vaelorian returns when Astraea is at about **45%**, then kill each commander from 35% to 0." },
        {
          roles = { "tank" },
          text = "Be ready for Vaelorian: he keeps his old threat table and can go straight for healers.",
        },
        { roles = { "healer" }, text = "Careful when Vaelorian returns: your healing threat can pull him onto you." },
      },
    },
  },
}
