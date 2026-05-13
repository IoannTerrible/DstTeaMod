name = "TTeaMod"
description = [[Adds tea to Don't Starve Together.

Regular spiders drop tea leaves at 10%. Brew a cup of tea in the crock pot (1 leaf + 3 ice, or 1 leaf + 3 twigs) for a warming dish that restores 25 health, 3 sanity, and 5 hunger.

Compatible with Warly's portable crock pot.

v1.0.0 — initial release.]]

author = "TechTeaStudio"
version = "1.0.0"
forumthread = ""

api_version = 10

dst_compatible = true
dont_starve_compatible = false
reign_of_giants_compatible = false
shipwrecked_compatible = false

all_clients_require_mod = true
client_only_mod = false

-- Workshop preview icon. Replace icon.png with modicon.tex/modicon.xml once exported through TexTool.
-- Until then, leave the two lines below commented; Klei will use the default mod icon.
-- icon_atlas = "modicon.xml"
-- icon       = "modicon.tex"

server_filter_tags = { "food", "crockpot", "spider", "tea" }

configuration_options = {}
