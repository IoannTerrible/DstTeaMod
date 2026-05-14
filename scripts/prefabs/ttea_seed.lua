-- Tea seed: an inventory item that can be deployed on the ground to spawn a
-- ttea_plant. Source: feeding a cooked `ttea` to a bird in a cage drops 4 of
-- these (hook in modmain.lua).

local assets = {
    Asset("ANIM",  "anim/ttea_leaf.zip"),  -- reuse leaf build, scaled small
    Asset("ATLAS", "images/inventoryimages/ttea_seed.xml"),
    Asset("IMAGE", "images/inventoryimages/ttea_seed.tex"),
}

local prefabs = { "ttea_plant" }

local function ondeploy(inst, pt, deployer)
    local plant = SpawnPrefab("ttea_plant")
    if plant ~= nil then
        plant.Transform:SetPosition(pt:Get())
        plant.SoundEmitter:PlaySound("dontstarve/wilson/plant_tree")
    end
    if inst.components.stackable ~= nil then
        inst.components.stackable:Get():Remove()
    else
        inst:Remove()
    end
end

local function fn()
    local inst = CreateEntity()

    inst.entity:AddTransform()
    inst.entity:AddAnimState()
    inst.entity:AddNetwork()
    inst.entity:AddSoundEmitter()

    MakeInventoryPhysics(inst)

    inst.AnimState:SetBank("ttea_leaf")
    inst.AnimState:SetBuild("ttea_leaf")
    inst.AnimState:PlayAnimation("idle")
    inst.AnimState:SetScale(0.45, 0.45)   -- look like a small seed

    inst:AddTag("ttea_seed")
    inst:AddTag("deployedplant")          -- hides the seed if planted on bad tile (defensive)

    MakeInventoryFloatable(inst, "small", 0.05)

    inst.entity:SetPristine()
    if not TheWorld.ismastersim then
        return inst
    end

    inst:AddComponent("inspectable")

    inst:AddComponent("stackable")
    inst.components.stackable.maxsize = TUNING.TTEA_LEAF_STACK

    inst:AddComponent("inventoryitem")
    inst.components.inventoryitem.atlasname = "images/inventoryimages/ttea_seed.xml"

    inst:AddComponent("deployable")
    inst.components.deployable.ondeploy = ondeploy
    inst.components.deployable:SetDeployMode(DEPLOYMODE.PLANT)

    inst:AddComponent("tradable")
    MakeHauntableLaunch(inst)

    return inst
end

return Prefab("ttea_seed", fn, assets, prefabs)
