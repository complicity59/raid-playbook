-- Hyjal Summit: WoW Forever 20-player raid. Baseline roster 2 tanks / 5 healers / 13 DPS
-- (4 tanks on Council of Thorns, 6 healers on Nythus).
-- Source: the guild's "Hyjal Summit Raid Field Guide" (Shindigg's walkthrough of Progress's clear, Dec 10),
-- updated for the Dec 15-17 hotfixes where they changed a mechanic. Spell IDs from Method.gg's boss guides.
-- Wings are listed in the guild's route; the three middle wings can be done in other orders.
return {
  id = "hyjal-summit",
  name = "Hyjal Summit",
  order = 2,
  wings = {
    { name = "Opening", bosses = { "bandalar", "old-gloomlurker" } },
    { name = "Undead wing", bosses = { "gharalis-the-abyssal", "kathris-the-haunted" } },
    { name = "Third wing", bosses = { "ancient-of-decay", "time-lost-battalion", "sylvestris-dusksong" } },
    { name = "Snowy wing", bosses = { "anara-chillwind", "elder-minderel", "tracker-stillwind" } },
    { name = "Final encounters", bosses = { "council-of-thorns", "nythus-the-dreambound", "the-wild-king" } },
  },
}
