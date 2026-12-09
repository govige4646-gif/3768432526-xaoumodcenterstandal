-- Xaou Boss Summon Window for FairyGUI
-- FGUI Package: XaoCtr
-- FGUI Component: BossSummon
--
-- Object names used:
--   card1_name, card1_Desc, card_btn1
--   card2_name, card2_Desc, card_btn2
--   card3_name, card3_Desc, card_btn13  -- 依据当前 FGUI 中的名称
--   btnPrevPage, btnNextpage, btnClose
--
-- 通过以下方式打开窗口:
--   Xaou_OpenBossSummonWindow()

local Xaou_Boss_View = nil
local Xaou_Boss_Page = 1
local Xaou_Boss_Unpack = table.unpack or unpack

local Xaou_Boss_List = {
    {
        name = "青龙",
        bossId = "Boss_Long",
        desc = "龙系首领/召唤系统测试\n用于测试按钮与战斗",
    },
    {
        name = "火凤",
        bossId = "Boss_Feng",
        desc = "火系首领/适合测试战斗效果\n通过 GameUlt.CallBoss 召唤",
    },
    {
        name = "烛龙",
        bossId = "Boss_Zhulong",
        desc = "高级测试首领\n若 ID 与游戏版本不符，可能无法召唤",
    },

    -- 页 2
    {
        name = "飞廉灾兽",
        kind = "godAnimal",
        bossId = "Fei",
        desc = "通过 Map:AddGodAnimal 召唤神兽飞廉\n与 CallBoss 使用不同系统",
    },
    {
        name = "精英敌人",
        kind = "elite",
        bossId = "EliteEnemy",
        desc = "在地图边缘生成精英敌人\n适合一般战斗测试",
    },
    {
        name = "测试消息",
        kind = "test",
        bossId = "TEST",
        desc = "仅测试按钮\n点击后显示消息，不真正召唤首领",
    },

    -- 第3页，以备将来新增
    {
        name = "空位1",
        kind = "test",
        bossId = "EMPTY_1",
        desc = "为将来新增首领预留",
    },
    {
        name = "空位2",
        kind = "test",
        bossId = "EMPTY_2",
        desc = "为将来新增首领预留",
    },
    {
        name = "空位3",
        kind = "test",
        bossId = "EMPTY_3",
        desc = "为将来新增首领预留",
    },
}
local function Xaou_Boss_ShowMsg(msg)
    if Xaou_LocalizeText then msg = Xaou_LocalizeText(msg) end
    pcall(function()
        if world ~= nil then world:ShowMsgBox(tostring(msg)) end
    end)
    pcall(function()
        if CS ~= nil and CS.XiaWorld ~= nil and CS.XiaWorld.UI ~= nil then
            CS.XiaWorld.UI.InGameUI.Instance:ShowMsg(tostring(msg))
        end
    end)
end

local function Xaou_Boss_UIPackage()
    if UIPackage ~= nil then return UIPackage end
    if CS ~= nil and CS.FairyGUI ~= nil then return CS.FairyGUI.UIPackage end
    return nil
end

local function Xaou_Boss_GRoot()
    if GRoot ~= nil then return GRoot.inst end
    if CS ~= nil and CS.FairyGUI ~= nil and CS.FairyGUI.GRoot ~= nil then
        return CS.FairyGUI.GRoot.inst
    end
    return nil
end

local function Xaou_Boss_SetText(obj, text)
    if obj == nil then return end
    if Xaou_LocalizeText then text = Xaou_LocalizeText(text) end
    pcall(function() obj.text = tostring(text or "") end)
    pcall(function() obj.title = tostring(text or "") end)
end

local function Xaou_Boss_SetVisible(obj, flag)
    if obj == nil then return end
    pcall(function() obj.visible = flag end)
end

local function Xaou_Boss_GetIcon(data)
    if data == nil then return "" end
    if data.icon ~= nil and tostring(data.icon) ~= "" then
        return tostring(data.icon)
    end

    local icon = ""
    pcall(function()
        local mgr = NpcMgr
        if mgr == nil and CS ~= nil and CS.XiaWorld ~= nil then
            mgr = CS.XiaWorld.NpcMgr.Instance
        end
        if mgr ~= nil then
            local def = mgr:GetRaceDef(tostring(data.bossId or ""))
            if def ~= nil and def.TexPath ~= nil then icon = tostring(def.TexPath) end
        end
    end)
    return icon
end

