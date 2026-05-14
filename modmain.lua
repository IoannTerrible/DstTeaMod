local GLOBAL = GLOBAL
local TUNING = GLOBAL.TUNING
local STRINGS = GLOBAL.STRINGS
local FOODTYPE = GLOBAL.FOODTYPE

-- ============================================================================
-- TUNING
-- ============================================================================

TUNING.TTEA_LEAF_HEALTH       = 1
TUNING.TTEA_LEAF_HUNGER       = 2
TUNING.TTEA_LEAF_SANITY       = 5
TUNING.TTEA_LEAF_PERISH_TIME  = 2 * TUNING.TOTAL_DAY_TIME
TUNING.TTEA_LEAF_STACK        = 20

TUNING.TTEA_LEAF_SPIDER_CHANCE     = 0.10
TUNING.TTEA_LEAF_GEKKO_CHANCE      = 0.50
TUNING.TTEA_LEAF_GEKKO_MIN         = 1
TUNING.TTEA_LEAF_GEKKO_MAX         = 3
TUNING.TTEA_LEAF_TUMBLEWEED_CHANCE = 0.33
TUNING.TTEA_LEAF_TUMBLEWEED_MIN    = 2
TUNING.TTEA_LEAF_TUMBLEWEED_MAX    = 3

-- Basic tea (now sanity-focused — was hp+25/san+3/hun+5 in v1.0–v1.1, rebalanced in v1.2)
TUNING.TEA_HEALTH             = 8
TUNING.TEA_HUNGER             = 12
TUNING.TEA_SANITY             = 25
TUNING.TEA_TEMPERATURE_DELTA  = 40
TUNING.TEA_TEMPERATURE_TIME   = 15
TUNING.TEA_PERISH_TIME        = 6 * TUNING.TOTAL_DAY_TIME
TUNING.TEA_STACK              = 20

-- Tea seed + plant
TUNING.TTEA_SEED_FROM_BIRD_COUNT = 4
TUNING.TTEA_PLANT_GROW_TIME      = 180             -- seconds from sprout to harvestable
TUNING.TTEA_PLANT_LEAVES_MIN     = 2
TUNING.TTEA_PLANT_LEAVES_MAX     = 3

-- WX-78 module
TUNING.WX78MODULE_TTEA_TICK_TIME     = 30          -- every N seconds while module installed
TUNING.WX78MODULE_TTEA_LEAVES_NEEDED = 2

-- ============================================================================
-- Tea variant registry
-- Each row defines a single tea prefab. Recipe is auto-registered as
-- `1 ttea_leaf + 2 <filler> + 1 twigs`. Stats roughly mirror the filler:
-- meat → hp+hun, monster → hp-san, fish/berries/kelp → san, mandrake → all.
-- ============================================================================

-- Per-row localised display names. en/ru kept inline for readability with the
-- rest of the row data. Newer locales (zh, es, pt_br, ko) live in a parallel
-- table just below to keep this column from sprawling sideways.
local TEA_VARIANTS = {
    -- prefab            filler         foodtype   hp  san  hun   English name        Russian name             Cup tint (R,G,B)
    ttea_meat        = { filler="meat",         foodtype="MEAT",    hp= 20, san=  0, hun= 25, en="Meat Tea",         ru="Мясной чай",            tint={180, 60, 60} },
    ttea_monster     = { filler="monstermeat",  foodtype="MEAT",    hp= 15, san=-10, hun= 15, en="Monster Tea",      ru="Чай из мяса монстра",   tint={120, 60,140} },
    ttea_fish        = { filler="fish",         foodtype="MEAT",    hp=  5, san= 20, hun= 20, en="Fish Tea",         ru="Рыбный чай",            tint={ 80,130,180} },
    ttea_honey       = { filler="honey",        foodtype="GOODIES", hp= 15, san= 20, hun= 20, en="Honey Tea",        ru="Медовый чай",           tint={210,160, 40} },
    ttea_carrot      = { filler="carrot",       foodtype="VEGGIE",  hp=  8, san= 15, hun= 20, en="Carrot Tea",       ru="Морковный чай",         tint={220,120, 50} },
    ttea_berries     = { filler="berries",      foodtype="VEGGIE",  hp=  5, san= 25, hun= 15, en="Berry Tea",        ru="Ягодный чай",           tint={170, 50, 90} },
    ttea_butter      = { filler="butter",       foodtype="GOODIES", hp= 25, san= 15, hun= 20, en="Butter Tea",       ru="Масляный чай",          tint={230,210,130} },
    ttea_dragonfruit = { filler="dragonfruit",  foodtype="VEGGIE",  hp= 15, san= 25, hun= 25, en="Dragonfruit Tea",  ru="Чай из драконьего фрукта", tint={230, 90,130} },
    ttea_pumpkin     = { filler="pumpkin",      foodtype="VEGGIE",  hp=  8, san= 15, hun= 25, en="Pumpkin Tea",      ru="Тыквенный чай",         tint={220,130, 50} },
    ttea_durian      = { filler="durian",       foodtype="VEGGIE",  hp=  8, san=-10, hun= 25, en="Durian Tea",       ru="Дурианный чай",         tint={170,170, 50} },
    ttea_eggplant    = { filler="eggplant",     foodtype="VEGGIE",  hp=  8, san= 15, hun= 18, en="Eggplant Tea",     ru="Чай из баклажана",      tint={ 90, 50,130} },
    ttea_corn        = { filler="corn",         foodtype="VEGGIE",  hp=  5, san= 10, hun= 25, en="Corn Tea",         ru="Кукурузный чай",        tint={230,210, 60} },
    ttea_mushroom    = { filler="red_cap",      foodtype="VEGGIE",  hp= -5, san= 30, hun= 10, en="Mushroom Tea",     ru="Грибной чай",           tint={170, 50, 50} },
    ttea_garlic      = { filler="garlic",       foodtype="VEGGIE",  hp= 18, san=  5, hun= 15, en="Garlic Tea",       ru="Чесночный чай",         tint={220,210,180} },
    ttea_pomegranate = { filler="pomegranate",  foodtype="VEGGIE",  hp=  5, san= 25, hun= 15, en="Pomegranate Tea",  ru="Гранатовый чай",        tint={180, 40, 60} },
    ttea_egg         = { filler="egg",          foodtype="GOODIES", hp=  3, san= 10, hun= 18, en="Egg Tea",          ru="Яичный чай",            tint={230,220,170} },
    ttea_cactus      = { filler="cactus_meat",  foodtype="VEGGIE",  hp= 10, san= 15, hun= 18, en="Cactus Tea",       ru="Кактусовый чай",        tint={ 80,140, 70} },
    ttea_kelp        = { filler="kelp",         foodtype="VEGGIE",  hp=  5, san= 20, hun= 20, en="Kelp Tea",         ru="Чай из ламинарии",      tint={ 60,120, 90} },
    ttea_mandrake    = { filler="mandrake",     foodtype="VEGGIE",  hp= 30, san= 50, hun= 50, en="Mandrake Tea",     ru="Мандрагоровый чай",     tint={200,230,140} },
    ttea_lichen      = { filler="lichen",       foodtype="VEGGIE",  hp=  3, san= 20, hun= 20, en="Lichen Tea",       ru="Лишайниковый чай",      tint={130,140, 90} },
}

