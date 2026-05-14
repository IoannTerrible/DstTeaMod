name = "TTeaMod"
description = [[Adds tea to Don't Starve Together.

Tea leaves drop from:
  Regular spiders at 10%
  Grass geckos at 50% (1 to 3 leaves)
  Tumbleweeds at 33% (2 to 3 leaves, alongside their usual loot)

Basic tea: 1 leaf + 3 ice, or 1 leaf + 3 twigs. Warming, sanity-focused (hp+8, san+25, hun+12, +40 deg for 15s). Stacks up to 20.

20 tea variants, each brewed as (1 leaf + 2 filler + 1 twigs). Fillers cover the full DST diet: meat, monster meat, fish, honey, carrot, berries, butter, dragonfruit, pumpkin, durian, eggplant, corn, mushroom, garlic, pomegranate, egg, cactus, kelp, mandrake, lichen.

Plant a tea bush: feed cooked basic tea to a bird in a cage and you get 4 tea seeds. Plant them and a tea bush grows in 3 minutes, then drops 2 to 3 leaves. Grows in any season.

WX-78: craft the Tea Circuit (4 leaves + 1 transistor at the Science Machine) or unlock it by scanning grass geckos 3 times. Install in a circuit slot; every 30 seconds WX consumes 2 leaves and plays the Nutrabrick bake animation to brew a fresh cup of tea straight into inventory.

Compatible with Warly's portable crock pot. English and Russian. Per-character flavour lines for the leaf and the basic tea.

v1.5.0]]

author = "TechTeaStudio"
version = "1.5.0"
forumthread = ""

api_version = 10

dst_compatible = true
dont_starve_compatible = false
reign_of_giants_compatible = false
shipwrecked_compatible = false

all_clients_require_mod = true
client_only_mod = false

-- Workshop preview icon. modicon.tex/xml are generated from icon.png by tools/png_to_tex.py.
icon_atlas = "modicon.xml"
icon       = "modicon.tex"

server_filter_tags = { "food", "crockpot", "spider", "tea" }

-- ============================================================================
-- User-tunable mod options (Mods menu -> Configure)
--
-- Each option is read at modmain load time via GLOBAL.GetModConfigData(name)
-- and used in place of the previously hard-coded TUNING constants. Defaults
-- below match the v1.4.0 hard-coded values exactly.
-- ============================================================================
configuration_options = {
    {
        name    = "leaf_drop_spider",
        label   = "Spider leaf drop",
        hover   = "Chance for a regular spider to drop a tea leaf on death.",
        options = {
            { description = "Off",         data = 0.0  },
            { description = "Rare (5%)",   data = 0.05 },
            { description = "Default 10%", data = 0.10 },
            { description = "Common 20%",  data = 0.20 },
            { description = "Very 30%",    data = 0.30 },
        },
        default = 0.10,
    },
    {
        name    = "leaf_drop_gekko",
        label   = "Grass gekko leaf drop",
        hover   = "Chance for a grass gekko to drop tea leaves on death.",
        options = {
            { description = "Off",         data = 0.0  },
            { description = "25%",         data = 0.25 },
            { description = "Default 50%", data = 0.50 },
            { description = "75%",         data = 0.75 },
            { description = "Always",      data = 1.0  },
        },
        default = 0.50,
    },
    {
        name    = "leaf_drop_tumbleweed",
        label   = "Tumbleweed bonus drop",
        hover   = "Chance for a picked tumbleweed to drop bonus tea leaves on top of its usual loot.",
        options = {
            { description = "Off",         data = 0.0  },
            { description = "15%",         data = 0.15 },
            { description = "Default 33%", data = 0.33 },
            { description = "50%",         data = 0.50 },
        },
        default = 0.33,
    },
    {
        name    = "tea_stack_size",
        label   = "Tea stack size",
        hover   = "How many cups of tea fit in one inventory slot. 1 = vanilla cooked-food behaviour.",
        options = {
            { description = "1 (vanilla)", data = 1  },
            { description = "10",          data = 10 },
            { description = "Default 20",  data = 20 },
            { description = "40",          data = 40 },
        },
        default = 20,
    },
    {
        name    = "wx78_module_enabled",
        label   = "WX-78 Tea Circuit",
        hover   = "Enable the WX-78-only Tea Circuit module, its recipe, and the brew stategraph state.",
        options = {
            { description = "Yes", data = true  },
            { description = "No",  data = false },
        },
        default = true,
    },
    {
        name    = "wx78_brew_interval",
        label   = "WX brew interval",
        hover   = "How often the WX-78 Tea Circuit attempts to brew a cup while installed.",
        options = {
            { description = "Fast (15s)",     data = 15  },
            { description = "Default (30s)",  data = 30  },
            { description = "Slow (60s)",     data = 60  },
            { description = "Very Slow (120s)", data = 120 },
        },
        default = 30,
    },
    {
        name    = "tea_perish_days",
        label   = "Tea perish time",
        hover   = "How many in-game days a finished cup of tea lasts before spoiling.",
        options = {
            { description = "3 days",       data = 3   },
            { description = "Default 6 days", data = 6 },
            { description = "10 days",      data = 10  },
            { description = "Never",        data = -1  },
        },
        default = 6,
    },
}
