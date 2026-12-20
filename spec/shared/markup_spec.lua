local load = require("spec.support.load")

describe("Markup", function()
  local Markup
  before_each(function()
    Markup = load.shared().Markup
  end)

  describe("validate", function()
    it("accepts plain text, bold and every marker", function()
      assert.same(
        {},
        Markup.validate("**Stack** on {skull} then {star}{circle}{diamond}{triangle}{moon}{square}{cross}")
      )
    end)

    it("reports unknown markers", function()
      assert.same({ "unknown marker {skul}" }, Markup.validate("go to {skul}"))
    end)

    it("reports an unclosed brace and unclosed bold", function()
      assert.same({ "unclosed {", "unclosed **" }, Markup.validate("**bold { never closed"))
    end)

    it("treats a single asterisk as text", function()
      assert.same({}, Markup.validate("5*2 yards"))
    end)
  end)

  describe("render wow", function()
    it("colors bold with the accent", function()
      assert.equal("Taunt at |cffffd1003|r", Markup.render("Taunt at **3**", "wow"))
    end)

    it("uses raid target textures", function()
      assert.equal("|TInterface\\TargetingFrame\\UI-RaidTargetingIcon_8:0|t", Markup.render("{skull}", "wow"))
    end)

    it("escapes a literal pipe", function()
      assert.equal("a || b", Markup.render("a | b", "wow"))
    end)

    it("closes bold left open", function()
      assert.equal("|cffffd100x|r", Markup.render("**x", "wow"))
    end)
  end)

  describe("render html", function()
    it("escapes HTML and renders bold", function()
      assert.equal("<strong>&lt;b&gt;</strong> &amp; &quot;q&quot;", Markup.render('**<b>** & "q"', "html"))
    end)

    it("renders markers as labelled spans", function()
      assert.equal(
        '<span class="marker marker-moon" role="img" aria-label="Moon"></span>',
        Markup.render("{moon}", "html")
      )
    end)

    it("leaves a pipe alone", function()
      assert.equal("a | b", Markup.render("a | b", "html"))
    end)
  end)

  it("renders plain text without markup", function()
    assert.equal("Stack on Skull", Markup.render("**Stack** on {skull}", "plain"))
  end)
end)

describe("Markup spells", function()
  local Markup
  local spells = { ["Rime Slam"] = 1302623, ["Snowdrift"] = false }
  before_each(function()
    Markup = load.shared().Markup
  end)

  it("reports unknown spells, missing spell lists and unclosed brackets", function()
    assert.same(
      { "unknown spell or item [Frostbolt] (add it to this boss's spells or items)" },
      Markup.validate("[Frostbolt]", {})
    )
    assert.same({ "spell references are not allowed here: [Rime Slam]" }, Markup.validate("[Rime Slam]"))
    assert.same({ "unclosed [" }, Markup.validate("oops [", {}))
  end)

  it("accepts spells whose ID is not known yet", function()
    assert.same({}, Markup.validate("Avoid [Snowdrift]", spells))
  end)

  it("lists the spells a text uses", function()
    assert.same(
      { "Rime Slam", "Snowdrift", "Rime Slam" },
      Markup.spellsUsed("[Rime Slam] [Snowdrift] [Rime Slam]", spells)
    )
  end)

  it("renders a real game spell link in WoW", function()
    assert.equal("|cff71d5ff|Hspell:1302623:0|hRime Slam|h|r", Markup.render("[Rime Slam]", "wow", spells))
  end)

  it("renders spells without an ID as colored text in WoW", function()
    assert.equal("|cff71d5ffSnowdrift|r", Markup.render("[Snowdrift]", "wow", spells))
  end)

  it("reopens bold after a spell inside bold", function()
    assert.equal(
      "|cffffd100a |cff71d5ff|Hspell:1302623:0|hRime Slam|h|r|cffffd100 b|r",
      Markup.render("**a [Rime Slam] b**", "wow", spells)
    )
  end)

  it("links spells to Wowhead on the web", function()
    assert.equal(
      '<a class="spell" href="https://www.wowhead.com/forever/spell=1302623" target="_blank" rel="noopener">'
        .. "Rime Slam</a>",
      Markup.render("[Rime Slam]", "html", spells)
    )
    assert.equal('<span class="spell">Snowdrift</span>', Markup.render("[Snowdrift]", "html", spells))
  end)

  it("renders plain spell names", function()
    assert.equal("Avoid Snowdrift", Markup.render("Avoid [Snowdrift]", "plain", spells))
  end)
end)

describe("Markup items", function()
  local Markup
  local spells = { ["Rime Slam"] = 1302623 }
  local items = { ["Strong Anti-Venom"] = 6453, ["Mystery Potion"] = false }
  before_each(function()
    Markup = load.shared().Markup
  end)

  it("resolves names in items as well as spells", function()
    assert.same({}, Markup.validate("[Rime Slam] then [Strong Anti-Venom]", spells, items))
    assert.same(
      { "Strong Anti-Venom" },
      Markup.referencesUsed("[Rime Slam] [Strong Anti-Venom]", "item", spells, items)
    )
    assert.same({ "Rime Slam" }, Markup.spellsUsed("[Rime Slam] [Strong Anti-Venom]", spells, items))
  end)

  it("renders a real game item link in WoW", function()
    assert.equal(
      "|cff71d5ff|Hitem:6453|hStrong Anti-Venom|h|r",
      Markup.render("[Strong Anti-Venom]", "wow", spells, items)
    )
    assert.equal("|cff71d5ffMystery Potion|r", Markup.render("[Mystery Potion]", "wow", spells, items))
  end)

  it("links items to Wowhead on the web", function()
    assert.equal(
      '<a class="spell item" href="https://www.wowhead.com/forever/item=6453" target="_blank" rel="noopener">'
        .. "Strong Anti-Venom</a>",
      Markup.render("[Strong Anti-Venom]", "html", spells, items)
    )
    assert.equal(
      '<span class="spell item">Mystery Potion</span>',
      Markup.render("[Mystery Potion]", "html", spells, items)
    )
  end)

  it("renders plain item names", function()
    assert.equal("Use Strong Anti-Venom", Markup.render("Use [Strong Anti-Venom]", "plain", spells, items))
  end)
end)
