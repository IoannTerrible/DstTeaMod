# Changelog

All notable changes to this mod are documented here.
Format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/) and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

### Added

- **Four new locales** in addition to the existing English and Russian: **Simplified Chinese (`zh` / `chs` / `zh_cn` / `zh-hans`)**, **Spanish (`es`)**, **Brazilian Portuguese (`pt_br` / `pt`)**, **Korean (`ko`)**. Each ships with the full fixed-prefab string set (`TTEA_LEAF`, `TTEA`, `TTEA_SEED`, `TTEA_PLANT`, `WX78MODULE_TTEA`) plus the 18-character + GENERIC DESCRIBE roster, and 380 auto-generated per-character variant quotes (20 variants × 19 characters). Total new strings shipped: 4 langs × 380 variant quotes + 4 langs × per-prefab name/recipe/describe = 1520 variant quotes + ~290 fixed-prefab strings.
- **`STRINGS_ZH` / `STRINGS_ES` / `STRINGS_PT_BR` / `STRINGS_KO` blocks** in `modmain.lua` mirror the existing `STRINGS_RU` shape: NAMES + RECIPE_DESC + per-character DESCRIBE for the 5 fixed prefabs.
- **`TEA_VARIANT_NAMES_LOC`** lookup table near `TEA_VARIANTS` holds per-locale display names for all 20 tea variants. Languages omitted from the table fall back to the English variant name.
- **`tools/generate_character_quotes.py`** extended with `TEMPLATES_ZH` / `_ES` / `_PT_BR` / `_KO` dicts plus filler-name columns (`zh`, `es`, `pt_br`, `ko`) on every row of the `VARIANTS` table. Re-running the script regenerates `scripts/variant_quotes_<lang>.lua` for all six supported languages.
- **`load_variant_quotes()`** refactored to use a `load_one(set, modname)` helper so adding the next locale needs one extra `load_one(...)` call rather than a copy-paste block.

### Changed

- **Locale dispatch in `modmain.lua`** now normalises `GLOBAL.LanguageTranslator.defaultlang` through `string.lower(...)` and accepts aliases per locale. Simplified Chinese matches `"zh"`, `"chs"`, `"zh_cn"`, `"zh-hans"`. Brazilian Portuguese matches `"pt"`, `"pt_br"`, `"pt-br"`, `"ptbr"`. Spanish matches `"es"` and `"spanish"`. Korean matches `"ko"` and `"korean"`. The existing `"ru"` branch is unchanged.

### Localisation notes

- **Spanish + Portuguese**: Romance gender agreement avoided by using gender-neutral constructions (`Té de X` / `Chá de X`, `X en el té` / `X no chá`) so a single template works across all 20 fillers regardless of their grammatical gender. Wendy's `Ni un té de X` and Wormwood's `X en el té! Hola, amigo!` were specifically rewritten from earlier drafts where article+filler clashed on feminine nouns.
- **Korean**: filler stored in dictionary form. Templates avoid the `이/가`, `을/를`, `와/과` postpositions that depend on the noun's final-syllable jongseong; almost all sentences glue the filler directly to `차` (tea) which takes no particle. The fallback `(으)로` form in the per-prefab GENERIC stub handles either ending and is overridden by the rich quote files at load time.
- **Simplified Chinese**: no inflection. Fillers snap directly against `茶`. WX-78's "ALL CAPS" voice is approximated with the bracketed `分析:` (analysis) label since `string.upper()` on Han characters is a no-op.
- **Voice consistency across locales**: WX-78 keeps the `分析:` / `ANÁLISIS:` / `ANÁLISE:` / `분석:` analysis label, Wormwood greets every plant filler, Wortox does `嘻嘻` / `ji ji` / `히히`, Wes is silent (`...`), Walter dispenses survival tips. Brand strings like `Camellia sinensis` and `Florp!` are kept untranslated where they're proper nouns / character vocalisations.

## [1.4.0] — 2026-05-14

First post-scaffold release. Consolidates everything done since `v1.0.0` (the initial scaffold commit) into one git revision. No new functional change vs `1.3.1`; the bump is just so the commit-message version matches a tagged-release version cleanly.

