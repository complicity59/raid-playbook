return {
  id = "flame-lord",
  name = "Flame Lord",
  icon = "flame-lord.png",
  summary = '{star}{circle}{diamond}{triangle}{moon}{square}{cross}{skull} **bold** <escaped> & "quoted" | piped.',
  spells = {
    ["Molten Blast"] = 12345,
    ["Ember Rain"] = false, -- ID unknown: rendered as plain spell-colored text
  },
  items = {
    ["Fire Protection Potion"] = 6049,
  },
  consumes = { "Fire Protection Potion" },
  phases = {
    {
      name = "Phase 1",
      notes = {
        { text = "Everyone note. Dodge [Ember Rain].", image = "wide.png", alt = "A wide diagram & more" },
        { roles = { "tank" }, text = "Tank note with **3 stacks of [Molten Blast]** then more." },
        { roles = { "healer" }, text = "Healer note.", image = "positions.png", alt = "Healer spots" },
        { roles = { "melee", "ranged" }, text = "Melee and ranged note at {skull}." },
      },
      calls = { "Stack on {skull}.", "Dodge [Ember Rain]." },
    },
    {
      name = "Phase 2 (tank and healer only)",
      notes = {
        { roles = { "tank" }, text = "Second tank note." },
        { roles = { "healer", "tank" }, text = "Shared healer and tank note. Drink a [Fire Protection Potion]." },
      },
    },
  },
}
