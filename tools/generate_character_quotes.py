"""
Generate per-character DESCRIBE quotes for every tea variant in every supported
language.

Output:
    scripts/variant_quotes_en.lua     (English)
    scripts/variant_quotes_ru.lua     (Russian)
    scripts/variant_quotes_zh.lua     (Simplified Chinese)
    scripts/variant_quotes_es.lua     (Spanish)
    scripts/variant_quotes_pt_br.lua  (Brazilian Portuguese)
    scripts/variant_quotes_ko.lua     (Korean)

Each file returns a table keyed by prefab name, each entry a sub-table keyed by
character name (matching STRINGS.CHARACTERS.<NAME>.DESCRIBE.* layout). modmain
loads each one with `require` and merges them into STRINGS_<XX> before
ApplyStrings runs.

The voices are template-based — one signature line per character with a
{filler} placeholder substituted per variant. That keeps each character
recognisable (WX is robotic across every brew, Wormwood greets every plant,
Wortox hees-hees with every cup) without hundreds of hand-written sentences.
Replace any line you want bespoke later — the file format is plain Lua, no
codegen runtime dependency.

Variant list mirrors TEA_VARIANTS in modmain.lua: 20 surface + 5 cave-exclusive.

Locale grammar notes:
    RU - filler stored in nominative; templates avoid declension-prone slots.
    KO - filler stored in dictionary form; postpositions are picked to be
         compatible regardless of final-syllable jongseong (e.g. "와/과" is
         avoided where possible; constructions like "X 차." dodge the issue).
    ES, PT-BR - filler nouns vary in gender; templates pick gender-neutral
         constructions like "Té de X" / "Chá de X" so we don't need separate
         masculine/feminine columns.
    ZH - no inflection, but no spaces between words; templates render naturally
         with the noun snapped right against surrounding characters.
"""

from __future__ import annotations

import os
import sys

REPO        = os.path.abspath(os.path.join(os.path.dirname(__file__), ".."))
OUT_EN      = os.path.join(REPO, "scripts", "variant_quotes_en.lua")
OUT_RU      = os.path.join(REPO, "scripts", "variant_quotes_ru.lua")
OUT_ZH      = os.path.join(REPO, "scripts", "variant_quotes_zh.lua")
OUT_ES      = os.path.join(REPO, "scripts", "variant_quotes_es.lua")
OUT_PT_BR   = os.path.join(REPO, "scripts", "variant_quotes_pt_br.lua")
OUT_KO      = os.path.join(REPO, "scripts", "variant_quotes_ko.lua")

# Column index map (used by render() to pull the right filler per language).
IDX_PREFAB     = 0
IDX_FILLER_ID  = 1
IDX_FILLER_EN  = 2
IDX_FILLER_RU  = 3
IDX_FILLER_ZH  = 4
IDX_FILLER_ES  = 5
IDX_FILLER_PT  = 6
IDX_FILLER_KO  = 7

