"""
Generate per-character DESCRIBE quotes for every tea variant in both languages.

Output:
    scripts/variant_quotes_en.lua    (English, N variants * 19 keys lines)
    scripts/variant_quotes_ru.lua    (Russian, same shape)

Each file returns a table keyed by prefab name, each entry a sub-table keyed by
character name (matching STRINGS.CHARACTERS.<NAME>.DESCRIBE.* layout). modmain
loads both with `require` and merges them into STRINGS_EN / STRINGS_RU before
ApplyStrings runs.

The voices are template-based — one signature line per character with a
{filler} placeholder substituted per variant. That keeps each character
recognisable (WX is robotic across every brew, Wormwood greets every plant,
Wortox hees-hees with every cup) without hundreds of hand-written sentences.
Replace any line you want bespoke later — the file format is plain Lua, no
codegen runtime dependency.

Variant list mirrors TEA_VARIANTS in modmain.lua: 20 surface + 5 cave-exclusive.
"""

from __future__ import annotations

import os
import sys

REPO = os.path.abspath(os.path.join(os.path.dirname(__file__), ".."))
OUT_EN = os.path.join(REPO, "scripts", "variant_quotes_en.lua")
OUT_RU = os.path.join(REPO, "scripts", "variant_quotes_ru.lua")

# (prefab,             filler_id,      filler_en,        filler_ru)
VARIANTS = [
    ("ttea_meat",         "meat",         "meat",           "мясо"),
    ("ttea_monster",      "monstermeat",  "monster meat",   "мясо монстра"),
    ("ttea_fish",         "fish",         "fish",           "рыба"),
    ("ttea_honey",        "honey",        "honey",          "мёд"),
    ("ttea_carrot",       "carrot",       "carrot",         "морковка"),
    ("ttea_berries",      "berries",      "berries",        "ягоды"),
    ("ttea_butter",       "butter",       "butter",         "масло"),
    ("ttea_dragonfruit",  "dragonfruit",  "dragonfruit",    "драконий фрукт"),
    ("ttea_pumpkin",      "pumpkin",      "pumpkin",        "тыква"),
    ("ttea_durian",       "durian",       "durian",         "дуриан"),
    ("ttea_eggplant",     "eggplant",     "eggplant",       "баклажан"),
    ("ttea_corn",         "corn",         "corn",           "кукуруза"),
    ("ttea_mushroom",     "red_cap",      "red mushroom",   "красный гриб"),
    ("ttea_garlic",       "garlic",       "garlic",         "чеснок"),
    ("ttea_pomegranate",  "pomegranate",  "pomegranate",    "гранат"),
    ("ttea_egg",          "egg",          "egg",            "яйцо"),
    ("ttea_cactus",       "cactus_meat",  "cactus flesh",   "кактусовое мясо"),
    ("ttea_kelp",         "kelp",         "kelp",           "ламинария"),
    ("ttea_mandrake",     "mandrake",     "mandrake",       "мандрагора"),
    ("ttea_lichen",       "lichen",       "lichen",         "лишайник"),

    # Cave-exclusive variants (added in [Unreleased])
    ("ttea_glowberry",     "glowberry",    "glowberry",      "светоягода"),
    ("ttea_slurper",       "slurper",      "slurper meat",   "мясо слизня"),
    ("ttea_mushtree",      "spore_medium", "mushroom spore", "грибная спора"),
    ("ttea_bluemushroom",  "blue_cap",     "blue mushroom",  "синий гриб"),
    ("ttea_greenmushroom", "green_cap",    "green mushroom", "зелёный гриб"),
]

# Character voice templates. Substitutions:
#   {filler}        — lowercase filler name in active language
#   {Filler_cap}    — first-letter capitalised
#   {FILLER_UPPER}  — all caps (WX78 voice)
TEMPLATES_EN = {
    "GENERIC":      "Tea brewed with {filler}.",
    "WILSON":       "Camellia sinensis blended with {filler}. Fascinating chemistry.",
    "WILLOW":       "{Filler_cap} tea. Could be hotter.",
    "WENDY":        "Even {filler} cannot lift this gloom.",
    "WOLFGANG":     "Wolfgang drink {filler} tea! Wolfgang strong!",
    "WX78":         "ANALYSIS: TEA + {FILLER_UPPER}. ACCEPTABLE.",
    "WICKERBOTTOM": "A traditional pairing: Camellia and {filler}.",
    "WOODIE":       "Lucy says {filler}-tea is alright. Who am I to argue?",
    "WAXWELL":      "How droll. {Filler_cap}-tea.",
    "WATHGRITHR":   "A tea of {filler}, brewed for shieldmaidens!",
    "WEBBER":       "We made tea with {filler}! Spider-friends would like it!",
    "WINONA":       "Tea with {filler}. Simple, honest, gets the job done.",
    "WORTOX":       "Hee hee! {Filler_cap} tea! What a treat!",
    "WORMWOOD":     "{Filler_cap} friend in tea! Hello!",
    "WURT":         "Florp! Tea with {filler}!",
    "WALTER":       "Survival tip: tea with {filler} keeps morale up!",
    "WANDA":        "No time. Sip {filler}-tea. Move on.",
    "WES":          "...",
    "WARLY":        "Ah, {filler}-tea. A pairing worthy of consideration.",
}

