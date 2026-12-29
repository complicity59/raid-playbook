# Raid Playbook

Raid strategies for **&lt;Stay Inside&gt;**, boss by boss, available in two places that look and behave the same:

1. **A WoW Forever addon.** Type `/rpb` in game.
2. **A minimal static website.** Plain HTML and CSS, no framework, works offline.

Pick a raid, pick a boss, then filter by role: **All · Tank · Healer · Melee · Ranged**. The **Raid Lead** tab
shows only a numbered list of short calls to read out to the raid, phase by phase.

## How it works

Strategy is written once, as Lua tables in `content/`. A build step validates it and generates both front ends:

```
content/<raid>/raid.lua          ─┐
content/<raid>/<boss>.lua        ─┼─ make build ─┬─ dist/RaidPlaybook/  (addon folder; zip it for the guild)
src/shared/  (logic used by both) ┘              └─ dist/web/           (static site; host anywhere)
```

## Repository layout

| Path | What lives there |
| --- | --- |
| `content/` | Strategy source. One dir per raid, one file per boss. `_example/` shows the schema. |
| `src/shared/` | Pure Lua 5.1 used by the addon and the build: roles, strings, theme, filter, markup, schema. |
| `src/addon/` | WoW-only code: the `.toc` template, navigation state, the window, events and slash commands. |
| `src/web/` | The site's stylesheet (tokens and filter rules are generated into it). |
| `tools/` | The build: `build.lua` (CLI) and `lib/` (loader, serializer, HTML generator). |
| `spec/` | busted tests: unit, golden-file, filter parity, and an addon smoke test against a fake WoW API. |
| `dist/` | Build output. Git-ignored, never edited by hand. |
| `.claude/skills/` | Guidance for Claude Code (and humans) on each part of the project. |

## Development

The only prerequisite is [nix](https://nixos.org) with flakes enabled. `flake.nix` pins every tool (Lua 5.1,
busted, luacheck, LuaFileSystem, stylua, ImageMagick, make, zip, diff). Every `make` target runs inside the dev shell
automatically, so you can call `make` from a plain shell or from `nix develop`.

```sh
make help         # list targets
make build        # validate content and generate dist/RaidPlaybook and dist/web
make preview      # same, but including the example raid, to see the UIs before real content exists
make test         # unit, golden-file, parity and smoke tests
make lint         # luacheck
make fmt          # stylua
make check        # fmt-check + lint + test + build; run before committing
make golden       # regenerate golden files after an intended output change
make package      # dist/RaidPlaybook-<version>.zip and dist/raid-playbook-web-<version>.zip
make install WOW_ADDONS=".../_forever_/Interface/AddOns"   # symlink the built addon into the client
make deploy        # temporary: upload dist/web to the test nginx server (asks for host, user, key)
```

Via nix directly: `nix build` produces both zips plus the site in `result/`, and `nix flake check` runs `make check`
in a sandbox. Flakes only see git-tracked files, so `git add` new files first.

Build variables: `INTERFACE` (TOC interface, default `16001` for WoW Forever 1.60.x), `VERSION` (default
`git describe`), `EXAMPLES=1`, `DIST`.

### Trying the addon in game

```sh
make install WOW_ADDONS="/path/to/World of Warcraft/_forever_/Interface/AddOns"
```

That's a one-time symlink. After that, `make build` and then `/reload` in game. Adding a file to the TOC requires
a client restart. In game: `/rpb` toggles the window, `/rpb <raid-id> [boss-id]` jumps to a raid or boss,
`/rpb reset` re-centers it. It's also on the logo button at the edge of the minimap (drag it to move it,
`/rpb minimap` hides or shows it) and in the minimap addon menu.

### Viewing the site

Open `dist/web/index.html` in a browser. No server needed.

### Publishing the site

**Temporary:** this is a test server for validating the site until it moves to official infrastructure.

The site is served by nginx on our own Ubuntu server. `make deploy` builds, then copies `dist/web/` to the
server's document root with rsync over ssh. It asks for the server's address, username and private key file
unless you pass them as `HOST`, `DEPLOY_USER` and `DEPLOY_KEY`:

