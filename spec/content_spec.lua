-- The real content in content/ must always validate, examples included.
local Build = require("tools.lib.build")

describe("content/", function()
  it("has no validation errors", function()
    local ns = Build.loadShared(".")
    local _, errors = Build.loadContent(ns, "content", true)
    assert.same({}, errors)
  end)
end)