# Russian templates are written for filler in the NOMINATIVE case, since the
# TEA_VARIANTS table stores fillers in their base dictionary form (мясо, рыба,
# мёд...). Avoiding constructions that need instrumental/genitive keeps the
# output grammatically valid across all 20 fillers without per-filler tables
# of declensions. The trade-off: slightly stilted phrasing in places.
TEMPLATES_RU = {
    "GENERIC":      "Чай. {Filler_cap} в составе.",
    "WILSON":       "Camellia sinensis и {filler}. Любопытная химия.",
    "WILLOW":       "Чашка. {Filler_cap}. Огня не хватает.",
    "WENDY":        "{Filler_cap}, чай, тлен...",
    "WOLFGANG":     "Вольфганг пить! {Filler_cap}! Чай! Сильнее!",
    "WX78":         "АНАЛИЗ: ЧАЙ + {FILLER_UPPER}. ПРИЕМЛЕМО.",
    "WICKERBOTTOM": "Камелия и {filler}. Классическое сочетание.",
    "WOODIE":       "Чай с примесью. {Filler_cap}. Люси одобряет.",
    "WAXWELL":      "Как мило. {Filler_cap} в чайнике.",
    "WATHGRITHR":   "Чай для воительниц! И {filler} в придачу!",
    "WEBBER":       "Чай! {Filler_cap}! Паучкам понравится!",
    "WINONA":       "Чай. Внутри — {filler}. Работает.",
    "WORTOX":       "Хи-хи! {Filler_cap}-чай! Лакомство!",
    "WORMWOOD":     "{Filler_cap} — друг! Привет, друг!",
    "WURT":         "Флорп! Чай и {filler}!",
    "WALTER":       "Совет: {filler}-чай — для бодрости!",
    "WANDA":        "Чай. {Filler_cap}. Быстрее, время идёт.",
    "WES":          "...",
    "WARLY":        "{Filler_cap}-чай. Достойное сочетание.",
}

CHARACTER_ORDER = [
    "GENERIC", "WILSON", "WILLOW", "WENDY", "WOLFGANG", "WX78",
    "WICKERBOTTOM", "WOODIE", "WAXWELL", "WATHGRITHR", "WEBBER",
    "WINONA", "WORTOX", "WORMWOOD", "WURT", "WALTER", "WANDA",
    "WES", "WARLY",
]


def fill_template(template: str, filler: str) -> str:
    cap = filler[:1].upper() + filler[1:]
    return (
        template
        .replace("{Filler_cap}",   cap)
        .replace("{FILLER_UPPER}", filler.upper())
        .replace("{filler}",       filler)
    )


def lua_escape(s: str) -> str:
    return s.replace("\\", "\\\\").replace('"', '\\"')


def render(templates: dict[str, str], lang_idx: int, lang_name: str) -> str:
    out = [
        f"-- AUTOGENERATED by tools/generate_character_quotes.py (lang: {lang_name}).",
        f"-- {len(VARIANTS)} variants * {len(CHARACTER_ORDER)} characters = {len(VARIANTS) * len(CHARACTER_ORDER)} strings.",
        f"-- Hand-edit any line that needs unique flavour; the file is plain Lua data.",
        "",
        "return {",
    ]
    for variant in VARIANTS:
        prefab    = variant[0]
        filler    = variant[lang_idx]
        out.append(f"    {prefab} = {{")
        for char in CHARACTER_ORDER:
            template = templates[char]
            line = fill_template(template, filler)
            out.append(f'        {char:<13} = "{lua_escape(line)}",')
        out.append("    },")
    out.append("}")
    return "\n".join(out) + "\n"


def main() -> int:
    os.makedirs(os.path.dirname(OUT_EN), exist_ok=True)

    with open(OUT_EN, "w", encoding="utf-8", newline="\n") as f:
        f.write(render(TEMPLATES_EN, 2, "English"))
    with open(OUT_RU, "w", encoding="utf-8", newline="\n") as f:
        f.write(render(TEMPLATES_RU, 3, "Russian"))

    total = len(VARIANTS) * len(CHARACTER_ORDER) * 2
    print(f"wrote {OUT_EN}")
    print(f"wrote {OUT_RU}")
    print(f"  total quotes: {total} ({len(VARIANTS)} variants * {len(CHARACTER_ORDER)} chars * 2 langs)")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
