-- Xaou Mod Center. Routes to existing feature windows without replacing game logic.

local XMC_View, XMC_Target, XMC_Section = nil, nil, "quick"
local XMC_CompatShell = false
local XMC_Page, XMC_PageSize = 1, 6
local XMC_FeatureData = {}
local XMC_WindowTitle = "Xaou ACS Mod"
Xaou_ModCenter_Language = Xaou_ModCenter_Language or "th"

local function xmc_is_english()
    if Xaou_IsEnglish then return Xaou_IsEnglish() end
    return Xaou_ModCenter_Language == "en"
end

local function xmc_t(thai, english)
    if xmc_is_english() then return english or thai end
    return thai
end

local XMC_Sections = {
    quick = {title="功能菜单", titleEn="Function Menu", desc="ACS_Mod 当前可用的功能", descEn="Available ACS_Mod features", features={
        {text="生成物品", textEn="Spawn Items", action="item"}, {text="敞开心扉+好感拉满", textEn="Open Heart + Max Favor", action="jianghu"},
        {text="打开空间仓库", textEn="Open Mini Universe", action="space"}, {text="物品工具", textEn="Item Tools", action="world_item"},
        {text="开启/关闭建造工具", textEn="Construction Tools", action="tools"}, {text="时间 / 季节 / 天气", textEn="Time / Season / Weather", action="time_weather"},
        {text="召唤首领", textEn="Summon Boss", action="boss"}, {text="开启/关闭自动收纳", textEn="World Tools", action="world_world"},

        {text="设置 FPS", textEn="Frame Rate Settings", action="fps"}, {text="管理地图", textEn="Map Management", action="map_tools"},
        {text="伤害数字", textEn="Damage Numbers", action="damage_numbers"},
        {text="开启全部太乙宝箱", textEn="Open All Taiyi Boxes", action="open_taiyi_boxes"},
        {text="开启宝箱其他全部", textEn="Open All Other Boxes", action="open_other_boxes"},
         
         
    }},
    npc = {title="系统 NPC", titleEn="NPC System", desc="管理角色和拉人入宗门", descEn="Manage characters and recruit NPCs", features={
        {text="调整神修功法", textEn="Divine Cultivation Stats", action="god_practice_stats"},
        {text="调整体修功法", textEn="Body Cultivation Tools", action="body_practice_tools"},
        {text="编辑 NPC ", textEn="Edit NPC", action="legacy_npc"}, {text="拉 NPC 入宗门", textEn="Recruit NPC", action="selector"},
        {text="提升全部五项属性", textEn="Increase Five Attributes", action="boost_five_stats"}, {text="立即突破", textEn="Break Through Now", action="breakthrough_now"},
        {text="复活 NPC", textEn="Revive NPC", action="revive_npc"}, {text="夺取 NPC 秘宝", textEn="Claim Secret Treasure", action="steal_npc_item"},
        {text="推迟天劫", textEn="Delay Heavenly Tribulation", action="extend_heavenly_tribulation"},
        {text="宠物立即成长", textEn="Instant Pet Growth", action="instant_pet_growth"},
        {text="立即觉醒满悟性", textEn="Full Pet Awakening", action="awaken_pet_intelligence"},


        
    }},
    book = {title="秘籍和功法", titleEn="Manuals and Arts", desc="书阁秘籍与功法学习系统", descEn="Library and cultivation art tools", features={
        {text="将秘籍存入书阁", textEn="Store Manuals in Library", action="bulk_book"}, {text="学习功法", textEn="Learn Cultivation Arts", action="learn"},
        {text="秘籍书册", textEn="Manual Book Tools", action="book_menu"},
        
    }},
    world = {title="世界", titleEn="World", desc="传送与跨地图旅行系统", descEn="Teleport and cross-map travel tools", features={
        {text="打开传送地图", textEn="Teleport Map", action="warp_map"},
        {text="返回主宗门", textEn="Return to Main Sect", action="warp_back"},
    }},
    developer = {title="反馈问题", titleEn="Report an Issue", desc="向模组作者反馈问题", descEn="Contact the mod developer", features={
        {text="Facebook 开发者", textEn="Developer Facebook", action="developer_facebook"},
        {text="GitHub 开发者", textEn="Developer GitHub", action="developer_github"},
        -- {text="开启 Mod Center 原", action="legacy_npc"},
        
    }},
}



