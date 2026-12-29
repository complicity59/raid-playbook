---
name: minimal-ui
description: UI rules for Raid Playbook's two front ends, the static web site and the in-game addon window, which must look and behave as alike as possible. Use when touching layout, styling, src/web/, src/shared/Theme.lua or Strings.lua, tools/lib/html.lua, or the addon's UI.lua.
---

# Minimal UI, two front ends, one experience

A player switching between the website on a second monitor and the addon in game should feel they're in the same
tool. Same layout, same order, same labels, same colors, same filter behavior. Simplicity is what makes that
achievable: every feature has to be built twice, so features are few.

## The shared layout

```
┌──────────────────────────────────────────────────────────────────┐
│ Raid Playbook  v1.5.0  Onyxia's Lair                         [x] │  title bar: name + version + raid
├───────────────┬──────────────────────────────────────────────────┤
│ « All raids   │  Onyxia                                          │  boss name
│               │  One-line summary...                             │  summary (always shown)
│ Onyxia      ◀ │  [All][Tank][Healer][Melee][Ranged][Raid Lead]   │  role tabs
│               │                                                  │
│               │  Phase 1                                         │  phase heading (accent)
│               │  ┃ RAID  Stack {skull} on pull.                  │  raid note: colored edge + label
│               │  ┃ TANK  Face her away from the raid.            │  role note: role color edge + label
│               │  Phase 2                                         │
└───────────────┴──────────────────────────────────────────────────┘
```

- **Navigation lives in the sidebar**, with no dropdowns. With no raid selected, the sidebar lists raids and the
  pane shows `Strings.pickRaidTitle`. Picking a raid opens its first boss. The sidebar then shows
  "« All raids" and that raid's bosses, with the current one highlighted. The web uses the same flow (`index.html`,
  then `<raid>/<boss>.html`).
- Role tabs: **All · Tank · Healer · Melee · Ranged · Raid Lead** from `Roles.list`. Raid Lead hides the summary
  and consumes box and shows only the numbered calls under each phase heading. Opening a different boss resets the tab to
  **All** (addon: `State.selectBoss`/`selectRaid`; web: each boss page opens on All). The tab survives a reload of
  the same boss (addon: SavedVariables; web: the URL hash, so `boss.html#tank` links work, when JS is on).
- Images: boss icons in the sidebar (40px) and diagrams attached to notes. The addon shows diagrams at the planned
  size (max 512x512); the web stretches them to the content column's width (a deliberate difference, below).
- Nothing else: no search, no photo galleries, no comments, no animations. Propose additions to the user before building
  them, and only if they can exist in both front ends.

## Parity rules

1. **Tokens come from `src/shared/Theme.lua`.** Colors, role and marker colors, spacing, sizes. The build emits
   them as CSS custom properties (`--accent`, `--role-tank`, `--space-md`, ...); `UI.lua` reads `ns.Theme`. No
   color literal goes in `style.css` or `UI.lua`.
2. **Same strings.** Every non-content string is in `src/shared/Strings.lua`.
3. **Same filter semantics.** `Filter.lua`, checked against the CSS by the parity spec (see `lua-testing`).
4. **Map elements one-to-one.** When adding UI, add a row here first:

| Concept | Web (`tools/lib/html.lua`, `src/web/style.css`) | Addon (`src/addon/UI.lua`) |
| --- | --- | --- |
| Window | `.window` grid, max-width `--page-width`, sidebar 220px | `RaidPlaybookFrame`, `BackdropTemplate`, 800×600 by default, sidebar 220px, movable, resizable, Esc closes |
| Title bar | `.titlebar`: `.brand` link + `.version` + `.crumb` raid name | title + version (`GameFontHighlightSmall`, muted) + crumb FontStrings + close button |
| Window size | the browser window (the page is fluid up to `--page-width`) | grip in the bottom-right corner resizes between `Theme.size` bounds; text re-wraps; size saved, `/rpb reset` restores it |
| Sidebar entry | `.list a`, `aria-current` = selected | pooled Button: label, HIGHLIGHT texture, `selected` bg |
| Back to raids | `.back` link | first sidebar button, muted color |
| Long boss lists | the page scrolls | sidebar is a scroll frame: mouse wheel scrolls it, the selected boss is kept in view, switching lists starts at the top (`State.scrollToShow`) |
| Role tabs | radio `<input>` + `<label>` in `.roles` | 6 `BackdropTemplate` buttons; selected = accent border + text |
| Phase heading | `<h2>` in accent | `GameFontNormal` FontString in accent |
| Note (every class) | `.note.tag-<color key>`, `.tag` label, colored left border; label and color key from `Filter.tagFor`, color from `Theme.tagColor` | FontString with colored uppercase label prefix + 3px edge texture, same label and color |
| Empty role | `.empty[data-empty-for]`, one per message | `Filter.emptyMessage(role)` FontString (`noNotesForRole`, or `noCallsForLead` on Raid Lead) |
| Raid Lead calls | `ol.calls` after the phase's notes, hidden except under `#role-lead` (generated rule, which also hides `.summary` and `.consumes`); muted `::marker` numbers in a `--call-number-width` column | per call: muted "N." FontString right-aligned in a `Theme.size.callNumberWidth` column at the note inset, wrapped text beside it; summary and consumes box skipped (`Filter.showsSummary`) |
| Raid marker | `.marker-<name>` with a colored Unicode glyph (`Theme.markers`) | the game's raid target icon texture |
| Spell or item reference | `a.spell` (items also `.item`) link to the Wowhead Forever page (new tab), or plain `.spell` text without an ID | real game spell or item link: hover = `GameTooltip`, click = pinned tooltip, shift-click = link in chat |
| Helpful consumes | `aside.consumes` floated top right (`--consumes-width`, sidebar background), muted uppercase `h2`, one item link per line; `.roles` clears it | sidebar-colored box at the top right of the content pane, `Theme.size.consumesWidth` wide; title and summary wrap in the width beside it; muted uppercase title, item links in `GameFontHighlightSmall` |
| Wing heading | `h2.wing` (muted, small, uppercase) above each wing's own `ol.list`, from `raid.lua` `wings` | sidebar row without a click handler: `GameFontHighlightSmall`, muted, uppercased, mouse disabled, one `GAP` above every wing but the first |
| Boss icon | if any boss in the raid has an icon: `ol.with-icons`, 48px rows, a 40px icon slot on every row (empty `<span class="icon">` without one), names clamp to two lines | same rule: 48px buttons, 40px texture slot, label wraps to max two lines; other rows stay 22px |
| Diagram | `<img class="diagram">` after the note text, full column width (`width`/`height` from the plan set only the aspect ratio), `alt` from content | pooled texture under the note text, `SetTexCoord` crops the power-of-two padding; the edge spans text and image |

