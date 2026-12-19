local load = require("spec.support.load")

describe("Filter", function()
  local Filter, Roles
  local boss = {
    phases = {
      {
        name = "P1",
        notes = {
          { text = "everyone" },
          { text = "tank", roles = { "tank" } },
          { text = "melee+ranged", roles = { "melee", "ranged" } },
        },
      },
      { name = "P2", notes = { { text = "healer", roles = { "healer" } } } },
    },
  }

  before_each(function()
    local ns = load.shared()
    Filter, Roles = ns.Filter, ns.Roles
  end)

  local function texts(notes)
    local out = {}
    for i, n in ipairs(notes) do
      out[i] = n.text
    end
    return out
  end

  it("shows everyone-notes under every role", function()
    for _, role in ipairs(Roles.list) do
      assert.is_true(Filter.isVisible({ text = "x" }, role.id))
    end
  end)

  it("shows every note under all", function()
    assert.same({ "everyone", "tank", "melee+ranged", "healer" }, texts(Filter.notesFor(boss, "all")))
  end)

  it("shows everyone-notes plus the role's own notes", function()
    assert.same({ "everyone", "tank" }, texts(Filter.notesFor(boss, "tank")))
    assert.same({ "everyone", "melee+ranged" }, texts(Filter.notesFor(boss, "ranged")))
    assert.same({ "everyone", "healer" }, texts(Filter.notesFor(boss, "healer")))
  end)

  it("drops phases left empty", function()
    local phases = Filter.phasesFor(boss, "melee")
    assert.equal(1, #phases)
    assert.equal("P1", phases[1].name)
  end)

  describe("rolesSeeing", function()
    it("is nil when an everyone-note is present", function()
      assert.is_nil(Filter.rolesSeeing(boss.phases[1].notes))
    end)

    it("lists each role once, in note order", function()
      assert.same(
        { "tank", "healer" },
        Filter.rolesSeeing({ { roles = { "tank" } }, { roles = { "healer", "tank" } } })
      )
    end)
  end)
end)