# (prefab, filler_id, en, ru, zh, es, pt_br, ko)
VARIANTS = [
    ("ttea_meat",         "meat",         "meat",          "мясо",            "肉",       "carne",          "carne",         "고기"),
    ("ttea_monster",      "monstermeat",  "monster meat",  "мясо монстра",    "怪物肉",   "carne monstruosa","carne monstruosa","괴물 고기"),
    ("ttea_fish",         "fish",         "fish",          "рыба",            "鱼",       "pescado",        "peixe",         "생선"),
    ("ttea_honey",        "honey",        "honey",         "мёд",             "蜂蜜",     "miel",           "mel",           "꿀"),
    ("ttea_carrot",       "carrot",       "carrot",        "морковка",        "胡萝卜",   "zanahoria",      "cenoura",       "당근"),
    ("ttea_berries",      "berries",      "berries",       "ягоды",           "浆果",     "bayas",          "frutas vermelhas","베리"),
    ("ttea_butter",       "butter",       "butter",        "масло",           "黄油",     "mantequilla",    "manteiga",      "버터"),
    ("ttea_dragonfruit",  "dragonfruit",  "dragonfruit",   "драконий фрукт",  "火龙果",   "pitaya",         "pitaia",        "용과"),
    ("ttea_pumpkin",      "pumpkin",      "pumpkin",       "тыква",           "南瓜",     "calabaza",       "abóbora",       "호박"),
    ("ttea_durian",       "durian",       "durian",        "дуриан",          "榴莲",     "durián",         "durião",        "두리안"),
    ("ttea_eggplant",     "eggplant",     "eggplant",      "баклажан",        "茄子",     "berenjena",      "berinjela",     "가지"),
    ("ttea_corn",         "corn",         "corn",          "кукуруза",        "玉米",     "maíz",           "milho",         "옥수수"),
    ("ttea_mushroom",     "red_cap",      "red mushroom",  "красный гриб",    "红蘑菇",   "champiñón rojo", "cogumelo vermelho","빨간 버섯"),
    ("ttea_garlic",       "garlic",       "garlic",        "чеснок",          "大蒜",     "ajo",            "alho",          "마늘"),
    ("ttea_pomegranate",  "pomegranate",  "pomegranate",   "гранат",          "石榴",     "granada",        "romã",          "석류"),
    ("ttea_egg",          "egg",          "egg",           "яйцо",            "鸡蛋",     "huevo",          "ovo",           "달걀"),
    ("ttea_cactus",       "cactus_meat",  "cactus flesh",  "кактусовое мясо", "仙人掌肉", "carne de cactus","polpa de cacto","선인장 살"),
    ("ttea_kelp",         "kelp",         "kelp",          "ламинария",       "海带",     "alga marina",    "alga marinha",  "켈프"),
    ("ttea_mandrake",     "mandrake",     "mandrake",      "мандрагора",      "曼德拉草", "mandrágora",     "mandrágora",    "맨드레이크"),
    ("ttea_lichen",       "lichen",       "lichen",        "лишайник",        "地衣",     "liquen",         "líquen",        "이끼"),

    # Cave-exclusive variants (added in [Unreleased])
    ("ttea_glowberry",     "glowberry",    "glowberry",      "светоягода",     "发光浆果", "baya luminosa",  "baga luminosa",  "발광 베리"),
    ("ttea_slurper",       "slurper",      "slurper meat",   "мясо слизня",    "吮舐怪肉", "carne de slurper","carne de slurper","슬러퍼 고기"),
    ("ttea_mushtree",      "spore_medium", "mushroom spore", "грибная спора",  "蘑菇孢子", "espora de hongo","esporo de cogumelo","버섯 포자"),
    ("ttea_bluemushroom",  "blue_cap",     "blue mushroom",  "синий гриб",     "蓝蘑菇",   "champiñón azul", "cogumelo azul",  "파란 버섯"),
    ("ttea_greenmushroom", "green_cap",    "green mushroom", "зелёный гриб",   "绿蘑菇",   "champiñón verde","cogumelo verde", "초록 버섯"),
]

# Character voice templates. Substitutions:
#   {filler}        - filler name in active language (lowercase form for languages
#                     that distinguish; Chinese/Korean ignore case)
#   {Filler_cap}    - first-letter capitalised (no-op for CJK / Cyrillic if the
#                     first char is already uppercase)
#   {FILLER_UPPER}  - all caps (WX78 voice). For CJK/Korean upper() is a no-op,
#                     so WX still reads as the surrounding-text style; the WX
#                     templates compensate by leaning on bracketed labels
#                     ("分析:", "분석:", "ANÁLISIS:") to convey machine voice.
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

