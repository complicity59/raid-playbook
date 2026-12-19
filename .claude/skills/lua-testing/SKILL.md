---
name: lua-testing
description: How to unit-test this project's Lua (shared modules, addon logic, the build tool) with busted under Lua 5.1, including the fake WoW API, golden-file tests for generated output, and the web/addon filter parity test. Use when writing or changing any Lua under src/ or tools/, adding a spec, or when a test fails.
---

# Testing Lua in this repo

Unit tests **are** possible for a WoW addon, and they're required here. You can't run the WoW client in CI, but
most of this project is pure data transformation, which tests cleanly outside the game. The rule that makes this
work: **logic in pure functions, frames as thin glue** (see `wow-addon-lua`).

Commands (each works from a plain shell; the Makefile enters the nix dev shell itself):

- `make test` runs `busted`, which runs `spec/**/*_spec.lua` (config in `.busted`). For one file:
  `nix develop -c busted spec/shared/markup_spec.lua`.
- `make lint` runs luacheck, which catches accidental globals and WoW API use in shared code.
- `make golden` regenerates golden files after an intended output change.
- `make check` runs fmt-check, lint, test and build. It must pass before every commit. `nix flake check` runs
  the same thing in a sandbox.

## What is tested, and where

| Layer | Spec | Approach |
| --- | --- | --- |
| Shared modules | `spec/shared/{roles,theme,markup,filter,schema}_spec.lua` | Plain unit tests, no stubs. Aim for every branch. |
| Addon logic | `spec/addon/state_spec.lua` | `State.lua` is pure: resolve/fallbacks, selection, persistence, slash parsing. |
| Addon frame code | `spec/addon/smoke_spec.lua` | Builds the fixtures, loads `dist/RaidPlaybook` **in TOC order** against fake WoW API, fires `ADDON_LOADED`, and drives every raid, boss and role through the slash command and `UI.Refresh`. Catches nil errors and typos, not layout. |
| Real content | `spec/content_spec.lua` | Everything in `content/` (examples included) validates. |
| Build | `spec/build_spec.lua` | Golden files, copied sources unchanged, determinism, ordering, `--examples`, version/interface substitution, error reporting, sandboxing, and the **web/addon filter parity test**. |

Layout is **not** unit-tested; verify it in game (checklist in `minimal-ui`). Don't grow the fake WoW API into a
layout engine.

## Loading addon-style files

Addon files take `(addonName, ns)` via `...` and are never `require`d:

```lua
local load = require("spec.support.load")

local ns = load.shared()                                    -- every src/shared module, in order
local State = load.files({ "src/addon/State.lua" }, ns).State
```

Create a fresh `ns` in `before_each`. Modules hang state off `ns`, and sharing one between tests hides
order-dependent bugs.

## The fake WoW API (`spec/support/wow.lua`)

- `wow.install()` / `wow.uninstall()` in `before_each` / `after_each`. It saves and restores the globals it
  touches.
- `wow.fake()` is a region where every method exists: `Get*` returns 0, `Is*` returns false, `Create*` returns
  another fake, `Show`/`Hide`/`IsShown` track visibility, and `SetScript` records handlers.
- Boolean setters (`SetWordWrap`, `SetMovable`, `EnableMouse`, `SetHyperlinksEnabled`, ...) reject non-booleans
  like the real client. `x and y` yields `nil`, not `false`, when `x` is nil; that bug reached the game once.
  Add any new boolean setter to `BOOLEAN_SETTERS` in `spec/support/wow.lua`.
- `wow.fire(event, ...)` calls every recorded `OnEvent` handler. `wow.printed` collects `print` output.
- Add a global to `GLOBALS` there only when addon code starts using it (and add it to `.luacheckrc` too).
- **busted sandboxes spec globals.** Assigning `RaidPlaybookDB = nil` in a spec writes to the spec's
  environment, not `_G`. Use `_G.RaidPlaybookDB` when a test sets a global the addon will read.

Shared-module specs must **not** install the fake. If a shared module only passes with it, it's using a WoW
global it shouldn't.

## Golden files

- Input: `spec/fixtures/content/`. It covers every schema feature, every markup token, multi-role notes,
  phases hidden for some roles, a tank-only boss (the empty-role message), raid ordering, and an `_hidden`
  example raid.
- Expected: `spec/fixtures/expected/`, which holds **generated files only** (`Data.lua`, the TOC, HTML and CSS).
  Addon TGAs are excluded too (binary ImageMagick output). A separate test checks their size, bit depth and
  orientation (bottom-up rows: the transparent padding must come first).
  Copied addon sources are checked by a separate test, so editing `UI.lua` doesn't touch goldens.
- On mismatch the test prints `diff -ru`. If the change is intended, run `make golden`, **read the diff in git**,
  and commit it with the code change. Never regenerate just to turn a red test green.
- `spec/fixtures/bad-content/` must produce an exact list of errors. Update that list when messages change.

## The parity test

The web filter is CSS and the addon filter is Lua. `build_spec.lua` parses each generated boss page, applies
the CSS rule (shown when there's no `data-roles`, the tab is `all`, or `data-roles` contains the role) and
asserts the visible note texts equal `Filter.notesFor(boss, role)` rendered to HTML. If you change the filter
semantics, change `Filter.lua`, the CSS generator and this rule together.

## Conventions

- Specs mirror source paths: `src/shared/Markup.lua` maps to `spec/shared/markup_spec.lua`.
- Test names state behavior ("escapes a literal pipe"), not method names.
- For a bug: write the failing spec first, then fix.
- Validation errors are data: assert on the exact returned list, not on `error()` messages.