-- Variant display names per locale. Keyed by the same prefab id as TEA_VARIANTS.
-- Only NAMES live here; flavour quotes go through the auto-generated
-- variant_quotes_<lang>.lua files. Languages omitted from the table fall back
-- to the English name in def.en.
local TEA_VARIANT_NAMES_LOC = {
    zh = {
        ttea_meat        = "肉茶",
        ttea_monster     = "怪物肉茶",
        ttea_fish        = "鱼茶",
        ttea_honey       = "蜂蜜茶",
        ttea_carrot      = "胡萝卜茶",
        ttea_berries     = "浆果茶",
        ttea_butter      = "黄油茶",
        ttea_dragonfruit = "火龙果茶",
        ttea_pumpkin     = "南瓜茶",
        ttea_durian      = "榴莲茶",
        ttea_eggplant    = "茄子茶",
        ttea_corn        = "玉米茶",
        ttea_mushroom    = "红蘑菇茶",
        ttea_garlic      = "大蒜茶",
        ttea_pomegranate = "石榴茶",
        ttea_egg         = "鸡蛋茶",
        ttea_cactus      = "仙人掌茶",
        ttea_kelp        = "海带茶",
        ttea_mandrake    = "曼德拉草茶",
        ttea_lichen      = "地衣茶",
    },
    es = {
        ttea_meat        = "Té de carne",
        ttea_monster     = "Té de carne monstruosa",
        ttea_fish        = "Té de pescado",
        ttea_honey       = "Té de miel",
        ttea_carrot      = "Té de zanahoria",
        ttea_berries     = "Té de bayas",
        ttea_butter      = "Té de mantequilla",
        ttea_dragonfruit = "Té de pitaya",
        ttea_pumpkin     = "Té de calabaza",
        ttea_durian      = "Té de durián",
        ttea_eggplant    = "Té de berenjena",
        ttea_corn        = "Té de maíz",
        ttea_mushroom    = "Té de champiñón",
        ttea_garlic      = "Té de ajo",
        ttea_pomegranate = "Té de granada",
        ttea_egg         = "Té de huevo",
        ttea_cactus      = "Té de cactus",
        ttea_kelp        = "Té de alga marina",
        ttea_mandrake    = "Té de mandrágora",
        ttea_lichen      = "Té de liquen",
    },
    pt_br = {
        ttea_meat        = "Chá de carne",
        ttea_monster     = "Chá de carne monstruosa",
        ttea_fish        = "Chá de peixe",
        ttea_honey       = "Chá de mel",
        ttea_carrot      = "Chá de cenoura",
        ttea_berries     = "Chá de frutas vermelhas",
        ttea_butter      = "Chá de manteiga",
        ttea_dragonfruit = "Chá de pitaia",
        ttea_pumpkin     = "Chá de abóbora",
        ttea_durian      = "Chá de durião",
        ttea_eggplant    = "Chá de berinjela",
        ttea_corn        = "Chá de milho",
        ttea_mushroom    = "Chá de cogumelo vermelho",
        ttea_garlic      = "Chá de alho",
        ttea_pomegranate = "Chá de romã",
        ttea_egg         = "Chá de ovo",
        ttea_cactus      = "Chá de cacto",
        ttea_kelp        = "Chá de alga marinha",
        ttea_mandrake    = "Chá de mandrágora",
        ttea_lichen      = "Chá de líquen",
    },
    ko = {
        ttea_meat        = "고기 차",
        ttea_monster     = "괴물 고기 차",
        ttea_fish        = "생선 차",
        ttea_honey       = "꿀 차",
        ttea_carrot      = "당근 차",
        ttea_berries     = "베리 차",
        ttea_butter      = "버터 차",
        ttea_dragonfruit = "용과 차",
        ttea_pumpkin     = "호박 차",
        ttea_durian      = "두리안 차",
        ttea_eggplant    = "가지 차",
        ttea_corn        = "옥수수 차",
        ttea_mushroom    = "빨간 버섯 차",
        ttea_garlic      = "마늘 차",
        ttea_pomegranate = "석류 차",
        ttea_egg         = "달걀 차",
        ttea_cactus      = "선인장 차",
        ttea_kelp        = "켈프 차",
        ttea_mandrake    = "맨드레이크 차",
        ttea_lichen      = "이끼 차",
    },
}

-- Expose the registry to prefab files (they run in GLOBAL env).
-- _G in DST is guarded by strict.lua on BOTH __index (reads of undeclared
-- variables) and __newindex (writes of new keys). The first declaration of
-- TTeaMod has to go through rawset to skip the write trap, and we can't
-- predicate it on `GLOBAL.TTeaMod or {}` because the read trips the read
-- trap before rawset is even called. Unconditional write is the simplest
-- form — nothing else assigns _G.TTeaMod earlier in the load.
GLOBAL.rawset(GLOBAL, "TTeaMod", {})
GLOBAL.TTeaMod.TEA_VARIANTS = TEA_VARIANTS

-- ============================================================================
-- Prefab files
-- ============================================================================

PrefabFiles = {
    "ttea_leaf",
    "ttea",
    "ttea_variants",       -- registers all 20 ttea_* variants in one file
    "ttea_seed",
    "ttea_plant",
    "wx78module_ttea",
}