For the actual feature breakdown see the `[1.1.0]`, `[1.2.0]`, `[1.3.0]`, and `[1.3.1]` entries below — they document, in order, the new drop sources + Russian localisation + character lines (`1.1.0`), 20 tea variants + cultivation + WX-78 module first-cut (`1.2.0`), the proper WX-78 circuit-slot integration with the Nutrabrick brewing animation (`1.3.0`), and the per-character DESCRIBE quote pass plus the `strict.lua` / `pcall` plumbing fixes the headless tester surfaced (`1.3.1`).

## [1.3.1] — 2026-05-14

Content pass on top of 1.3.0: per-character flavour lines for every tea variant + plumbing fixes the headless tester surfaced.

### Added

- **`localizer` subagent** promoted to **system-level** at `~/.claude/agents/localizer.md` (model `claude-opus-4-7`). Universal across any project format — Lua / JSON / .NET .resx / gettext .po / YAML / Markdown. Discovery step always reads the project's `CLAUDE.md` first to learn project-specific architecture (TTeaMod's two-layer string system is now documented in `CLAUDE.md → Localization architecture`). Aware of: morphologically rich languages (case agreement for RU/PL/CZ/DE/FI/HU/TR), CJK/RTL conventions, brand and character voice consistency, and the user's "no em-dashes in author markdown" rule. Output is editing the source — never hand-edits generated artifacts. Workflow for adding e.g. German to this project: invoke localizer with "add `de` locale to DstTeaMod" → it reads CLAUDE.md → adds `TEMPLATES_DE` + native-name column to `tools/generate_character_quotes.py` + `STRINGS_DE` block to `modmain.lua` → returns a short summary, leaves the regenerate step to the human.
- **760 per-character DESCRIBE quotes** (380 English, 380 Russian) covering all 20 tea variants across every playable DST character plus GENERIC. Auto-generated by `tools/generate_character_quotes.py` from a 19-entry template table — one signature line per character (WX78 = "ANALYSIS: TEA + {FILLER}. ACCEPTABLE.", Wormwood = "{Filler} friend in tea! Hello!", Wes = "...", etc.) with the variant's filler interpolated. Output ships in `scripts/variant_quotes_en.lua` and `scripts/variant_quotes_ru.lua` as plain Lua data — hand-edit any line that needs bespoke flavour.
- **`load_variant_quotes()`** helper in `modmain.lua` — pcall-guarded `require("variant_quotes_en")` / `..._ru`, merges into `STRINGS_EN.DESCRIBE` / `STRINGS_RU.DESCRIBE` before `ApplyStrings` runs. If the generated files are deleted the per-variant GENERIC stubs from the previous registry loop remain as fallback.

### Fixed

- **`strict.lua` read trap on `_G.TTeaMod`** at the top of `modmain.lua`. The 1.3.0 fix `GLOBAL.rawset(GLOBAL, "TTeaMod", GLOBAL.TTeaMod or {})` bypassed `__newindex` but the `GLOBAL.TTeaMod` read on the right-hand side still tripped `__index` ("variable 'TTeaMod' is not declared"). Replaced with the unconditional `GLOBAL.rawset(GLOBAL, "TTeaMod", {})` — there is no prior definition to preserve at the top of mod load.
- **`pcall` not in mod-env whitelist** — `load_variant_quotes` originally called bare `pcall(require, ...)` and DST aborted modmain at the call site with *"attempt to call global 'pcall' (a nil value)"*. Klei's mod sandbox exposes `require` but not `pcall` / `xpcall` / `error`. Pinned `local pcall = GLOBAL.pcall` at the top of the block; `require` works as-is because DST routes mod-script lookups through the engine's package path automatically.

### Changed

- **`AddRecipe` → `AddRecipe2`** for `wx78module_ttea`. Modern config-table signature; Klei auto-routes the recipe into the MODS crafting filter when none specified. Eliminates the *"function AddRecipe in modmain is deprecated"* warning.
- **`CLAUDE.md` local-tool paths** corrected — DST install is on `D:\SteamLibrary\…`, not `C:\Program Files (x86)\…`, and the dedicated-server binary is `dontstarve_dedicated_server_nullrenderer_x64.exe` (the non-`_x64` variant was deprecated mid-2024). Added paths to Don't Starve Mod Tools (`autocompiler.exe`, `png.exe`, `scml.exe`) and the local Python (`D:\EternalQuest\Pypon\python.exe`).

## [1.3.0] — 2026-05-14

WX-78 circuit-slot integration. The Tea Circuit is no longer a passive inventory item — it's a real circuit module that installs into a WX-78 circuit slot, plays the Nutrabrick bake animation when brewing, and wears down like vanilla modules.