# Simplified Chinese. No spaces between tokens; the noun glues right to 茶.
# WX78 capitalisation is conveyed via the "分析:" label since upper() on Han
# characters is a no-op.
TEMPLATES_ZH = {
    "GENERIC":      "用{filler}泡的茶。",
    "WILSON":       "山茶与{filler}的组合。化学反应很有趣。",
    "WILLOW":       "{filler}茶。火候还差点。",
    "WENDY":        "连{filler}也驱散不了这片阴郁。",
    "WOLFGANG":     "沃尔夫冈喝{filler}茶!沃尔夫冈强壮!",
    "WX78":         "分析: 茶 + {FILLER_UPPER}。可以接受。",
    "WICKERBOTTOM": "传统搭配:山茶与{filler}。",
    "WOODIE":       "露西说{filler}茶不错。我有什么好反驳的呢?",
    "WAXWELL":      "真是滑稽。{filler}茶。",
    "WATHGRITHR":   "{filler}之茶,为持盾少女而酿!",
    "WEBBER":       "我们用{filler}泡茶啦!蜘蛛朋友们会喜欢的!",
    "WINONA":       "{filler}茶。简单、实在、管用。",
    "WORTOX":       "嘻嘻!{filler}茶!真是享受!",
    "WORMWOOD":     "{filler}朋友在茶里!你好!",
    "WURT":         "Florp!{filler}茶!",
    "WALTER":       "生存小贴士:{filler}茶能提升士气!",
    "WANDA":        "没时间了。喝口{filler}茶。继续走。",
    "WES":          "...",
    "WARLY":        "啊,{filler}茶。值得细细品味的搭配。",
}

# Spanish. Gender-neutral phrasings via "Té de X" so we don't need per-filler
# masculine/feminine tracking. Capitalised filler at sentence start works
# because Spanish nouns capitalise normally there.
TEMPLATES_ES = {
    "GENERIC":      "Té preparado con {filler}.",
    "WILSON":       "Camellia sinensis mezclada con {filler}. Química fascinante.",
    "WILLOW":       "Té de {filler}. Podría estar más caliente.",
    "WENDY":        "Ni un té de {filler} disipa esta tristeza.",
    "WOLFGANG":     "¡Wolfgang beber té de {filler}! ¡Wolfgang fuerte!",
    "WX78":         "ANÁLISIS: TÉ + {FILLER_UPPER}. ACEPTABLE.",
    "WICKERBOTTOM": "Una combinación tradicional: Camellia y {filler}.",
    "WOODIE":       "Lucy dice que el té de {filler} está bien. ¿Quién soy yo para discutirlo?",
    "WAXWELL":      "Qué pintoresco. Té de {filler}.",
    "WATHGRITHR":   "¡Un té de {filler}, preparado para escuderas!",
    "WEBBER":       "¡Hicimos té con {filler}! ¡A las arañas les encantará!",
    "WINONA":       "Té con {filler}. Sencillo, honesto, eficaz.",
    "WORTOX":       "¡Ji ji! ¡Té de {filler}! ¡Qué delicia!",
    "WORMWOOD":     "¡{Filler_cap} en el té! ¡Hola, amigo!",
    "WURT":         "¡Florp! ¡Té con {filler}!",
    "WALTER":       "Consejo de supervivencia: ¡el té de {filler} sube la moral!",
    "WANDA":        "Sin tiempo. Sorbo de té de {filler}. Sigamos.",
    "WES":          "...",
    "WARLY":        "Ah, té de {filler}. Una combinación a considerar.",
}

# Brazilian Portuguese. Same gender-neutral strategy as Spanish using
# "Chá de X". Wortox keeps "ji ji" for sound consistency across Romance langs.
TEMPLATES_PT_BR = {
    "GENERIC":      "Chá feito com {filler}.",
    "WILSON":       "Camellia sinensis misturada com {filler}. Química fascinante.",
    "WILLOW":       "Chá de {filler}. Podia estar mais quente.",
    "WENDY":        "Nem mesmo {filler} dissipa essa melancolia.",
    "WOLFGANG":     "Wolfgang beber chá de {filler}! Wolfgang forte!",
    "WX78":         "ANÁLISE: CHÁ + {FILLER_UPPER}. ACEITÁVEL.",
    "WICKERBOTTOM": "Uma combinação tradicional: Camellia e {filler}.",
    "WOODIE":       "A Lucy diz que chá de {filler} está bom. Quem sou eu para discordar?",
    "WAXWELL":      "Que pitoresco. Chá de {filler}.",
    "WATHGRITHR":   "Um chá de {filler}, preparado para guerreiras!",
    "WEBBER":       "Fizemos chá com {filler}! Os amigos aranha vão adorar!",
    "WINONA":       "Chá com {filler}. Simples, honesto, dá conta.",
    "WORTOX":       "Ji ji! Chá de {filler}! Que delícia!",
    "WORMWOOD":     "{Filler_cap} no chá! Olá, amigo!",
    "WURT":         "Florp! Chá com {filler}!",
    "WALTER":       "Dica de sobrevivência: chá de {filler} levanta o moral!",
    "WANDA":        "Sem tempo. Um gole de chá de {filler}. Em frente.",
    "WES":          "...",
    "WARLY":        "Ah, chá de {filler}. Uma combinação digna de consideração.",
}