Assets = {
    Asset("ATLAS", "images/inventoryimages/ttea_leaf.xml"),
    Asset("IMAGE", "images/inventoryimages/ttea_leaf.tex"),
    Asset("ATLAS", "images/inventoryimages/ttea.xml"),
    Asset("IMAGE", "images/inventoryimages/ttea.tex"),
    Asset("ATLAS", "images/inventoryimages/ttea_seed.xml"),
    Asset("IMAGE", "images/inventoryimages/ttea_seed.tex"),
    Asset("ATLAS", "images/inventoryimages/wx78module_ttea.xml"),
    Asset("IMAGE", "images/inventoryimages/wx78module_ttea.tex"),
}
-- Append the 20 variant atlas/image assets generated by tools/build_assets.py
for prefab_name, _ in pairs(TEA_VARIANTS) do
    table.insert(Assets, Asset("ATLAS", "images/inventoryimages/" .. prefab_name .. ".xml"))
    table.insert(Assets, Asset("IMAGE", "images/inventoryimages/" .. prefab_name .. ".tex"))
end

-- ============================================================================
-- Strings — English default + Russian override at load time
-- (per-character quotes only for the two original items; variants get a single
-- GENERIC line each to keep the strings table sane. Per-character expansion is
-- a follow-up.)
-- ============================================================================

local STRINGS_EN = {
    NAMES = {
        TTEA_LEAF        = "Tea Leaf",
        TTEA             = "Tea",
        TTEA_SEED        = "Tea Seed",
        TTEA_PLANT       = "Tea Bush",
        WX78MODULE_TTEA  = "Tea Circuit",
    },
    RECIPE_DESC = {
        TTEA = "A warm, calming brew.",
    },
    DESCRIBE = {
        TTEA_LEAF = {
            GENERIC      = "It smells faintly fragrant.",
            WILSON       = "Camellia sinensis! What a find.",
            WILLOW       = "Boring leaf. Set it on fire?",
            WENDY        = "A small, dying thing. We have much in common.",
            WOLFGANG     = "Tiny leaf! Wolfgang need whole tree!",
            WX78         = "ANALYSIS: PHOTOSYNTHETIC LITTER.",
            WICKERBOTTOM = "Camellia sinensis. The cornerstone of countless ceremonies.",
            WOODIE       = "Looks like a leaf to me. What do you think, Lucy?",
            WAXWELL      = "How quaint. A simple leaf.",
            WATHGRITHR   = "A leaf, plain and pitifully small.",
            WEBBER       = "Our spider friends shared their leaves!",
            WINONA       = "Looks like a tea leaf to me.",
            WORTOX       = "Hee hee! A wee leafy treat!",
            WORMWOOD     = "Leaf friend! Hello!",
            WURT         = "Florp! Strange leaf!",
            WALTER       = "Survival tip: tea leaves are great for morale!",
            WANDA        = "No time to steep.",
            WES          = "...",
            WARLY        = "An ingredient with great potential.",
        },
        TTEA = {
            GENERIC      = "Warm. Reassuring.",
            WILSON       = "Hot, fragrant, infused with flavour. Marvelous.",
            WILLOW       = "Hot tea is hot. I like hot.",
            WENDY        = "Steam rises like a soul leaving the body.",
            WOLFGANG     = "Drink keeps Wolfgang belly warm. Stronger!",
            WX78         = "LIQUID WITH PARTICULATE. CONTAMINATION RISK.",
            WICKERBOTTOM = "A proper infusion. Stimulating yet calming.",
            WOODIE       = "Hits the spot after splittin' wood, eh?",
            WAXWELL      = "A civilized beverage in an uncivilized realm.",
            WATHGRITHR   = "Mortals drink this whilst gods drink mead!",
            WEBBER       = "Steamy and good! We share it with the spiders!",
            WINONA       = "Now THAT'S a fine cuppa.",
            WORTOX       = "Sip-sip, hee hee, warms an old imp's soul!",
            WORMWOOD     = "Hot. Wet. Pretty smell.",
            WURT         = "Hot water! Different! Merm tea?",
            WALTER       = "A perfect cup! Just like Dad makes it.",
            WANDA        = "A moment of warmth. Take it. Quickly.",
            WES          = "...",
            WARLY        = "A simple infusion. Sometimes simple is sublime.",
        },
        TTEA_SEED       = { GENERIC = "Plant it. Patience yields leaves." },
        TTEA_PLANT      = { GENERIC = "A tea bush. Will offer leaves in time." },
        WX78MODULE_TTEA = { GENERIC = "A circuit that brews a basic cup from stored leaves." },
    },
}

local STRINGS_RU = {
    NAMES = {
        TTEA_LEAF        = "Чайный лист",
        TTEA             = "Чай",
        TTEA_SEED        = "Семя чая",
        TTEA_PLANT       = "Чайный куст",
        WX78MODULE_TTEA  = "Чайная плата",
    },
    RECIPE_DESC = {
        TTEA = "Тёплый успокаивающий напиток.",
    },
    DESCRIBE = {
        TTEA_LEAF = {
            GENERIC      = "Слабый приятный аромат.",
            WILSON       = "Camellia sinensis! Какая находка.",
            WILLOW       = "Скучный листочек. Поджечь?",
            WENDY        = "Маленькое увядающее существо. У нас много общего.",
            WOLFGANG     = "Малюсенький лист! Вольфгангу нужно целое дерево!",
            WX78         = "АНАЛИЗ: ФОТОСИНТЕТИЧЕСКИЙ МУСОР.",
            WICKERBOTTOM = "Camellia sinensis. Основа бесчисленных церемоний.",
            WOODIE       = "Похоже на лист. Что скажешь, Люси?",
            WAXWELL      = "Как мило. Простой листочек.",
            WATHGRITHR   = "Лист, простой и жалкий мал.",
            WEBBER       = "Наши друзья-пауки поделились листьями!",
            WINONA       = "На мой взгляд — обычный чайный лист.",
            WORTOX       = "Хи-хи! Малюсенький листик-вкусняшка!",
            WORMWOOD     = "Лист-друг! Привет!",
            WURT         = "Флорп! Странный лист!",
            WALTER       = "Совет выживальщика: листья отлично поднимают боевой дух!",
            WANDA        = "Нет времени заваривать.",
            WES          = "...",
            WARLY        = "Ингредиент с большим потенциалом.",
        },
        TTEA = {
            GENERIC      = "Тёплый. Успокаивает.",
            WILSON       = "Горячий, ароматный, насыщенный. Восхитительно.",
            WILLOW       = "Горячий чай горячий. Я люблю горячее.",
            WENDY        = "Пар поднимается, как душа покидающая тело.",
            WOLFGANG     = "Напиток греет Вольфганга живот. Сильнее!",
            WX78         = "ЖИДКОСТЬ С ПРИМЕСЯМИ. РИСК ЗАГРЯЗНЕНИЯ.",
            WICKERBOTTOM = "Должным образом заваренный напиток. Бодрит и успокаивает.",
            WOODIE       = "В самый раз после колки дров, а?",
            WAXWELL      = "Цивилизованный напиток в нецивилизованном краю.",
            WATHGRITHR   = "Смертные пьют сие, а боги — мёд!",
            WEBBER       = "Дымится и вкусно! Делимся с пауками!",
            WINONA       = "Вот ЭТО хорошая чашечка.",
            WORTOX       = "Хлюп-хлюп, хи-хи, греет старую душу!",
            WORMWOOD     = "Горячо. Мокро. Приятно пахнет.",
            WURT         = "Горячая вода! Странно! Чай мермов?",
            WALTER       = "Идеальная чашка! Как папа делает.",
            WANDA        = "Минутка тепла. Бери. Быстро.",
            WES          = "...",
            WARLY        = "Простой настой. Иногда простота — это великолепно.",
        },
        TTEA_SEED       = { GENERIC = "Посади. Терпение принесёт листья." },
        TTEA_PLANT      = { GENERIC = "Чайный куст. Со временем даст листья." },
        WX78MODULE_TTEA = { GENERIC = "Плата, заваривающая базовую чашку из запаса листьев." },
    },
}

