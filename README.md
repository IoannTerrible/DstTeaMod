<p align="center">
  <img src="icon.png" alt="TTeaMod logo" width="160" />
</p>

<h1 align="center">TTeaMod</h1>

<p align="center">
  A <strong>Don't Starve Together</strong> mod that adds tea. Regular spiders drop tea leaves; brew a warm cup of tea in the crock pot for a sanity nibble and a temperature bump.
</p>

<p align="center">
  <img alt="DST" src="https://img.shields.io/badge/Don't%20Starve%20Together-API%2010-2F4858?logo=steam&logoColor=white" />
  <img alt="version" src="https://img.shields.io/badge/version-1.0.0-blue" />
  <a href="LICENSE"><img alt="License" src="https://img.shields.io/badge/license-MIT-blue.svg" /></a>
  <img alt="status" src="https://img.shields.io/badge/status-local%20only-orange" />
</p>

## Overview

TTeaMod is a small content mod for Don't Starve Together. It plugs into Klei's mod API (`api_version = 10`) and adds two prefabs plus two crock-pot recipes. Nothing is replaced; nothing is balance-rebalanced. If you don't fight a spider, you never see the mod.

The intent is to give spider farming a quiet secondary reward — a stack of tea leaves over a few in-game days — and to give the crock pot a no-frills warming dish that doesn't need meat. Tea is a cousin of *Pierogi*: warms you, restores a bit of health, gives you a sip of sanity.

## What it adds

| Prefab | Display | Source | Stack | Perish | Eaten raw / cooked |
|---|---|---|---|---|---|
| `ttea_leaf` | Tea Leaf | 10% drop from regular `spider` (warriors, cave, queens, spitters, dangling all excluded) | 20 | 2 in-game days &rarr; `spoiled_food` | san **+5**, hun **+2**, hp **+1** |
| `ttea` | Tea | Crock pot only | 1 (vanilla DST cooked-food rule) | 6 in-game days &rarr; `spoiled_food` | hp **+25**, san **+3**, hun **+5**, temperature **+40 °** for **10 s** |

## Recipes

Two paths produce the same `ttea`. Both register on `cookpot` and on `portablecookpot` (Warly compat) at priority `100`, which is well above the vanilla maximum (`unagi @ 30`), so neither path is ever shadowed.

```
1× ttea_leaf  +  3× ice    →  ttea
1× ttea_leaf  +  3× twigs  →  ttea
```

The tea leaf is the dominant ingredient — it must be present and exactly `1` for either path to match.

## Install

### Local development (this repo)

1. Clone:
   ```powershell
   git clone https://github.com/TechTeaStudio/DstTeaMod.git
   cd DstTeaMod
   ```
2. Symlink the repo into the DST mods folder so every save in the repo is picked up by the next game restart:
   ```powershell
   New-Item -ItemType SymbolicLink `
     -Path  "C:\Program Files (x86)\Steam\steamapps\common\Don't Starve Together\mods\TTeaMod" `
     -Target "$PWD"
   ```
3. Launch DST &rarr; *Mods* &rarr; *Server Mods* &rarr; enable **TTeaMod**.

### Workshop

Not yet — this is a local-only release. Once the Steam Workshop publish pipeline lands, this section will document the subscription URL.

## Quick start (in-game)

Once the mod is enabled, drop into a *Host Game* world and open the console with `~`:

```lua
c_spawn("ttea_leaf", 10)              -- spawn 10 leaves
c_spawn("ttea")                       -- spawn a finished cup of tea
c_spawn("spider", 20); c_killallplayers()   -- ...or kill 20 spiders to verify the 10% drop
```

To brew tea in survival, drop `1× ttea_leaf + 3× ice` (or `+ 3× twigs`) into any crock pot and light the fire — it cooks in 0.5 of the standard cook time.

## Asset pipeline

`.tex` + `.xml` atlases cannot be authored by a text editor &mdash; DST's GUI rejects raw PNG. The repo source-of-truth is two high-resolution PNGs at the root:

| Source | Used for |
|---|---|
| `icon.png` | Mod tile (`modicon.tex`) and the `ttea` inventory icon |
| `tealeaf.png` | The `ttea_leaf` inventory icon |

### Recommended path: Klei Mod Tools (Steam App 245850)

Install **Don't Starve Mod Tools** via Steam. Then one command rebuilds every asset:

```bash
python tools/build_assets.py
```

It resizes the source PNGs to the dimensions Klei's autocompiler expects (64&times;64 for inventory, 256&times;256 for modicon), invokes `mod_tools/autocompiler.exe`, and moves the `modicon` outputs back to the repo root. The result is DXT5-compressed `.tex` with a full mip pyramid (~5&ndash;90 KiB per atlas).

### Fallback path: pure Python (no Mod Tools needed)

```bash
python tools/png_to_tex.py icon.png    --name modicon   --out .                       --size 256
python tools/png_to_tex.py icon.png    --name ttea      --out images/inventoryimages  --size 64
python tools/png_to_tex.py tealeaf.png --name ttea_leaf --out images/inventoryimages  --size 64
```

