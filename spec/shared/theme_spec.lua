local load = require("spec.support.load")

describe("Theme", function()
  local Theme
  before_each(function()
    Theme = load.shared().Theme
  end)

  it("converts hex to WoW 0..1 components", function()
    local r, g, b = Theme.rgb("#ff8000")
    assert.equal(1, r)
    assert.near(128 / 255, g, 1e-9)
    assert.equal(0, b)
  end)

  it("uses only #rrggbb colors", function()
    for _, group in ipairs({ Theme.colors, Theme.roles, Theme.markers }) do
      for name, hex in pairs(group) do
        assert.truthy(hex:find("^#%x%x%x%x%x%x$"), name)
      end
    end
  end)

  it("has a color for every raid marker", function()
    for _, name in ipairs(load.shared().Markup.markerNames) do
      assert.is_string(Theme.markers[name], name)
    end
  end)
end)