local STRINGS_ZH = {
    NAMES = {
        TTEA_LEAF        = "茶叶",
        TTEA             = "茶",
        TTEA_SEED        = "茶种子",
        TTEA_PLANT       = "茶树",
        WX78MODULE_TTEA  = "茶电路",
    },
    RECIPE_DESC = {
        TTEA = "一杯温暖、令人安宁的饮品。",
    },
    DESCRIBE = {
        TTEA_LEAF = {
            GENERIC      = "散发着淡淡的清香。",
            WILSON       = "Camellia sinensis!真是好发现。",
            WILLOW       = "无聊的叶子。烧了它?",
            WENDY        = "一片小小的、正在凋零的东西。我们有许多共通之处。",
            WOLFGANG     = "小叶子!沃尔夫冈要整棵树!",
            WX78         = "分析: 光合作用的废料。",
            WICKERBOTTOM = "Camellia sinensis。无数仪式的基石。",
            WOODIE       = "在我看来就是片叶子。你怎么说,露西?",
            WAXWELL      = "真是有趣。一片普通的叶子。",
            WATHGRITHR   = "一片叶子,平凡而瘦小。",
            WEBBER       = "蜘蛛朋友们分享了它们的叶子!",
            WINONA       = "在我看来就是片普通的茶叶。",
            WORTOX       = "嘻嘻!一小片叶子点心!",
            WORMWOOD     = "叶子朋友!你好!",
            WURT         = "Florp!奇怪的叶子!",
            WALTER       = "生存小贴士:茶叶能极好地提升士气!",
            WANDA        = "没时间冲泡了。",
            WES          = "...",
            WARLY        = "潜力巨大的食材。",
        },
        TTEA = {
            GENERIC      = "温暖。令人安心。",
            WILSON       = "热的、香的、风味丰富的。妙极了。",
            WILLOW       = "热茶就是热的。我喜欢热的。",
            WENDY        = "蒸汽升腾,如灵魂离开躯体。",
            WOLFGANG     = "饮品让沃尔夫冈肚子暖暖!更强壮!",
            WX78         = "含颗粒物的液体。污染风险。",
            WICKERBOTTOM = "一份正宗的浸泡茶。提神又安神。",
            WOODIE       = "劈完柴喝一口,正是时候,是吧?",
            WAXWELL      = "在不文明之地里的文明饮品。",
            WATHGRITHR   = "凡人喝这个,而众神饮蜜酒!",
            WEBBER       = "热腾腾又好喝!和蜘蛛们分享!",
            WINONA       = "这才是好茶嘛。",
            WORTOX       = "啜啜,嘻嘻,温暖了老精怪的心!",
            WORMWOOD     = "热。湿。香。",
            WURT         = "热水!好奇怪!鱼人茶?",
            WALTER       = "完美的一杯!和爸爸泡的一样。",
            WANDA        = "片刻的温暖。拿着。快。",
            WES          = "...",
            WARLY        = "一份简单的浸泡。简单有时即是极致。",
        },
        TTEA_SEED       = { GENERIC = "种下它。耐心会带来叶子。" },
        TTEA_PLANT      = { GENERIC = "一株茶树。假以时日会结出叶子。" },
        WX78MODULE_TTEA = { GENERIC = "一块用储备叶子冲泡基础茶的电路。" },
    },
}