table.insert(XMC_Sections.npc.features, 1, {
    text="设定最大弟子数量",
    textEn="Set Disciple Capacity",
    action="school_capacity"
})

local function xmc_child(view, name)
    local value=nil; pcall(function() value=view:GetChild(name) end); return value
end
local function xmc_text(obj, value)
    if not obj then return end
    pcall(function() obj.text=tostring(value or "") end); pcall(function() obj.title=tostring(value or "") end)
end
local function xmc_visible(obj, value)
    if not obj then return end
    pcall(function() obj.visible=value==true end); pcall(function() obj.touchable=value==true end); pcall(function() obj.enabled=value==true end)
end
local function xmc_enabled(obj, value)
    if not obj then return end
    pcall(function() obj.enabled=value==true end)
    pcall(function() obj.touchable=value==true end)
    pcall(function() obj.alpha=value==true and 1 or 0.45 end)
end
local function xmc_name(npc)
    if Xaou_SafeNpcName then return Xaou_SafeNpcName(npc) end
    local name=xmc_t("NPC 目标", "Target NPC"); pcall(function() name=tostring(npc.Name or npc:GetName()) end); return name
end
local function xmc_real_npc(npc)
    if Xaou_GetRealNpcObject then return Xaou_GetRealNpcObject(npc) end
    local real=npc; pcall(function() if npc.npcObj then real=npc.npcObj end end); return real
end
local function xmc_update_target(view)
    local name=xmc_name(XMC_Target)
    if XMC_CompatShell then
        xmc_text(xmc_child(view,"subtitle"),xmc_t("目标 NPC: ", "Target NPC: ")..name..xmc_t(" | 开发者: Xaou009", " | Developer: Xaou009"))
    else
        xmc_text(xmc_child(view,"npcName"),name)
    end
    local status=xmc_t("就绪", "Ready")
    local real=xmc_real_npc(XMC_Target)
    pcall(function()
        local school=real.SchoolID or 0
        local stage=real.Practice and real.Practice.GongStage or "-"
        status=xmc_t("宗门: ", "Sect: ")..tostring(school)..xmc_t(" | 修炼阶段: ", " | Stage: ")..tostring(stage)
    end)
    if not XMC_CompatShell then xmc_text(xmc_child(view,"npcStatus"),status) end
    local icon=""; pcall(function() icon=tostring(real.Race.TexPath or real.Race.Rolepaint or "") end)
    local loader=xmc_child(view,XMC_CompatShell and "portrait" or "npcPortrait"); pcall(function() loader.url=icon end); xmc_visible(loader,icon~="")
end
local function xmc_refresh(view)
    xmc_text(xmc_child(view,"title"),XMC_WindowTitle)
    local section=XMC_Sections[XMC_Section] or XMC_Sections.quick
    local total=#section.features
    local maxPage=math.max(1,math.ceil(total/XMC_PageSize))
    XMC_Page=math.max(1,math.min(XMC_Page,maxPage))
    local first=(XMC_Page-1)*XMC_PageSize+1
    xmc_text(xmc_child(view,XMC_CompatShell and "npcName" or "sectionTitle"),xmc_is_english() and section.titleEn or section.title)
    local sectionDesc=xmc_is_english() and section.descEn or section.desc
    xmc_text(xmc_child(view,XMC_CompatShell and "npcStatus" or "description"),sectionDesc..xmc_t("  |  页 ", "  |  Page ")..tostring(XMC_Page).."/"..tostring(maxPage))
    XMC_FeatureData={}
    for i=1,XMC_PageSize do
        local btn=xmc_child(view,XMC_CompatShell and (i<=3 and ({"btnOpenHeart","btnMaxFavor","btnRefresh"})[i] or "") or ("feature"..i)); local data=section.features[first+i-1]
        if data then xmc_text(btn,xmc_is_english() and data.textEn or data.text); XMC_FeatureData[i]=data; xmc_visible(btn,true)
        else xmc_visible(btn,false) end
    end
    if not XMC_CompatShell then
        local prev,nextb=xmc_child(view,"feature7"),xmc_child(view,"feature8")
        xmc_text(prev,xmc_t("◀ 上一页", "◀ Previous"));xmc_text(nextb,xmc_t("下一页 ▶", "Next ▶"))
        xmc_visible(prev,true);xmc_visible(nextb,true)
        xmc_enabled(prev,XMC_Page>1);xmc_enabled(nextb,XMC_Page<maxPage)
    end
    local menus={{"menuQuick","quick","功能菜单","Functions"},{"menuNpc","npc","NPC","NPC"},{"menuBook","book","秘籍","Manuals"},{"menuWorld","world","世界","World"},{"menuDeveloper","developer","开发者","Developer"}}
    for index,m in ipairs(menus) do
        local menuName=XMC_CompatShell and ("npcBtn"..tostring(index)) or m[1]
        xmc_text(xmc_child(view,menuName),(XMC_Section==m[2] and "▶ " or "")..(xmc_is_english() and m[4] or m[3]))
    end
    if XMC_CompatShell then
        xmc_text(xmc_child(view,"npcBtn6"),xmc_t("关闭窗口", "Close Window"))
        xmc_visible(xmc_child(view,"btnPrev"),false);xmc_visible(xmc_child(view,"btnNext"),false);xmc_visible(xmc_child(view,"txtPage"),false)
        xmc_text(xmc_child(view,"hint"),xmc_t("在左侧选择分类，再在右侧选择工具", "Choose a category on the left, then select a tool on the right"))
    end
    xmc_text(xmc_child(view,"btnLanguage"),xmc_t("语言: TH", "Language: EN"))
