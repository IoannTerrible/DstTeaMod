-- Tea plant: spawns small, grows for TTEA_PLANT_GROW_TIME seconds, becomes
-- harvestable, drops 2..3 ttea_leaf when picked, then removes itself.
-- (One-shot — replant a seed to grow more.)

local assets = {
    Asset("ANIM",  "anim/ttea_leaf.zip"),  -- reuse leaf build
}

local prefabs = { "ttea_leaf" }

local function on_picked(inst, picker, loot)
    -- Lootdropper/pickable handles loot delivery via numtoharvest below.
    -- We just disappear after one pick.
    inst:DoTaskInTime(0, function() inst:Remove() end)
end

local function become_ready(inst)
    inst.AnimState:SetScale(1.0, 1.0)
    if inst.components.pickable ~= nil then
        inst.components.pickable.canbepicked = true
    end
    inst:AddTag("ttea_plant_ready")
end

local function fn()
    local inst = CreateEntity()

    inst.entity:AddTransform()
    inst.entity:AddAnimState()
    inst.entity:AddNetwork()
    inst.entity:AddSoundEmitter()

    inst.AnimState:SetBank("ttea_leaf")
    inst.AnimState:SetBuild("ttea_leaf")
    inst.AnimState:PlayAnimation("idle")
    inst.AnimState:SetScale(0.5, 0.5)   -- starts small

    inst:AddTag("plant")
    inst:AddTag("ttea_plant")
    inst:AddTag("structure")            -- so player can't walk through

    MakeObstaclePhysics(inst, 0.25)

    inst.entity:SetPristine()
    if not TheWorld.ismastersim then
        return inst
    end

    inst:AddComponent("inspectable")

    inst:AddComponent("pickable")
    inst.components.pickable:SetUp("ttea_leaf", 0)
    inst.components.pickable.numtoharvest = math.random(TUNING.TTEA_PLANT_LEAVES_MIN, TUNING.TTEA_PLANT_LEAVES_MAX)
    inst.components.pickable.canbepicked = false   -- not yet — wait for grow
    inst.components.pickable.onpickedfn = on_picked

    -- Defensive: explicit lootdropper for ash if burned, etc.
    inst:AddComponent("lootdropper")

    inst:AddComponent("workable")
    inst.components.workable:SetWorkAction(ACTIONS.DIG)
    inst.components.workable:SetWorkLeft(1)
    inst.components.workable:SetOnFinishCallback(function(inst, digger)
        -- Dug up — drop 1 seed back to the player
        local seed = SpawnPrefab("ttea_seed")
        if seed ~= nil and digger ~= nil and digger.components.inventory ~= nil then
            digger.components.inventory:GiveItem(seed)
        end
        inst:Remove()
    end)

    -- Grow timer
    inst:DoTaskInTime(TUNING.TTEA_PLANT_GROW_TIME, become_ready)

    MakeHauntableLaunchAndIgnite(inst)

    return inst
end

return Prefab("ttea_plant", fn, assets, prefabs)
