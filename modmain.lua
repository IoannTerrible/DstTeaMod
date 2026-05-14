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

-- Add a generic NAME + RECIPE_DESC + DESCRIBE entry for every tea variant
-- (names from the registry; recipe descriptions reused; describe is a single
-- GENERIC line per variant — per-character expansion is a follow-up).
for prefab_name, def in pairs(TEA_VARIANTS) do
    local NAME_KEY = string.upper(prefab_name)
    STRINGS_EN.NAMES[NAME_KEY] = def.en
    STRINGS_RU.NAMES[NAME_KEY] = def.ru
    STRINGS_EN.RECIPE_DESC[NAME_KEY] = def.en .. "."
    STRINGS_RU.RECIPE_DESC[NAME_KEY] = def.ru .. "."
    STRINGS_EN.DESCRIBE[NAME_KEY] = { GENERIC = "Tea brewed with " .. def.filler .. "." }
    STRINGS_RU.DESCRIBE[NAME_KEY] = { GENERIC = "Чай, заваренный с использованием: " .. def.filler .. "." }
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
-- table; 760 strings total across both languages.
--
-- pcall has to come through GLOBAL — Klei's mod env exposes `require` but
-- NOT `pcall`. The guard keeps the mod alive if the quote files are deleted
-- in development (falls back to the per-variant GENERIC stub set above).
local pcall = GLOBAL.pcall
local function load_variant_quotes()
    local ok_en, en_quotes = pcall(require, "variant_quotes_en")
    if ok_en and type(en_quotes) == "table" then
        for prefab_name, char_map in pairs(en_quotes) do
            STRINGS_EN.DESCRIBE[string.upper(prefab_name)] = char_map
        end
    end
    local ok_ru, ru_quotes = pcall(require, "variant_quotes_ru")
    if ok_ru and type(ru_quotes) == "table" then
        for prefab_name, char_map in pairs(ru_quotes) do
            STRINGS_RU.DESCRIBE[string.upper(prefab_name)] = char_map
        end
    end
end
load_variant_quotes()

ApplyStrings(STRINGS_EN)
if GetCurrentLocale() == "ru" then
    ApplyStrings(STRINGS_RU)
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
-- Brewing FX — wisps of steam rise from the pot while a tea recipe cooks
-- ============================================================================
-- We piggy-back on the vanilla `slow_steam_fx1`..`slow_steam_fx5` prefabs that
-- Klei uses for hot springs (see scripts/prefabs/hotspring.lua) — same
-- aesthetic, no new art. Each tick picks one of the five anim variants at
-- random and spawns it at the pot's position.
--
-- Detection rule: any product whose prefab name starts with "ttea" is one of
-- ours (basic `ttea` + the 20 `ttea_<filler>` variants registered through
-- TEA_VARIANTS). The check happens inside the periodic task itself, which
-- self-cancels when stewer:IsCooking() becomes false — that covers every exit
-- path (done, harvested, stop-on-fire, save/load, hammered) without needing
-- to wrap each individual stewer callback.

local SpawnPrefab = GLOBAL.SpawnPrefab

local TEA_BREW_FX_PREFAB_BASE = "slow_steam_fx"  -- vanilla; suffix is 1..5
local TEA_BREW_FX_VARIANTS    = 5
local TEA_BREW_FX_PERIOD      = 0.6              -- seconds between wisps
local TEA_BREW_FX_FIRST_DELAY = 0.2              -- shorter so feedback is instant

-- Check that at least one variant of the chosen FX prefab exists in this DST
-- build. If Klei renames or removes the family in a future patch the whole
-- block silently no-ops instead of erroring on every brew.
local function brew_fx_prefab_available()
    local prefabs = GLOBAL.Prefabs
    if prefabs == nil then return false end
    for i = 1, TEA_BREW_FX_VARIANTS do
        if prefabs[TEA_BREW_FX_PREFAB_BASE..i] ~= nil then
            return true
        end
    end
    return false
end

local TEA_BREW_FX_AVAILABLE = brew_fx_prefab_available()

local function is_tea_product(product)
    -- Matches "ttea" (basic) and "ttea_<anything>" (variants). Cheap string
    -- prefix check — no table lookup needed.
    return product ~= nil
        and type(product) == "string"
        and product:sub(1, 4) == "ttea"
