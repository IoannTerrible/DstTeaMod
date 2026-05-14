-- Registers every tea variant in one go. The registry is populated by
-- modmain.lua via the public RegisterTeaVariant() API and exposed via
-- GLOBAL.TTeaMod.TEA_VARIANTS.
--
-- Each variant reuses anim/ttea.zip for its world build (same teapot+cup
-- silhouette) and its own placeholder inventory atlas. To give each variant
-- a unique world model later, replicate the exported/ttea/ pattern — author
-- a Spriter project per variant and update the SetBuild call.

local function make_variant_assets(prefab_name)
    return {
        Asset("ANIM",  "anim/ttea.zip"),
        Asset("ATLAS", "images/inventoryimages/" .. prefab_name .. ".xml"),
        Asset("IMAGE", "images/inventoryimages/" .. prefab_name .. ".tex"),
    }
end

local function make_variant_fn(prefab_name, def)
    return function()
        local inst = CreateEntity()

        inst.entity:AddTransform()
        inst.entity:AddAnimState()
        inst.entity:AddNetwork()

        MakeInventoryPhysics(inst)

        inst.AnimState:SetBank("ttea")
        inst.AnimState:SetBuild("ttea")
        inst.AnimState:PlayAnimation("idle")

        inst:AddTag("preparedfood")
        inst:AddTag("icebox_valid")

        MakeInventoryFloatable(inst, "med", 0.05)

        inst.entity:SetPristine()
        if not TheWorld.ismastersim then
            return inst
        end

        inst:AddComponent("inspectable")

        inst:AddComponent("inventoryitem")
        inst.components.inventoryitem.atlasname = "images/inventoryimages/" .. prefab_name .. ".xml"

        inst:AddComponent("stackable")
        inst.components.stackable.maxsize = TUNING.TEA_STACK

        inst:AddComponent("edible")
        inst.components.edible.foodtype             = FOODTYPE[def.foodtype] or FOODTYPE.GOODIES
        inst.components.edible.healthvalue          = def.hp
        inst.components.edible.hungervalue          = def.hun
        inst.components.edible.sanityvalue          = def.san
        inst.components.edible.temperaturedelta     = TUNING.TEA_TEMPERATURE_DELTA
        inst.components.edible.temperatureduration  = TUNING.TEA_TEMPERATURE_TIME

        inst:AddComponent("perishable")
        inst.components.perishable:SetPerishTime(TUNING.TEA_PERISH_TIME)
        inst.components.perishable:StartPerishing()
        inst.components.perishable.onperishreplacement = "spoiled_food"

        inst:AddComponent("tradable")

        MakeHauntableLaunch(inst)

        return inst
    end
end

local prefabs = {}
for prefab_name, def in pairs(TTeaMod.TEA_VARIANTS) do
    table.insert(prefabs, Prefab(
        prefab_name,
        make_variant_fn(prefab_name, def),
        make_variant_assets(prefab_name),
        { "spoiled_food" }
    ))
end

return unpack(prefabs)
