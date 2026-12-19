local load = require("spec.support.load")

describe("State", function()
  local State
  local data = {
    raids = {
      { id = "hyjal", bosses = { { id = "rage" }, { id = "archimonde" } } },
      { id = "ony", bosses = { { id = "onyxia" } } },
    },
  }

  before_each(function()
    State = load.files({ "src/addon/State.lua" }, load.shared()).State
  end)

  describe("resolve", function()
    it("starts on the raid list with the all filter", function()
      assert.same({ role = "all" }, State.resolve(data, nil))
    end)

    it("restores a saved raid, boss and role", function()
      assert.same(
        { raid = "hyjal", boss = "archimonde", role = "healer" },
        State.resolve(data, { raid = "hyjal", boss = "archimonde", role = "healer" })
      )
    end)

    it("falls back to the first boss when the saved one is gone", function()
      assert.equal("rage", State.resolve(data, { raid = "hyjal", boss = "removed" }).boss)
    end)

    it("falls back to the raid list when the saved raid is gone", function()
      assert.same({ role = "all" }, State.resolve(data, { raid = "removed", boss = "x", role = "bogus" }))
    end)
  end)

  it("selecting a raid selects its first boss", function()
    local s = State.resolve(data)
    assert.is_true(State.selectRaid(data, s, "hyjal"))
    assert.equal("rage", s.boss)
    assert.is_false(State.selectRaid(data, s, "nope"))
    assert.equal("hyjal", s.raid)
  end)

  it("only selects bosses of the current raid", function()
    local s = State.resolve(data, { raid = "hyjal" })
    assert.is_false(State.selectBoss(data, s, "onyxia"))
    assert.is_true(State.selectBoss(data, s, "archimonde"))
    local raid, boss = State.current(data, s)
    assert.equal("hyjal", raid.id)
    assert.equal("archimonde", boss.id)
  end)

  it("going back to the raid list clears raid and boss", function()
    local s = State.resolve(data, { raid = "hyjal", role = "tank" })
    State.showRaidList(s)
    assert.same({ role = "tank" }, s)
  end)

  it("opens a different boss on the All tab, and keeps the tab for the same boss", function()
    local s = State.resolve(data, { raid = "hyjal", role = "tank" })
    assert.equal("tank", s.role) -- a restored session keeps its tab
    State.selectBoss(data, s, s.boss)
    assert.equal("tank", s.role)
    State.selectBoss(data, s, "archimonde")
    assert.equal("all", s.role)
    State.selectRole(s, "healer")
    State.selectRaid(data, s, "ony")
    assert.equal("all", s.role)
    State.selectRole(s, "melee")
    assert.is_false(State.selectBoss(data, s, "nope"))
    assert.equal("melee", s.role) -- a failed selection changes nothing
  end)

  it("rejects unknown roles", function()
    local s = State.resolve(data)
    assert.is_false(State.selectRole(s, "dps"))
    assert.is_true(State.selectRole(s, "melee"))
    assert.equal("melee", s.role)
  end)

  it("reads the spell ID out of game spell links only", function()
    assert.equal(1302623, State.spellIdFromLink("spell:1302623:0"))
    assert.equal(42, State.spellIdFromLink("spell:42"))
    assert.is_nil(State.spellIdFromLink("item:1234"))
    assert.is_nil(State.spellIdFromLink(nil))
  end)

  describe("sidebar scrolling", function()
    it("clamps to the scrollable range", function()
      assert.equal(0, State.clampScroll(-30, 400, 650))
      assert.equal(250, State.clampScroll(900, 400, 650))
      assert.equal(0, State.clampScroll(50, 400, 300)) -- list fits: never scrolls
    end)

    it("scrolls just enough to show the selected row", function()
      assert.equal(200, State.scrollToShow(0, 400, 650, 550, 600)) -- below the view: bottom lines up
      assert.equal(100, State.scrollToShow(250, 400, 650, 100, 150)) -- above the view: top lines up
      assert.equal(120, State.scrollToShow(120, 400, 650, 200, 250)) -- already visible: stays
      assert.equal(0, State.scrollToShow(0, 400, 650, nil, nil)) -- raid list: no selection
    end)
  end)

  it("persists raid, boss and role but keeps other saved keys", function()
    local db = { point = { "CENTER" } }
    State.persist({ raid = "ony", boss = "onyxia", role = "ranged" }, db)
    assert.same({ point = { "CENTER" }, raid = "ony", boss = "onyxia", role = "ranged" }, db)
  end)

  describe("windowSize", function()
    it("uses the default size when nothing valid is saved", function()
      assert.same({ 800, 600 }, { State.windowSize(nil) })
      assert.same({ 800, 600 }, { State.windowSize({ "wide", 600 }) })
    end)

    it("keeps a saved size within the resize bounds, in whole pixels", function()
      assert.same({ 900.0, 700.0 }, { State.windowSize({ 900.4, 699.6 }) })
      assert.same({ 660, 400 }, { State.windowSize({ 10, 10 }) })
      assert.same({ 1400, 1000 }, { State.windowSize({ 5000, 5000 }) })
    end)
  end)

  describe("parseCommand", function()
    it("toggles with no arguments", function()
      assert.same({ cmd = "toggle" }, State.parseCommand(""))
      assert.same({ cmd = "toggle" }, State.parseCommand("   "))
    end)

    it("recognizes help and reset", function()
      assert.same({ cmd = "help" }, State.parseCommand("help"))
      assert.same({ cmd = "reset" }, State.parseCommand(" RESET "))
    end)

    it("opens a raid and optional boss, case-insensitively", function()
      assert.same({ cmd = "open", raid = "hyjal" }, State.parseCommand("Hyjal"))
      assert.same({ cmd = "open", raid = "hyjal", boss = "archimonde" }, State.parseCommand("hyjal  archimonde"))
    end)
  end)
end)