end

function Xaou_ToggleModCenterLanguage()
    local language = xmc_is_english() and "th" or "en"
    if Xaou_SetLanguage then Xaou_SetLanguage(language) else Xaou_ModCenter_Language = language end
    if XMC_View then
        xmc_update_target(XMC_View)
        xmc_refresh(XMC_View)
    end
    return Xaou_ModCenter_Language
end

function Xaou_CloseStandaloneModCenter()
    if XMC_View then pcall(function() XMC_View:RemoveFromParent() end);pcall(function() XMC_View:Dispose() end);XMC_View=nil end
end

local function xmc_open_legacy()
    if Xaou_OpenNpcManagerWindow then return Xaou_OpenNpcManagerWindow(XMC_Target) end
    if XaouItemWindow then
        XaouItemWindow:SetNpcTarget(XMC_Target); XaouItemWindow.mainMode="npc"; XaouItemWindow.npcPage="quick"
        XaouItemWindow:Show(); pcall(function() XaouItemWindow:RefreshList() end)
    end
end
local function xmc_action(action)
    local worldToolSections = {
        world_item = "item",
        world_world = "world",
        world_season = "season",
        world_weather = "weather",
        world_building = "building",
    }
    if worldToolSections[action] then
        if Xaou_OpenWorldToolsWindow == nil then
            pcall(require, "Scripts/Xaou_WorldTools_Core.lua")
            pcall(require, "Scripts/Xaou_WorldTools_Window.lua")
        end
        if Xaou_OpenWorldToolsWindow then
            local section = worldToolSections[action]
            Xaou_CloseStandaloneModCenter()
            local ok, result, detail = pcall(function()
                return Xaou_OpenWorldToolsWindow(nil, section)
            end)
            if ok and result ~= false then return true end
            if world then
                world:ShowMsgBox(xmc_t("打开工具失败\n", "Failed to open tool window\n") .. tostring(detail or result))
            end
            return false
        end
        if world then world:ShowMsgBox(xmc_t("未找到系统世界工具", "World Tools system was not found")) end
        return false
    end
    if action=="school_capacity" then
        if Xaou_OpenSchoolCapacitySelector==nil then
            pcall(require, 'Scripts/Xaou_SchoolCapacity.lua')
        end
        if Xaou_OpenSchoolCapacitySelector then
            return Xaou_OpenSchoolCapacitySelector()
        end
        if world then world:ShowMsgBox(xmc_t("未找到设定弟子数量的系统", "Disciple capacity system was not found")) end
        return false
    end
    if action=="damage_numbers" then
        local damageMod=GameMain:GetMod("Xaou_DamageNumbers",true)
        if damageMod==nil then
            pcall(require,'Scripts/Xaou_DamageNumbers.lua')
            damageMod=GameMain:GetMod("Xaou_DamageNumbers",true)
        end
        if damageMod~=nil and damageMod.Toggle~=nil then
            return damageMod:Toggle()
        end
        if world then world:ShowMsgBox(xmc_t("未找到系统伤害数字", "Damage Numbers system was not found")) end
        return false
    end
    if action=="body_practice_tools" then
        if Xaou_OpenBodyPracticeWindow==nil then
            pcall(require,"Scripts/Xaou_BodyPractice_Window.lua")
        end
        if Xaou_OpenBodyPracticeWindow then
            local ok,result,detail=pcall(function() return Xaou_OpenBodyPracticeWindow(XMC_Target) end)
            if ok and result~=false then Xaou_CloseStandaloneModCenter();return result end
            if world then world:ShowMsgBox(xmc_t("开启页调整体修功法失败\n","Failed to open Body Cultivation Tools\n")..tostring(detail or result)) end
            return false
        end
        if world then world:ShowMsgBox(xmc_t("未找到系统调整体修功法","Body cultivation tool was not found")) end
        return false
    end
    if action=="god_practice_stats" then
        if XMC_Target==nil then
            if world then world:ShowMsgBox(xmc_t("请选择 NPC 先", "Please select an NPC first")) end
            return false
        end
        if Xaou_OpenGodPracticeWindow==nil then
            pcall(require, 'Scripts/Xaou_GodPractice_Window.lua')
        end
        if Xaou_OpenGodPracticeWindow then
            local target=XMC_Target
            Xaou_CloseStandaloneModCenter()
            local ok,result=pcall(function() return Xaou_OpenGodPracticeWindow(target) end)
            if ok and result~=false then return true end
            if world then world:ShowMsgBox(xmc_t("开启页调整神修功法失败\n", "Failed to open Divine Cultivation Stats\n")..tostring(result)) end
            return false
        end
        if world then world:ShowMsgBox(xmc_t("未找到系统调整神修功法", "Divine cultivation stat system was not found")) end
        return false
    end
    if action=="open_other_boxes" then
        if Xaou_ConfirmOpenAllOtherBoxes==nil then pcall(require,'Scripts/Xaou_TaiyiBox_Core.lua') end
        if Xaou_ConfirmOpenAllOtherBoxes then
            return Xaou_ConfirmOpenAllOtherBoxes(XMC_Target)
        end
        if world then world:ShowMsgBox(xmc_t("未找到开启其他类型宝箱的系统", "Other box system was not found")) end
        return false
    end
    if action=="open_taiyi_boxes" then
        if Xaou_ConfirmOpenAllTaiyiBoxes==nil then pcall(require,'Scripts/Xaou_TaiyiBox_Core.lua') end
        if Xaou_ConfirmOpenAllTaiyiBoxes then
            return Xaou_ConfirmOpenAllTaiyiBoxes(XMC_Target)
        end
        if world then world:ShowMsgBox(xmc_t("未找到开启太乙宝箱的系统", "Taiyi box system was not found")) end
        return false
    end
    if action=="fps" and Xaou_OpenFpsWindow then
        Xaou_CloseStandaloneModCenter()
        return Xaou_OpenFpsWindow()
    end
    if action=="item" and Xaou_OpenItemSpawnerWindow then
        local ok, result = pcall(Xaou_OpenItemSpawnerWindow)
        if ok and result ~= false then
            Xaou_CloseStandaloneModCenter()
            return result
        end
        if world then world:ShowMsgBox(xmc_t("打开物品生成器失败\n", "Failed to open Item Spawner\n")..tostring(result)) end
        return false
    end
    if action=="jianghu" and Xaou_OpenJianghuRelationsWindow then return Xaou_OpenJianghuRelationsWindow() end
    if action=="boss" then
        if Xaou_OpenBossSummonWindow==nil then pcall(require,'Scripts/XaouBossSummonWindow.lua') end
        if Xaou_OpenBossSummonWindow then return Xaou_OpenBossSummonWindow() end
    end
    if action=="building_temp" then
        if Xaou_OpenWorldToolsWindow then
            Xaou_CloseStandaloneModCenter()
            return Xaou_OpenWorldToolsWindow(nil, "building")
        end
    end
    if action=="manual_books" and Xaou_OpenBookMenuWindow then
        local ok,result=pcall(function()
            return Xaou_OpenBookMenuWindow(XMC_Target, "manual")
        end)
    
        if ok and result~=false then
            Xaou_CloseStandaloneModCenter()
            return result
        end
    
        if world then
            world:ShowMsgBox(
                xmc_t("开启页秘籍书册失败\n", "Failed to open Manual Books\n")..
                tostring(result)
            )
        end
        return false
    end
    if action=="learn" and Xaou_OpenLearnWindow then
        local target=XMC_Target
        local ok,result=pcall(function() return Xaou_OpenLearnWindow(target) end)
        if ok and result~=false then Xaou_CloseStandaloneModCenter();return result end
        if world then world:ShowMsgBox(xmc_t("开启页功法学习失败\n", "Failed to open Cultivation Learning\n")..tostring(result)) end
        return false
    end
    if action=="time_weather" then
        if Xaou_OpenWorldToolsWindow == nil then
            pcall(require, "Scripts/Xaou_WorldTools_Core.lua")
            pcall(require, "Scripts/Xaou_WorldTools_Window.lua")
        end
        if Xaou_OpenWorldToolsWindow ~= nil then
            Xaou_CloseStandaloneModCenter()
            local ok, result = pcall(function()
                return Xaou_OpenWorldToolsWindow(nil, "climate")
            end)
            if ok and result ~= false then return true end
            if world then world:ShowMsgBox(xmc_t("开启菜单时间 / 季节 / 天气失败\n", "Failed to open Time / Season / Weather\n") .. tostring(result)) end
            return false
        end
        if world then world:ShowMsgBox(xmc_t("未找到时间工具窗口", "Time tools window was not found")) end
        return false
    end
    if action=="instant_pet_growth" then
        if Xaou_InstantGrowPet == nil then
            pcall(require, "Scripts/Xaou_PetGrowth_Core.lua")
        end
        if Xaou_InstantGrowPet == nil then
            if world then world:ShowMsgBox(xmc_t("未找到宠物成长系统", "Pet growth system was not found")) end
            return false
        end
        return Xaou_InstantGrowPet(XMC_Target)
    end
    if action=="awaken_pet_intelligence" then
        if Xaou_AwakenPetIntelligence == nil then
            pcall(require, "Scripts/Xaou_PetGrowth_Core.lua")
        end
        if Xaou_AwakenPetIntelligence == nil then
            if world then world:ShowMsgBox(xmc_t("未找到宠物觉醒系统", "Pet intelligence system was not found")) end
            return false
        end
        return Xaou_AwakenPetIntelligence(XMC_Target)
    end
    if action=="boost_five_stats" then
        if XMC_Target == nil then
            if world then world:ShowMsgBox(xmc_t("请选择 NPC 先", "Please select an NPC first")) end
            return false
        end

        if Xaou_ApplyNpcActions == nil then
            pcall(require, "Scripts/Xaou_NpcHelper.lua")
            pcall(require, "Scripts/Xaou_NpcActions.lua")
        end

        if Xaou_ApplyNpcActions == nil then
            if world then world:ShowMsgBox(xmc_t("未找到系统增加数值: 状态 NPC", "NPC attribute system was not found")) end
            return false
        end

        local ok, success, detail = pcall(function()
            return Xaou_ApplyNpcActions(XMC_Target, {
                {kind="addmodifier", id="QuanBu76"},
            })
        end)

        if ok and success == true then
            if world then world:ShowMsgBox(xmc_t("提升全部五项属性 已成功", "All five attributes were increased")) end
            return true
        end

        if world then
            world:ShowMsgBox(xmc_t("增加数值: 状态失败\n", "Failed to increase attributes\n") .. tostring(detail or success))
        end
        return false
    end
    if action=="breakthrough_now" then
        if XMC_Target == nil then
            if world then world:ShowMsgBox(xmc_t("请选择 NPC 先", "Please select an NPC first")) end
            return false
        end

        if Xaou_ApplyNpcActions == nil then
            pcall(require, "Scripts/Xaou_NpcHelper.lua")
            pcall(require, "Scripts/Xaou_NpcActions.lua")
        end

        if Xaou_ApplyNpcActions == nil then
            if world then world:ShowMsgBox(xmc_t("未找到管理系统 NPC", "NPC management system was not found")) end
            return false
        end

        local ok, success, detail = pcall(function()
            return Xaou_ApplyNpcActions(XMC_Target, {
                {kind="breakthrough"},
            })
        end)

        if ok and success == true then
            if world then world:ShowMsgBox(xmc_t("突破指令执行成功", "Breakthrough command completed")) end
            return true
        end

        if world then
            world:ShowMsgBox(xmc_t("突破失败\n", "Breakthrough failed\n") .. tostring(detail or success))
        end
        return false
    end
    if action=="revive_npc" or action=="steal_npc_item" then
        if XMC_Target == nil then
            if world then world:ShowMsgBox(xmc_t("请选择 NPC 先", "Please select an NPC first")) end
            return false
        end

        if Xaou_ApplyNpcActions == nil then
            pcall(require, "Scripts/Xaou_NpcHelper.lua")
            pcall(require, "Scripts/Xaou_NpcActions.lua")
        end

        if Xaou_ApplyNpcActions == nil then
            if world then world:ShowMsgBox(xmc_t("未找到管理系统 NPC", "NPC management system was not found")) end
            return false
        end

        local modifierId = action=="revive_npc"
            and "Modifier_YinYangShuangYu76"
            or "Dan_BaiYanLang76"

        Xaou_CloseStandaloneModCenter()
        local ok, success, detail = pcall(function()
            return Xaou_ApplyNpcActions(XMC_Target, {
                {kind="addmodifier", id=modifierId},
            })
        end)

        if ok and success == true then return true end
        if world then
            world:ShowMsgBox(xmc_t("开启目标选择模式失败\n", "Failed to start target selection\n") .. tostring(detail or success))
        end
        return false
    end
    if action=="extend_heavenly_tribulation" then
        if XMC_Target == nil then
            if world then world:ShowMsgBox(xmc_t("请选择 NPC 先", "Please select an NPC first")) end
            return false
        end

        if Xaou_ApplyNpcActions == nil then
            pcall(require, "Scripts/Xaou_NpcHelper.lua")
            pcall(require, "Scripts/Xaou_NpcActions.lua")
        end

        if Xaou_ApplyNpcActions == nil then
            if world then world:ShowMsgBox(xmc_t("未找到管理系统 NPC", "NPC management system was not found")) end
            return false
        end

        local ok, success, detail = pcall(function()
            return Xaou_ApplyNpcActions(XMC_Target, {
                {kind="addmodifier", id="Dan_ZhongLi76"},
            })
        end)

        if ok and success == true then
            if world then world:ShowMsgBox(xmc_t("推迟天劫已 100 天", "Heavenly Tribulation delayed by 100 days")) end
            return true
        end

        if world then
            world:ShowMsgBox(xmc_t("推迟天劫失败\n", "Failed to delay Heavenly Tribulation\n") .. tostring(detail or success))
        end
        return false
    end
    if action=="bulk_book" and Xaou_OpenBulkEsotericaWindow then
        local target=XMC_Target
        local ok,result=pcall(function() return Xaou_OpenBulkEsotericaWindow(target) end)
        if ok and result~=false then Xaou_CloseStandaloneModCenter();return result end
        if world then world:ShowMsgBox(xmc_t("开启页存入秘籍失败\n", "Failed to open Manual Storage\n")..tostring(result)) end
        return false
    end
    if action=="unlock_all_gong" then
        if Xaou_RunNewBookCommand==nil then
            pcall(require, "Scripts/Xaou_BookMenu_Core.lua")
        end
    
        if Xaou_RunNewBookCommand then
            local ok, success, detail=pcall(function()
                return Xaou_RunNewBookCommand(XMC_Target, {
                    text=xmc_t("全部主系功法", "All Main Cultivation Arts"),
                    category="unlock",
                    story="Xaou_Unlock_AllGong",
                })
            end)
    
            if ok and success==true then
                if world then
                    world:ShowMsgBox(xmc_t("全部主系功法已解锁", "All main cultivation arts were unlocked"))
                end
                return true
            end
    
            if world then
                world:ShowMsgBox(
                    xmc_t("解锁功法失败\n", "Failed to unlock cultivation arts\n")..
                    tostring(detail or success)
                )
            end
            return false
        end
    end
    if action=="book_menu" and Xaou_OpenBookMenuWindow then
        local target=XMC_Target
        local ok,result=pcall(function() return Xaou_OpenBookMenuWindow(target) end)
        if ok and result~=false then Xaou_CloseStandaloneModCenter();return result end
        if world then world:ShowMsgBox(xmc_t("开启秘籍菜单失败\n", "Failed to open Manual Menu\n")..tostring(result)) end
        return false
    end
    if action=="world_tools" and Xaou_OpenWorldToolsWindow then
        local ok,result=pcall(function() return Xaou_OpenWorldToolsWindow(nil,"world") end)
        if ok and result~=false then Xaou_CloseStandaloneModCenter();return result end
        if world then world:ShowMsgBox(xmc_t("开启世界工具失败\n", "Failed to open World Tools\n")..tostring(result)) end
        return false
    end
    if action=="map_tools" then
        if Xaou_OpenMapToolsWindow==nil then
            pcall(require, "Scripts/Xaou_MapTools_Window.lua")
        end
        if Xaou_OpenMapToolsWindow then
            local ok,result,detail=pcall(function() return Xaou_OpenMapToolsWindow() end)
            if ok and result~=false then Xaou_CloseStandaloneModCenter();return result end
            if world then
                world:ShowMsgBox(xmc_t("开启页管理地图失败\n", "Failed to open Map Management\n")..tostring(detail or result))
            end
            return false
        end
        if world then world:ShowMsgBox(xmc_t("未找到地图管理系统", "Map Management system was not found")) end
        return false
    end
    if action=="space" then
        local opener = Xaou_SpaceRing_OpenOriginalStorageUI
        if opener == nil then
            if world then world:ShowMsgBox(xmc_t("未找到原版空间仓库功能", "The original Mini Universe function was not found")) end
            return false
        end

        local ok, result = pcall(function()
            return opener(XMC_Target)
        end)

        if ok and result ~= false then
            return result
        end

        if world then
            world:ShowMsgBox(xmc_t("打开空间仓库失败\n", "Failed to open Mini Universe\n") .. tostring(result))
        end
        return false
    end
    if action=="developer_facebook" then
        local url = "https://web.facebook.com/asstasst2/?locale=th_TH"

        local ok, result = pcall(function()
            CS.UnityEngine.Application.OpenURL(url)
            return true
        end)

        if ok and result == true then
            return true
        end

        if world then
            world:ShowMsgBox(
                xmc_t(
                    "开启 Facebook 失败",
                    "Failed to open Facebook"
                )
            )
        end

        return false
    end
    if action=="developer_github" then
        local url = "https://github.com/xaouxaou009-debug/Mod"
        if Xaou_OpenUrl == nil then
            pcall(require, "Scripts/Xaou_NpcHelper.lua")
        end

        local ok, success, detail = pcall(function()
            if Xaou_OpenUrl ~= nil then
                return Xaou_OpenUrl(url)
            end
            if CS and CS.UnityEngine and CS.UnityEngine.Application then
                CS.UnityEngine.Application.OpenURL(url)
                return true
            end
            error("Application.OpenURL not found")
        end)

        if ok and success == true then return true end
        if world then
            world:ShowMsgBox(xmc_t("开启 GitHub 失败\n", "Failed to open GitHub\n") .. tostring(detail or success))
        end
        return false
    end
    Xaou_CloseStandaloneModCenter()
    if action=="tools" and Xaou_OpenConstructionToolsWindow then return Xaou_OpenConstructionToolsWindow() end
    if action=="selector" and Xaou_OpenExternalNpcSelector then return Xaou_OpenExternalNpcSelector() end
    if action=="warp_map" or action=="warp_home" or action=="warp_back" or action=="map_info" then
        if Xaou_WarpSystem==nil then pcall(require, 'Scripts/Xaou_WarpSystem.lua') end
        if Xaou_WarpSystem then
            if action=="warp_map" and Xaou_WarpSystem.ShowMap then return Xaou_WarpSystem.ShowMap(XMC_Target) end
            if action=="warp_home" and Xaou_WarpSystem.WarpSelectedNpcHome then return Xaou_WarpSystem.WarpSelectedNpcHome(XMC_Target) end
            if action=="warp_back" and Xaou_WarpSystem.BackToSchool then return Xaou_WarpSystem.BackToSchool() end
            if action=="map_info" and Xaou_WarpSystem.DebugMapInfo then return Xaou_WarpSystem.DebugMapInfo() end
        end
    end
    if action=="legacy_npc" then return xmc_open_legacy() end
    if world then world:ShowMsgBox(xmc_t("此功能尚未就绪", "This feature is not available yet")) end
