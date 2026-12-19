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

    it("reports markup errors with their path", function()
      assert.same({ "summary: unknown marker {skul}" }, Schema.validateBoss(boss({ summary = "{skul}" }), "boss"))
    end)

    it("requires the id to match the file name", function()
      assert.same({ 'id: must match the file name "other.lua"' }, Schema.validateBoss(boss(), "other"))
    end)
  end)

  describe("checkBossFiles", function()
    it("reports missing and unlisted boss files", function()
      assert.same(
        { "bosses[2]: no file b.lua", "orphan.lua: not listed in raid.lua bosses" },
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
      "phases[1].notes[1].text: unknown spell [Frostbolt] (add it to this boss's spells)",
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
end)