Only depends on Pillow (`pip install Pillow`). Emits uncompressed BGRA KTEX (pixelformat 4) &mdash; functionally identical but ~6&times; larger than the autocompiler output. Use this if you're working from a machine without the Mod Tools install.

### Reloading in DST

The game caches `.tex` files at mod load time. After rebuilding assets, **disable + re-enable** TTeaMod in *Mods &rarr; Server Mods*, or restart the game outright (required for the `modicon.tex` change to show on the mod tile, since it loads before the *Mods* menu).

### World models

When the leaf or cup is on the ground (not in inventory), they still fall back to vanilla builds (`petals` for `ttea_leaf`, `plate_food` for `ttea`) until `anim/ttea_leaf.zip` and `anim/ttea.zip` are exported from Spriter. That's purely cosmetic &mdash; gameplay works either way.

## Configuration

TTeaMod exposes seven tunable knobs via the in-game *Mods &rarr; Server Mods &rarr; Configure Mod* menu. Defaults match the values in this README; tweak them per world without editing source.

| Option | Choices | Default | What it controls |
|---|---|---|---|
| **Spider leaf drop** | Off, Rare 5%, **10%**, Common 20%, Very 30% | 10% | Chance for a regular spider to drop a tea leaf on death. |
| **Grass gekko leaf drop** | Off, 25%, **50%**, 75%, Always | 50% | Chance for a grass gekko to drop 1 to 3 tea leaves on death. |
| **Tumbleweed bonus drop** | Off, 15%, **33%**, 50% | 33% | Chance for a picked tumbleweed to drop 2 to 3 bonus tea leaves on top of vanilla loot. |
| **Tea stack size** | 1 (vanilla), 10, **20**, 40 | 20 | How many cups of tea fit in one inventory slot. `1` restores vanilla DST cooked-food behaviour. |
| **WX-78 Tea Circuit** | **Yes**, No | Yes | Master toggle for the WX-78-only Tea Circuit module, its Science Machine recipe, and the brewing stategraph state. When disabled, the chip is unobtainable in normal play. |
| **WX brew interval** | Fast 15s, **30s**, Slow 60s, Very Slow 120s | 30s | How often an installed Tea Circuit attempts to brew a cup. |
| **Tea perish time** | 3 days, **6 days**, 10 days, Never | 6 days | How long a finished cup of tea lasts before it spoils into `spoiled_food`. |

Changes apply at world load. To re-tune mid-world, save and quit, adjust the option, then resume.

## Project layout

```
DstTeaMod/
├── modinfo.lua                       <- Workshop metadata, version, compatibility flags
├── modmain.lua                       <- TUNING, recipes, AddPrefabPostInit on spider
├── icon.png                          <- 256x256 Workshop preview (PNG placeholder)
├── scripts/
│   └── prefabs/
│       ├── ttea_leaf.lua             <- Tea-leaf inventory item
│       └── ttea.lua                  <- Crock-pot cup of tea
├── images/
│   └── inventoryimages/              <- (PNG placeholders — convert to .tex/.xml via TexTool)
├── anim/                             <- (empty — drop Spriter exports here as .zip)
├── .claude/
│   └── agents/
│       └── tester.md                 <- Opus 4.7 subagent: headless DST mod-load check
├── CLAUDE.md
├── CHANGELOG.md
├── README.md
└── LICENSE
```

## Build &amp; test

There is no compile step — Lua is interpreted by the game. The only meaningful test is **does the mod load without Lua errors**, which the `tester` subagent automates:

```powershell
# Invoke the subagent from a Claude Code session in this repo
/agents tester
```

It launches `dontstarve_dedicated_server_nullrenderer.exe` against a throwaway `TTeaModTest` cluster with the mod enabled, lets Klei's loader prime for ~20 s, then greps `server_log.txt` for Lua errors (`LUA ERROR`, `attempt to`, `bad argument`, `nil value`, traceback). It reports only failures.

Manual equivalent:

```powershell
& "C:\Program Files (x86)\Steam\steamapps\common\Don't Starve Together\bin64\dontstarve_dedicated_server_nullrenderer.exe" `
  -console -cluster TTeaModTest -shard Master
```

then watch the console / `~/Documents/Klei/DoNotStarveTogether/TTeaModTest/Master/server_log.txt`.

## Versioning &amp; release

Version lives in `modinfo.lua` as `version = "X.Y.Z"`. Bump rules (Semantic Versioning):

- Tuning tweak or bug fix &rarr; `Z + 1`
- New item, new recipe, or other additive content &rarr; `Y + 1`, reset `Z = 0`
- Anything that breaks an existing save (renamed prefab, removed item) &rarr; `X + 1`, reset `Y = Z = 0`

Commit format follows the global TTS convention: `vX.Y.Z <short description>`. The release/publish branch is `product`. CI/CD for the Steam Workshop publish step is unimplemented this release.

See [CHANGELOG.md](CHANGELOG.md) for the full history.

## License

Licensed under the [MIT License](LICENSE). Copyright &copy; Tech Tea Studio.

<p align="center">
  Built by <a href="https://techteastudio.cc">Tech Tea Studio</a>.
</p>