local STRINGS_ES = {
    NAMES = {
        TTEA_LEAF        = "Hoja de té",
        TTEA             = "Té",
        TTEA_SEED        = "Semilla de té",
        TTEA_PLANT       = "Arbusto de té",
        WX78MODULE_TTEA  = "Circuito de té",
    },
    RECIPE_DESC = {
        TTEA = "Una infusión cálida y reconfortante.",
    },
    DESCRIBE = {
        TTEA_LEAF = {
            GENERIC      = "Desprende una fragancia suave.",
            WILSON       = "¡Camellia sinensis! Vaya hallazgo.",
            WILLOW       = "Hoja aburrida. ¿La quemo?",
            WENDY        = "Una pequeña cosa que se marchita. Tenemos mucho en común.",
            WOLFGANG     = "¡Hoja diminuta! ¡Wolfgang necesitar árbol entero!",
            WX78         = "ANÁLISIS: BASURA FOTOSINTÉTICA.",
            WICKERBOTTOM = "Camellia sinensis. La piedra angular de innumerables ceremonias.",
            WOODIE       = "A mí me parece una hoja. ¿Tú qué opinas, Lucy?",
            WAXWELL      = "Qué pintoresco. Una simple hoja.",
            WATHGRITHR   = "Una hoja, llana y lastimosamente pequeña.",
            WEBBER       = "¡Nuestros amigos arañas compartieron sus hojas!",
            WINONA       = "A mi parecer, una hoja de té normal.",
            WORTOX       = "¡Ji ji! ¡Una hojita golosina!",
            WORMWOOD     = "¡Hoja amiga! ¡Hola!",
            WURT         = "¡Florp! ¡Hoja extraña!",
            WALTER       = "Consejo de supervivencia: ¡las hojas de té son geniales para la moral!",
            WANDA        = "No hay tiempo para infusiones.",
            WES          = "...",
            WARLY        = "Un ingrediente con gran potencial.",
        },
        TTEA = {
            GENERIC      = "Cálido. Reconfortante.",
            WILSON       = "Caliente, fragante, lleno de sabor. Maravilloso.",
            WILLOW       = "El té caliente está caliente. Me gusta lo caliente.",
            WENDY        = "El vapor sube como un alma que abandona el cuerpo.",
            WOLFGANG     = "¡Bebida calienta panza de Wolfgang! ¡Más fuerte!",
            WX78         = "LÍQUIDO CON PARTÍCULAS. RIESGO DE CONTAMINACIÓN.",
            WICKERBOTTOM = "Una infusión como Dios manda. Estimula y calma a la vez.",
            WOODIE       = "Va de perlas tras partir leña, ¿eh?",
            WAXWELL      = "Una bebida civilizada en un reino incivilizado.",
            WATHGRITHR   = "¡Los mortales beben esto mientras los dioses beben hidromiel!",
            WEBBER       = "¡Humeante y rico! ¡Lo compartimos con las arañas!",
            WINONA       = "Eso SÍ que es una buena tacita.",
            WORTOX       = "¡Sorbo a sorbo, ji ji, calienta el alma de un viejo diablillo!",
            WORMWOOD     = "Caliente. Húmedo. Huele bonito.",
            WURT         = "¡Agua caliente! ¡Qué raro! ¿Té de merm?",
            WALTER       = "¡Una taza perfecta! Igual que la que prepara papá.",
            WANDA        = "Un instante de calor. Tómalo. Rápido.",
            WES          = "...",
            WARLY        = "Una infusión sencilla. A veces lo simple es sublime.",
        },
        TTEA_SEED       = { GENERIC = "Plántala. La paciencia da hojas." },
        TTEA_PLANT      = { GENERIC = "Un arbusto de té. Con el tiempo dará hojas." },
        WX78MODULE_TTEA = { GENERIC = "Un circuito que prepara una taza básica con las hojas almacenadas." },
    },
}

local STRINGS_PT_BR = {
    NAMES = {
        TTEA_LEAF        = "Folha de chá",
        TTEA             = "Chá",
        TTEA_SEED        = "Semente de chá",
        TTEA_PLANT       = "Arbusto de chá",
        WX78MODULE_TTEA  = "Circuito de chá",
    },
    RECIPE_DESC = {
        TTEA = "Uma infusão quente e reconfortante.",
    },
    DESCRIBE = {
        TTEA_LEAF = {
            GENERIC      = "Tem um aroma suave.",
            WILSON       = "Camellia sinensis! Que achado.",
            WILLOW       = "Folha sem graça. Atear fogo?",
            WENDY        = "Uma coisinha pequena e murchando. Temos muito em comum.",
            WOLFGANG     = "Folha pequenininha! Wolfgang precisar árvore inteira!",
            WX78         = "ANÁLISE: LIXO FOTOSSINTÉTICO.",
            WICKERBOTTOM = "Camellia sinensis. A pedra angular de incontáveis cerimônias.",
            WOODIE       = "Pra mim parece uma folha. O que você acha, Lucy?",
            WAXWELL      = "Que pitoresco. Uma simples folha.",
            WATHGRITHR   = "Uma folha, simples e penosamente pequena.",
            WEBBER       = "Os amigos aranha dividiram as folhas com a gente!",
            WINONA       = "Pra mim é uma folha de chá comum.",
            WORTOX       = "Ji ji! Uma folhinha gostosa!",
            WORMWOOD     = "Folha amiga! Olá!",
            WURT         = "Florp! Folha estranha!",
            WALTER       = "Dica de sobrevivência: folhas de chá são ótimas pra moral!",
            WANDA        = "Sem tempo pra preparar.",
            WES          = "...",
            WARLY        = "Um ingrediente com grande potencial.",
        },
        TTEA = {
            GENERIC      = "Quente. Reconfortante.",
            WILSON       = "Quente, perfumado, cheio de sabor. Maravilhoso.",
            WILLOW       = "Chá quente é quente. Gosto de quente.",
            WENDY        = "O vapor sobe como uma alma deixando o corpo.",
            WOLFGANG     = "Bebida esquenta a barriga do Wolfgang! Mais forte!",
            WX78         = "LÍQUIDO COM PARTICULADO. RISCO DE CONTAMINAÇÃO.",
            WICKERBOTTOM = "Uma infusão de verdade. Estimula e acalma ao mesmo tempo.",
            WOODIE       = "Cai bem depois de cortar lenha, hein?",
            WAXWELL      = "Uma bebida civilizada num reino sem civilização.",
            WATHGRITHR   = "Mortais bebem isto enquanto os deuses bebem hidromel!",
            WEBBER       = "Fumegante e gostoso! Dividimos com as aranhas!",
            WINONA       = "ISSO sim é uma boa xícara.",
            WORTOX       = "Sorvendo, ji ji, esquenta a alma de um velho diabrete!",
            WORMWOOD     = "Quente. Molhado. Cheirinho bom.",
            WURT         = "Água quente! Esquisito! Chá de merm?",
            WALTER       = "Uma xícara perfeita! Igualzinho ao do papai.",
            WANDA        = "Um instante de calor. Pegue. Rápido.",
            WES          = "...",
            WARLY        = "Uma infusão simples. Às vezes o simples é sublime.",
        },
        TTEA_SEED       = { GENERIC = "Plante. A paciência rende folhas." },
        TTEA_PLANT      = { GENERIC = "Um arbusto de chá. Com o tempo dá folhas." },
        WX78MODULE_TTEA = { GENERIC = "Um circuito que prepara uma xícara básica com as folhas armazenadas." },
    },
}

