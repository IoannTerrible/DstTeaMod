local assets = {
    -- Asset("ANIM",  "anim/ttea.zip"),
    -- Asset("ATLAS", "images/inventoryimages/ttea.xml"),
    -- Asset("IMAGE", "images/inventoryimages/ttea.tex"),
}

local prefabs = { "spoiled_food" }

local function fn()
    local inst = CreateEntity()

    inst.entity:AddTransform()
    inst.entity:AddAnimState()
    inst.entity:AddNetwork()

    MakeInventoryPhysics(inst)

    -- Vanilla fallback build for the cup. Replace once anim/ttea.zip ships.
    inst.AnimState:SetBank("plate_food")
    inst.AnimState:SetBuild("plate_food")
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

    inst:AddComponent("edible")
    inst.components.edible.foodtype             = FOODTYPE.GOODIES
    inst.components.edible.healthvalue          = TUNING.TEA_HEALTH
    inst.components.edible.hungervalue          = TUNING.TEA_HUNGER
    inst.components.edible.sanityvalue          = TUNING.TEA_SANITY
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

return Prefab("ttea", fn, assets, prefabs)
