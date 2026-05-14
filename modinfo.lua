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

v1.4.0]]

author = "TechTeaStudio"
version = "1.4.0"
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

configuration_options = {}
