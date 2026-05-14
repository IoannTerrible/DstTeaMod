-- WX-78 Tea Circuit (proper circuit slot integration, v1.3).
--
-- The module installs into a WX-78 circuit slot via the upgrademodule component
-- (the same component vanilla wx78module_* prefabs use). When installed, a
-- periodic task runs every TUNING.WX78MODULE_TTEA_TICK_TIME seconds. If WX has
-- TUNING.WX78MODULE_TTEA_LEAVES_NEEDED leaves AND is not in a busy state, the
-- task consumes the leaves and drives WX into the "wx_brew_ttea" stategraph
-- state (registered in modmain.lua, mirroring wx_bake). At frame 46 of that
-- state the brewed ttea is dropped into WX's inventory.
--
-- The module is consumed at the same rate as vanilla circuits via finiteuses,
-- with TUNING.WX78_MODULE_USES total uses and TUNING.WX78_MODULE_CONSUMPTION
-- per uninstall.

local assets = {
    Asset("ANIM",  "anim/ttea_leaf.zip"),  -- placeholder build until a dedicated chip SCML is authored
    Asset("ATLAS", "images/inventoryimages/wx78module_ttea.xml"),
    Asset("IMAGE", "images/inventoryimages/wx78module_ttea.tex"),
}

local prefabs = { "ttea" }

-- ---------------------------------------------------------------------------
-- Inventory helpers
-- ---------------------------------------------------------------------------

local function count_leaves(owner)
    if owner == nil or owner.components.inventory == nil then return 0, {} end
    local total = 0
    local items = owner.components.inventory:FindItems(function(it)
        return it.prefab == "ttea_leaf"
    end)
    for _, item in ipairs(items) do
        total = total + (item.components.stackable ~= nil and item.components.stackable:StackSize() or 1)
    end
    return total, items
end

local function consume_leaves(items, amount)
    local consumed = 0
    for _, item in ipairs(items) do
        if consumed >= amount then break end
        if item.components.stackable ~= nil then
            local stack = item.components.stackable:StackSize()
            local take = math.min(stack, amount - consumed)
            for i = 1, take do
                local single = item.components.stackable:Get(1)
                if single ~= nil then single:Remove() end
            end
            consumed = consumed + take
        else
            item:Remove()
            consumed = consumed + 1
        end
    end
    return consumed
end

-- ---------------------------------------------------------------------------
-- Periodic brew tick
-- ---------------------------------------------------------------------------

local function ttea_brew_tick(inst, wx)
    if wx == nil or not wx:IsValid() then return end
    if wx.components.inventory == nil then return end
    -- Guard: don't interrupt an existing action
    if wx.sg ~= nil and wx.sg:HasStateTag("busy") then return end

    local total, items = count_leaves(wx)
    if total < TUNING.WX78MODULE_TTEA_LEAVES_NEEDED then return end

    if consume_leaves(items, TUNING.WX78MODULE_TTEA_LEAVES_NEEDED) < TUNING.WX78MODULE_TTEA_LEAVES_NEEDED then
        return
    end

    if wx.sg ~= nil then
        -- The state spawns ttea at frame 46 (see modmain.lua AddStategraphState).
        wx.sg:GoToState("wx_brew_ttea")
    else
        -- Fallback for any future edge case where the stategraph isn't available.
        local tea = SpawnPrefab("ttea")
        if tea ~= nil then
            wx.components.inventory:GiveItem(tea)
        end
    end
end

-- ---------------------------------------------------------------------------
-- Module activate / deactivate
-- ---------------------------------------------------------------------------

local function ttea_activate(inst, wx, isloading)
    if inst._ttea_task ~= nil then inst._ttea_task:Cancel() end
    inst._ttea_task = inst:DoPeriodicTask(TUNING.WX78MODULE_TTEA_TICK_TIME, function()
        ttea_brew_tick(inst, wx)
    end)
end

local function ttea_deactivate(inst, wx)
    if inst._ttea_task ~= nil then
        inst._ttea_task:Cancel()
        inst._ttea_task = nil
    end
end

-- ---------------------------------------------------------------------------
-- Prefab construction
-- ---------------------------------------------------------------------------

local function fn()
    local inst = CreateEntity()

    inst.entity:AddTransform()
    inst.entity:AddAnimState()
    inst.entity:AddNetwork()

    MakeInventoryPhysics(inst)

    inst.AnimState:SetBank("ttea_leaf")
    inst.AnimState:SetBuild("ttea_leaf")
    inst.AnimState:PlayAnimation("idle")
    inst.AnimState:SetScale(0.6, 0.6)

    inst:AddTag("wx78module")
    inst:AddTag("ttea_circuit")

    MakeInventoryFloatable(inst, "med", 0.05)

    -- Client-side info, mirrors the pattern in vanilla scripts/prefabs/wx78_modules.lua.
    -- The values come from the module definition registered in modmain.lua.
    if TTeaMod ~= nil and TTeaMod.MODULE_TTEA_DEF ~= nil then
        inst._netid = TTeaMod.MODULE_TTEA_DEF.module_netid
        inst._slots = TTeaMod.MODULE_TTEA_DEF.slots
        inst._type  = TTeaMod.MODULE_TTEA_DEF.type
    end

    inst.entity:SetPristine()
    if not TheWorld.ismastersim then return inst end

    inst:AddComponent("inspectable")

    inst:AddComponent("inventoryitem")
    inst.components.inventoryitem.atlasname = "images/inventoryimages/wx78module_ttea.xml"

    -- upgrademodule binds this prefab to a WX-78 circuit slot.
    inst:AddComponent("upgrademodule")
    inst.components.upgrademodule:SetRequiredSlots(1)
    inst.components.upgrademodule:SetType(CIRCUIT_BARS.ALPHA)
    inst.components.upgrademodule.onactivatedfn   = ttea_activate
    inst.components.upgrademodule.ondeactivatedfn = ttea_deactivate

    -- Modules wear out like vanilla.
    inst:AddComponent("finiteuses")
    inst.components.finiteuses:SetMaxUses(TUNING.WX78_MODULE_USES)
    inst.components.finiteuses:SetUses(TUNING.WX78_MODULE_USES)
    inst.components.finiteuses:SetOnFinished(inst.Remove)

    MakeHauntableLaunch(inst)

    return inst
end

return Prefab("wx78module_ttea", fn, assets, prefabs)
