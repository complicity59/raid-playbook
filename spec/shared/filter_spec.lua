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

  it("shows raid-wide notes only under all (the Raid tab)", function()
    for _, role in ipairs(Roles.list) do
      assert.equal(role.id == "all", Filter.isVisible({ text = "x" }, role.id), role.id)
    end
  end)

  it("shows every note under all", function()
    assert.same({ "everyone", "tank", "melee+ranged", "healer" }, texts(Filter.notesFor(boss, "all")))
  end)

  it("shows only the role's own notes under a role", function()
    assert.same({ "tank" }, texts(Filter.notesFor(boss, "tank")))
    assert.same({ "melee+ranged" }, texts(Filter.notesFor(boss, "ranged")))
    assert.same({ "healer" }, texts(Filter.notesFor(boss, "healer")))
  end)

  it("drops phases left empty", function()
    local phases = Filter.phasesFor(boss, "healer")
    assert.equal(1, #phases)
    assert.equal("P2", phases[1].name)
  end)

  describe("rolesSeeing", function()
    it("ignores raid-wide notes", function()
      assert.same({ "tank", "melee", "ranged" }, Filter.rolesSeeing(boss.phases[1].notes))
      assert.same({}, Filter.rolesSeeing({ { text = "everyone" } }))
    end)

    it("lists each role once, in note order", function()
      assert.same(
        { "tank", "healer" },
        Filter.rolesSeeing({ { roles = { "tank" } }, { roles = { "healer", "tank" } } })
      )
    end)
  end)
end)