### Added

- **Proper circuit-slot integration** for `wx78module_ttea`. The prefab now carries an `upgrademodule` component (`CIRCUIT_BARS.ALPHA`, 1 slot), the same component vanilla circuits use, and registers a module definition with Klei's circuit registry through `require("wx78_moduledefs").AddNewModuleDefinition`. The registry assigns a `module_netid` that the client-side UI uses to draw the chip.
- **`wx_brew_ttea`** stategraph state added to WX-78 via `AddStategraphState("wx78", ...)`. Mirrors `SGWX78Common.wx_bake` — same `wx_bake` animation, same sound timeline (research-ding at frame 32, module tray sounds at 41 / 68, busy tag dropped at 70) — but at frame 46 it spawns `ttea` and inserts it into WX's inventory instead of dropping a `wx78_foodbrick` on the ground. Active task tag is `{ "busy", "doing" }`, animation runs to completion before returning to idle.
- **Scanning discovery** — `AddCreatureScanDataDefinition("grass_gekko", "ttea", 3)`. Scanning a grass gekko three times unlocks the module in WX's scan log.
- **`finiteuses`** on the module: `TUNING.WX78_MODULE_USES` total uses, `TUNING.WX78_MODULE_CONSUMPTION` per uninstall (or half with `wx78_circuitry_betterunplug`). Same lifetime as vanilla circuits.

### Changed

- **`wx78module_ttea.lua`** rewritten. The old passive-tick design (item-in-inventory periodic check) is replaced with the canonical `onactivatedfn` / `ondeactivatedfn` install-callback pair on the `upgrademodule` component. The periodic brew task lives on the module instance and is cancelled on deactivate. The brew tick now drives WX into `wx_brew_ttea` rather than spawning tea silently, so the animation and sound play every cycle.
- **`modinfo.lua → version`** bumped to `1.3.0`.

### Deferred to v1.4

- **Tea as random-seed weed in farms** — requires reaching into Klei's local `WEED_DEFS` table in `weed_defs.lua` and re-running the weed-plant factory. The integration is non-trivial because weed prefabs are constructed at game-startup before mods run; a runtime patch would need to splice the prefab list. Bird-feeding path remains the canonical way to obtain `ttea_seed` in 1.3.
- **Per-character DESCRIBE for the 20 tea variants** — 18 characters × 20 variants × 2 languages = 720 strings of bespoke flavour text. Each variant currently has a single generic line; the original `ttea` and `ttea_leaf` already have the full per-character roster.
- **Dedicated chip SCML** — the `wx78module_ttea` build currently reuses `anim/ttea_leaf.zip` and renders as a small leaf-shaped icon in WX's circuit UI. A purpose-built chip Spriter project would match vanilla chip aesthetics.

## [1.2.0] — 2026-05-14

Major content release. 20 new tea variants, tea cultivation, WX-78 integration, and a balance pass on the base tea.

### Added