```sh
make deploy HOST=203.0.113.10 DRY_RUN=1   # preview what would change
make deploy                               # asks for the IP or DNS name, username and key file
make deploy HOST=example.org DEPLOY_USER=ubuntu DEPLOY_KEY=~/.ssh/id_ed25519 DEPLOY_PATH=/var/www/raid-playbook
```

It also uploads `dist/RaidPlaybook-<version>.zip` to `DOWNLOAD_PATH` (default `/var/www/downloads`), keeping
older zips. Every page's "Install as addon" link goes to `install.html`, which links
`/downloads/RaidPlaybook-<version>.zip` for the version the site was built from. nginx needs a matching location:

```nginx
location /downloads/ {
    alias /var/www/downloads/;
}
```

`DEPLOY_PATH` defaults to `/var/www/html`, and the ssh user needs write access to it and to `DOWNLOAD_PATH`. The upload mirrors
`dist/web/` exactly: files on the server that aren't in the build (like nginx's default page) are deleted.

## Adding a strategy

1. For a new raid, `cp -r content/_example content/<raid-id>` and edit `raid.lua` (the `id` must match the
   directory name).
2. Add `content/<raid-id>/<boss-id>.lua` and list the boss id in `raid.lua`.
3. Run `make build`. Validation errors point at the exact file and field.
4. Run `make check`, then commit.

### Images

Put PNGs in `content/<raid-id>/images/` and reference them by file name:

- **Boss icon** (sidebar, both UIs): `icon = "chillhowl.png"` in the boss file. At least 32x32; non-square
  portraits are fitted with transparent padding, never cropped. Convert JPG/WebP to PNG first.
- **Diagram** (under a note, filtered by role like any note):
  `{ roles = { "ranged" }, text = "Caption.", image = "chillhowl-spread.png", alt = "What it shows" }`.

### Raid Lead calls

Each phase can have a `calls` list: short lines, in the order the raid leader says them. They show only under the
**Raid Lead** tab, numbered, and that tab shows nothing else (no summary, notes or diagrams):

```lua
{ name = "Phase 1", calls = { "Stack on {skull}.", "Tanks swap at **3** [Bitter Cold]." }, notes = { ... } },
```

Limits: 1024x1024 and 400 KB per PNG. Diagrams display at up to 512x512 in both UIs. Flat-color diagrams compress
best; screenshots get big fast. The build converts images for the addon (WoW needs TGA), so you only ever add PNGs.
**New images need a full game restart** to show up in the addon; `/reload` isn't enough.

Full schema, markup (`**bold**`, `{skull}` and the other raid markers, `[Spell Name]` and `[Item Name]` links) and writing tips are in
[`.claude/skills/content-pipeline/SKILL.md`](.claude/skills/content-pipeline/SKILL.md).

## Versioning

The version is always visible at the top of the addon window and of every website page, right after the title.

- **A git tag is the version.** If the commit being built has a tag (`v1.2.0`), that tag is shown.
- **No tag: the short commit hash is shown** (`6c51eb0`), so untagged builds are never mistaken for releases.
- **`-dirty` is added** when the build includes uncommitted changes (`v1.2.0-dirty`, `6c51eb0-dirty`).
- `make package` names the zips with the same version. `nix build` always shows the commit hash, because nix
  flakes can't see git tags; use `make package` for tagged releases.

Tags are semver (`vMAJOR.MINOR.PATCH`), with meanings specific to this project:

| Part | Bump when | Example |
| --- | --- | --- |
| **MAJOR** | A new phase of WoW Forever (new raids arrive with it) | `v1.4.2` -> `v2.0.0` |
| **MINOR** | Strategy content changes: anything under `content/` (raids, bosses, notes, spells, images) | `v1.4.2` -> `v1.5.0` |
| **PATCH** | Addon or website changes with no content change: code, layout, styling, build, fixes | `v1.4.2` -> `v1.4.3` |

If a release has both content and app changes, bump MINOR. Bumping one part resets the parts to its right to 0.

To release:

```sh
make check                      # must pass
git tag v1.5.0                  # on a clean, committed tree
make package                    # dist/RaidPlaybook-v1.5.0.zip, dist/raid-playbook-web-v1.5.0.zip
git push --tags                 # if there is a remote
```
