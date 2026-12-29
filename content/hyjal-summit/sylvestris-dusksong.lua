return {
  id = "sylvestris-dusksong",
  name = "Sylvestris Dusksong",
  icon = "sylvestris-dusksong.png",
  summary = "Sylvestris alone, then her hippogriff **Stormwraith**, then both together on a shared health pool. "
    .. "Stay spread all fight for [Rain of Arrows] and [Storm Leap].",
  spells = {
    ["Charged Shot"] = 1272771,
    -- Rain of Arrows, Storm Leap and Ruination IDs from Method's guide (its other two IDs match ours).
    ["Rain of Arrows"] = 1272606,
    ["Ricochet"] = 1272758,
    ["Ruination"] = 1272973,
    ["Storm Leap"] = 1272962,
  },
  phases = {
    {
      name = "100-80%: Sylvestris",
      calls = {
        "Tank her on the wall. Everyone else spread.",
        "Out of [Rain of Arrows].",
      },
      notes = {
        {
          text = "Tanks hold her against the wall with melee close behind. Ranged and healers stay max spread "
            .. "and run out of arrows.",
          image = "sylvestris-dusksong-positions.png",
          alt = "Sylvestris and Stormwraith side by side at the north wall with both tanks on them. Melee stand "
            .. "just south of the bosses; ranged spread in a wide line below them and healers in a line at the "
            .. "back.",
        },
        { text = "[Rain of Arrows] falls from the sky: move out." },
        { roles = { "tank" }, text = "Tank her against the wall." },
        { roles = { "tank" }, text = "[Charged Shot] is a very heavy hit: have mitigation ready every time." },
        { roles = { "healer", "melee", "ranged" }, text = "Spread out." },
        {
          roles = { "healer" },
          text = "Focus the tank through [Charged Shot]. [Ricochet] adds raid damage (spreading may help).",
        },
      },
    },
    {
      name = "80-60%: Stormwraith (bird)",
      calls = {
        "Switch to the bird. Stay spread for [Storm Leap].",
        "Mages: decurse [Ruination].",
      },
      notes = {
        { text = "**Be spread out.** [Storm Leap] makes the bird jump on you." },
        { text = "Sylvestris reportedly takes **99%** less damage now: switch to the bird." },
        { roles = { "tank" }, text = "**OT:** pick up the bird." },
        { roles = { "tank" }, text = "Don't move after [Storm Leap]: the bird comes back to you." },
        { roles = { "ranged" }, text = "**Mages:** decurse [Ruination] asap." },
      },
    },
    {
      name = "60-0%: Both",
      calls = {
        "Shared health: burn. Stay spread.",
      },
      notes = {
        { text = "They share health: burn them." },
        { text = "**Stay spread.** [Storm Leap] will hit you, then the bird comes back." },
        { roles = { "tank" }, text = "**MT:** pick up Sylvestris. She resets threat: keep taunting." },
        { roles = { "tank" }, text = "**OT:** pick up the bird." },
      },
    },
  },
}