- **20 tea variants** registered via `TEA_VARIANTS` in `modmain.lua`. Each is its own prefab (`ttea_meat`, `ttea_monster`, `ttea_fish`, `ttea_honey`, `ttea_carrot`, `ttea_berries`, `ttea_butter`, `ttea_dragonfruit`, `ttea_pumpkin`, `ttea_durian`, `ttea_eggplant`, `ttea_corn`, `ttea_mushroom`, `ttea_garlic`, `ttea_pomegranate`, `ttea_egg`, `ttea_cactus`, `ttea_kelp`, `ttea_mandrake`, `ttea_lichen`). Each has its own English + Russian name, its own placeholder inventory icon, and its own crock-pot recipe shaped as `1 ttea_leaf + 2 <filler> + 1 twigs` (priority `101`, above the basic ttea recipe so the variant always wins the matcher when its filler is present).
- **Single-file prefab registration** — all 20 variants are emitted from `scripts/prefabs/ttea_variants.lua` via the multi-return Prefab pattern. The factory consumes the `TEA_VARIANTS` registry passed through `GLOBAL.TTeaMod.TEA_VARIANTS`.
- **`ttea_seed`** — plantable inventory item (`scripts/prefabs/ttea_seed.lua`). Deployable via `DEPLOYMODE.PLANT`. Source: feed a cooked `ttea` to a bird (crow / robin / robin_winter / canary / puffin) — the hooked `eater.oneatfn` drops `TUNING.TTEA_SEED_FROM_BIRD_COUNT = 4` seeds beside the bird.
- **`ttea_plant`** — the tea bush (`scripts/prefabs/ttea_plant.lua`). Sprouts at 50% scale, grows for `TUNING.TTEA_PLANT_GROW_TIME = 180s`, becomes harvestable. Picking yields 2 to 3 `ttea_leaf` and removes the bush. Diggable with a shovel to recover the seed. Grows in any season — not tied to vanilla farm seasons.
- **`wx78module_ttea`** — WX-78-only Tea Circuit (`scripts/prefabs/wx78module_ttea.lua`). Crafted at the Science Machine from `4× ttea_leaf + 1× transistor`. While in WX-78's inventory, a periodic task runs every `TUNING.WX78MODULE_TTEA_TICK_TIME = 30s`: if WX has `TUNING.WX78MODULE_TTEA_LEAVES_NEEDED = 2` leaves, the task consumes 2 and inserts 1 basic `ttea`. Owner-guard (`owner.prefab == "wx78"`) skips the tick for any other holder. Bound to inventory put/drop/remove events.
  - **TODO** flagged in the prefab: hook into Klei's WX-78 circuit-slot system (`scripts/wx78_moduledefs.lua`) so the module rides on the proper circuit container and plays the Nutrabrick production animation from `SGwx78_common.lua` on each brew. Right now it works as a regular inventory item — character restriction is enforced at tick time, not at install time.
- **Russian localization** extended to the new prefabs (`TTEA_SEED`, `TTEA_PLANT`, `WX78MODULE_TTEA`, all 20 variants).
- **`tools/generate_placeholders.py`** — single-shot Pillow script that writes 22 placeholder 64x64 PNGs (20 variants + seed + module) into `images/inventoryimages/`. Each placeholder is a flat coloured square with a 1-2 letter label baked in. Replace with real artwork when ready and re-run `tools/build_assets.py`; the file paths stay the same.

### Changed

- **Basic `ttea` rebalanced** from `hp+25 / san+3 / hun+5` to `hp+8 / san+25 / hun+12` and temperature delta duration extended from 10s to 15s. The previous numbers were uncharacteristically health-heavy for a sanity-restoring drink — the new spread mirrors the niche the player expects from "tea" in DST.
- **Basic `ttea` recipe priority** dropped to `100`; variant recipes use `101` so they always win the matcher when a valid filler is in the pot. Adding `3 ice` or `3 twigs` to a lone leaf still produces the basic ttea; adding `2 filler + 1 twig` produces the matching variant.
- **`modinfo.lua` description** rewritten to list the 20 variants, the seed/plant loop, and the WX-78 circuit.
- **`modinfo.lua → version`** bumped to `1.2.0`.

### Pipeline summary

| Source | Trigger | Chance | Quantity |
|---|---|---|---|
| `spider` | death | 10% | 1 leaf |
| `grass_gekko` | death | 50% | 1 to 3 leaves |
| `tumbleweed` | pick (additive) | 33% | 2 to 3 leaves |
| `ttea_plant` | harvest | 100% | 2 to 3 leaves (one-shot, dies after pick) |
| `birdcage` (bird eats `ttea`) | feed | 100% | 4 `ttea_seed` |
| `wx78module_ttea` (in WX inventory) | tick every 30s | 100% if `>=2 leaves` | 1 basic `ttea`, consumes 2 leaves |

## [1.1.0] — 2026-05-14

Content + polish pass on top of 1.0.0.

### Added

- **Two new tea-leaf drop sources** (additive to the spider drop):
  - **Grass geckos** — 50% chance on death to drop **1 to 3** `ttea_leaf` (`TUNING.TTEA_LEAF_GEKKO_*`). Hooks `grass_gekko` via `AddPrefabPostInit` + `"death"` event listener.
  - **Tumbleweeds** — 33% chance on pick to drop **2 to 3** `ttea_leaf`, **in addition** to the tumbleweed's vanilla loot (`TUNING.TTEA_LEAF_TUMBLEWEED_*`). Wraps the existing `pickable.onpickedfn` so vanilla loot is preserved.
