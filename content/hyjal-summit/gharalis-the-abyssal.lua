return {
  id = "gharalis-the-abyssal",
  name = "Gharalis the Abyssal",
  icon = "gharalis-the-abyssal.png",
  summary = "Bring back three pearls to summon the crocodile, kill it, then burn the ghost of Kathris "
    .. "to **40%** in about 30 sec or the croc revives.",
  spells = {
    ["Reeking Miasma"] = 1298627,
  },
  phases = {
    {
      name = "Summoning",
      notes = {
        {
          text = "Three runners fetch the underwater pearls at the same time and place them on the empty pedestals "
            .. "(one is already filled). Pearls last about **1 min**.",
        },
        { text = "Don't tank the fish: they hit very hard, and stealth was unreliable." },
        { roles = { "ranged" }, text = "Hunters: use pets to lure the fish away from the pearl runners." },
      },
    },
    {
      name = "Crocodile",
      notes = {
        { text = "[Reeking Miasma] (green debuff): go into the water to cleanse it, then come back." },
        {
          roles = { "tank" },
          text = "Move the croc around the platform so purple acid pools don't build up in front of it.",
        },
        { roles = { "tank" }, text = "Tanks appeared to swap on a tank debuff; the trigger is unconfirmed." },
        { roles = { "healer" }, text = "Heal through the raid-wide DoT; it can't be dispelled." },
        { roles = { "melee", "ranged" }, text = "Save offensive cooldowns for the ghost." },
      },
    },
    {
      name = "Kathris apparition",
      notes = {
        {
          text = "When the croc dies, burn the ghost to **40%** in about **30 sec**. If it's above 40%, the croc revives at full health.",
        },
        {
          roles = { "melee", "ranged" },
          text = "All damage cooldowns here. Progress needed two cycles; one may be possible.",
        },
      },
    },
  },
}
