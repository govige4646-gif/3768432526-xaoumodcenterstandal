-- Xaou world and item tools. Player-facing APIs only; no probe code.

Xaou_WorldToolsState = Xaou_WorldToolsState or {
    AutoStorage = false,
    NoFog = false,
    SelectedItem = nil,
}

local XaouWorldTools = GameMain:NewMod("Xaou_WorldTools")

local function show(text)
    if Xaou_LocalizeText then text = Xaou_LocalizeText(text) end
    pcall(function() world:ShowMsgBox(tostring(text or "")) end)
end

local function csharp_count(list)
    if list == nil then return 0 end
    local count = 0
    pcall(function() count = tonumber(list.Count) or 0 end)
    return count
end

local function csharp_item(list, index)
    local value = nil
    pcall(function() value = list:get_Item(index) end)
    if value == nil then pcall(function() value = list[index] end) end
    return value
end

local function item_name(item)
    local name = "物品"
    pcall(function() name = tostring(item:GetName()) end)
    return name
end

local function item_count(item)
    if item == nil then return 0 end
    local count = nil
    pcall(function() count = tonumber(item.Count) end)
    if count == nil or count < 1 then
        pcall(function() count = tonumber(item.FreeCount) end)
    end
    return count or 0
end

local function run_item(item, action)
    if item == nil then return false, "请先选择地面上的物品" end

    if action == "double" then
        local count = item_count(item)
        if count < 1 then return false, "无法读取该物品的数量" end

        -- Mobile XLua can expose callable methods through ':' while a field lookup
        -- such as item.ChangeCount still returns nil. Invoke it directly instead.
        local ok, err = pcall(function() item:ChangeCount(count * 2) end)
        if not ok then
            ok, err = pcall(function() item:ChangeCount(count * 2, false) end)
        end
        if not ok then
            return false, "增加数量物品失败\n" .. tostring(err)
        end
        return true, "物品数量×2 成功\n" .. item_name(item)
    end

    if action == "youcui" then
        if item.SoulCrystalYouPowerUp == nil then return false, "该物品不支持炼妖" end
        if item.Rate ~= nil and tonumber(item.Rate) >= 12 then return false, "该物品已达最高品阶" end
        item:SoulCrystalYouPowerUp(100)
        return true, "炼妖成功\n" .. item_name(item)
    end

    if action == "lingcui" then
        if item.SoulCrystalLingPowerUp == nil then return false, "该物品不支持炼灵" end
        item:SoulCrystalLingPowerUp(100)
        return true, "炼灵成功\n" .. item_name(item)
    end

    if action == "full_ling" then
        if item.AddLing == nil or item.MaxLing == nil or item.LingV == nil then
            return false, "该物品没有灵力栏位"
        end
        local need = math.max(0, (tonumber(item.MaxLing) or 0) - (tonumber(item.LingV) or 0))
        item:AddLing(need)
        return true, "灵力充满\n" .. item_name(item)
    end

    if action == "tribulation" then
        if item.Fabao == nil or item.Fabao.AddGodCount == nil then
            return false, "仅限法宝使用"
        end
        for _ = 1, 36 do item.Fabao:AddGodCount(1) end
        return true, "法宝天劫×36 成功\n" .. item_name(item)
    end

    return false, "未找到指令物品"
end

function Xaou_WorldTools_RunItem(action, item)
    item = item or Xaou_WorldToolsState.SelectedItem
    local ok, success, message = pcall(function()
        local result, reason = run_item(item, action)
        return result, reason
    end)
    if not ok then show("执行失败\n" .. tostring(success)); return false end
    show(message)
    return success == true
end

function Xaou_WorldTools_UnlockMap()
    local ok, err = pcall(function() CS.XiaWorld.PlacesMgr.Instance:UnlockAll() end)
    show(ok and "地图全部地点已开启" or ("地图打开失败\n" .. tostring(err)))
    return ok
end

function Xaou_WorldTools_SetNoFog(enabled, quiet)
    enabled = enabled == true
    local ok, err = pcall(function()
        CS.GameMain.Instance.NoFog = enabled
        if CS.MapRender.Instance ~= nil and CS.MapRender.Instance.Fog ~= nil then
            CS.MapRender.Instance.Fog.enabled = not enabled
        end
        Xaou_WorldToolsState.NoFog = enabled
    end)
    if quiet ~= true then
        show(ok and (enabled and "地图迷雾已关闭" or "地图迷雾已开启") or ("切换迷雾失败\n" .. tostring(err)))
    end
    return ok
end

function Xaou_WorldTools_ToggleFog()
    return Xaou_WorldTools_SetNoFog(not Xaou_WorldToolsState.NoFog)
end

function Xaou_WorldTools_SetTime(hour, label)
    local value = tonumber(hour) or 6
    local ok, err = pcall(function()
        local helper = GameMain:GetMod("BuildModeHelper")
        if helper == nil then error("BuildModeHelper not found") end
        helper:ChangeTime(value)
    end)
    show(ok and ("时间" .. tostring(label or value) .. "已设") or ("更改时间失败\n" .. tostring(err)))
    return ok