- **`ttea` now stacks to 20** like all standard cooked dishes. `TUNING.TEA_STACK = 20`, `stackable` component added to the prefab. (Vanilla DST cooked food does not stack; this is a deliberate override.)
- **Per-character flavour lines** for both `ttea_leaf` and `ttea`. Every playable DST character has their own quote: WILSON, WILLOW, WENDY, WOLFGANG, WX78, WICKERBOTTOM, WOODIE, WAXWELL, WATHGRITHR, WEBBER, WINONA, WORTOX, WORMWOOD, WURT, WALTER, WANDA, WES (mime: `"..."`), WARLY. Plus a `GENERIC` fallback for unknown characters.
- **Russian localization**. `modmain.lua` checks `GLOBAL.LanguageTranslator.defaultlang` at load time and applies a Russian string table (item names, recipe description, every character's DESCRIBE entry). English remains the default and the fallback.

### Changed

- **Mod description** rewritten in `modinfo.lua` to list all three drop sources and the stack-to-20 detail. Em-dashes (`—`) replaced with regular punctuation.
- **`modinfo.lua → version`** bumped to `1.1.0`.

### Tuning summary

| Source | Trigger | Chance | Quantity |
|---|---|---|---|
| `spider` | death | 10% | 1 |
| `grass_gekko` | death | 50% | 1 to 3 |
| `tumbleweed` | pick (additive) | 33% | 2 to 3 |

## [1.0.0] — 2026-05-13

Initial release. Adds one new item, one new crock-pot dish, two recipes.

### Added

- **`ttea_leaf`** — new inventory item, displayed as *Tea Leaf*.
  - Drops from regular spiders only (vanilla prefab `spider`) at **10%** chance per kill. Warriors, cave spiders, queens, spitters, and dangling depth dwellers do NOT drop it.
  - Stack size: **20**.
  - Perishes in **2 in-game days** into `spoiled_food`.
  - Raw eat values: sanity **+5**, hunger **+2**, health **+1**.
  - Internal tags: `ttea_leaf`, `veggie`.
- **`ttea`** — new crock-pot dish, displayed as *Tea*.
  - Stats: health **+25**, sanity **+3**, hunger **+5**.
  - Warms the player on consumption: `temperaturedelta = +40` for `temperatureduration = 10` seconds (same pattern as vanilla *Pierogi*).
  - Foodtype: `GOODIES`.
- **Two crock-pot recipes** for `ttea`, both registered at priority `100` (well above every vanilla recipe — currently topped by `unagi` at `30`):
  - `1× ttea_leaf + 3× ice` → `ttea`
  - `1× ttea_leaf + 3× twigs` → `ttea`
- **Warly compatibility** — both recipes registered on `cookpot` *and* `portablecookpot`.
- **`tester` subagent** (`.claude/agents/tester.md`, model `claude-opus-4-7`) — launches `dontstarve_dedicated_server_nullrenderer.exe` against a throwaway cluster with the mod enabled, parses `server_log.txt`, reports only Lua errors.
- **Beads tracking** — database `TTeaMod` in the shared `hyperion-dolt` container. Seed issues `TTeaMod-1`…`TTeaMod-9` cover the initial scaffold work and dependencies.

### Known limitations

- **Inventory images are PNG-only.** Real `.tex` / `.xml` atlases must be generated through TexTool — see README → *Asset Pipeline*. Until then, inventory icons render as missing-texture squares.
- **World models fall back to vanilla builds** — `petals` for `ttea_leaf`, `plate_food` for `ttea`. Replace once `anim/ttea_leaf.zip` and `anim/ttea.zip` are exported from Spriter.
- **No Workshop publish pipeline** — mod is local-only this release. The `product` branch exists for a future `steamcmd workshop_build_item` workflow.
- **English strings only** — `STRINGS.NAMES.TTEA_LEAF` and `STRINGS.NAMES.TTEA` are not localised.

[1.4.0]: https://github.com/TechTeaStudio/DstTeaMod/releases/tag/v1.4.0
[1.3.1]: https://github.com/TechTeaStudio/DstTeaMod/releases/tag/v1.3.1
[1.3.0]: https://github.com/TechTeaStudio/DstTeaMod/releases/tag/v1.3.0
[1.2.0]: https://github.com/TechTeaStudio/DstTeaMod/releases/tag/v1.2.0
[1.1.0]: https://github.com/TechTeaStudio/DstTeaMod/releases/tag/v1.1.0
[1.0.0]: https://github.com/TechTeaStudio/DstTeaMod/releases/tag/v1.0.0