local function Xaou_Boss_SetIcon(loader, data)
    if loader == nil then return end
    local icon = Xaou_Boss_GetIcon(data)
    pcall(function() loader.url = icon end)
    pcall(function() loader.icon = icon end)
    Xaou_Boss_SetVisible(loader, icon ~= "")
end

local function Xaou_Boss_SetTouchable(obj, flag)
    if obj == nil then return end
    pcall(function() obj.touchable = flag end)
    pcall(function() obj.enabled = flag end)
    pcall(function() obj.grayed = not flag end)
end

local function Xaou_Boss_GetChild(view, ...)
    if view == nil then return nil end
    local names = {...}
    for _, name in ipairs(names) do
        local ok, child = pcall(function() return view:GetChild(name) end)
        if ok and child ~= nil then return child end
    end
    return nil
end

function Xaou_CloseBossSummonWindow()
    if Xaou_Boss_View ~= nil then
        pcall(function() Xaou_Boss_View:RemoveFromParent() end)
        pcall(function() Xaou_Boss_View:Dispose() end)
        Xaou_Boss_View = nil
    end
end

local function Xaou_Boss_CallBoss(data)
    if data == nil then return end

    local kind = data.kind or "boss"
    local ok = false

    if kind == "test" then
        Xaou_Boss_ShowMsg("测试按钮: " .. tostring(data.name))
        return
    end

    if kind == "godAnimal" then
        if Map ~= nil and Map.AddGodAnimal ~= nil then
            ok = pcall(function()
                Map:AddGodAnimal(data.bossId, 0)
            end)
        end

        if ok then
            Xaou_Boss_ShowMsg("召唤神兽: " .. tostring(data.name))
        else
            Xaou_Boss_ShowMsg("召唤神兽失败: " .. tostring(data.name))
        end
        return
    end

    if kind == "elite" then
        if NpcMgr ~= nil and NpcMgr.CreateEliteEnemysAtSide ~= nil then
            ok = pcall(function()
                NpcMgr:CreateEliteEnemysAtSide("", CS.XiaWorld.g_emThingDir.None, Map, 0)
            end)
        end

        if ok then
            Xaou_Boss_ShowMsg("精英敌人已生成")
        else
            Xaou_Boss_ShowMsg("生成精英敌人失败")
        end
        return
    end

    if GameUlt == nil or GameUlt.CallBoss == nil then
        Xaou_Boss_ShowMsg("未找到 GameUlt.CallBoss")
        return
    end

    ok = pcall(function()
        return GameUlt.CallBoss(data.bossId, nil, nil, false)
    end)

    if ok then
        Xaou_Boss_ShowMsg("已召唤首领: " .. tostring(data.name))
    else
        Xaou_Boss_ShowMsg("召唤首领失败: " .. tostring(data.name))
    end
end

local function Xaou_Boss_Refresh(view)
    if view == nil then return end

    Xaou_Boss_SetText(Xaou_Boss_GetChild(view, "title", "txtTitle"), "召唤首领")

    local pageSize = 3
    local total = #Xaou_Boss_List
    local maxPage = math.max(1, math.ceil(total / pageSize))

    if Xaou_Boss_Page < 1 then Xaou_Boss_Page = 1 end
    if Xaou_Boss_Page > maxPage then Xaou_Boss_Page = maxPage end

    local slots = {
        {
            card = Xaou_Boss_GetChild(view, "card1"),
            icon = Xaou_Boss_GetChild(view, "card1_icon"),
            name = Xaou_Boss_GetChild(view, "card1_name"),
            desc = Xaou_Boss_GetChild(view, "card1_Desc", "card1_desc"),
            btn  = Xaou_Boss_GetChild(view, "card_btn1", "card1_btn"),
        },
        {
            card = Xaou_Boss_GetChild(view, "card2"),
            icon = Xaou_Boss_GetChild(view, "card2_icon"),
            name = Xaou_Boss_GetChild(view, "card2_name"),
            desc = Xaou_Boss_GetChild(view, "card2_Desc", "card2_desc"),
            btn  = Xaou_Boss_GetChild(view, "card_btn2", "card2_btn"),
        },
        {
            card = Xaou_Boss_GetChild(view, "card3"),
            icon = Xaou_Boss_GetChild(view, "card3_icon"),
            name = Xaou_Boss_GetChild(view, "card3_name"),
            desc = Xaou_Boss_GetChild(view, "card3_Desc", "card3_desc"),
            -- 目前 FGUI 中看到的名称是 card_btn13，故先填入
            btn  = Xaou_Boss_GetChild(view, "card_btn13", "card_btn3", "card3_btn"),
        },
    }

    for i = 1, pageSize do
        local index = (Xaou_Boss_Page - 1) * pageSize + i
        local data = Xaou_Boss_List[index]
        local slot = slots[i]

        if data ~= nil then
            Xaou_Boss_SetVisible(slot.card, true)
            Xaou_Boss_SetIcon(slot.icon, data)
            Xaou_Boss_SetText(slot.name, data.name)
            Xaou_Boss_SetText(slot.desc, data.desc)
            Xaou_Boss_SetText(slot.btn, "召唤首领")
            Xaou_Boss_SetTouchable(slot.btn, true)

            if slot.btn ~= nil then
                slot.btn.data = data
            end
        else
            Xaou_Boss_SetVisible(slot.card, false)
            Xaou_Boss_SetIcon(slot.icon, nil)
            Xaou_Boss_SetText(slot.name, "")
            Xaou_Boss_SetText(slot.desc, "")
            Xaou_Boss_SetText(slot.btn, "")
            Xaou_Boss_SetTouchable(slot.btn, false)
            if slot.btn ~= nil then
                slot.btn.data = nil
            end
        end
    end

    local txtPage = Xaou_Boss_GetChild(view, "txtPage", "pageText")
    Xaou_Boss_SetText(txtPage, tostring(Xaou_Boss_Page) .. "/" .. tostring(maxPage))
