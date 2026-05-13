# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Session Start

At the start of every session, read the global instructions file before doing anything else:
```
C:\Users\qwert\.claude\CLAUDE.md
```
It defines commit format (`v<VERSION> <Short description>`), version bumping, the subagent pipeline (planner → worker → architect → tester), TDD rules, and communication mode.

## What this repo is

`TTeaMod` is a Don't Starve Together (DST) mod, written in Lua against Klei's mod API (`api_version = 10`). It adds:

- A new inventory item `ttea_leaf` that drops from regular spiders at 10%.
- A new crock-pot dish `ttea` (display name *Tea*) with two ingredient paths (`1× ttea_leaf + 3× ice` or `1× ttea_leaf + 3× twigs`).

This is not a .NET project — there is no `.csproj`, no `dotnet build`, no NuGet. The standard four-stage subagent pipeline still applies in spirit, but the `worker`/`tester` roles look different (see below).

## Local Tool Paths

| Tool | Path |
|---|---|
| DST install (Steam) | `C:\Program Files (x86)\Steam\steamapps\common\Don't Starve Together` |
| DST dedicated server | `<DST>\bin64\dontstarve_dedicated_server_nullrenderer.exe` |
| DST mod directory | `<DST>\mods\TTeaMod` (the game loads mods from here, not from this repo) |
| TexTool (asset converter) | user-installed, varies — used to convert `.png` → `.tex` + `.xml` |
| Spriter (animations) | optional — used to author `anim/*.zip` builds |

To exercise the mod locally without publishing it to the Workshop, **symlink** the repo directory into the DST mods folder rather than copying:

```powershell
New-Item -ItemType SymbolicLink `
  -Path "C:\Program Files (x86)\Steam\steamapps\common\Don't Starve Together\mods\TTeaMod" `
  -Target "D:\Smth\Reps\DstTeaMod"
```

(Requires an elevated PowerShell or Developer Mode enabled.) After that, every save in the repo is picked up by the next game/server restart.

## Running the mod

### Quick check — host an in-game world

1. Symlink as above.
2. Launch DST → *Play* → *Host Game* → in the mod list, enable **TTeaMod**.
3. In console (`~`): `c_spawn("ttea_leaf")`, `c_spawn("ttea")`, `c_spawn("spider", 10)` then kill them to verify the 10% drop.

### Headless smoke test — dedicated server null renderer

Used by the `tester` subagent (see `.claude/agents/tester.md`):

```powershell
& "C:\Program Files (x86)\Steam\steamapps\common\Don't Starve Together\bin64\dontstarve_dedicated_server_nullrenderer.exe" `
  -console -cluster TTeaModTest -shard Master
