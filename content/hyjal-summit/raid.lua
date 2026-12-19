-- Hyjal Summit: WoW Forever 20-player raid. Baseline roster 2 tanks / 5 healers / 13 DPS
-- (4 tanks on Council of Thorns, 6 healers on Nythus).
-- Source: the guild's "Hyjal Summit Raid Field Guide" (Shindigg's walkthrough of Progress's clear, Dec 10),
-- updated for the Dec 15-17 hotfixes where they changed a mechanic. Spell IDs from Method.gg's boss guides.
-- Boss order follows that progression route: opening, undead wing, snowy wing, third wing, final encounters.
-- The three wings can be done in other orders.
return {
  id = "hyjal-summit",
  name = "Hyjal Summit",
  order = 2,
  bosses = {
    "bandalar", -- opening
    "old-gloomlurker",
    "gharalis-the-abyssal", -- undead wing
    "kathris-the-haunted",
    "anara-chillwind", -- snowy wing
    "elder-minderel",
    "tracker-stillwind",
    "ancient-of-decay", -- third wing
    "time-lost-battalion",
    "sylvestris-dusksong",
    "council-of-thorns", -- final encounters
    "nythus-the-dreambound",
    "the-wild-king",
  },
}