local STRINGS_KO = {
    NAMES = {
        TTEA_LEAF        = "찻잎",
        TTEA             = "차",
        TTEA_SEED        = "차 씨앗",
        TTEA_PLANT       = "차나무",
        WX78MODULE_TTEA  = "차 회로",
    },
    RECIPE_DESC = {
        TTEA = "따뜻하고 마음을 가라앉혀 주는 음료.",
    },
    DESCRIBE = {
        TTEA_LEAF = {
            GENERIC      = "은은한 향이 난다.",
            WILSON       = "동백나무! 대단한 발견이야.",
            WILLOW       = "지루한 잎사귀. 불 붙일까?",
            WENDY        = "작고 시들어가는 것. 우리 사이엔 공통점이 많네.",
            WOLFGANG     = "조그만 잎! 볼프강에겐 나무 한 그루가 필요해!",
            WX78         = "분석: 광합성 잔여물.",
            WICKERBOTTOM = "동백나무. 수많은 의식의 초석이지.",
            WOODIE       = "내 눈에는 그냥 잎인데. 루시, 어떻게 생각해?",
            WAXWELL      = "참 고풍스럽군. 그저 잎사귀 한 장.",
            WATHGRITHR   = "잎사귀 한 장, 평범하고 안타까울 만큼 작다.",
            WEBBER       = "거미 친구들이 잎을 나눠줬어!",
            WINONA       = "내 눈엔 평범한 찻잎이야.",
            WORTOX       = "히히! 작은 잎사귀 간식!",
            WORMWOOD     = "잎 친구! 안녕!",
            WURT         = "플로르프! 이상한 잎!",
            WALTER       = "생존 팁: 찻잎은 사기 진작에 최고지!",
            WANDA        = "우려낼 시간 없어.",
            WES          = "...",
            WARLY        = "잠재력이 큰 재료.",
        },
        TTEA = {
            GENERIC      = "따뜻하다. 안심된다.",
            WILSON       = "뜨겁고 향긋하고 풍미가 깊군. 훌륭해.",
            WILLOW       = "뜨거운 차는 뜨겁다. 뜨거운 게 좋아.",
            WENDY        = "김이 영혼이 몸을 떠나듯 피어오른다.",
            WOLFGANG     = "이 음료가 볼프강 배 따뜻하게 한다! 더 강해진다!",
            WX78         = "입자가 섞인 액체. 오염 위험.",
            WICKERBOTTOM = "제대로 우린 차로군. 정신을 깨우면서도 가라앉혀 주지.",
            WOODIE       = "장작 패고 한 모금이면 딱이지, 응?",
            WAXWELL      = "비문명한 땅에서 마시는 문명한 음료군.",
            WATHGRITHR   = "필멸자가 이걸 마실 때 신들은 벌꿀술을 마신다!",
            WEBBER       = "김이 모락모락 맛있어! 거미들과 나눠 마셔!",
            WINONA       = "이게 바로 좋은 한 잔이야.",
            WORTOX       = "홀짝홀짝, 히히, 늙은 도깨비 영혼이 따뜻해지네!",
            WORMWOOD     = "뜨거워. 젖었어. 좋은 냄새.",
            WURT         = "뜨거운 물! 신기해! 멀머의 차?",
            WALTER       = "완벽한 한 잔! 아빠가 만들어주던 그대로야.",
            WANDA        = "잠깐의 온기. 받아. 빨리.",
            WES          = "...",
            WARLY        = "단순한 우림차. 단순함이 곧 숭고할 때가 있지.",
        },
        TTEA_SEED       = { GENERIC = "심어보자. 인내가 잎을 가져다 준다." },
        TTEA_PLANT      = { GENERIC = "차나무 한 그루. 시간이 지나면 잎을 내어준다." },
        WX78MODULE_TTEA = { GENERIC = "비축한 잎으로 기본 차 한 잔을 우려내는 회로." },
    },
}

-- Add a generic NAME + RECIPE_DESC + DESCRIBE entry for every tea variant
-- (names from the registry; recipe descriptions reused; describe is a single
-- GENERIC line per variant — auto-generated per-character expansion arrives
-- below via load_variant_quotes()).
for prefab_name, def in pairs(TEA_VARIANTS) do
    local NAME_KEY = string.upper(prefab_name)
    STRINGS_EN.NAMES[NAME_KEY] = def.en
    STRINGS_RU.NAMES[NAME_KEY] = def.ru
    STRINGS_ZH.NAMES[NAME_KEY]    = (TEA_VARIANT_NAMES_LOC.zh    or {})[prefab_name] or def.en
    STRINGS_ES.NAMES[NAME_KEY]    = (TEA_VARIANT_NAMES_LOC.es    or {})[prefab_name] or def.en
    STRINGS_PT_BR.NAMES[NAME_KEY] = (TEA_VARIANT_NAMES_LOC.pt_br or {})[prefab_name] or def.en
    STRINGS_KO.NAMES[NAME_KEY]    = (TEA_VARIANT_NAMES_LOC.ko    or {})[prefab_name] or def.en
    STRINGS_EN.RECIPE_DESC[NAME_KEY] = def.en .. "."
    STRINGS_RU.RECIPE_DESC[NAME_KEY] = def.ru .. "."
    STRINGS_ZH.RECIPE_DESC[NAME_KEY]    = STRINGS_ZH.NAMES[NAME_KEY] .. "。"
    STRINGS_ES.RECIPE_DESC[NAME_KEY]    = STRINGS_ES.NAMES[NAME_KEY] .. "."
    STRINGS_PT_BR.RECIPE_DESC[NAME_KEY] = STRINGS_PT_BR.NAMES[NAME_KEY] .. "."
    STRINGS_KO.RECIPE_DESC[NAME_KEY]    = STRINGS_KO.NAMES[NAME_KEY] .. "."
    STRINGS_EN.DESCRIBE[NAME_KEY] = { GENERIC = "Tea brewed with " .. def.filler .. "." }
    STRINGS_RU.DESCRIBE[NAME_KEY] = { GENERIC = "Чай, заваренный с использованием: " .. def.filler .. "." }
    STRINGS_ZH.DESCRIBE[NAME_KEY]    = { GENERIC = "用" .. def.filler .. "泡的茶。" }
    STRINGS_ES.DESCRIBE[NAME_KEY]    = { GENERIC = "Té preparado con " .. def.filler .. "." }
    STRINGS_PT_BR.DESCRIBE[NAME_KEY] = { GENERIC = "Chá feito com " .. def.filler .. "." }
    STRINGS_KO.DESCRIBE[NAME_KEY]    = { GENERIC = def.filler .. "(으)로 우린 차." }
end

