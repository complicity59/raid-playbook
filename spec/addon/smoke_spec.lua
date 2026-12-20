-- Loads the generated addon exactly as the TOC lists it, against fake WoW API, and drives every UI path.
-- This catches nil errors and typos in frame code; it does not check layout (that is done in game).
local Build = require("tools.lib.build")
local wow = require("spec.support.wow")

local function tmpdir()
  local path = os.tmpname()
  os.remove(path)
  return path
end

local function tocFiles(path)
  local files = {}
  for line in io.lines(path) do
    if line ~= "" and line:sub(1, 1) ~= "#" then
      files[#files + 1] = line
    end
  end
  return files
end

describe("addon smoke test", function()
  local out, ns

  setup(function()
    out = tmpdir()
    assert(Build.run({ content = "spec/fixtures/content", out = out, version = "test", interface = "16001" }))
  end)

  teardown(function()
    os.execute("rm -rf '" .. out .. "'")
  end)

  before_each(function()
    wow.install()
    ns = {}
    local dir = out .. "/RaidPlaybook/"
    for _, file in ipairs(tocFiles(dir .. "RaidPlaybook.toc")) do
      assert(loadfile(dir .. file))("RaidPlaybook", ns)
    end
    wow.fire("ADDON_LOADED", "RaidPlaybook")
  end)

  after_each(function()
    wow.uninstall()
  end)

  it("creates SavedVariables on ADDON_LOADED", function()
    assert.is_table(RaidPlaybookDB)
    assert.equal(RaidPlaybookDB, ns.db)
  end)

  it("ignores other addons' ADDON_LOADED", function()
    _G.RaidPlaybookDB = nil -- busted sandboxes spec globals, so go through _G
    wow.fire("ADDON_LOADED", "SomethingElse")
    assert.is_nil(_G.RaidPlaybookDB)
  end)

  it("adds a minimap button that toggles the window, drags around the edge, and hides with /rpb minimap", function()
    local button = ns.MinimapButton and wow.frames[#wow.frames] -- created on ADDON_LOADED, after the event frame
    assert.truthy(button and button.scripts.OnClick)
    assert.is_true(button.shown)

    button.scripts.OnClick(button)
    local window
    for _, f in ipairs(wow.frames) do
      window = window or (f.name == "RaidPlaybookFrame" and f)
    end
    assert.is_true(window:IsShown())
    button.scripts.OnClick(button)
    assert.is_false(window:IsShown())

    -- Dragging follows the cursor: straight above the minimap center (100, 100) is 90 degrees.
    button.scripts.OnDragStart(button)
    wow.cursor = { 100, 160 }
    button.scripts.OnUpdate(button)
    button.scripts.OnDragStop(button)
    assert.equal(90, ns.db.minimapAngle)

    SlashCmdList.RAIDPLAYBOOK("minimap")
    assert.is_false(button.shown)
    assert.is_true(ns.db.minimapHidden)
    SlashCmdList.RAIDPLAYBOOK("minimap")
    assert.is_true(button.shown)
  end)

  it("goes home when the title is clicked, and shows the guild card there", function()
    SlashCmdList.RAIDPLAYBOOK("molten-test flame-lord")
    assert.equal("molten-test", ns.state.raid)
    local home
    for _, f in ipairs(wow.frames) do
      home = home or (f.scripts.OnClick and f.parent and f.parent.name == "RaidPlaybookFrame" and f)
    end
    assert.is_table(home)
    home.scripts.OnClick(home)
    assert.is_nil(ns.state.raid)
    assert.is_nil(ns.state.boss)
  end)

  it("registers /rpb and /playbook", function()
    assert.equal("/rpb", SLASH_RAIDPLAYBOOK1)
    assert.equal("/playbook", SLASH_RAIDPLAYBOOK2)
    assert.is_function(SlashCmdList.RAIDPLAYBOOK)
  end)

  it("drives every view without errors", function()
    local slash = SlashCmdList.RAIDPLAYBOOK
    slash("") -- open on the raid list
    for _, raid in ipairs(ns.Data.raids) do
      for _, boss in ipairs(raid.bosses) do
        slash(raid.id .. " " .. boss.id)
        for _, role in ipairs(ns.Roles.list) do
          ns.State.selectRole(ns.state, role.id)
          ns.UI.Refresh()
        end
      end
    end
    assert.same({ raid = "older-raid", boss = "first", role = "ranged" }, {
      raid = RaidPlaybookDB.raid,
      boss = RaidPlaybookDB.boss,
      role = RaidPlaybookDB.role,
    })
    slash("reset")
    slash("help")
    slash("") -- toggle closed
    RaidPlaybook_OnAddonCompartmentClick()
  end)

  it("handles spell links like the game: hover tooltip, click pins, shift-click links in chat", function()
    SlashCmdList.RAIDPLAYBOOK("molten-test flame-lord")
    local child
    for _, f in ipairs(wow.frames) do
      child = child or (f.scripts.OnHyperlinkEnter and f)
    end
    assert.is_table(child)
    local shown, tooltip = {}, _G.GameTooltip
    tooltip.SetSpellByID = function(_, id)
      shown[#shown + 1] = "spell " .. id
    end
    tooltip.SetItemByID = function(_, id)
      shown[#shown + 1] = "item " .. id
    end

    child.scripts.OnHyperlinkEnter(child, "spell:12345:0")
    child.scripts.OnHyperlinkEnter(child, "item:6453")
    child.scripts.OnHyperlinkEnter(child, "achievement:999") -- not ours: ignored
    child.scripts.OnHyperlinkLeave(child)
    assert.same({ "spell 12345", "item 6453" }, shown)

    child.scripts.OnHyperlinkClick(child, "spell:12345:0", "Molten Blast", "LeftButton")
    assert.same({ "spell:12345:0" }, wow.itemRefs)

    wow.modified = true
    child.scripts.OnHyperlinkClick(child, "spell:12345:0", "Molten Blast", "LeftButton")
    child.scripts.OnHyperlinkClick(child, "item:6453", "Strong Anti-Venom", "LeftButton")
    child.scripts.OnHyperlinkClick(child, "item:7777", "Uncached", "LeftButton") -- no link yet: nothing
    assert.same({
      "|cff71d5ff|Hspell:12345:0|h[Spell 12345]|h|r",
      "|cffffffff|Hitem:6453::::::::|h[Item 6453]|h|r",
    }, wow.chat)
  end)

  it("never lets an error escape /rpb: it reports it in chat and the next attempt starts clean", function()
    local realCreateFrame = _G.CreateFrame
    _G.CreateFrame = function(kind, ...)
      if kind == "ScrollFrame" then
        error("simulated missing API")
      end
      return realCreateFrame(kind, ...)
    end
    assert.has_no.errors(function()
      SlashCmdList.RAIDPLAYBOOK("")
    end)
    assert.truthy(wow.printed[1]:find("simulated missing API", 1, true))
    assert.equal(1, #wow.errors)

    _G.CreateFrame = realCreateFrame
    SlashCmdList.RAIDPLAYBOOK("molten-test flame-lord")
    assert.equal(1, #wow.errors)
  end)

  it("hovers draw behind the text: no textures in the HIGHLIGHT layer, and enter/leave work everywhere", function()
    SlashCmdList.RAIDPLAYBOOK("molten-test flame-lord")
    for _, layer in ipairs(wow.textureLayers) do
      assert.are_not.equal("HIGHLIGHT", layer)
    end
    local hovered = 0
    for _, f in ipairs(wow.frames) do
      if f.scripts.OnEnter then
        f.scripts.OnEnter(f)
        f.scripts.OnLeave(f)
        hovered = hovered + 1
      end
    end
    assert.is_true(hovered >= 5) -- at least the role tabs
    for _, f in ipairs(wow.frames) do
      if f.scripts.OnMouseWheel then
        f.scripts.OnMouseWheel(f, -1) -- scroll the sidebar down and back up
        f.scripts.OnMouseWheel(f, 1)
      end
    end
  end)

  it("resizes with the grip: re-lays out, saves the size, and /rpb reset forgets it", function()
    SlashCmdList.RAIDPLAYBOOK("molten-test flame-lord")
    local window, grip
    for _, f in ipairs(wow.frames) do
      window = window or (f.scripts.OnSizeChanged and f)
      grip = grip or (f.scripts.OnMouseDown and f)
    end
    assert.is_table(window)
    assert.is_table(grip)
    grip.scripts.OnMouseDown(grip)
    window.scripts.OnSizeChanged(window, 1000, 700)
    grip.scripts.OnMouseUp(grip)
    -- The fake frame reports a 0x0 size, so the saved size is the minimum: what matters is that it's saved.
    assert.same({ 660, 400 }, RaidPlaybookDB.size)
    SlashCmdList.RAIDPLAYBOOK("reset")
    assert.is_nil(RaidPlaybookDB.size)
    assert.is_nil(RaidPlaybookDB.point)
  end)

  it("saves a dragged window's position on whole pixels", function()
    SlashCmdList.RAIDPLAYBOOK("")
    local window
    for _, f in ipairs(wow.frames) do
      window = window or (f.name == "RaidPlaybookFrame" and f)
    end
    window.GetPoint = function()
      return "TOPLEFT", nil, "BOTTOMLEFT", 412.5, 700.25
    end
    window.scripts.OnDragStop(window)
    assert.same({ "TOPLEFT", "BOTTOMLEFT", 413, 700 }, RaidPlaybookDB.point)
  end)

  it("reports unknown raids in chat", function()
    SlashCmdList.RAIDPLAYBOOK("nowhere")
    assert.truthy(wow.printed[1]:find('no raid "nowhere"', 1, true))
  end)
end)