# Korean. The trickiest particle is the subject/object marker after a noun
# (이/가, 을/를, 와/과) — it depends on whether the noun ends in a consonant.
# We dodge it by using constructions that don't require the marker right after
# {filler}: "X 차" (X tea, no particle), "X로 우린 차" uses 로/으로 which is
# similarly final-consonant-sensitive — so we use "{filler} 차" almost
# universally. WX uses 분석 (bunseok = analysis) as the bracket label.
TEMPLATES_KO = {
    "GENERIC":      "{filler} 차.",
    "WILSON":       "동백나무 잎과 {filler}의 조합. 흥미로운 화학반응이군.",
    "WILLOW":       "{filler} 차. 좀 더 뜨거우면 좋겠어.",
    "WENDY":        "{filler} 차도 이 우울함을 걷어내지 못해.",
    "WOLFGANG":     "볼프강 {filler} 차 마신다! 볼프강 강하다!",
    "WX78":         "분석: 차 + {FILLER_UPPER}. 허용 가능.",
    "WICKERBOTTOM": "전통적인 조합: 동백나무와 {filler}.",
    "WOODIE":       "루시가 {filler} 차 괜찮다고 하네. 내가 뭐라 할까?",
    "WAXWELL":      "참 우습군. {filler} 차라니.",
    "WATHGRITHR":   "{filler} 차, 방패 처녀들을 위한 음료다!",
    "WEBBER":       "{filler}로 차 만들었어! 거미 친구들도 좋아할 거야!",
    "WINONA":       "{filler} 차. 단순하고 솔직하고 잘 통한다.",
    "WORTOX":       "히히! {filler} 차! 별미군!",
    "WORMWOOD":     "{filler} 친구가 차 안에! 안녕!",
    "WURT":         "플로르프! {filler} 차!",
    "WALTER":       "생존 팁: {filler} 차는 사기를 올려줘!",
    "WANDA":        "시간 없어. {filler} 차 한 모금. 계속 가자.",
    "WES":          "...",
    "WARLY":        "아, {filler} 차. 고려해 볼 만한 조합이군.",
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
        prefab    = variant[IDX_PREFAB]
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

    targets = [
        (OUT_EN,    TEMPLATES_EN,    IDX_FILLER_EN, "English"),
        (OUT_RU,    TEMPLATES_RU,    IDX_FILLER_RU, "Russian"),
        (OUT_ZH,    TEMPLATES_ZH,    IDX_FILLER_ZH, "Simplified Chinese"),
        (OUT_ES,    TEMPLATES_ES,    IDX_FILLER_ES, "Spanish"),
        (OUT_PT_BR, TEMPLATES_PT_BR, IDX_FILLER_PT, "Brazilian Portuguese"),
        (OUT_KO,    TEMPLATES_KO,    IDX_FILLER_KO, "Korean"),
    ]

    for path, templates, idx, name in targets:
        with open(path, "w", encoding="utf-8", newline="\n") as f:
            f.write(render(templates, idx, name))
        print(f"wrote {path}")

    total = len(VARIANTS) * len(CHARACTER_ORDER) * len(targets)
    print(f"  total quotes: {total} ({len(VARIANTS)} variants * {len(CHARACTER_ORDER)} chars * {len(targets)} langs)")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
