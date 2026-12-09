-- Unified Xaou item, world, climate and special-building menu.

local XWT_View = nil
local XWT_Section = "world"
local XWT_Item = nil

local sections = {
    climate = {
        title = "时间 / 季节 / 天气",
        description = "选择时段，或打开季节与天气设置页",
        actions = {
            {"清晨", "time_morning"}, {"正午", "time_noon"},
            {"傍晚", "time_evening"}, {"夜晚", "time_night"},
            {"选择季节", "open_season"}, {"选择天气", "open_weather"},
        },
    },
    item = {
        title = "物品工具",
        description = "先选择地面的物品，再打开 Xaou 工具使用这些指令",
        actions = {
            {"物品数量×2", "item_double"},
            {"炼妖/提升品阶", "item_youcui"},
            {"炼灵", "item_lingcui"},
            {"灵力充满", "item_full_ling"},
            {"法宝天劫×36", "item_tribulation"},
        },
    },
    world = {
        title = "世界工具",
        description = "控制地图、迷雾与自动收纳",
        actions = {
            {"开启/关闭自动收纳", "toggle_auto"},
            {"立即收纳进库", "collect_now"},
        },
    },
    season = {
        title = "选择季节",
        description = "将世界日期移动到所选季节的起点",
        actions = {
            {"春季", "spring"}, {"夏季", "summer"},
            {"秋季", "autumn"}, {"冬季", "winter"},
        },
    },
    weather = {
        title = "选择天气",
        description = "通过游戏 BuildModeHelper 更改当前天气",
        actions = {
            {"晴朗", "weather_clear"}, {"小雨/小雪", "weather_light"},
            {"大雨/大雪", "weather_heavy"}, {"沙尘暴", "weather_dust"},
            {"永夜", "weather_night"}, {"雷暴", "weather_lightning"},
        },
    },
    building = {
        title = "Xaou 特殊建筑",
        description = "从特殊建筑分类中建造，再选择建筑使用其专属按钮",
        actions = {
            {"控温炉", "building_temp"},
            {"灵力传输法阵", "building_qi"},
        },
    },
}

local function child(view, name)
    local value = nil; pcall(function() value = view:GetChild(name) end); return value
end
local function set_text(obj, value)
    if obj == nil then return end
    if Xaou_LocalizeText then value = Xaou_LocalizeText(value) end
    pcall(function() obj.text = tostring(value or "") end)
    pcall(function() obj.title = tostring(value or "") end)
end
local function set_visible(obj, value)
    if obj == nil then return end
    pcall(function() obj.visible = value == true end)
    pcall(function() obj.touchable = value == true end)
end
local function show(text)
    if Xaou_LocalizeText then text = Xaou_LocalizeText(text) end
    pcall(function() world:ShowMsgBox(tostring(text)) end)
end

function Xaou_CloseWorldToolsWindow()
    if XWT_View ~= nil then
        pcall(function() XWT_View:RemoveFromParent() end)
        pcall(function() XWT_View:Dispose() end)
        XWT_View = nil
    end
end

local function run(action)
    local item_actions = {
        item_double = "double", item_youcui = "youcui", item_lingcui = "lingcui",
        item_full_ling = "full_ling", item_tribulation = "tribulation",
    }
    if item_actions[action] then return Xaou_WorldTools_RunItem(item_actions[action], XWT_Item) end
    if action == "unlock_map" then return Xaou_WorldTools_UnlockMap() end
    if action == "toggle_fog" then return Xaou_WorldTools_ToggleFog() end
    if action == "toggle_auto" then return Xaou_WorldTools_ToggleAutoStorage() end
    if action == "collect_now" then return Xaou_WorldTools_CollectSpaceRingNow(false) end
    if action == "time_morning" then return Xaou_WorldTools_SetTime(5, "清晨") end
    if action == "time_noon" then return Xaou_WorldTools_SetTime(11, "正午") end
    if action == "time_evening" then return Xaou_WorldTools_SetTime(17, "傍晚") end
    if action == "time_night" then return Xaou_WorldTools_SetTime(1, "夜晚") end
    if action == "spring" then return Xaou_WorldTools_SetSeason(14, "春季") end
    if action == "summer" then return Xaou_WorldTools_SetSeason(42, "夏季") end
    if action == "autumn" then return Xaou_WorldTools_SetSeason(75, "秋季") end
    if action == "winter" then return Xaou_WorldTools_SetSeason(98, "冬季") end
    if action == "weather_clear" then return Xaou_WorldTools_SetWeather("Clear", "晴朗") end
    if action == "weather_light" then return Xaou_WorldTools_SetWeather("LightRain", "小雨/小雪") end
    if action == "weather_heavy" then return Xaou_WorldTools_SetWeather("HeavyRain", "大雨/大雪") end
    if action == "weather_dust" then return Xaou_WorldTools_SetWeather("DustStorm", "沙尘暴") end
    if action == "weather_night" then return Xaou_WorldTools_SetWeather("PermanentNight", "永夜") end
    if action == "weather_lightning" then return Xaou_WorldTools_SetWeather("LightningStorm", "雷暴") end
    if action == "building_temp" then return show("从特殊建筑分类建造 '控温炉'\n然后选择该建筑，点击设定温度") end
    if action == "building_qi" then return show("从特殊建筑分类建造 '灵力传输法阵'\n然后选择该建筑，点击获取灵力或补充灵力") end