**Deliberate difference:** installing. Every web page's title bar has an "Install as addon" link
(`Strings.installAddon`) to `install.html`, which links the zip of the exact version the site was built from
(`downloads/RaidPlaybook-<version>.zip`) and explains how to install it. The addon has no counterpart: if you can
see it, it's installed.

**Deliberate difference:** source link. Every web page has a muted footer below the window linking the GitHub
repository (`Strings.sourceCode`, `html.lua` `SOURCE_URL`). The addon has no footer.

Home page credit, in both: the home screen ends with "Brought to you by <stay inside>" (`Strings.broughtBy`), the
link preview card (`src/web/og-image.jpg`) and "Join us on PvP Horde" (`Strings.joinUs`). The web shows the JPEG
at column width; the build converts it for the addon to `images/home.tga` (488x256 in a 512x256 canvas,
`Data.home.image`). The title (web brand link, addon title button) goes back to this screen.

**Deliberate difference:** link previews. Every web page's `<head>` carries a description and Open Graph /
Twitter card tags pointing at `og-image.jpg` (1200x630, made from the guild logo, kill screenshot and the title, in
`src/web/`) on `html.SITE_URL`. The addon has nothing to share.

**Deliberate difference:** minimap button. The addon has a round logo button on the minimap edge to open the
window. The website has no counterpart: it's always open.

**Deliberate difference:** raid markers. The web doesn't ship the game's icon files (that would mean images), so it uses colored
glyphs (★ ● ◆ ▲ ☾ ■ ✖ ☠). The addon uses the real textures.

**Deliberate difference:** diagram size. The addon caps diagrams at the planned size (max 512x512, its texture
limit). The web stretches them to the full content column from the original PNG, so they're easier to read on a
wide screen. Both keep the same aspect ratio.

**Deliberate difference:** spells and items. The addon uses real game links (tooltip on hover, click to pin,
shift-click into chat). The website can't show game tooltips without Wowhead's external script, so the name
links to the Wowhead page instead. References with an unknown ID (`false`) are plain colored text in both.

## Web: no framework, no build step beyond ours

- Static HTML plus one CSS file. **No JavaScript framework, no npm, no bundler, no CDN, no web fonts.** It works
  from `file://` and on any static host.
- JavaScript is optional enhancement only: one inline script on boss pages (remember the role, sync the hash).
  With JS off, everything still works.
- Filtering is pure CSS. Radio inputs plus `:has()` rules are generated from `Roles.list` by `html.css()`:
  `body:has(#role-tank:checked) .note[data-roles]:not([data-roles~="tank"]) { display: none; }`, with the same
  rule for `.phase[data-roles]`. A role that sees nothing turns on `.empty[data-empty-for~="tank"]`.
- Semantic HTML: `<header>`, `<nav>`, `<main>`, `<h1>`/`<h2>`, lists, and real `<a href>` links.
- Accessibility: visible focus rings, keyboard-reachable tabs (radios), contrast ≥ 4.5:1 for body text, marker
  spans carry `role="img"` and `aria-label`, and role is never shown by color alone (the label is always there).
- Responsive: under 640px the sidebar stacks above the content. One grid, one media query.
- Dark theme to match the game, system font stack.
- Budget: each page under 50 KB uncompressed including CSS.

## Addon: native and quiet

- Blizzard templates and font objects; no custom fonts. The only custom textures are the content images.
- One window, lazily created, reused; rendering re-populates pooled regions in place.
- Never auto-open on login or zone-in. Chat output only for `/rpb help` and command errors.

## Before calling UI work done

- Web: check desktop and ~375px widths, with JS disabled, and keyboard-only.
- Addon: `/reload`, `/rpb`, then click through raid list → raid → each boss → every role tab, drag the window,
  `/reload` again and confirm the raid, boss, role and position were restored.
- Put the two side by side. If they disagree on anything a player would notice, fix it or record the deliberate
  difference above.
