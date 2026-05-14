local assets = {
    -- World-model build: our own single-frame Spriter build with the tealeaf.png art.
    -- Compiled from exported/ttea_leaf/ttea_leaf.scml by autocompiler -> anim/ttea_leaf.zip.
    Asset("ANIM", "anim/ttea_leaf.zip"),

    -- Inventory icon (built from tealeaf.png by tools/build_assets.py).
    Asset("ATLAS", "images/inventoryimages/ttea_leaf.xml"),
    Asset("IMAGE", "images/inventoryimages/ttea_leaf.tex"),
}

local prefabs = { "spoiled_food" }

local function fn()
    local inst = CreateEntity()

    inst.entity:AddTransform()
    inst.entity:AddAnimState()
    inst.entity:AddNetwork()

    MakeInventoryPhysics(inst)

    -- Our own build/bank, single-frame "idle" animation pointing at the leaf art.
    inst.AnimState:SetBank("ttea_leaf")
    inst.AnimState:SetBuild("ttea_leaf")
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
    -- Bind the GUI to our atlas (otherwise DST falls back to the vanilla master atlas
    -- `images/inventoryimages4.xml` and logs `Could not find region 'ttea_leaf.tex'`).
    inst.components.inventoryitem.atlasname = "images/inventoryimages/ttea_leaf.xml"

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
