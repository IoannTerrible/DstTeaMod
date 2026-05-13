# Changelog

All notable changes to this mod are documented here.
Format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/) and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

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

[1.0.0]: https://github.com/TechTeaStudio/DstTeaMod/releases/tag/v1.0.0
