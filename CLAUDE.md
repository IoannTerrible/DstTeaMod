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
| DST install (Steam) | `D:\SteamLibrary\steamapps\common\Don't Starve Together` (override with `$env:DST_PATH`) |
| DST dedicated server | `<DST>\bin64\dontstarve_dedicated_server_nullrenderer_x64.exe` (the non-`_x64` binary was deprecated in mid-2024) |
| DST mod directory | `<DST>\mods\TTeaMod` (the game loads mods from here, junctioned to this repo) |
| Don't Starve Mod Tools | `D:\SteamLibrary\steamapps\common\Don't Starve Mod Tools\mod_tools\` (Steam App 245850) — provides `autocompiler.exe` and Spriter |
| Klei `png.exe` | `<ModTools>\png.exe` — invoked by autocompiler for PNG → KTEX conversion |
| Klei `scml.exe` | `<ModTools>\scml.exe` — Spriter SCML → ZIP build compiler |
| Python (for in-repo build scripts) | `D:\EternalQuest\Pypon\python.exe` (3.13.7, with Pillow) |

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

`.tex` + `.xml` atlases cannot be authored by a text editor — DST's GUI rejects raw PNG. Two scripts in `tools/` cover this:

**Primary: `tools/build_assets.py`** — full Klei pipeline.

Prerequisite: **Don't Starve Mod Tools** installed via Steam (App ID `245850`). The script auto-detects `mod_tools/autocompiler.exe` under the common Steam library roots (`C:\Program Files (x86)\Steam\…`, `D:\SteamLibrary\…`, etc.).

```powershell
python tools\build_assets.py
```

What it does, in order:

1. Resizes `icon.png` (root) and `tealeaf.png` (root) into the layout autocompiler expects:
   - `icon.png    → images/inventoryimages/ttea.png      (64×64)`
   - `tealeaf.png → images/inventoryimages/ttea_leaf.png (64×64)`
   - `icon.png    → images/modicon/modicon.png           (256×256)`
2. Runs `autocompiler.exe` (it walks `images/` and `bigportraits/` per `mod_tools/png.txt`). Output: `.tex` (DXT5 + full mip pyramid) and `.xml` (single-element atlas) next to each source PNG.
3. Moves the modicon outputs from the staging dir `images/modicon/` back to repo root (`modicon.tex`, `modicon.xml`) and removes the staging dir.

**Fallback: `tools/png_to_tex.py`** — pure Python, no Mod Tools.

Use this when Mod Tools isn't installed (e.g. on a CI runner). Only needs Pillow. Produces uncompressed BGRA KTEX (pixelformat 4) — ~6× larger than DXT5 but pixel-identical at runtime.

```powershell
python tools\png_to_tex.py icon.png    --name modicon   --out .                       --size 256
python tools\png_to_tex.py icon.png    --name ttea      --out images\inventoryimages  --size 64
python tools\png_to_tex.py tealeaf.png --name ttea_leaf --out images\inventoryimages  --size 64
```

**Reloading in DST.** Textures are cached at mod-load time. After rebuilding assets:
- For inventory icons: disable+enable TTeaMod in *Mods → Server Mods*, *Apply*.
- For `modicon.tex`: full game restart (the mod tile is rendered before the *Mods* menu is shown).

Prefab world models (when an item sits on the ground) still fall back to vanilla builds (`petals` for the leaf, `plate_food` for the cup) until `anim/ttea_leaf.zip` and `anim/ttea.zip` are exported from Spriter. That's cosmetic-only — gameplay works regardless.

## Subagent Pipeline

The global four-stage pipeline (`planner` → `worker` → `architect` → `tester`) targets .NET. For this Lua mod the practical mapping is:

- **planner** — still useful: read the relevant Klei prefab as a reference (e.g. `scripts/prefabs/petals.lua` for veggie-like items, `scripts/prefabs/pierogi.lua` for the warming-food pattern).
- **worker** — edits Lua directly. No TDD framework in DST modding; "tests" mean "load the mod and assert no Lua errors". For small balance tweaks (a number in `TUNING`), skip TDD entirely.
- **architect** — checks: `GLOBAL.` prefix used correctly, master-sim guards (`if not TheWorld.ismastersim then return inst end`) present, no global pollution from `modmain.lua`, version bumped in `modinfo.lua`.
- **tester** — `.claude/agents/tester.md`, model `claude-opus-4-7`. Launches `dontstarve_dedicated_server_nullrenderer_x64.exe`, greps the server log for Lua errors, reports only failures.
- **localizer** — `~/.claude/agents/localizer.md` (system-level, universal). Reads this project's CLAUDE.md on the Discovery step, then translates against the *Localization architecture* section below. Invoke when adding a new locale, when an existing translation reads grammatically wrong, or when the English source changes.

## Localization architecture

Two-layer string system. Both layers honour `GLOBAL.LanguageTranslator.defaultlang` at modmain load time and apply the matching `STRINGS_<XX>` set; English is the default fallback.

### Layer 1 — Inline tables in `modmain.lua`

`STRINGS_EN` and `STRINGS_RU` blocks near the top of `modmain.lua`. Cover:

- `NAMES.<PREFAB_UPPER>` for the 5 fixed prefabs: `TTEA_LEAF`, `TTEA`, `TTEA_SEED`, `TTEA_PLANT`, `WX78MODULE_TTEA`.
- `RECIPE_DESC.TTEA` (basic tea crockpot recipe card).
- `DESCRIBE.<PREFAB_UPPER>` per-character quotes for the same 5 fixed prefabs (full 18-character + GENERIC roster for `TTEA_LEAF` and `TTEA`; single GENERIC line for the seed / plant / module).
- Variant `NAMES.<VARIANT_UPPER>` for all 20 variants — synthesised from the `TEA_VARIANTS` registry in the same file via a `for prefab_name, def in pairs(TEA_VARIANTS) do ... end` loop at modmain init time.

Adding a new locale here means adding a `local STRINGS_<XX> = { NAMES = {...}, RECIPE_DESC = {...}, DESCRIBE = {...} }` block and a corresponding `if GetCurrentLocale() == "<xx>" then ApplyStrings(STRINGS_<XX>) end` line.

### Layer 2 — Auto-generated variant quotes

`tools/generate_character_quotes.py` is the source of truth for per-character DESCRIBE lines on the 20 tea variants. It defines:

- `VARIANTS = [(prefab, filler_id, filler_en, filler_ru, …)]` — 20 rows. Add a new column for each new locale's native filler name (e.g. `filler_de` for German).
- `TEMPLATES_EN`, `TEMPLATES_RU`, … — one dict per language, 19 keys each (`GENERIC` + 18 character codes). Each value is a string with `{filler}`, `{Filler_cap}`, `{FILLER_UPPER}` placeholders.

Run `python tools\generate_character_quotes.py` after editing — it emits `scripts/variant_quotes_<xx>.lua` files. **Never hand-edit those `.lua` files** — they're regenerated.

`modmain.lua → load_variant_quotes()` does `require("variant_quotes_<xx>")` per language and merges into the matching `STRINGS_<XX>.DESCRIBE`. `pcall` is shimmed at the top of that block via `local pcall = GLOBAL.pcall` because Klei's mod env doesn't expose `pcall` directly.

### Russian-specific notes

Filler names in `VARIANTS` are stored in **nominative case** (`мясо`, `рыба`, `мёд`). All `TEMPLATES_RU` patterns are written to work with nominative — constructions like *"Чай. {Filler_cap}. Огня не хватает."* avoid the `{filler}` slot landing in a position that needs declension. If a future translator wants more natural Russian phrases, the right move is to add columns for instrumental/genitive forms (`filler_ru_inst`, `filler_ru_gen`) and a new placeholder set in `fill_template()`.

### "No `—` em-dashes" rule

Applies to `modinfo.lua → description`, `README.md`, `CHANGELOG.md`, and any markdown the user reads as authored. Lua strings shown in the in-game UI (`STRINGS.NAMES.*`, `STRINGS.CHARACTERS.*.DESCRIBE.*`) may use em-dashes freely — there they are not a tell of AI generation.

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