end

local function Xaou_Boss_BindCardButton(view, btnNameList)
    local btn = Xaou_Boss_GetChild(view, Xaou_Boss_Unpack(btnNameList))
    if btn == nil then return end

    Xaou_Boss_SetTouchable(btn, true)
    btn.onClick:Add(function()
        Xaou_Boss_CallBoss(btn.data)
    end)
end

function Xaou_OpenBossSummonWindow()
    Xaou_CloseBossSummonWindow()

    local pkg = Xaou_Boss_UIPackage()
    local root = Xaou_Boss_GRoot()

    if pkg == nil or root == nil then
        Xaou_Boss_ShowMsg("未找到 FairyGUI / GRoot")
        return
    end

    pcall(function() pkg.AddPackage("UI/XaoCtr") end)

    local view = nil
    pcall(function()
        view = pkg.CreateObject("XaoCtr", "BossSummon")
    end)

    if view == nil then
        Xaou_Boss_ShowMsg("无法打开 XaouUI/BossSummon")
        return
    end

    Xaou_Boss_View = view
    root:AddChild(view)

    pcall(function()
        view.x = (root.width - view.width) / 2
        view.y = (root.height - view.height) / 2
    end)

    Xaou_Boss_BindCardButton(view, {"card_btn1", "card1_btn"})
    Xaou_Boss_BindCardButton(view, {"card_btn2", "card2_btn"})
    Xaou_Boss_BindCardButton(view, {"card_btn13", "card_btn3", "card3_btn"})

    local btnPrev = Xaou_Boss_GetChild(view, "btnPrevPage", "btnPrev")
    local btnNext = Xaou_Boss_GetChild(view, "btnNextpage", "btnNextPage", "btnNext")
    local btnClose = Xaou_Boss_GetChild(view, "btnClose", "Close")

    Xaou_Boss_SetText(btnPrev, "◀")
    Xaou_Boss_SetText(btnNext, "▶")
    Xaou_Boss_SetText(btnClose, "×")

    if btnPrev ~= nil then
        Xaou_Boss_SetTouchable(btnPrev, true)
        btnPrev.onClick:Add(function()
            Xaou_Boss_Page = Xaou_Boss_Page - 1
            Xaou_Boss_Refresh(view)
        end)
    end

    if btnNext ~= nil then
        Xaou_Boss_SetTouchable(btnNext, true)
        btnNext.onClick:Add(function()
            Xaou_Boss_Page = Xaou_Boss_Page + 1
            Xaou_Boss_Refresh(view)
        end)
    end

    if btnClose ~= nil then
        Xaou_Boss_SetTouchable(btnClose, true)
        btnClose.onClick:Add(function()
            Xaou_CloseBossSummonWindow()
        end)
    end

    Xaou_Boss_Refresh(view)
end

-- 别名，以备其他测试按钮调用
function Xaou_OpenBossWindow()
    Xaou_OpenBossSummonWindow()
end

function OpenBossSummonWindow()
    Xaou_OpenBossSummonWindow()
end
