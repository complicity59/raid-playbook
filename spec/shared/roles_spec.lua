local load = require("spec.support.load")

describe("Roles", function()
  local ns
  before_each(function()
    ns = load.shared()
  end)

  it("lists the filter tabs in display order", function()
    local ids = {}
    for i, r in ipairs(ns.Roles.list) do
      ids[i] = r.id
    end
    assert.same({ "all", "tank", "healer", "melee", "ranged", "lead" }, ids)
  end)

  it("does not allow tagging a note with all or lead", function()
    assert.is_false(ns.Roles.isTaggable("all"))
    assert.is_false(ns.Roles.isTaggable("lead"))
    assert.is_true(ns.Roles.isTaggable("healer"))
    assert.is_false(ns.Roles.isTaggable("dps"))
  end)

  it("has a theme color for every taggable role", function()
    for _, r in ipairs(ns.Roles.list) do
      if ns.Roles.isTaggable(r.id) then
        assert.is_string(ns.Theme.roles[r.id], r.id)
      end
    end
  end)

  it("joins labels for multi-role notes", function()
    assert.equal("Melee · Ranged", ns.Roles.labelFor({ "melee", "ranged" }))
  end)
end)
