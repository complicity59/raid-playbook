-- Behind the Vord'anaar Prison door. Early information only; few groups had killed this boss when written.
return {
  id = "dellynar-songwood",
  name = "Del'lynar Songwood",
  icon = "dellynar-songwood.png",
  summary = "Arcane mage with four untouchable images. Two groups take turns soaking [Arcane Orb], and the raid "
    .. "runs to the far side on [Inexorable Advance]. At **10%** he stops time and leaves.",
  spells = {
    ["Arcane Cascade"] = 1295641,
    ["Arcane Orb"] = 1297881,
    ["Arcane Vulnerability"] = 1298674,
    ["Inexorable Advance"] = 1297898,
    ["Open Portal"] = 1297971,
    ["Runic Tempest"] = 1295659,
    ["Time Stop"] = 1297966,
  },
  phases = {
    {
      name = "Whole fight",
      calls = {
        "Two soak groups: **1 tank, 1 healer, 3 DPS** each.",
        "Melee east, ranged and healers close west.",
        "Away from images during [Arcane Cascade].",
        "[Runic Tempest]: **5 yd** out, defensive.",
      },
      notes = {
        {
          text = "Both tanks south of him, melee on the east side, ranged and healers close on the west side.",
          image = "dellynar-songwood-positions.png",
          alt = "Del'lynar in the middle of the room with both tanks just south of him. Three melee stand on "
            .. "his east side. Three ranged and two healers stand close on his west side, in a box labelled "
            .. "ranged close.",
        },
        { text = "Behind the Vord'anaar Prison door. Someone needs the **Brooch of the Wardens** to open it." },
        { text = "Split into two soak groups: **1 tank, 1 healer and 3 DPS** each." },
        {
          text = "His four **Arcane Images** can't be damaged. Stay away from them while they channel "
            .. "[Arcane Cascade] (**24 sec**); then they dash to random players.",
        },
        { text = "[Runic Tempest]: move **5+ yd** away from the group and use a defensive." },
        { roles = { "ranged", "healer" }, text = "Stand close to him on the west side, opposite the melee." },
        { roles = { "healer" }, text = "Use cooldowns on the [Runic Tempest] target." },
      },
    },
    {
      name = "Loop: Arcane Orb x2, Inexorable Advance",
      calls = {
        "[Arcane Orb]: active tank's group, **3** soak.",
        "Tanks swap after each orb.",
        "[Inexorable Advance]: run to the far side, back to center after the dash.",
      },
      notes = {
        {
          text = "[Arcane Orb] goes at the active tank: **3** players from that tank's group stand between the "
            .. "orb and the tank. Never soak two in a row: [Arcane Vulnerability] makes the next one hit "
            .. "**500%** harder.",
        },
        {
          text = "[Inexorable Advance] after every second orb: he teleports to one side and sweeps across, "
            .. "leaving puddles. Run to the far side, wait for the images to dash there, then come back to the "
            .. "center. Don't stand in the puddles.",
        },
        {
          roles = { "tank" },
          text = "Keep him near the center. Move him only for [Arcane Cascade] or [Inexorable Advance].",
        },
        {
          roles = { "tank" },
          text = "Targeted by [Arcane Orb]? Step slightly away from the boss so your group can get between you "
            .. "and the orb.",
        },
        {
          roles = { "tank" },
          text = "Swap after each [Arcane Orb]: the other tank taunts, so their group soaks the next one.",
        },
        { roles = { "healer" }, text = "Heal through the [Arcane Orb] damage." },
      },
    },
    {
      name = "10%: Time Stop",
      calls = {
        "**10%**: [Time Stop]. Fight over.",
      },
      notes = {
        {
          text = "[Time Stop] stuns everyone for **12 sec**, then [Open Portal]: he leaves and the fight ends.",
        },
      },
    },
  },
}
