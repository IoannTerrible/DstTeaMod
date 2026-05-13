local assets = {
    -- Vanilla fallback build until anim/ttea_leaf.zip exists (Spriter export).
    -- Asset("ANIM",  "anim/ttea_leaf.zip"),
    -- Inventory icon placeholders — uncomment after TexTool conversion:
    -- Asset("ATLAS", "images/inventoryimages/ttea_leaf.xml"),
    -- Asset("IMAGE", "images/inventoryimages/ttea_leaf.tex"),
}

local prefabs = { "spoiled_food" }

local function fn()
    local inst = CreateEntity()

    inst.entity:AddTransform()
    inst.entity:AddAnimState()
    inst.entity:AddNetwork()

    MakeInventoryPhysics(inst)

    -- Cosmetic fallback to a vanilla build. Replace once anim/ttea_leaf.zip ships.
    inst.AnimState:SetBank("petals")
    inst.AnimState:SetBuild("petals")
    inst.AnimState:PlayAnimation("idle")

    inst:AddTag("ttea_leaf")
    inst:AddTag("veggie")

    MakeInventoryFloatable(inst, "med", 0.05, { 0.85, 0.4, 0.85 })

    inst.entity:SetPristine()
    if not TheWorld.ismastersim then
        return inst
    end

    inst:AddComponent("inspectable")

    inst:AddComponent("stackable")
    inst.components.stackable.maxsize = TUNING.TTEA_LEAF_STACK

    inst:AddComponent("inventoryitem")

    inst:AddComponent("edible")
    inst.components.edible.foodtype     = FOODTYPE.VEGGIE
    inst.components.edible.healthvalue  = TUNING.TTEA_LEAF_HEALTH
    inst.components.edible.hungervalue  = TUNING.TTEA_LEAF_HUNGER
    inst.components.edible.sanityvalue  = TUNING.TTEA_LEAF_SANITY

    inst:AddComponent("perishable")
    inst.components.perishable:SetPerishTime(TUNING.TTEA_LEAF_PERISH_TIME)
    inst.components.perishable:StartPerishing()
    inst.components.perishable.onperishreplacement = "spoiled_food"

    inst:AddComponent("tradable")

    MakeHauntableLaunch(inst)

    return inst
end

return Prefab("ttea_leaf", fn, assets, prefabs)
