---
name: wow-addon-lua
description: Best practices for writing World of Warcraft (WoW Forever) addon Lua, TOC files and frame UI code. Use when creating or editing anything under src/addon/ or src/shared/, the .toc file, SavedVariables, slash commands, events, or when debugging the addon in game.
---

# World of Warcraft addon Lua

## Target client: WoW Forever

- **WoW Forever** (released 2026-11-04) is Blizzard's new Classic-based game, but it runs on the **mainline
  (retail) UI code**: most 12.1.5 APIs and templates are available. Use retail references (warcraft.wiki.gg API
  pages), not Classic Era ones.
- TOC interface: **16001** (client 1.60.x). It's set by `INTERFACE` in the Makefile and substituted into the TOC.
  Re-verify before each release with `/dump select(4, GetBuildInfo())`. A stale value marks the addon "out of
  date".
- Install folder: `World of Warcraft/_forever_/Interface/AddOns/`.
- It inherits Midnight's addon restrictions: combat data is "secret", meaning it can be displayed but not read.
  This addon is a display-only reference book, so that doesn't affect it. Keep it that way.
- Launch raids are Barrow Deeps, Hyjal Summit and Onyxia's Lair, with more in 2027.
- If an API seems missing, check it in game (`/dump C_SomeNamespace`) before writing around it, and note what
  you find in this skill.

The client embeds **Lua 5.1**.

## Language constraints (Lua 5.1 in WoW)

- No `goto`, no integer division `//`, no bitwise operators (use `bit.band` etc.), no `table.unpack`
  (use `unpack`), no `table.pack`, no `utf8` library.
- No `io`, `os` (except `os.time`/`os.date`/`os.clock`), `require`, `loadfile`, `dofile`. Files are loaded only
  through the TOC.
- `#t` is only reliable for sequences. Keep content arrays contiguous.
- WoW adds globals like `strsplit`, `strtrim`, `wipe`, `tinsert`. Shared modules (`src/shared/`) must **not** use
  them, because they also run in the build. Use `string.*` / `table.*` there.
- `string.format("%d", 1.5)` errors in 5.1. Floor first.
- `string.upper` is byte-wise: fine for ASCII labels, but never apply it to text containing `|c` escapes (it
  turns `|r` into `|R`).

## File structure and namespace

Every file starts with `local addonName, ns = ...` (or `local _, ns = ...`).

- `ns` is the addon's private table. Modules hang off it: `ns.Roles`, `ns.Theme`, `ns.Filter`, `ns.Data`,
  `ns.State`, `ns.UI`, plus `ns.db` (SavedVariables) and `ns.state` (current navigation).
- **Create no globals** beyond the allow-list in `.luacheckrc`: `RaidPlaybookDB`, `SLASH_RAIDPLAYBOOK1/2`,
  `RaidPlaybook_OnAddonCompartmentClick`, and our `SlashCmdList.RAIDPLAYBOOK` entry. Frames named in
  `CreateFrame` (`RaidPlaybookFrame`, `RaidPlaybookScrollFrame`, `RaidPlaybookMinimapButton`) become globals too. Only name a frame when
  something needs it, such as `UISpecialFrames` or a template that looks itself up by name.
- WoW API reads must be listed in `.luacheckrc` `WOW_API`. Add to it deliberately.

| File (`src/addon/`) | Contents |
| --- | --- |
| `RaidPlaybook.toc` | Template; the file list is the load order **and** what the build copies. |
| `State.lua` | Pure navigation logic and slash parsing, with no WoW API. Unit-tested. |
| `UI.lua` | The window. Reads `ns.Data` / `ns.state`, asks `Filter` what to show, lays it out. |
| `MinimapButton.lua` | The round logo button on the minimap edge (no LibDBIcon). Click toggles, drag moves it; the angle is saved in `ns.db.minimapAngle`, `/rpb minimap` sets `ns.db.minimapHidden`. Angle math is in `State`. |
| `Core.lua` | `ADDON_LOADED`, SavedVariables, slash commands, compartment callback. Loaded last. |

## TOC

```
## Interface: @INTERFACE@
## Title: |cffffd100Raid Playbook|r
## Notes: <Stay Inside> raid strategies, boss by boss. /rpb
## Version: @VERSION@
## SavedVariables: RaidPlaybookDB
## IconTexture: Interface\AddOns\RaidPlaybook\images\logo
## AddonCompartmentFunc: RaidPlaybook_OnAddonCompartmentClick
```

- The folder name, the TOC filename and the addon name must all be `RaidPlaybook`.
- `## Version:` and the version in the title bar (`ns.Data.version`, written by the build) both come from
  `VERSION` in the Makefile: the git tag, else the commit hash, plus `-dirty`. Never hard-code it. Meanings of
  each semver part are in README.md "Versioning".
- One plain `RaidPlaybook.toc` is enough while only Forever is targeted. To also support retail later, add
  per-flavor TOCs (`RaidPlaybook_Mainline.toc`) with their own interface numbers rather than branching code.
- A new file in the TOC needs a client restart, not just `/reload`.

## Events and lifecycle

- SavedVariables exist **only after** this addon's `ADDON_LOADED` (check the name argument, then unregister).
  Never read `RaidPlaybookDB` at file scope.
- `State.resolve(ns.Data, ns.db)` turns saved ids into a valid state, falling back when a raid or boss was
  removed in an update. Persist through `State.persist` only (raid, boss, role). The window position lives in
  `ns.db.point` and its size in `ns.db.size` (`State.windowSize` validates and clamps it).
