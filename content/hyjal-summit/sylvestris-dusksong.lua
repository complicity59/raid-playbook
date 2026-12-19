return {
  id = "sylvestris-dusksong",
  name = "Sylvestris Dusksong",
  icon = "sylvestris-dusksong.png",
  summary = "Heavy tank shots and a gryphon. Hit Sylvestris while it flies, switch when it lands, "
    .. "then cleave both once she mounts.",
  spells = {
    ["Charged Shot"] = 1272771,
    ["Ricochet"] = 1272758,
  },
  phases = {
    {
      name = "Phase 1: gryphon airborne",
      notes = {
        { text = "DPS Sylvestris. Multi-DoT classes may be able to hit the gryphon too." },
        { roles = { "tank" }, text = "[Charged Shot] is a very heavy hit: have mitigation ready every time." },
        {
          roles = { "healer" },
          text = "Focus the tank through [Charged Shot]. [Ricochet] adds raid damage (spreading may help).",
        },
      },
    },
    {
      name = "Phase 2: gryphon lands",
      notes = {
        { text = "Sylvestris reportedly takes **99%** less damage now: switch to the gryphon." },
        { text = "Stay out of the gryphon's charge path." },
        { roles = { "healer" }, text = "Decurse players hit by the gryphon." },
      },
    },
    {
      name = "Phase 3: mounted",
      notes = {
        { text = "They share a health pool: cleave both. All earlier mechanics now happen together." },
        { roles = { "healer" }, text = "Keep healing through [Charged Shot] and removing curses." },
      },
    },
  },
}
