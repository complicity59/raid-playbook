---
name: content-pipeline
description: How raid/boss strategy content is authored and turned into both the WoW addon data and the static HTML site. Use when adding or editing a raid or boss under content/, changing the content schema or inline markup, or working on tools/ or the shared Lua modules in src/shared/.
---

# Content pipeline: one source, two outputs

Strategy content is written **once**, as plain Lua tables under `content/`. `make build` runs
`tools/build.lua`, which validates it and writes two outputs:

```
content/<raid>/raid.lua            ┐
content/<raid>/<boss>.lua          ├─> tools/build.lua ─┬─> dist/RaidPlaybook/   (installable addon folder)
src/shared/*.lua  (used by both)   ┘                    └─> dist/web/            (static site)
```

`dist/` is git-ignored and never edited by hand. If an output looks wrong, fix the content, the shared module
or the generator, then rebuild.

## Files

| Path | Role |
| --- | --- |
| `tools/build.lua` | CLI wrapper: parses `--content --out --version --interface --examples`, prints errors, sets the exit code. |
| `tools/lib/build.lua` | `Build.run(opts)`, plus `loadShared`, `loadContent`, `addonData`, `writeAddon`, `writeWeb`. Tests call these. |
| `tools/lib/html.lua` | Page templates (`indexPage`, `bossPage`) and the generated CSS (`css`). |
| `tools/lib/serialize.lua` | Deterministic Lua-table writer for `Data.lua`. |
| `src/addon/RaidPlaybook.toc` | TOC template. Its file list decides what's copied into the addon and in what order. |
| `src/web/style.css` | Hand-written CSS. The build replaces the `/* @GENERATED@ */` line with tokens and filter rules. |

## Why Lua tables as the source format

- The addon consumes Lua natively, so `Data.lua` is just the validated tables serialized back out.
- No parser dependency (YAML/Markdown) to install, port to Lua 5.1, or keep in sync between two runtimes.
- Officers editing strategy only touch `text = "..."` strings; the structure around them is copy-paste.

## The shared-module pattern (most important rule)

Logic that both outputs need lives in `src/shared/` and runs **unchanged** in the WoW client and in the build:

```lua
local _, ns = ...            -- in WoW: addon name + private namespace table
ns = ns or {}

local Filter = {}
function Filter.isVisible(note, role) ... end

ns.Filter = Filter
return Filter                -- ignored by WoW
```

- In WoW the TOC lists the file and the client calls it with `(addonName, ns)`.
- The build and tests call `loadfile(path)("RaidPlaybook", ns)` (`Build.loadShared`, `spec/support/load.lua`).
  They never `require` it.
- Shared modules may use **only** Lua 5.1 stdlib functions that also exist in WoW (`string`, `table`, `math`,
  `pairs`, `ipairs`, `select`, `type`, `tostring`, `tonumber`, `unpack`, `error`, `pcall`). No `io`, `os`,
  `require`, `loadfile`, `debug`, WoW API, or WoW-only helpers like `strsplit`. luacheck enforces this
  (`files["src/shared/"]` in `.luacheckrc`).

| Module | Responsibility | Shipped in addon? |
| --- | --- | --- |
| `Roles.lua` | The tab list and labels: `all`, `tank`, `healer`, `melee`, `ranged`, `lead`. The one place to add a role. | yes |
| `Strings.lua` | Every UI string that isn't content ("« All raids", empty states). | yes |
| `Theme.lua` | Design tokens: colors, role colors, marker colors, spacing, sizes. | yes |
| `Filter.lua` | `isVisible`, `phasesFor`, `notesFor`, `callsFor`, `rolesSeeing`, `rolesSeeingPhase`, `showsSummary`, `emptyMessage`: the one definition of filter semantics. | yes |
| `Markup.lua` | Tokenizes and renders note text for `"wow"`, `"html"`, `"plain"`. | no, build time only |
| `Schema.lua` | `validateRaid`, `validateBoss`, `checkBossFiles` → lists of `path: problem`. | no, build time only |

Whether a shared module ships is decided by listing it in the TOC template.

## Content schema

### `content/<raid-id>/raid.lua`

```lua
return {
  id = "onyxias-lair",             -- must equal the directory name; lowercase kebab-case
  name = "Onyxia's Lair",
  order = 3,                       -- lists sort by order, highest first (newest tier = biggest number)
  bosses = { "onyxia" },           -- display order; each id -> <boss-id>.lua
}
```

A raid with wings lists `wings` **instead of** `bosses`. Each wing becomes a heading in the sidebar of both UIs:

```lua
  wings = {                        -- display order, wing by wing
    { name = "Undead wing", bosses = { "gharalis-the-abyssal", "kathris-the-haunted" } },
    { name = "Snowy wing", bosses = { "anara-chillwind", "elder-minderel" } },
  },
```