end

local function refresh(view)
    local section = sections[XWT_Section] or sections.world
    set_text(child(view, "title"), "世界与物品工具")
    set_text(child(view, "subtitle"), "Xaou 为游戏原版系统提供的辅助工具")
    set_text(child(view, "npcName"), XWT_Item and "正在处理所选物品" or "公共工具")
    set_text(child(view, "npcStatus"), "迷雾: " .. (Xaou_WorldToolsState.NoFog and "关闭" or "开启") .. "  |  自动收纳: " .. (Xaou_WorldToolsState.AutoStorage and "开启" or "关闭"))
    set_text(child(view, "brand"), "开发者: Xaou009")
    set_visible(child(view, "npcPortrait"), false)
    set_visible(child(view, "menuPanel"), false)
    set_visible(child(view, "menuQuick"), false)
    set_visible(child(view, "menuNpc"), false)
    set_visible(child(view, "menuBook"), false)
    set_visible(child(view, "menuWorld"), false)
    set_visible(child(view, "menuDeveloper"), false)
    set_text(child(view, "sectionTitle"), section.title)
    set_text(child(view, "description"), section.description)
    for i = 1, 8 do
        local button = child(view, "feature" .. tostring(i))
        local data = section.actions[i]
        set_visible(button, data ~= nil)
        if data ~= nil then set_text(button, data[1]) end
    end
    set_text(child(view, "btnLanguage"), "返回 Mod 中心")
end

function Xaou_OpenWorldToolsWindow(item, section)
    Xaou_CloseWorldToolsWindow()
    XWT_Item = item or Xaou_WorldToolsState.SelectedItem
    XWT_Section = section or "world"
    local pkg = UIPackage or (CS.FairyGUI and CS.FairyGUI.UIPackage)
    local root = (GRoot and GRoot.inst) or (CS.FairyGUI and CS.FairyGUI.GRoot.inst)
    if pkg == nil or root == nil then return false, "FairyGUI/GRoot not found" end
    pcall(function() pkg.AddPackage("UI/XaoCtr") end)
    local view = nil
    local ok, err = pcall(function() view = pkg.CreateObject("XaoCtr", "XaouModCenterWindow") end)
    if not ok or view == nil then return false, tostring(err or "CreateObject returned nil") end
    XWT_View = view
    root:AddChild(view)
    view.x = (root.width - view.width) / 2
    view.y = (root.height - view.height) / 2

    local close = child(view, "btnClose"); if close then close.onClick:Add(Xaou_CloseWorldToolsWindow) end
    local menus = {{"menuQuick", "item"}, {"menuNpc", "world"}, {"menuBook", "season"}, {"menuWorld", "weather"}, {"menuDeveloper", "building"}}
    for _, data in ipairs(menus) do
        local section_key = data[2]
        local button = child(view, data[1])
        if button then button.onClick:Add(function() XWT_Section = section_key; refresh(view) end) end
    end
    for i = 1, 8 do
        local index = i
        local button = child(view, "feature" .. tostring(i))
        if button then button.onClick:Add(function()
            local current = sections[XWT_Section]
            local data = current and current.actions[index]
            if data then
                if data[2] == "open_season" then
                    XWT_Section = "season"
                elseif data[2] == "open_weather" then
                    XWT_Section = "weather"
                else
                    run(data[2])
                end
                refresh(view)
            end
        end) end
    end
    local back = child(view, "btnLanguage")
    if back then back.onClick:Add(function()
        Xaou_CloseWorldToolsWindow()
        if Xaou_OpenStandaloneModCenter then Xaou_OpenStandaloneModCenter(Xaou_CurrentNpcTarget) end
    end) end
    refresh(view)
    return true
end