end

function Xaou_OpenStandaloneModCenter(npc)
    Xaou_CloseStandaloneModCenter(); XMC_Target=npc or Xaou_CurrentNpcTarget; XMC_Section="quick";XMC_Page=1
    local pkg=UIPackage or (CS.FairyGUI and CS.FairyGUI.UIPackage); local root=(GRoot and GRoot.inst) or (CS.FairyGUI and CS.FairyGUI.GRoot.inst)
    if not pkg or not root then return false end
    pcall(function() pkg.AddPackage("UI/XaoCtr") end)
    local view=nil
    local errors={}
    local function try_create(label, creator)
        if view then return end
        local ok, value=pcall(creator)
        if ok and value then view=value else errors[#errors+1]=label..": "..tostring(value) end
    end
    try_create("CreateObject",function() return pkg.CreateObject("XaoCtr","XaouModCenterWindow") end)
    try_create("CreateObject.xml",function() return pkg.CreateObject("XaoCtr","XaouModCenterWindow.xml") end)
    try_create("CreateObjectFromURL",function() return pkg.CreateObjectFromURL("ui://xmc97319xmc01") end)
    try_create("package item URL",function()
        local url=pkg.GetItemURL("XaoCtr","XaouModCenterWindow")
        if not url or tostring(url)=="" then return nil end
        return pkg.CreateObjectFromURL(url)
    end)
    if not view then
        try_create("compat JianghuNpcWindow",function() return nil end)
        if view then XMC_CompatShell=true end
    else
        XMC_CompatShell=false
    end
    if not view then return false,table.concat(errors,"\n") end
    XMC_View=view;root:AddChild(view);view.x=(root.width-view.width)/2;view.y=(root.height-view.height)/2
    xmc_text(xmc_child(view,"btnClose"),"×");xmc_text(xmc_child(view,"btnLanguage"),xmc_t("语言: TH", "Language: EN"))
    local menus={{"menuQuick","quick"},{"menuNpc","npc"},{"menuBook","book"},{"menuWorld","world"},{"menuDeveloper","developer"}}
    for index,m in ipairs(menus) do
        local buttonName, sectionName=XMC_CompatShell and ("npcBtn"..tostring(index)) or m[1],m[2]
        local b=xmc_child(view,buttonName)
        if b then b.onClick:Add(function() XMC_Section=sectionName;XMC_Page=1;xmc_refresh(view) end) end
    end
    local featureLimit=XMC_CompatShell and 3 or XMC_PageSize
    for i=1,featureLimit do
        local featureIndex=i
        local b=xmc_child(view,XMC_CompatShell and ({"btnOpenHeart","btnMaxFavor","btnRefresh"})[featureIndex] or ("feature"..featureIndex))
        if b then b.onClick:Add(function() local d=XMC_FeatureData[featureIndex];if d then xmc_action(d.action) end end) end
    end
    if not XMC_CompatShell then
        local prev,nextb=xmc_child(view,"feature7"),xmc_child(view,"feature8")
        if prev then prev.onClick:Add(function() if XMC_Page>1 then XMC_Page=XMC_Page-1;xmc_refresh(view) end end) end
        if nextb then nextb.onClick:Add(function()
            local section=XMC_Sections[XMC_Section] or XMC_Sections.quick
            local maxPage=math.max(1,math.ceil(#section.features/XMC_PageSize))
            if XMC_Page<maxPage then XMC_Page=XMC_Page+1;xmc_refresh(view) end
        end) end
    end
    local close=xmc_child(view,"btnClose");if close then close.onClick:Add(Xaou_CloseStandaloneModCenter) end
    if XMC_CompatShell then local close2=xmc_child(view,"npcBtn6");if close2 then close2.onClick:Add(Xaou_CloseStandaloneModCenter) end end
    local lang=xmc_child(view,"btnLanguage");if lang then lang.onClick:Add(Xaou_ToggleModCenterLanguage) end
    xmc_update_target(view);xmc_refresh(view);return true
end
