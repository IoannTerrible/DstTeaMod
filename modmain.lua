local GLOBAL = GLOBAL
local TUNING = GLOBAL.TUNING
local STRINGS = GLOBAL.STRINGS
local FOODTYPE = GLOBAL.FOODTYPE

-- ----------------------------------------------------------------------------
-- TUNING — all balance constants in one place
-- ----------------------------------------------------------------------------

TUNING.TTEA_LEAF_HEALTH       = 1
TUNING.TTEA_LEAF_HUNGER       = 2
TUNING.TTEA_LEAF_SANITY       = 5
TUNING.TTEA_LEAF_PERISH_TIME  = 2 * TUNING.TOTAL_DAY_TIME   -- 2 in-game days
TUNING.TTEA_LEAF_STACK        = 20
TUNING.TTEA_LEAF_DROP_CHANCE  = 0.10

TUNING.TEA_HEALTH             = 25
TUNING.TEA_HUNGER             = 5
TUNING.TEA_SANITY             = 3
TUNING.TEA_TEMPERATURE_DELTA  = 40
TUNING.TEA_TEMPERATURE_TIME   = 10
TUNING.TEA_PERISH_TIME        = 6 * TUNING.TOTAL_DAY_TIME

-- ----------------------------------------------------------------------------
-- Prefab files — Klei mod loader auto-requires scripts/prefabs/<name>.lua
-- ----------------------------------------------------------------------------

PrefabFiles = {
    "ttea_leaf",
    "ttea",
}

Assets = {
    -- Inventory images are PNG placeholders until TexTool produces .tex/.xml.
    -- Once available, uncomment and ship the .tex + .xml in images/inventoryimages/.
    -- Asset("ATLAS", "images/inventoryimages/ttea_leaf.xml"),
    -- Asset("IMAGE", "images/inventoryimages/ttea_leaf.tex"),
    -- Asset("ATLAS", "images/inventoryimages/ttea.xml"),
    -- Asset("IMAGE", "images/inventoryimages/ttea.tex"),
}

-- ----------------------------------------------------------------------------
-- Display strings (English only this release)
-- ----------------------------------------------------------------------------

STRINGS.NAMES.TTEA_LEAF = "Tea Leaf"
STRINGS.CHARACTERS.GENERIC.DESCRIBE.TTEA_LEAF = "It smells faintly fragrant."

STRINGS.NAMES.TTEA = "Tea"
STRINGS.CHARACTERS.GENERIC.DESCRIBE.TTEA = "Warm. Reassuring."

STRINGS.RECIPE_DESC = STRINGS.RECIPE_DESC or {}
STRINGS.RECIPE_DESC.TTEA = "A warm, calming brew."

-- ----------------------------------------------------------------------------
-- 10% drop of ttea_leaf from regular spiders only
-- ----------------------------------------------------------------------------

AddPrefabPostInit("spider", function(inst)
    -- Guard: master-sim only. Lootdropper exists only on the server.
    if not GLOBAL.TheWorld.ismastersim then
        return
    end
    -- Guard: exact prefab match — exclude spider_warrior, spider_hider,
    -- spider_spitter, spider_dropper, spider_moon, spider_healer, etc.
    if inst.prefab ~= "spider" then
        return
    end
    if inst.components.lootdropper ~= nil then
        inst.components.lootdropper:AddChanceLoot("ttea_leaf", TUNING.TTEA_LEAF_DROP_CHANCE)
    end
end)

-- ----------------------------------------------------------------------------
-- Crock-pot recipes
-- ----------------------------------------------------------------------------

-- Ingredient weighting. The cooker fingerprints the pot contents by tags;
-- giving ttea_leaf its own tag key with the highest weight lets test_fn
-- distinguish it from any other veggie-ish leaf.
AddIngredientValues({ "ttea_leaf" }, { veggie = 0.5, ttea_leaf_weight = 1 })

local TEA_PRIORITY = 100   -- well above the vanilla maximum (unagi @ 30)

local function tea_test(cooker, names, tags)
    -- The leaf is mandatory and dominates the recipe.
    if names.ttea_leaf ~= 1 then
        return false
    end
    -- Two ingredient paths.
    if names.ice == 3 then
        return true
    end
    if names.twigs == 3 then
        return true
    end
    return false
end

local tea_recipe = {
    name      = "ttea",          -- result prefab
    test      = tea_test,
    priority  = TEA_PRIORITY,
    weight    = 1,
    cooktime  = 0.5,
    foodtype  = FOODTYPE.GOODIES,
    health    = TUNING.TEA_HEALTH,
    hunger    = TUNING.TEA_HUNGER,
    sanity    = TUNING.TEA_SANITY,
    perishtime = TUNING.TEA_PERISH_TIME,
}

AddCookerRecipe("cookpot",         tea_recipe)
AddCookerRecipe("portablecookpot", tea_recipe)   -- Warly compatibility