end

function Xaou_WorldTools_SetSeason(day, label)
    local ok, err = pcall(function()
        local helper = GameMain:GetMod("BuildModeHelper")
        if helper == nil or helper.ChangeDay == nil then error("未找到 BuildModeHelper.ChangeDay") end
        helper:ChangeDay(tonumber(day))
    end)
    show(ok and ("季节" .. tostring(label or "所选季节") .. "已设") or ("更改季节失败\n" .. tostring(err)))
    return ok
end

function Xaou_WorldTools_SetWeather(weather, label)
    local ok, err = pcall(function()
        if weather == "Clear" then
            World.Weather:ClearAllWeather()
        else
            local helper = GameMain:GetMod("BuildModeHelper")
            if helper == nil or helper.ChangeWeather == nil then error("未找到 BuildModeHelper.ChangeWeather") end
            helper:ChangeWeather(tostring(weather))
        end
    end)
    show(ok and ("天气" .. tostring(label or weather) .. "已设") or ("更改天气失败\n" .. tostring(err)))
    return ok
end

local function find_sleeve_building()
    local list = nil
    pcall(function() list = CS.XiaWorld.ThingMgr.Instance:GetThingList(CS.XiaWorld.g_emThingType.Building) end)
    if list == nil then pcall(function() list = ThingMgr:GetThingList(g_emThingType.Building) end) end
    for i = 0, csharp_count(list) - 1 do
        local building = csharp_item(list, i)
        local def_name = nil
        pcall(function() def_name = tostring(building.def.Name) end)
        if def_name == "Building_SleeveSpace" then return building end
    end
    return nil
end

function Xaou_WorldTools_CollectSpaceRingNow(quiet)
    local building = find_sleeve_building()
    if building == nil then
        if not quiet then show("未找到正在运作的小世界建筑") end
        return false
    end
    local working = false
    pcall(function() working = building.BuildingState == g_emBuildingState.Working end)
    if not working then
        if not quiet then show("小世界建筑尚未运作") end
        return false
    end
    local key = nil
    pcall(function() key = building.Key end)
    local ok, err = pcall(function() Map:CollectToRemoteStorage(key) end)
    if not quiet then show(ok and "已指令收纳进空间仓库" or ("自动收纳失败\n" .. tostring(err))) end
    return ok
end

function Xaou_WorldTools_ToggleAutoStorage()
    Xaou_WorldToolsState.AutoStorage = not Xaou_WorldToolsState.AutoStorage
    if Xaou_WorldToolsState.AutoStorage then Xaou_WorldTools_CollectSpaceRingNow(true) end
    show(Xaou_WorldToolsState.AutoStorage and "已开启自动收纳进空间仓库" or "已关闭自动收纳")
    return Xaou_WorldToolsState.AutoStorage
end

function Xaou_WorldTools_OpenForItem(item)
    Xaou_WorldToolsState.SelectedItem = item
    if Xaou_OpenWorldToolsWindow ~= nil then return Xaou_OpenWorldToolsWindow(item, "item") end
    show("未找到世界工具窗口")
    return false
end

function XaouWorldTools:AddItemButton(item)
    if item == nil then return end
    local is_item = false
    pcall(function() is_item = item.ThingType == g_emThingType.Item end)
    if not is_item then return end
    pcall(function() item:RemoveBtnData("倍2") end)
    item:AddBtnData(
        "倍2",
        "res/Sprs/ui/icon_hand",
        "Xaou_WorldTools_OpenForItem(bind)",
        "数量×2、炼妖、补充灵力与增加法宝天劫，作用于所选物品",
        nil
    )
end

function XaouWorldTools:OnEnter()
    self._autoTimer = 0
    local event = GameMain:GetMod("_Event")
    if event ~= nil then
        event:RegisterEvent(g_emEvent.SelectItem, function(_, item)
            Xaou_WorldToolsState.SelectedItem = item
            self:AddItemButton(item)
        end, "Xaou_WorldTools_SelectItem")
    end
    if Xaou_WorldToolsState.NoFog then Xaou_WorldTools_SetNoFog(true, true) end
end

function XaouWorldTools:OnStep(dt)
    if not Xaou_WorldToolsState.AutoStorage then return end
    self._autoTimer = (self._autoTimer or 0) + (tonumber(dt) or 0)
    if self._autoTimer < 2 then return end
    self._autoTimer = 0
    Xaou_WorldTools_CollectSpaceRingNow(true)
end

function XaouWorldTools:OnSave()
    return { AutoStorage = Xaou_WorldToolsState.AutoStorage == true, NoFog = Xaou_WorldToolsState.NoFog == true }
end

function XaouWorldTools:OnLoad(data)
    data = data or {}
    Xaou_WorldToolsState.AutoStorage = data.AutoStorage == true
    Xaou_WorldToolsState.NoFog = data.NoFog == true
end

function XaouWorldTools:OnAfterLoad()
    if Xaou_WorldToolsState.NoFog then Xaou_WorldTools_SetNoFog(true, true) end
end

function XaouWorldTools:NeedSyncData() return false end