`Schema.bossEntries` flattens either form into one ordered list; the build sets `boss.wing` from it, so the rest
of the pipeline (and the addon's `raid.bosses`) only sees a flat boss list.

### `content/<raid-id>/<boss-id>.lua`

```lua
return {
  id = "onyxia",                   -- must equal the file name (no .lua)
  name = "Onyxia",
  icon = "onyxia.png",              -- optional; PNG in content/<raid-id>/images/, shown in the sidebar
  summary = "One or two sentences shown above the phases under every filter.",
  spells = {                       -- optional; referenced in any text as [Spell Name]
    ["Rime Slam"] = 1302623,       -- in-game spell ID (wowhead.com/forever/spell=<ID> confirms it)
    ["Snowdrift"] = false,         -- false while the ID is unknown: shown as plain spell-colored text
  },
  items = {                        -- optional; consumables etc., referenced the same way as [Item Name]
    ["Strong Anti-Venom"] = 6453,  -- in-game item ID (wowhead.com/forever/item=<ID> confirms it)
  },
  phases = {
    {
      name = "Phase 1",
      calls = { "Stack on {skull}.", "Tanks swap at **3** [Rime Slam]." },  -- optional; Raid Lead tab only
      notes = {
        { text = "Applies to everyone." },                          -- no roles = a Raid note
        { roles = { "tank" }, text = "Tank-only detail." },
        { roles = { "melee", "ranged" }, text = "Shared by two roles." },
        { text = "Positions.", image = "onyxia-p1.png", alt = "Tanks north, raid spread south" },  -- Positioning
      },
    },
  },
}
```

Validation (`Schema.lua`; the build reports every error at once as `file: path: problem` and writes nothing):

- `id`s are lowercase kebab-case and match the file or directory name.
- Every boss listed in `raid.lua` has a file, and every boss file is listed (no orphans).
- A raid has `bosses` or `wings`, not both. Each wing has a non-empty `name` and a non-empty `bosses` list, and
  a boss appears only once across all wings.
- `phases` and `notes` are non-empty arrays.
- `calls` (optional, per phase) is a non-empty list of text lines for the Raid Lead tab, checked like note text
  (markup, `[Spell]` references count as used).
- `roles`, when present, is a non-empty list of `tank` / `healer` / `melee` / `ranged`, with no duplicates.
- Every text field is non-empty and uses only known markup.
- `consumes` (optional) lists item names from `items`, in display order, for the "Helpful consumes" box at the
  top right of the boss (e.g. `consumes = { "Greater Fire Protection Potion" }`). Listing an item there counts
  as using it, so it needn't also appear in a note.
- `spells` (optional) maps a spell name to its in-game spell ID, or `false` while the ID is unknown. Every
  `[Name]` must be defined, and every definition must be used. Only real spells go here; creatures, totems and
  ground effects stay **bold**. Note uncertain IDs in a comment next to the entry.
- `items` (optional) works the same way for items (potions, consumables), with in-game item IDs. A name can be in
  `spells` or `items`, not both. Player abilities (Tremor Totem, Crippling Poison) stay plain text.
- `icon` (boss) and `image` (note) are bare PNG file names in `content/<raid-id>/images/`. A note with an `image`
  needs `alt` (what the diagram shows); its `text` is the caption. The build checks each file: it must be a real
  PNG, at most 1024x1024 and 400 KB; icons must be at least 32x32. Flat-color diagrams stay small.
- Unknown keys are errors, which catches typos like `role =` and `note =`.
- Directories starting with `_` (e.g. `content/_example`) are always validated but published only with
  `--examples` (`make preview`).

Content files are loaded in a **sandbox** (empty environment, precompiled chunks refused), so they can only
return data.

## Filter semantics

There are six tabs: **All, Tank, Healer, Melee, Ranged, Raid Lead**, in `Roles.list` order (ids `all` and `lead`
for the first and last). Notes can be tagged only with the four roles (`Roles.isTaggable`).

Every note is in one class, decided by `Filter.isVisible` and labelled by `Filter.tagFor`:

| Class | In content | Label | Shown under |
| --- | --- | --- | --- |
| Raid | no `roles`, no `image` | RAID | every tab |
| Role | `roles`, no `image` | e.g. TANK · MELEE | All, and each listed role |
| Positioning | `image` (with or without `roles`) | POSITIONING, or POSITIONING · TANK | All, and each listed role (no `roles` = All only) |

- Every note shows its label and a colored edge under every filter. No bullets: Raid and Positioning have their
  own colors (`Theme.tags`); role and role-positioning notes use their first role's color.
- A phase with no visible notes is hidden. If a role sees nothing on a boss at all, show
  `Strings.noNotesForRole` (`Filter.emptyMessage`).
- **Raid Lead** (`lead`) is not a note class: it shows no notes at all, and no summary or "Helpful consumes" box
  (`Filter.showsSummary`). It shows each phase's `calls` as a numbered list under the phase heading; phases
  without calls are hidden, and a boss without any shows `Strings.noCallsForLead`. No other tab shows calls.
  The web writes `lead` into a phase's `data-roles` when it has calls (`Filter.rolesSeeingPhase`).

Writing calls: one short imperative line each, in the order they're said, e.g. "Tanks swap on [Vicious Bite]."
Link the key spell, skip the explanation (the notes have it), and no images.

The addon calls `Filter` directly. The web page can't run Lua, so the generator writes the same decision into
`data-roles` (on notes and phases) and `data-empty-for` attributes, and generated CSS applies it.
`spec/build_spec.lua` ("web and addon filters show the same notes") proves the two agree for every fixture boss
and role, calls included.

## Inline markup

Keep it tiny. Every token needs a WoW, an HTML and a plain rendering in `Markup.lua`, plus tests.

| Source | WoW | HTML | plain |
| --- | --- | --- | --- |
| `**bold**` | `\|cffffd100bold\|r` (Theme accent) | `<strong>bold</strong>` | `bold` |
| `{skull}` `{cross}` `{square}` `{moon}` `{triangle}` `{diamond}` `{circle}` `{star}` | `\|TInterface\\TargetingFrame\\UI-RaidTargetingIcon_N:0\|t` | `<span class="marker marker-skull" role="img" aria-label="Skull"></span>` (CSS glyph) | `Skull` |
| `[Spell Name]` | game spell link `\|cff71d5ff\|Hspell:<ID>:0\|hName\|h\|r`, or colored text if the ID is `false` | `<a class="spell" href="https://www.wowhead.com/forever/spell=<ID>">`, or `<span class="spell">` | `Spell Name` |
| `[Item Name]` | game item link `\|cff71d5ff\|Hitem:<ID>\|hName\|h\|r`, or colored text if the ID is `false` | `<a class="spell item" href="https://www.wowhead.com/forever/item=<ID>">`, or `<span class="spell item">` | `Item Name` |
| a literal `\|` | `\|\|` | `\|` | `\|` |
| `< > & "` | unchanged | escaped | unchanged |

A single `*` is literal. An unknown `{name}` or `[Name]`, an unclosed `{`, `[` or `**` is a validation error.

Spells and items carry no text of our own. The addon uses the game's tooltip, and the website links to Wowhead. Anything a
player needs to know about a spell goes in the note text.

## Build outputs

- `dist/RaidPlaybook/`: TOC (with `@VERSION@` and `@INTERFACE@` filled in), the shared and addon files the TOC
  lists, and the generated `Data.lua`. All text in `Data.lua` is pre-rendered to WoW escapes, so the client does
  no parsing.
- Images: the site serves the original PNGs from `dist/web/<raid>/images/`. The addon gets TGA copies made with
  ImageMagick in `dist/RaidPlaybook/images/<raid>/`: icons fitted inside 64x64 with transparent padding (never cropped; the web uses object-fit: contain), diagrams scaled to fit
  512x512 (never enlarged) and padded to power-of-two sides, stored bottom-up. `Images.planDiagram` picks the
  display size, and both UIs use it, so a diagram is the same size in both.
- `dist/web/`: `index.html` (raid list), `<raid>/<boss>.html` per boss, and `style.css`. Links are relative, so
  the site works from `file://` or any static host. A raid link goes to its first boss.
- Output is byte-for-byte deterministic (sorted keys, no timestamps). That's what makes golden tests work.

## Workflow: adding or updating a strategy

1. `cp -r content/_example content/<raid-id>` (for a new raid), then edit `raid.lua` and remove the
   leading `_` from its id.
2. Add `content/<raid-id>/<boss-id>.lua` and list its id in `raid.lua` `bosses`.
3. `make build` and fix any validation errors.
4. Check it: open `dist/web/index.html`, and in game run `make install WOW_ADDONS=...` once, then `/reload`.
5. `make check` before committing.

Any change under `content/` is a **MINOR** version bump when released (README.md "Versioning"). Say so when you
finish; tag only when the user asks.

## Writing good strategy text

- Lead with the action: "Taunt at 3 stacks", not "When the tank has 3 stacks it is time to...".
- One mechanic per note. Players read these mid-pull.
- Put numbers in bold: stacks, yards, percentages, timers.
- Use markers for positions instead of describing directions.
- Tag a note with a role only if the other roles can safely ignore it.