```

The mod must be enabled in `Documents\Klei\DoNotStarveTogether\TTeaModTest\modoverrides.lua`. If anything in `modinfo.lua` / `modmain.lua` / `scripts/prefabs/*.lua` has a Lua error, the server log surfaces it within a few seconds. The tester subagent greps the log and reports only the errors.

## Architecture

### Layout

```
TTeaMod/
├── modinfo.lua                            ← Workshop metadata: name, description, version, compatibility flags
├── modmain.lua                            ← Mod entry: TUNING, recipes, hooks, prefab registration
├── icon.png                               ← Workshop preview (256×256). PNG placeholder; convert to modicon.tex/xml for Workshop.
├── scripts/
│   └── prefabs/
│       ├── ttea_leaf.lua                  ← Dropped item (edible, perishable, stackable)
│       └── ttea.lua                       ← Cooked drink (warming, sanity-restoring)
├── images/
│   └── inventoryimages/
│       ├── ttea_leaf.png                  ← Placeholder; replace with ttea_leaf.tex + ttea_leaf.xml
│       └── ttea.png                       ← Same
├── anim/                                  ← (empty for now) Spriter exports go here as .zip builds
├── .claude/
│   └── agents/
│       └── tester.md                      ← Opus 4.7 subagent for DST headless mod-load check
├── CLAUDE.md
├── CHANGELOG.md
├── README.md
└── LICENSE
```

### Mod API surface used

- `AddPrefabPostInit("spider", fn)` — extends the vanilla `spider` lootdropper with a 10% chance for `ttea_leaf`. Guarded by `inst.prefab == "spider"` so warriors / cave spiders / queens / spitters / dangling depth dwellers are excluded.
- `AddCookerRecipe(cooker, recipe)` — registers the `ttea` recipe on both `cookpot` and `portablecookpot` (Warly compatibility). Priority `100` overrides every vanilla collision.
- `AddIngredientValues({ "ttea_leaf" }, { veggie = 1 })` — makes the cooker treat the leaf as a veggie-class ingredient for fallback selection.
- `PrefabFiles = { "ttea_leaf", "ttea" }` — Klei's mod loader auto-requires each name as `scripts/prefabs/<name>.lua`.
- `STRINGS.NAMES.*` / `STRINGS.CHARACTERS.GENERIC.DESCRIBE.*` — English-only display strings.
- `TUNING.*` — all balance constants live here, prefixed `TTEA_LEAF_` / `TEA_`.

### Version source of truth

There is no `VERSION` file or `.csproj`. The single source is `version = "1.0.0"` in `modinfo.lua`. Bump it before committing and use that version in the commit message.

### Asset pipeline

`.tex` + `.xml` atlases cannot be authored by a text editor — they need TexTool or Klei's `ktools`. Workflow:

1. Author the PNG (256×256 for `modicon`, 64×64 for inventory images).
2. Open TexTool → load the PNG → export → emits `<name>.tex` and `<name>.xml` next to the PNG.
3. Drop them into `images/inventoryimages/` (for inventory) or repo root (for `modicon`).
4. Uncomment the matching `Asset("ATLAS", …)` / `Asset("IMAGE", …)` entries in `modmain.lua` and the prefab files.

Until that conversion happens, the prefab world models fall back to a vanilla build (`petals` for the leaf, `plate_food` for the cup) and inventory icons show as missing-texture squares. This is a cosmetic-only issue — gameplay works.

## Subagent Pipeline

The global four-stage pipeline (`planner` → `worker` → `architect` → `tester`) targets .NET. For this Lua mod the practical mapping is:

- **planner** — still useful: read the relevant Klei prefab as a reference (e.g. `scripts/prefabs/petals.lua` for veggie-like items, `scripts/prefabs/pierogi.lua` for the warming-food pattern).
- **worker** — edits Lua directly. No TDD framework in DST modding; "tests" mean "load the mod and assert no Lua errors". For small balance tweaks (a number in `TUNING`), skip TDD entirely.
- **architect** — checks: `GLOBAL.` prefix used correctly, master-sim guards (`if not TheWorld.ismastersim then return inst end`) present, no global pollution from `modmain.lua`, version bumped in `modinfo.lua`.
- **tester** — `.claude/agents/tester.md`, model `claude-opus-4-7`. Launches `dontstarve_dedicated_server_nullrenderer.exe`, greps the server log for Lua errors, reports only failures.

## Issue Tracking with Beads

- Database: `TTeaMod` in the shared `hyperion-dolt` container (container id `1d030940e2f4…`, port `3307`).
- `bd` CLI is **not in PATH** on this machine — query Dolt directly with `docker exec`.

```powershell
# All open issues
docker exec hyperion-dolt dolt sql -q `
  "SELECT id, title, priority, issue_type, status FROM TTeaMod.issues WHERE status != 'closed' ORDER BY priority, id;"

# Ready (no open blockers)
docker exec hyperion-dolt dolt sql -q `
  "SELECT id, title, priority FROM TTeaMod.ready_issues ORDER BY priority, id;"

# Specific issue
docker exec hyperion-dolt dolt sql -q `
  "SELECT id, title, description, design, acceptance_criteria FROM TTeaMod.issues WHERE id = 'TTeaMod-3';"
```

Priority: `0` critical · `1` high · `2` normal · `3` low · `4` backlog.

Close an issue:
```powershell
docker exec hyperion-dolt dolt sql -q `
  "USE TTeaMod; UPDATE issues SET status='closed', closed_at=NOW() WHERE id='TTeaMod-X'; CALL DOLT_COMMIT('-Am','TTeaMod-X closed');"
```

## Committing

Format: `v<VERSION> <Short description>` (≤ 72 chars, single line).

```powershell
git commit -m "v1.0.0 Initial scaffold + ttea_leaf + ttea recipe"
```

- Version from `modinfo.lua → version`. Bump it **before** committing so the commit message and the in-game version agree.
- No `Co-Authored-By` lines.
- No multi-line body.
- **Never push** unless the user explicitly asks.

## CI/CD branch — `product`

The release/publish branch is `product`, not `main`. For now this repo carries no GitHub Actions workflow (Workshop publishing pipeline is unspecified). When one is added later — likely a `steamcmd workshop_build_item` step — its triggers must be `branches: ["product"]` on both `push` and `pull_request`.

## Documentation conventions

- No `---` horizontal rules in Markdown body content (user preference — see global CLAUDE.md). Use `##` / `###` headings to delimit sections.
- Code references in chat use the `file_path:line_number` form so the user can click through.
