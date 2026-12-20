return {
  id = "onyxia",
  name = "Onyxia",
  icon = "onyxia.png",
  summary = "Three phases: tank her on the ground facing the north wall, spread and kill whelps while she flies, "
    .. "then handle the fears when she lands at **40%**.",
  spells = {
    ["Bellowing Roar"] = 18431, -- Method.gg also lists 445498
    ["Cleave"] = 19983, -- Method.gg also lists 68868
    -- Method.gg calls it "Breath" and lists 1297517 and 17086 (17086 is Classic's Deep Breath).
    ["Deep Breath"] = 1297517,
    ["Fireball"] = 18392,
    ["Flame Breath"] = 18435,
    ["Knock Away"] = 19633,
    ["Tail Sweep"] = 15847, -- Method.gg also lists 68867
    ["Wing Buffet"] = 18500,
  },
  items = { -- Classic item ID; confirm on wowhead.com/forever
    ["Greater Fire Protection Potion"] = 13457,
  },
  consumes = { "Greater Fire Protection Potion" },
  phases = {
    {
      name = "Before the pull",
      notes = {
        {
          text = "Split the raid into two groups, **left** and **right**, for the phase 2 whelps. Assign a main "
            .. "tank, a second tank, and whelp tanks on each side.",
        },
        { text = "Most of her damage is fire: bring a [Greater Fire Protection Potion]." },
        {
          roles = { "healer", "ranged" },
          text = "**Priests:** set up a Fear Ward rotation on the main tank for phase 3.",
        },
      },
    },
    {
      name = "Phase 1 (100-65%): ground",
      notes = {
        {
          text = "Only the main tank faces her: [Flame Breath] is a frontal cone and [Cleave] hits around her "
            .. "target.",
        },
        { text = "Never stand behind her: [Tail Sweep] hits and knocks back anyone there." },
        {
          roles = { "tank" },
          text = "Pull her to the north wall with your back to it, so [Wing Buffet] can't knock you far.",
        },
        {
          roles = { "tank" },
          text = "**Second tank:** stay second on threat. [Knock Away] cuts the main tank's threat by **25%**.",
        },
        { roles = { "melee" }, text = "Stand at her side, between the front and back legs." },
        { roles = { "ranged", "healer" }, text = "Stand off her left side, spread out." },
        { roles = { "melee", "ranged" }, text = "Give the tanks a few seconds of threat before you go all in." },
        { roles = { "healer" }, text = "Tank damage is heavy at the start while the tanks get her in place." },
      },
    },
    {
      name = "Phase 2 (65-40%): air and whelps",
      notes = {
        {
          text = "At **65%** she takes off. Spread **8-10 yd**: [Fireball] hits the player with the most threat "
            .. "and splashes.",
        },
        {
          text = "[Deep Breath]: when the warning appears, get well out of her path and stay out of the fire "
            .. "until it clears.",
        },
        { text = "Whelps pour out of the side caves: let the whelp tanks pick them up before you AoE." },
        {
          roles = { "tank" },
          text = "**Whelp tanks:** grab the whelps on your side. Don't be top threat on Onyxia: [Fireball] wipes "
            .. "its target's threat.",
        },
        { roles = { "melee" }, text = "Kill the whelps on your side." },
        { roles = { "ranged" }, text = "Keep damaging Onyxia while tanks and melee handle the whelps." },
        {
          roles = { "healer" },
          text = "Stay spread. Don't overheal the whelp tanks early, or the whelps come for you.",
        },
      },
    },
    {
      name = "Phase 3 (40-0%): ground and fear",
      notes = {
        {
          text = "At **40%** she lands and phase 1 abilities return. Hold damage until the main tank has her "
            .. "facing the north wall again.",
        },
        {
          text = "[Bellowing Roar] fears the whole raid. **Shamans:** keep a Tremor Totem down. **Warriors:** "
            .. "Berserker Rage. Get back to your spot when the fear ends.",
        },
        { text = "Don't stand on the cracks in the floor: they erupt in lava." },
        {
          text = "Pulled threat? Run to the tank, not away: losing a player beats a [Flame Breath] or [Cleave] "
            .. "on the raid.",
        },
        { roles = { "tank" }, text = "Pick her up and turn her to the north wall again." },
        { roles = { "healer", "ranged" }, text = "**Priests:** keep Fear Ward on the main tank." },
        {
          roles = { "healer" },
          text = "Fears interrupt your heals. **Holy paladins** can Divine Shield through one to keep healing "
            .. "the tank.",
        },
      },
    },
  },
}