local function ApplyStrings(set)
    for name, value in pairs(set.NAMES) do
        STRINGS.NAMES[name] = value
    end
    STRINGS.RECIPE_DESC = STRINGS.RECIPE_DESC or {}
    for name, value in pairs(set.RECIPE_DESC) do
        STRINGS.RECIPE_DESC[name] = value
    end
    for item, charmap in pairs(set.DESCRIBE) do
        for char, line in pairs(charmap) do
            STRINGS.CHARACTERS[char] = STRINGS.CHARACTERS[char] or {}
            STRINGS.CHARACTERS[char].DESCRIBE = STRINGS.CHARACTERS[char].DESCRIBE or {}
            STRINGS.CHARACTERS[char].DESCRIBE[item] = line
        end
    end
end

local function GetCurrentLocale()
    if GLOBAL.LanguageTranslator ~= nil and GLOBAL.LanguageTranslator.defaultlang ~= nil then
        return GLOBAL.LanguageTranslator.defaultlang
    end
    return "en"
end

-- Load auto-generated per-character DESCRIBE quotes for all 20 tea variants.
-- Built by tools/generate_character_quotes.py from a 19-character template
-- table; 19 chars * 20 variants = 380 strings per language, 6 languages
-- shipped (en, ru, zh, es, pt_br, ko) -> 2280 strings total.
--
-- pcall has to come through GLOBAL — Klei's mod env exposes `require` but
-- NOT `pcall`. The guard keeps the mod alive if the quote files are deleted
-- in development (falls back to the per-variant GENERIC stub set above).
local pcall = GLOBAL.pcall
local function load_one(set, modname)
    local ok, quotes = pcall(require, modname)
    if ok and type(quotes) == "table" then
        for prefab_name, char_map in pairs(quotes) do
            set.DESCRIBE[string.upper(prefab_name)] = char_map
        end
    end
end
local function load_variant_quotes()
    load_one(STRINGS_EN,    "variant_quotes_en")
    load_one(STRINGS_RU,    "variant_quotes_ru")
    load_one(STRINGS_ZH,    "variant_quotes_zh")
    load_one(STRINGS_ES,    "variant_quotes_es")
    load_one(STRINGS_PT_BR, "variant_quotes_pt_br")
    load_one(STRINGS_KO,    "variant_quotes_ko")
end
load_variant_quotes()

-- Klei's `LanguageTranslator.defaultlang` is the user's selected display
-- language. Common values are "en", "ru", "zh"/"chs" (DST has used both for
-- Simplified Chinese over time), "es", "pt"/"pt_br" (Brazilian Portuguese is
-- "pt_br" in modern strings.lua but older strings.lua used plain "pt"), "ko".
-- The lower() guard tolerates any future "ZH" / "ES" upper-case wandering.
ApplyStrings(STRINGS_EN)
local locale = string.lower(GetCurrentLocale() or "en")
if locale == "ru" then
    ApplyStrings(STRINGS_RU)
elseif locale == "zh" or locale == "chs" or locale == "zh_cn" or locale == "zh-hans" then
    ApplyStrings(STRINGS_ZH)
elseif locale == "es" or locale == "spanish" then
    ApplyStrings(STRINGS_ES)
elseif locale == "pt" or locale == "pt_br" or locale == "pt-br" or locale == "ptbr" then
    ApplyStrings(STRINGS_PT_BR)
elseif locale == "ko" or locale == "korean" then
    ApplyStrings(STRINGS_KO)
end

-- ============================================================================
-- Helper: drop N leaves from a source entity at its position
-- ============================================================================

local function ChanceDropLeaves(inst, chance, min_count, max_count)
    if math.random() >= chance then return end
    local count = math.random(min_count, max_count)
    for i = 1, count do
        if inst.components.lootdropper ~= nil then
            inst.components.lootdropper:SpawnLootPrefab("ttea_leaf")
        end
    end
end

-- ============================================================================
-- Tea leaf drop sources (spider, grass_gekko, tumbleweed) — unchanged from v1.1
-- ============================================================================

AddPrefabPostInit("spider", function(inst)
    if not GLOBAL.TheWorld.ismastersim then return end
    if inst.prefab ~= "spider" then return end
    if inst.components.lootdropper ~= nil then
        inst.components.lootdropper:AddChanceLoot("ttea_leaf", TUNING.TTEA_LEAF_SPIDER_CHANCE)
    end
end)

AddPrefabPostInit("grass_gekko", function(inst)
    if not GLOBAL.TheWorld.ismastersim then return end
    inst:ListenForEvent("death", function()
        ChanceDropLeaves(inst,
            TUNING.TTEA_LEAF_GEKKO_CHANCE,
            TUNING.TTEA_LEAF_GEKKO_MIN,
            TUNING.TTEA_LEAF_GEKKO_MAX)
    end)
end)

AddPrefabPostInit("tumbleweed", function(inst)
    if not GLOBAL.TheWorld.ismastersim then return end
    if inst.components.pickable == nil then return end
    local original_onpickedfn = inst.components.pickable.onpickedfn
    inst.components.pickable.onpickedfn = function(inst, picker, loot)
        if original_onpickedfn ~= nil then
            original_onpickedfn(inst, picker, loot)
        end
        ChanceDropLeaves(inst,
            TUNING.TTEA_LEAF_TUMBLEWEED_CHANCE,
            TUNING.TTEA_LEAF_TUMBLEWEED_MIN,
            TUNING.TTEA_LEAF_TUMBLEWEED_MAX)
    end
end)

-- ============================================================================
-- Bird feeding: cooked ttea → 4 ttea_seed on the ground next to the bird
-- ============================================================================

local function HookBirdEater(inst)
    if not GLOBAL.TheWorld.ismastersim then return end
    if inst.components.eater == nil then return end

    local original_oneatfn = inst.components.eater.oneatfn
    inst.components.eater.oneatfn = function(self, food)
        if original_oneatfn ~= nil then
            original_oneatfn(self, food)
        end
        if food ~= nil and food.prefab == "ttea" then
            for i = 1, TUNING.TTEA_SEED_FROM_BIRD_COUNT do
                local seed = GLOBAL.SpawnPrefab("ttea_seed")
                if seed ~= nil then
                    -- Spawn at the bird's position. If there's a lootdropper, fling it.
                    local x, y, z = inst.Transform:GetWorldPosition()
                    seed.Transform:SetPosition(x, y, z)
                    if seed.Physics ~= nil then
                        local angle = math.random() * 2 * math.pi
                        local speed = 1 + math.random()
                        seed.Physics:SetVel(speed * math.cos(angle), 3 + math.random() * 2, speed * math.sin(angle))
                    end
                end
            end
        end
    end
