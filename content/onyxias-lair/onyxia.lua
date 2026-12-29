return {
  id = "onyxia",
  name = "Onyxia",
  icon = "onyxia.png",
  summary = "Three phases: tank her at the back of the room with the raid on her left side, kill the guards and "
    .. "whelps while she flies, then handle the fears when she lands at **40%**.",
  spells = {
    ["Bellowing Roar"] = 18431, -- Method.gg also lists 445498
    ["Berserker Rage"] = 18499,
    ["Blast Nova"] = 1298428, -- the guards' cast
    ["Cleave"] = 19983, -- Method.gg also lists 68868
    -- Method.gg calls it "Breath" and lists 1297517 and 17086 (17086 is Classic's Deep Breath).
    ["Deep Breath"] = 1297517,
    ["Fear Ward"] = 6346,
    ["Fireball"] = 18392,
    ["Flame Breath"] = 18435,
    ["Tail Sweep"] = 15847, -- Method.gg also lists 68867
    ["Tremor Totem"] = 8143,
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
          text = "While clearing the trash on the way in, either have **rogues** stagger their stuns or keep melee "
            .. "DPS out of the trash kills.",
        },
      },
    },
    {
      name = "Phase 1 (100-65%): ground",
      calls = {
        "Everyone on her left. Never in front or at the tail.",
        "White damage until she's at the back.",
        "**65%**: cooldowns.",
      },
      notes = {
        {
          text = "Phase 1 positions: everyone on her left side, tank at the back wall. Stay out of the tail zone.",
          image = "onyxia-p1-positions.png",
          alt = "Onyxia facing the back wall with the tank in front of her. Healers, melee and ranged stand in a "
            .. "green zone on her left side; the red zone behind her is the tail.",
        },
        { roles = { "tank" }, text = "Pull Onyxia to the back of the room." },
        { roles = { "melee", "ranged" }, text = "White damage only until she's established at the back." },
        {
          text = "On the pull the whole raid stays on her **left** side. Never get in front of the tank: her "
            .. "frontal [Flame Breath] and [Cleave] one-shot you. Don't go too far left, or you pull whelps.",
        },
        { text = "Stay out of her tail ([Tail Sweep]): fight from her side and don't move." },
        {
          roles = { "melee", "ranged" },
          text = "At **65%** pop all cooldowns, pump hard, and follow her to the back of the room.",
        },
      },
    },
    {
      name = "Phase 2 (65-40%): air, guards and whelps",
      calls = {
        "Guards first. Then melee whelps, ranged Onyxia.",
        "Spread **8-10 yd**. Stay out of [Deep Breath].",
        "[Greater Fire Protection Potion] now.",
        "Don't push **40%** until she's in position.",
      },
      notes = {
        { roles = { "tank" }, text = "**2** assigned tanks take the whelps." },
        {
          roles = { "tank" },
          text = "Don't be top threat on Onyxia while she flies: [Fireball] wipes its target's threat.",
        },
        { roles = { "tank" }, text = "The **2** other tanks pick up the guards at the back." },
        { roles = { "melee", "ranged" }, text = "Full DPS on the guards until they're dead." },
        { roles = { "melee" }, text = "Run out of the guards' [Blast Nova] when it's being cast." },
        {
          text = "Spread out: don't stack, and don't move around more than you need to. Stay on your assigned "
            .. "side.",
        },
        {
          text = "[Fireball] hits the player with the most threat on Onyxia and splashes: stay **8-10 yd** apart.",
        },
        { roles = { "healer" }, text = "Get comfy on your assigned side." },
        {
          text = "Phase 2 positions: ranged and healers spread across the room and only move when a breath path "
            .. "crosses them. Melee and whelp tanks on the sides, guard tanks at the back.",
          image = "onyxia-p2-positions.png",
          alt = "Onyxia's lair from above with Onyxia in the center and six red breath paths fanning out from her. "
            .. "Ranged and healers are spread between the paths. Melee and a tank stand on the left and right "
            .. "sides by the whelp caves, and two tanks hold the guards at the bottom.",
        },
        { roles = { "melee" }, text = "After the guards, stay on the whelps for the rest of phase 2." },
        { roles = { "ranged" }, text = "After the guards, stay on Onyxia for the rest of phase 2." },
        {
          text = "Keep Onyxia in view, and never be in the path of her [Deep Breath]. Keep her on your focus "
            .. "frame: target her and type **/focus** (or right-click her portrait and choose Set Focus), and her "
            .. "frame stays up whoever you're targeting.",
        },
        { text = "Use [Greater Fire Protection Potion] liberally throughout this phase." },
        {
          roles = { "melee", "ranged" },
          text = "Make sure Onyxia is floating in a decent position before you bring her to **40%**.",
        },
      },
    },
    {
      name = "Phase 3 (40-0%): ground and fear",
      calls = {
        "She lands: stop DPS until the tank moves her.",
        "Back to her left side.",
        "[Bellowing Roar]: [Fear Ward], [Tremor Totem], [Berserker Rage].",
      },
      notes = {
        {
          roles = { "melee", "ranged" },
          text = "When she lands, stop DPS and let the tank pull her back to the phase 1 position.",
        },
        {
          text = "Everyone back to the phase 1 position (her left side). Set up so a fear is unlikely to send you "
            .. "into the whelps.",
        },
        { roles = { "tank" }, text = "Onyxia is tauntable in Forever: pick her up and move her back." },
        {
          roles = { "healer", "ranged" },
          text = "**Priests:** rotate [Fear Ward] on the tank, aiming for **100%** uptime.",
        },
        {
          roles = { "tank" },
          text = "**Warriors:** pop [Berserker Rage] off cooldown when [Bellowing Roar] is being cast.",
        },
        {
          roles = { "healer", "melee", "ranged" },
          text = "**Shamans:** keep a [Tremor Totem] down near the tank and the raid to break the fear.",
        },
        {
          text = "At times [Bellowing Roar] will go off and fear you. Get back into a reasonable position and "
            .. "chill.",
        },
      },
    },
  },
}