end

local function spawn_one_brew_wisp(inst)
    if not TEA_BREW_FX_AVAILABLE then return end
    local stewer = inst.components.stewer
    if stewer == nil or not stewer:IsCooking() or not is_tea_product(stewer.product) then
        -- Cooking ended (done, harvested, fire-stopped) or the product is not
        -- ours. Cancel so we don't keep ticking forever.
        if inst._ttea_brew_fx_task ~= nil then
            inst._ttea_brew_fx_task:Cancel()
            inst._ttea_brew_fx_task = nil
        end
        return
    end
    local idx = math.random(TEA_BREW_FX_VARIANTS)
    local fx_name = TEA_BREW_FX_PREFAB_BASE..idx
    local ok, fx = GLOBAL.pcall(SpawnPrefab, fx_name)
    if ok and fx ~= nil and fx.Transform ~= nil then
        local x, y, z = inst.Transform:GetWorldPosition()
        fx.Transform:SetPosition(x, y, z)
    end
end

local function start_brew_fx(inst)
    if not TEA_BREW_FX_AVAILABLE then return end
    if inst._ttea_brew_fx_task ~= nil then
        inst._ttea_brew_fx_task:Cancel()
    end
    -- One wisp right away (so the player gets immediate feedback that the pot
    -- recognised a tea recipe), then keep ticking.
    spawn_one_brew_wisp(inst)
    inst._ttea_brew_fx_task = inst:DoPeriodicTask(TEA_BREW_FX_PERIOD, spawn_one_brew_wisp, TEA_BREW_FX_FIRST_DELAY)
end

local function stop_brew_fx(inst)
    if inst._ttea_brew_fx_task ~= nil then
        inst._ttea_brew_fx_task:Cancel()
        inst._ttea_brew_fx_task = nil
    end
end

local function maybe_start_brew_fx(inst)
    -- Called from wrapped onstartcooking / oncontinuecooking. The stewer has
    -- already set `product` by this point (see Stewer:StartCooking and
    -- Stewer:OnLoad in components/stewer.lua), so the prefix check is valid.
    local stewer = inst.components.stewer
    if stewer ~= nil and is_tea_product(stewer.product) then
        start_brew_fx(inst)
    end
end

local function hook_cookpot_for_brew_fx(inst)
    if not TEA_BREW_FX_AVAILABLE then return end
    -- Master-sim only: SpawnPrefab on FX entities is networked and replicates
    -- to clients automatically.
    if not GLOBAL.TheWorld.ismastersim then return end

    local stewer = inst.components.stewer
    if stewer == nil then return end

    local original_onstart    = stewer.onstartcooking
    local original_oncontinue = stewer.oncontinuecooking
    local original_ondone     = stewer.ondonecooking
    local original_onharvest  = stewer.onharvest
    local original_onspoil    = stewer.onspoil

    stewer.onstartcooking = function(pot)
        if original_onstart ~= nil then original_onstart(pot) end
        maybe_start_brew_fx(pot)
    end

    stewer.oncontinuecooking = function(pot)
        if original_oncontinue ~= nil then original_oncontinue(pot) end
        maybe_start_brew_fx(pot)
    end

    stewer.ondonecooking = function(pot)
        stop_brew_fx(pot)
        if original_ondone ~= nil then original_ondone(pot) end
    end

    stewer.onharvest = function(pot)
        stop_brew_fx(pot)
        if original_onharvest ~= nil then original_onharvest(pot) end
    end

    stewer.onspoil = function(pot)
        stop_brew_fx(pot)
        if original_onspoil ~= nil then original_onspoil(pot) end
    end

    -- Belt and braces: also clean up if the entity is removed mid-cook (e.g.
    -- the pot is hammered while brewing, or burns down). The periodic task
    -- would self-cancel on the next tick anyway since IsCooking() becomes
    -- false, but `onremove` is the proper hook.
    inst:ListenForEvent("onremove", stop_brew_fx)
end

AddPrefabPostInit("cookpot",         hook_cookpot_for_brew_fx)
AddPrefabPostInit("portablecookpot", hook_cookpot_for_brew_fx)
AddPrefabPostInit("archive_cookpot", hook_cookpot_for_brew_fx)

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