end

for _, bird_prefab in ipairs({ "crow", "robin", "robin_winter", "canary", "puffin" }) do
    AddPrefabPostInit(bird_prefab, HookBirdEater)
end

-- ============================================================================
-- Crock-pot recipes
-- ============================================================================

-- Ingredient weighting. Leaf gets its own tag so test_fn can distinguish.
AddIngredientValues({ "ttea_leaf" }, { veggie = 1, ttea_leaf_weight = 1 })

local TEA_PRIORITY = 100   -- well above vanilla max (unagi @ 30)

-- Basic ttea: 1 leaf + 3 ice OR 1 leaf + 3 twigs.
local function basic_tea_test(cooker, names, tags)
    if names.ttea_leaf ~= 1 then return false end
    if names.ice == 3 then return true end
    if names.twigs == 3 then return true end
    return false
end

local basic_tea_recipe = {
    name      = "ttea",
    test      = basic_tea_test,
    priority  = TEA_PRIORITY,
    weight    = 1,
    cooktime  = 0.5,
    foodtype  = FOODTYPE.GOODIES,
    health    = TUNING.TEA_HEALTH,
    hunger    = TUNING.TEA_HUNGER,
    sanity    = TUNING.TEA_SANITY,
    perishtime = TUNING.TEA_PERISH_TIME,
}
AddCookerRecipe("cookpot",         basic_tea_recipe)
AddCookerRecipe("portablecookpot", basic_tea_recipe)

-- 20 tea variants: 1 leaf + 2 <filler> + 1 twigs.
local function make_variant_test(filler_prefab)
    return function(cooker, names, tags)
        if names.ttea_leaf ~= 1 then return false end
        if names.twigs ~= 1 then return false end
        if (names[filler_prefab] or 0) ~= 2 then return false end
        return true
    end
end

for prefab_name, def in pairs(TEA_VARIANTS) do
    local recipe = {
        name      = prefab_name,
        test      = make_variant_test(def.filler),
        priority  = TEA_PRIORITY + 1,  -- one tick above basic, so they win the matcher
        weight    = 1,
        cooktime  = 0.5,
    }
    AddCookerRecipe("cookpot",         recipe)
    AddCookerRecipe("portablecookpot", recipe)
end

-- ============================================================================
-- WX-78 integration — circuit module + brewing state
-- ============================================================================

-- 1) Register a new module definition with Klei's circuit-slot system. The
--    netid the registry assigns becomes the client-side identifier the
--    upgrademodule UI uses to draw the chip. The actual prefab is constructed
--    by scripts/prefabs/wx78module_ttea.lua (it can't go through Klei's
--    MakeModule helper because that helper hard-codes the "chips" anim build).

local wx78_moduledefs = require("wx78_moduledefs")

local TTEA_MODULE_DATA = {
    name  = "ttea",
    type  = GLOBAL.CIRCUIT_BARS.ALPHA,
    slots = 1,
    -- activatefn/deactivatefn live on the prefab itself (see wx78module_ttea.lua)
}
wx78_moduledefs.AddNewModuleDefinition(TTEA_MODULE_DATA)
GLOBAL.TTeaMod.MODULE_TTEA_DEF = TTEA_MODULE_DATA  -- shared with the prefab file

-- Optional: scanning a grass gekko 3 times unlocks the recipe in WX's scan log.
-- (Vanilla scandata is consulted by Klei's dataanalyzer.lua during scan ticks.)
wx78_moduledefs.AddCreatureScanDataDefinition("grass_gekko", "ttea", 3)

-- 2) Add a brewing stategraph state to WX-78. Mirrors SGWX78Common.wx_bake:
--    same animation, same sound timeline, but at frame 46 we spawn ttea into
--    inventory instead of dropping a wx78_foodbrick on the ground.

local State        = GLOBAL.State
local FrameEvent   = GLOBAL.FrameEvent
local EventHandler = GLOBAL.EventHandler

AddStategraphState("wx78", State{
    name = "wx_brew_ttea",
    tags = { "busy", "doing" },

    onenter = function(inst)
        inst.components.locomotor:Stop()
        inst.AnimState:PlayAnimation("wx_bake")
    end,

    timeline = {
        FrameEvent(13, function(inst) inst.SoundEmitter:PlaySound("dontstarve/creatures/egg/egg_hot_steam_LP", "wx_baking") end),
        FrameEvent(32, function(inst)
            inst.SoundEmitter:PlaySound("dontstarve/common/researchmachine_lvl1_ding", nil, 0.2)
            inst.SoundEmitter:KillSound("wx_baking")
        end),
        FrameEvent(41, function(inst) inst.SoundEmitter:PlaySound("WX_rework/module_tray/open") end),
        FrameEvent(46, function(inst)
            local tea = GLOBAL.SpawnPrefab("ttea")
            if tea ~= nil and inst.components.inventory ~= nil then
                inst.components.inventory:GiveItem(tea)
            end
        end),
        FrameEvent(68, function(inst) inst.SoundEmitter:PlaySound("WX_rework/module_tray/close") end),
        FrameEvent(70, function(inst) inst.sg:RemoveStateTag("busy") end),
    },

    events = {
        EventHandler("animover", function(inst)
            if inst.AnimState:AnimDone() then
                inst.sg:GoToState("idle")
            end
        end),
    },

    onexit = function(inst)
        inst.SoundEmitter:KillSound("wx_baking")
    end,
})

-- 3) Fallback Science Machine recipe so the module can be crafted directly
--    while WX's scan-based unlock matures. Anyone can craft it; only WX-78
--    has the circuit slots to install it (the upgrademodule component on the
--    item handles that gating internally).
--    Modern AddRecipe2 signature: (name, ingredients, tech, config, filters).
--    Filters omitted -> Klei auto-adds the recipe to the MODS crafting filter.
AddRecipe2(
    "wx78module_ttea",
    {
        Ingredient("ttea_leaf",  4),
        Ingredient("transistor", 1),
    },
    GLOBAL.TECH.SCIENCE_TWO,
    {
        atlas = "images/inventoryimages/wx78module_ttea.xml",
        image = "wx78module_ttea.tex",
    }
)
