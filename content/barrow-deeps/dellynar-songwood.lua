-- Behind the Vord'anaar Prison door. Early information only; few groups had killed this boss when written.
return {
  id = "dellynar-songwood",
  name = "Del'lynar Songwood",
  icon = "dellynar-songwood.png",
  summary = "Arcane mage with four untouchable images. Soak every [Arcane Orb] with three players "
    .. "and run to the far wall when he teleports.",
  spells = {
    ["Arcane Orb"] = 1297881,
  },
  phases = {
    {
      name = "Whole fight",
      notes = {
        { text = "Behind the Vord'anaar Prison door. Someone needs the **Brooch of the Wardens** to open it." },
        { text = "His four images can't be damaged. Ignore them." },
        { text = "Three players stand in front of every [Arcane Orb]." },
        { text = "When he teleports, run to the far wall." },
        { roles = { "tank" }, text = "Swap tanks after each [Arcane Orb]." },
      },
    },
  },
}
