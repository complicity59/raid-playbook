local load = require("spec.support.load")

describe("Schema", function()
  local Schema
  before_each(function()
    Schema = load.shared().Schema
  end)

  local function boss(overrides)
    local b = {
      id = "boss",
      name = "Boss",
      summary = "Summary.",
      phases = { { name = "P1", notes = { { text = "Note." } } } },
    }
    for k, v in pairs(overrides or {}) do
      b[k] = v
    end
    return b
  end

  describe("validateRaid", function()
    it("accepts a valid raid", function()
      assert.same(
        {},
        Schema.validateRaid(
          { id = "onyxias-lair", name = "Onyxia's Lair", order = 1, bosses = { "onyxia" } },
          "onyxias-lair"
        )
      )
    end)

    it("reports every problem at once", function()
      assert.same({
        "colour: unknown field",
        'id: must match the directory name "other"',
        "order: must be a number",
        'bosses[2]: duplicate boss "a"',
      }, Schema.validateRaid({ id = "raid", name = "R", colour = 1, bosses = { "a", "a" } }, "other"))
    end)

    it("rejects ids that are not kebab-case", function()
      local errors = Schema.validateRaid({ id = "Bad_Id", name = "R", order = 1, bosses = { "x-" } })
      assert.equal(2, #errors)
    end)
  end)

  describe("validateBoss", function()
    it("accepts a valid boss", function()
      assert.same({}, Schema.validateBoss(boss(), "boss"))
    end)

    it("catches field typos", function()
      local b = boss({ phases = { { name = "P1", notes = { { role = { "tank" }, text = "x" } } } } })
      assert.same({ "phases[1].notes[1].role: unknown field" }, Schema.validateBoss(b, "boss"))
    end)

    it("rejects unknown, duplicate and 'all' roles", function()
      local b = boss({
        phases = { { name = "P1", notes = { { roles = { "healers", "tank", "tank", "all" }, text = "x" } } } },
      })
      assert.same({
        'phases[1].notes[1].roles[1]: unknown role "healers" (use tank, healer, melee or ranged)',
        'phases[1].notes[1].roles[3]: duplicate role "tank"',
        'phases[1].notes[1].roles[4]: unknown role "all" (use tank, healer, melee or ranged)',
      }, Schema.validateBoss(b, "boss"))
    end)

    it("rejects empty roles lists, phases and notes", function()
      assert.same({ "phases: must be a non-empty list" }, Schema.validateBoss(boss({ phases = {} }), "boss"))
      local b =
        boss({ phases = { { name = "P1", notes = { { roles = {}, text = "x" } } }, { name = "P2", notes = {} } } })
      assert.same({
        "phases[1].notes[1].roles: must be a non-empty list, or left out for everyone",
        "phases[2].notes: must be a non-empty list",
      }, Schema.validateBoss(b, "boss"))
    end)

    it("accepts Raid Lead calls on a phase and checks them like note text", function()
      local ok = boss({
        spells = { Blast = 1 },
        phases = { { name = "P1", notes = { { text = "x" } }, calls = { "[Blast]." } } },
      })
      assert.same({}, Schema.validateBoss(ok, "boss"))
      local bad = boss({ phases = { { name = "P1", notes = { { text = "x" } }, calls = { "{skul}", "" } } } })
      assert.same({
        "phases[1].calls[1]: unknown marker {skul}",
        "phases[1].calls[2]: must be a non-empty string",
      }, Schema.validateBoss(bad, "boss"))
      local empty = boss({ phases = { { name = "P1", notes = { { text = "x" } }, calls = {} } } })
      assert.same({
        'phases[1].calls: must be a non-empty list of lines, like { "Stack on {skull}." }, or left out',
      }, Schema.validateBoss(empty, "boss"))
    end)

    it("rejects lead as a note role", function()
      local b = boss({ phases = { { name = "P1", notes = { { roles = { "lead" }, text = "x" } } } } })
      assert.same(
        { 'phases[1].notes[1].roles[1]: unknown role "lead" (use tank, healer, melee or ranged)' },
        Schema.validateBoss(b, "boss")
      )
    end)

    it("reports markup errors with their path", function()
      assert.same({ "summary: unknown marker {skul}" }, Schema.validateBoss(boss({ summary = "{skul}" }), "boss"))
    end)

    it("requires the id to match the file name", function()
      assert.same({ 'id: must match the file name "other.lua"' }, Schema.validateBoss(boss(), "other"))
    end)
  end)

  describe("wings", function()
    local function raid(fields)
      fields.id, fields.name, fields.order = "raid", "R", 1
      return fields
    end

    it("accepts wings in place of bosses, and lists their bosses in order", function()
      local r = raid({ wings = { { name = "A", bosses = { "x", "y" } }, { name = "B", bosses = { "z" } } } })
      assert.same({}, Schema.validateRaid(r))
      assert.same({
        { id = "x", wing = "A", path = "wings[1].bosses[1]" },
        { id = "y", wing = "A", path = "wings[1].bosses[2]" },
        { id = "z", wing = "B", path = "wings[2].bosses[1]" },
      }, Schema.bossEntries(r))
    end)

    it("rejects bad wings and duplicates across wings", function()
      assert.same(
        { "wings: use either bosses or wings, not both" },
        Schema.validateRaid(raid({ bosses = { "x" }, wings = { { name = "A", bosses = { "y" } } } }))
      )
      assert.same(
        {
          "wings[1].name: must be a non-empty string",
          'wings[2].bosses[1]: duplicate boss "x"',
          "wings[3].colour: unknown field",
          "wings[3].bosses: must be a non-empty list of boss ids",
        },
        Schema.validateRaid(raid({
          wings = {
            { bosses = { "x" } },
            { name = "B", bosses = { "x" } },
            { name = "C", bosses = {}, colour = 1 },
          },
        }))
      )
    end)

    it("names the wing entry of a missing boss file", function()
      assert.same(
        { "wings[1].bosses[2]: no file b.lua" },
        Schema.checkBossFiles(raid({ wings = { { name = "A", bosses = { "a", "b" } } } }), { "a" })
      )
    end)
  end)

  describe("checkBossFiles", function()
    it("reports missing and unlisted boss files", function()
      assert.same(
        { "bosses[2]: no file b.lua", "orphan.lua: not listed in raid.lua bosses or wings" },
        Schema.checkBossFiles({ bosses = { "a", "b" } }, { "a", "orphan" })
      )
    end)
  end)
end)

describe("Schema spells", function()
  local Schema
  before_each(function()
    Schema = load.shared().Schema
  end)

  local function boss(spells, text)
    return {
      id = "boss",
      name = "Boss",
      summary = "Summary.",
      spells = spells,
      phases = { { name = "P1", notes = { { text = text } } } },
    }
  end

  it("accepts spell IDs and false for unknown IDs", function()
    assert.same(
      {},
      Schema.validateBoss(boss({ ["Rime Slam"] = 1302623, Snowdrift = false }, "[Rime Slam] [Snowdrift]"), "boss")
    )
  end)

  it("rejects unknown and unused spells", function()
    assert.same({
      "phases[1].notes[1].text: unknown spell or item [Frostbolt] (add it to this boss's spells or items)",
      'spells["Blizzard"]: never used; reference it as [Blizzard] or remove it',
    }, Schema.validateBoss(boss({ Blizzard = 1311628 }, "[Frostbolt]"), "boss"))
  end)

  it("rejects values that are not a spell ID or false", function()
    local message = "must be the in-game spell ID (a positive whole number), or false while it is unknown"
    assert.same({
      'spells["A"]: ' .. message,
      'spells["B"]: ' .. message,
      'spells["C"]: ' .. message,
    }, Schema.validateBoss(boss({ A = 1.5, B = { id = 1 }, C = true }, "x"), "boss"))
  end)

  it("requires spells to be a name-keyed table", function()
    local errors = Schema.validateBoss(boss({ 1302623 }, "x"), "boss")
    assert.same({ 'spells: must be a table like { ["Spell Name"] = 1234567 }' }, errors)
  end)

  local function withItems(items, text)
    local b = boss({ ["Rime Slam"] = 1302623 }, "[Rime Slam] " .. text)
    b.items = items
    return b
  end

  it("accepts item IDs and false for unknown IDs", function()
    local b = withItems({ ["Strong Anti-Venom"] = 6453, Mystery = false }, "[Strong Anti-Venom] [Mystery]")
    assert.same({}, Schema.validateBoss(b, "boss"))
  end)

  it("accepts consumes that name items, and rejects anything else", function()
    local b = withItems({ ["Strong Anti-Venom"] = 6453 }, "x")
    b.consumes = { "Strong Anti-Venom" } -- counts as a use of the item
    assert.same({}, Schema.validateBoss(b, "boss"))
    b.consumes = { "Mystery Potion", 5 }
    assert.same({
      "consumes[1]: must name an item from this boss's items (Mystery Potion)",
      "consumes[2]: must name an item from this boss's items (5)",
      'items["Strong Anti-Venom"]: never used; reference it as [Strong Anti-Venom] or remove it',
    }, Schema.validateBoss(b, "boss"))
    b.consumes = {}
    assert.same({
      'consumes: must be a non-empty list of item names, like { "Greater Fire Protection Potion" }',
      'items["Strong Anti-Venom"]: never used; reference it as [Strong Anti-Venom] or remove it',
    }, Schema.validateBoss(b, "boss"))
  end)

  it("rejects bad, unused and duplicate items", function()
    assert.same({
      'items["Bad"]: must be the in-game item ID (a positive whole number), or false while it is unknown',
      'items["Rime Slam"]: is also in spells; a name can only be one of them',
      'items["Unused"]: never used; reference it as [Unused] or remove it',
    }, Schema.validateBoss(withItems({ Bad = 1.5, ["Rime Slam"] = 1, Unused = 2 }, "x"), "boss"))
    assert.same(
      { 'items: must be a table like { ["Item Name"] = 1234567 }' },
      Schema.validateBoss(withItems({ 6453 }, "x"), "boss")
    )
  end)
end)
