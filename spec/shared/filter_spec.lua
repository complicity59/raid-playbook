local load = require("spec.support.load")

describe("Filter", function()
  local Filter, Roles, Theme
  local boss = {
    phases = {
      {
        name = "P1",
        notes = {
          { text = "raid" },
          { text = "tank", roles = { "tank" } },
          { text = "melee+ranged", roles = { "melee", "ranged" } },
          { text = "positions", image = "p.png" },
        },
      },
      {
        name = "P2",
        notes = {
          { text = "healer", roles = { "healer" } },
          { text = "healer positions", roles = { "healer" }, image = "h.png" },
        },
      },
      { name = "P3", notes = { { text = "more positions", image = "q.png" } }, calls = { "Call one.", "Call two." } },
    },
  }

  before_each(function()
    local ns = load.shared()
    Filter, Roles, Theme = ns.Filter, ns.Roles, ns.Theme
  end)

  local function texts(notes)
    local out = {}
    for i, n in ipairs(notes) do
      out[i] = n.text
    end
    return out
  end

  it("shows Raid notes (no roles, no image) under every tab but Raid Lead", function()
    for _, role in ipairs(Roles.list) do
      assert.equal(role.id ~= "lead", Filter.isVisible({ text = "x" }, role.id), role.id)
    end
  end)

  describe("Raid Lead tab", function()
    it("shows no notes, only the phases with calls", function()
      assert.same({}, Filter.notesFor(boss, "lead"))
      local phases = Filter.phasesFor(boss, "lead")
      assert.equal(1, #phases)
      assert.equal("P3", phases[1].name)
      assert.same({ "Call one.", "Call two." }, phases[1].calls)
      assert.same({ "Call one.", "Call two." }, Filter.callsFor(boss))
    end)

    it("never shows calls under the other tabs", function()
      for _, role in ipairs(Roles.list) do
        if role.id ~= "lead" then
          for _, phase in ipairs(Filter.phasesFor(boss, role.id)) do
            assert.is_nil(phase.calls, role.id)
          end
        end
      end
    end)

    it("hides the summary only there", function()
      for _, role in ipairs(Roles.list) do
        assert.equal(role.id ~= "lead", Filter.showsSummary(role.id), role.id)
      end
    end)

    it("has its own empty message", function()
      assert.equal(load.shared().Strings.noCallsForLead, Filter.emptyMessage("lead"))
      assert.equal(load.shared().Strings.noNotesForRole, Filter.emptyMessage("tank"))
    end)

    it("is in rolesSeeingPhase only for phases with calls", function()
      assert.same({ "healer" }, Filter.rolesSeeingPhase(boss.phases[2]))
      assert.same({ "lead" }, Filter.rolesSeeingPhase(boss.phases[3]))
    end)
  end)

  it("shows Positioning notes without roles only under all", function()
    for _, role in ipairs(Roles.list) do
      assert.equal(role.id == "all", Filter.isVisible({ text = "x", image = "p.png" }, role.id), role.id)
    end
  end)

  it("shows every note under all", function()
    assert.same(
      { "raid", "tank", "melee+ranged", "positions", "healer", "healer positions", "more positions" },
      texts(Filter.notesFor(boss, "all"))
    )
  end)

  it("shows Raid notes plus the role's own notes and positioning under a role", function()
    assert.same({ "raid", "tank" }, texts(Filter.notesFor(boss, "tank")))
    assert.same({ "raid", "melee+ranged" }, texts(Filter.notesFor(boss, "ranged")))
    assert.same({ "raid", "healer", "healer positions" }, texts(Filter.notesFor(boss, "healer")))
  end)

  it("drops phases left empty", function()
    local phases = Filter.phasesFor(boss, "melee")
    assert.equal(1, #phases)
    assert.equal("P1", phases[1].name)
  end)

  describe("rolesSeeing", function()
    it("lists the tabs that show any of the notes, in tab order", function()
      assert.same({ "tank", "healer", "melee", "ranged" }, Filter.rolesSeeing({ { text = "raid" } }))
      assert.same({ "healer", "melee" }, Filter.rolesSeeing({ { roles = { "melee", "healer" } } }))
      assert.same({ "healer" }, Filter.rolesSeeing(boss.phases[2].notes))
    end)

    it("is empty for positioning without roles", function()
      assert.same({}, Filter.rolesSeeing(boss.phases[3].notes))
    end)
  end)

  describe("tagFor", function()
    it("labels each note class and picks its color key", function()
      local cases = {
        { { text = "x" }, "Raid", "raid" },
        { { text = "x", roles = { "tank", "melee" } }, "Tank · Melee", "tank" },
        { { text = "x", image = "p.png" }, "Positioning", "positioning" },
        { { text = "x", image = "p.png", roles = { "healer" } }, "Positioning · Healer", "healer" },
      }
      for _, c in ipairs(cases) do
        local label, key = Filter.tagFor(c[1])
        assert.equal(c[2], label)
        assert.equal(c[3], key)
        assert.is_string(Theme.tagColor(key), key)
      end
    end)
  end)
end)
