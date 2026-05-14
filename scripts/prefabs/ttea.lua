local assets = {
    -- World-model build: our own single-frame Spriter build with the icon.png art.
    -- Compiled from exported/ttea/ttea.scml by autocompiler -> anim/ttea.zip.
    Asset("ANIM", "anim/ttea.zip"),

    -- Inventory icon (built from icon.png by tools/build_assets.py — same art as the modicon).
    Asset("ATLAS", "images/inventoryimages/ttea.xml"),
    Asset("IMAGE", "images/inventoryimages/ttea.tex"),
}

local prefabs = { "spoiled_food" }

local function fn()
    local inst = CreateEntity()

    inst.entity:AddTransform()
    inst.entity:AddAnimState()
    inst.entity:AddNetwork()

    MakeInventoryPhysics(inst)

    -- Our own build/bank, single-frame "idle" animation pointing at the teapot art.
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
    -- Bind the GUI to our atlas (otherwise DST falls back to the vanilla master atlas).
    inst.components.inventoryitem.atlasname = "images/inventoryimages/ttea.xml"

    -- Cooked dishes don't stack in vanilla DST. We override that — tea stacks up to 20.
    inst:AddComponent("stackable")
    inst.components.stackable.maxsize = TUNING.TEA_STACK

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