- Content comes from `Data.lua` and is **never** written to SavedVariables.
- The window is created lazily on first open, so the addon costs nothing until it's used.

## Frames and widgets

- Create frames **once** and reuse them. `UI.lua` pools FontStrings and textures in the scroll child and
  releases them on every render. Never `CreateFrame` per render, because frames are never garbage-collected.
- Backdrops: inherit `"BackdropTemplate"` and use `Interface\\Buttons\\WHITE8x8` with Theme colors.
- Scrolling: `UIPanelScrollFrameTemplate` with a child frame whose height is set after layout. Set each
  FontString's width explicitly, or it won't wrap and `GetStringHeight()` is wrong.
- Escape closes the window via `UISpecialFrames`. It's draggable and clamped, and the position is saved on
  `OnDragStop`. It's resizable from a grip in the bottom-right corner (`StartSizing`, `SetResizeBounds` from
  `Theme.size.windowMin*`/`windowMax*`); `OnSizeChanged` re-lays out the content at the new width, and the size is
  saved when the grip is released. `/rpb reset` restores the default position and size.
- **Whole pixels or blurry text.** A frame at a fractional offset draws every FontString between screen pixels,
  and the text looks fuzzy next to other addons. `GetPoint()` after a drag returns fractions, so the position is
  rounded by `State.windowPoint` when saved and when restored, and the window is snapped to it after each drag.
- Fonts: built-in font objects (`GameFontNormal`, `GameFontHighlight`, `GameFontNormalLarge`) for a native look
  and UI-scale support. Colors come only from `ns.Theme` (`Theme.rgb`, `Theme.colorize`).
- Text escapes: `|cffRRGGBB...|r` color, `|T path:size|t` texture, `|n` newline, `||` a literal pipe. Content
  arrives pre-rendered by `Markup.lua` at build time, so UI code just calls `SetText`.
- Spell links: Markup renders `[Spell]` as a standard `|Hspell:<ID>:0|h` link. The scroll child has
  `SetHyperlinksEnabled(true)` and handles `OnHyperlinkEnter` (`GameTooltip:SetSpellByID`), `OnHyperlinkLeave`
  and `OnHyperlinkClick`. On click, `IsModifiedClick("CHATLINK")` inserts `C_Spell.GetSpellLink(id)` with
  `ChatEdit_InsertLink`; the game's own link, not our display text, so chat accepts it. A plain click goes
  to `SetItemRef`, which pins the tooltip. The chat-insert API names are unverified on Forever; check them in game.
- Item links: `[Item]` renders as `|Hitem:<ID>|h`. `State.linkTarget` tells the two apart; hover uses
  `GameTooltip:SetItemByID`, shift-click inserts the link from `C_Item.GetItemInfo(id)` (nil until the client has
  cached the item, so the first shift-click may do nothing). Unverified on Forever; check in game.
- Images: the addon can't load PNG, so the build ships TGA (32-bit, uncompressed, bottom-up rows, power-of-two
  sides) under `images/<raid>/`. `Data.lua` has the texture path without extension, plus the display size and
  the `right`/`bottom` texture coords of the picture inside its padded canvas. **New image files need a full
  client restart**; `/reload` only picks up changes to files that already existed when the game started.
  Pooled textures reset `SetTexCoord` on reuse.
- Hover: never put an opaque texture in the `HIGHLIGHT` draw layer. It draws above `OVERLAY` text and icons and
  blanks the button out. `UI.lua` uses `addHover`: a `BACKGROUND` texture shown on `OnEnter` (not on the
  selected item), matching the web's `:hover`. The smoke test fails if any texture uses `HIGHLIGHT`.
- Non-ASCII in UI strings (`•`, `«`, `·`) must be in the default font's glyph set. Check new symbols in game.

## Combat and taint

- No secure templates, no protected functions, no hooks on Blizzard frames, so the window can open in combat.
- Don't read combat or unit state (auras, health, cooldowns). It's out of scope and restricted anyway.

## Slash commands

`/rpb` or `/playbook` toggle; `/rpb <raid-id> [boss-id]` deep-links; `/rpb reset` re-centers; `/rpb minimap` hides or shows the
minimap button; `/rpb help`.

The logo (`assets/raid-playbook-logo.png`) is converted by the build to `images/logo.tga` (64x64) and used by the
minimap button and the TOC `IconTexture`. The button masks it to a circle with `SetMask`; unverified on Forever.
Parsing lives in `State.parseCommand` (tested); `Core.lua` only dispatches. Avoid `/rp`, which roleplay addons
claim.

## In-game debugging

- `/console scriptErrors 1` shows Lua errors (or install BugGrabber + BugSack).
- `/reload` after `make build`, or a client restart if the TOC file list changed.
- `/dump <expr>`, `/fstack` (frame under cursor), `/etrace` (event trace), `/tinspect RaidPlaybookFrame`.
- Dev loop: once, `make install WOW_ADDONS="/path/to/World of Warcraft/_forever_/Interface/AddOns"` (a symlink
  to `dist/RaidPlaybook`), then `make build` and `/reload`.

## Packaging

`make package` writes `dist/RaidPlaybook-<version>.zip` with a top-level `RaidPlaybook/` folder; players unzip
it into `_forever_/Interface/AddOns/`. `nix build` produces the same zip. No libraries are embedded. If one is
ever needed, vendor it under `src/addon/libs/` and list it in the TOC.
