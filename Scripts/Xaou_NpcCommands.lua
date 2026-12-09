-- ============================================================
-- XAOU NPC COMMANDS
-- NPC 指令菜单与全部条目
-- ============================================================


function Xaou_IsJianghuPagedPage(page)
    page = tostring(page or "")
    return string.find(page, "jianghu_p", 1, true) == 1
end

function Xaou_GetNpcPageTitle(page)
    page = tostring(page or "main")
    if page == "main" then return "主菜单" end
    if page == "quick" then return "快捷" end
    if page == "character" then return "角色" end
    if page == "combat" then return "战斗" end
    if page == "work" then return "工作" end
    if page == "cancel" then return "炼丹" end
    if page == "more" then return "更多" end
    
    if page == "sect" then return "宗门" end
    if page == "world" then return "世界/时间" end
    if page == "beast" then return "妖兽" end
    if page == "qianKun" then return "小世界" end
    if page == "system" then return "系统" end
    if page == "debug" then return "Debug" end
    if page == "jianghu" or Xaou_IsJianghuPagedPage(page) or page == "jianghu_all" then return "其他宗门 NPC" end
    return page
end


local function Xaou_AddJianghuSeedKeys(dict, seeds, seen)
    if dict == nil then return end
    local function add(value)
        value = tonumber(value) or value
        if value == nil then return end
        local key = tostring(value)
        if not seen[key] then
            seen[key] = true
            table.insert(seeds, value)
        end
    end
    pcall(function()
        for seed, _ in pairs(dict) do add(seed) end
    end)
    pcall(function()
        local e = dict:GetEnumerator()
        while e:MoveNext() do add(e.Current.Key) end
        pcall(function() e:Dispose() end)
    end)
    pcall(function()
        local e = dict.Keys:GetEnumerator()
        while e:MoveNext() do add(e.Current) end
        pcall(function() e:Dispose() end)
    end)
end

local function Xaou_ResolveJianghuDef(mgr, school, seed)
    local def = nil
    pcall(function() def = mgr:GetJHNpcDataByRandomSeed(seed) end)
    if def == nil then
        pcall(function() def = mgr:GetJHNpcDataBySeed(seed) end)
    end
    if def == nil and school ~= nil then
        pcall(function()
            local template = school.JianghuNpcs[seed]
            if template ~= nil then def = mgr:GetJianghuNpcDef(template) end
        end)
    end
    return def
end

local function Xaou_ResolveJianghuName(mgr, def, seed)
    local name = "NPC seed " .. tostring(seed)
    if def ~= nil then
        name = tostring(def.LastName or "") .. tostring(def.FristName or def.FirstName or "")
        if name == "" then name = "NPC seed " .. tostring(seed) end
    end
    pcall(function()
        local gameName = mgr:GetJHNpcName(seed, true, false)
        if gameName ~= nil and tostring(gameName) ~= "" then name = tostring(gameName) end
    end)
    return name
end

-- 汇总登记 NPC 世界与 KnowNpcData，避免刚结识的 NPC 从列表中消失
-- 安全模式修正：将"拉取全部数据"与"分页显示"分开
function Xaou_BuildJianghuNpcRawList(limit)
    local list = {}
    local seeds = {}
    local seen = {}
    local maxCount = tonumber(limit or 9999) or 9999

    local ok, err = pcall(function()
        local GSchool = CS.XiaWorld.SchoolGlobleMgr.Instance
        local mgr = JianghuMgr
        if mgr == nil then mgr = CS.XiaWorld.JianghuMgr.Instance end
        if GSchool == nil and mgr == nil then error("未找到系统 其他宗门 NPC") end

        Xaou_AddJianghuSeedKeys(GSchool and GSchool.JianghuNpcs or nil, seeds, seen)
        Xaou_AddJianghuSeedKeys(mgr and mgr.KnowNpcData or nil, seeds, seen)

        table.sort(seeds, function(a, b)
            return tonumber(a) < tonumber(b)
        end)

        for _, seed in ipairs(seeds) do
            local know = nil
            pcall(function() know = mgr:GetKnowNpcData(seed) end)

            -- Keep NPCs from the world registry even when KnowNpcData has not
            -- been created yet. This lets newly generated/encountered NPCs
            -- appear in the list; opening the heart creates KnowNpcData later.
            local def = Xaou_ResolveJianghuDef(mgr, GSchool, seed)
            local name = Xaou_ResolveJianghuName(mgr, def, seed)
            local status = "在场"
            pcall(function()
                if GSchool:IsJianghuNpcDie(seed) then status = "已死亡"
                elseif GSchool:IsJianghuNpcLeave(seed) then status = "已离开" end
            end)

            local fav = "未知"
            local open = "关闭"
            if know ~= nil then
                fav = tostring(know.favour or "?")
                if tonumber(know.hlock or 0) == 1 then open = "开启" end
            end

            table.insert(list, {
                text = name .. "【" .. status .. " | ❤" .. fav .. " | 心境:" .. open .. "】",
                page = "jhnpc_" .. tostring(seed)
            })

            if #list >= maxCount then break end
        end
    end)

    if not ok then
        table.insert(list, {text="ERROR 拉取名单失败", actions={{kind="message", title="其他宗门 NPC", text=tostring(err)}}})
    end
    if #list == 0 then
        table.insert(list, {text="未找到 其他宗门 NPC", actions={{kind="message", title="其他宗门 NPC", text="未找到 JianghuNpcs 数据"}}})
    end

    return list
end

function Xaou_BuildJianghuNpcCommands(page)
    local all = Xaou_BuildJianghuNpcRawList(9999)

    local perPage = 16
    local pageNo = tonumber(page or 1) or 1
    if pageNo < 1 then pageNo = 1 end

    local total = #all
    local totalPage = math.ceil(total / perPage)
    if totalPage < 1 then totalPage = 1 end
    if pageNo > totalPage then pageNo = totalPage end

    local list = {}
    local startIndex = (pageNo - 1) * perPage + 1
    local endIndex = math.min(startIndex + perPage - 1, total)

    for i = startIndex, endIndex do
        table.insert(list, all[i])
    end

    local prevPage = pageNo - 1
    local nextPage = pageNo + 1

    -- 翻页按钮：将页码文字与下一页按钮分开，以免混淆
    if prevPage < 1 then
        table.insert(list, {text="◀ 已是第一页", actions={{kind="message", title="其他宗门 NPC", text="此处已是第一页"}}})
    else
        table.insert(list, {text="◀ 上一页", page="jianghu_p" .. tostring(prevPage)})
    end

    if nextPage > totalPage then
        table.insert(list, {text="页 " .. tostring(pageNo) .. "/" .. tostring(totalPage) .. " | 已是最后一页", actions={{kind="message", title="其他宗门 NPC", text="此处已是最后一页"}}})
    else
        table.insert(list, {text="页 " .. tostring(pageNo) .. "/" .. tostring(totalPage) .. " | 下一页 ▶", page="jianghu_p" .. tostring(nextPage)})
    end

    return list
end

function Xaou_BuildJianghuNpcActionPage(page)
    local seed = tostring(page):gsub("jhnpc_", "")
    return {
        { text="🤝 敞开心扉", actions={{kind="openheartseed", seed=seed}} },
        { text="💞 敞开心扉 + 好感拉满", actions={{kind="openheartseed", seed=seed, favor=true}} },
        { text="📋 查看详情", actions={{kind="jhinfo", seed=seed}} },
        { text="◀ 返回", page="jianghu" },
    }
end

function Xaou_GetNpcCommands(page)
    page = tostring(page or "main")

    if page == "main" then
        return {
            { text="1. 快捷设置", page="quick" },
            { text="2. 角色", page="character" },
            { text="3. 战斗", page="combat" },
            { text="5. 炼丹", page="cancel" },
            { text="6. 更多", page="more" },
            { text="7. 其他宗门 NPC", page="jianghu" },
            
        }

    elseif page == "quick" then
        return {
            { text="1. 困难模式", actions={
                {kind="modifier", prop="RecoveryPower", value=999},
                {kind="modifier", prop="MagicDamageRecoveryPowerAddV", value=9999},
                {kind="modifier", prop="LingAbsorbSpeed", value=1000},
                {kind="modifier", prop="NutritionToJingYuanK", value=1000},
                {kind="modifier", prop="NutritionWaterAutoRecover", value=1000},
            }},
            { text="2. 无需进食/饮水/疲惫", actions={
                {kind="modifier", prop="FatigueConsumeConstant", value=-10},
                {kind="modifier", prop="WaterConsumeConstant", value=-10},
                {kind="modifier", prop="HappyConsumeConstant", value=-10},
                {kind="modifier", prop="NutritionConsumeConstant", value=-10},
                {kind="modifier", prop="PracticeFoodConsumeConstant", value=-10},
            }},
            { text="3. 天赋最高", actions={
                {kind="modifier", prop="IntelligenceSkillEXPConstant", value=999},
                {kind="modifier", prop="PotentialOfBasepracticeAddValue", value=1000},
                {kind="modifier", prop="BasepracticeSpeedCoefficient", value=1000},
                {kind="modifier", prop="DeepPracticeSpeedSpecialCoefficient", value=1000},
                {kind="modifier", prop="MindStateBaseValue", value=1000},
                {kind="modifier", prop="SpeedOfMindStateCoefficient", value=1000},
                {kind="modifier", prop="SpeedOfMindStateCoefficientByMoods", value=-1000},
                {kind="modifier", prop="InspirationCoefficient", value=1000},
            }},
            { text="4. 神器/神丹炼制", actions={
                {kind="modifier", prop="FabaoMake_SpeedAddV", value=100000},
                {kind="modifier", prop="FabaoMake_SuccessRateAddV", value=100000},
                {kind="modifier", prop="FabaoMake_LingInheritRateAddV", value=100000},
                {kind="modifier", prop="FabaoMake_QualityAddV", value=100000},
                {kind="modifier", prop="FabaoMake_TwelveRateChance", value=100000},
                {kind="modifier", prop="DanMake_Speed", value=100000},
                {kind="modifier", prop="DanMake_SpeedAddV", value=100000},
                {kind="modifier", prop="DanMake_SuccessRate", value=100000},
                {kind="modifier", prop="DanMake_SuccessRateAddV", value=100000},
            }},
            { text="5. 丹药产量×100", actions={{kind="modifier", prop="DanMake_YieldAddP", value=100}} },
            { text="6. 战力极限", actions={
                {kind="modifier", prop="NpcFight_BaseHitChance", value=1000},
                {kind="modifier", prop="NpcFight_BaseDodgeChance", value=1000},
                {kind="modifier", prop="NpcFight_ShieldConversionEquipAdd", value=1000},
                {kind="modifier", prop="NpcFight_FabaoNum", value=5},
                {kind="modifier", prop="NpcFight_FabaoPowerAddP", value=1000},
                {kind="modifier", prop="NpcFight_SpellPowerAddP", value=1000},
                {kind="modifier", prop="NpcFight_ShieldConversionRateAddP", value=1000},
            }},
            { text="7. 修炼加成", actions={
                {kind="modifier", prop="LeadExperienceAddtion", value=999},
                {kind="modifier", prop="WorldMapFlySpeed", value=1000},
                {kind="modifier", prop="WorldMapFlySpeedAddP", value=1000},
                {kind="modifier", prop="ExperiencePrestigeAddP", value=1000},
                {kind="modifier", prop="ExperienceFindSpeedAddV", value=1000},
            }},
            { text="8. 工作效率最高", actions={
                {kind="modifier", prop="GlobalEfficiency", value=100000},
                {kind="modifier", prop="BaseWorkSpeed", value=999},
            }},
            { text="9. ◀ 返回", page="main" },
        }

    elseif page == "character" then
        return {
            { text="提升五行抗性 +999", actions={
                {kind="modifier", prop="NpcFight_ShieldResistanceToJin", value=999},
                {kind="modifier", prop="NpcFight_ShieldResistanceToMu", value=999},
                {kind="modifier", prop="NpcFight_ShieldResistanceToShui", value=999},
                {kind="modifier", prop="NpcFight_ShieldResistanceToHuo", value=999},
                {kind="modifier", prop="NpcFight_ShieldResistanceToTu", value=999},
            }},
            { text="提升身体恢复 +999", actions={{kind="modifier", prop="RecoveryPower", value=999}} },
            { text="提升移动速度 +999", actions={{kind="modifier", prop="MoveSpeed", value=999}} },
            { text="提升基础心情 +999", actions={{kind="modifier", prop="BaseEmotionAddV", value=999}} },
            { text="提升最低舒适温度 +999", actions={{kind="modifier", prop="ComfyTMin", value=999}} },
            { text="提升最高舒适温度 +999", actions={{kind="modifier", prop="ComfyTMax", value=999}} },
            { text="极限最低耐受温度 +999", actions={{kind="modifier", prop="ToleranceTMin", value=999}} },
            { text="极限最高耐受温度 +999", actions={{kind="modifier", prop="ToleranceTMax", value=999}} },
            { text="提升疼痛耐受 +999", actions={{kind="modifier", prop="PainTolerance", value=999}} },
            { text="噩梦发生率 +0.1", actions={{kind="modifier", prop="NightmareHappenPercent", value=0.1}} },
            { text="美梦发生率 +1", actions={{kind="modifier", prop="NiceDreamHappenPercent", value=1}} },
            { text="调整比率: 能量消耗 +999", actions={{kind="modifier", prop="FatigueConsumeConstant", value=999}} },
            { text="调整加成: 能量恢复 +999", actions={{kind="modifier", prop="FatigueRecoveryConstant", value=999}} },
            { text="调整比率: 食物消耗 +999", actions={{kind="modifier", prop="NutritionConsumeConstant", value=999}} },
            { text="调整加成: 食物恢复 +999", actions={{kind="modifier", prop="NutritionRecoveryConstant", value=999}} },
            { text="调整比率: 饮水消耗 +999", actions={{kind="modifier", prop="WaterConsumeConstant", value=999}} },
            { text="调整加成: 饮水恢复 +999", actions={{kind="modifier", prop="WaterRecoveryConstant", value=999}} },
            { text="调整比率: 娱乐消耗 +999", actions={{kind="modifier", prop="HappyConsumeConstant", value=999}} },
            { text="调整加成: 娱乐恢复 +999", actions={{kind="modifier", prop="NiceDreamHappenPercent", value=999}} },
            { text="调整比率: 真元消耗 +999", actions={{kind="modifier", prop="PracticeFoodConsumeConstant", value=999}} },
            { text="调整加成: 真元恢复 +999", actions={{kind="modifier", prop="PracticeFoodRecoveryConstant", value=999}} },
            { text="调整加成: 内伤恢复 +999", actions={{kind="modifier", prop="MagicDamageRecoveryPowerAddV", value=999}} },
            { text="调整潜力加成 +999", actions={{kind="modifier", prop="PotentialOfBasepracticeAddValue", value=999}} },           
            { text="调整天劫惩罚加成 +999", actions={{kind="modifier", prop="GodPenaltyAddV", value=999}} }, 
            { text="调整心境稳定度 +999", actions={{kind="modifier", prop="SpeedOfMindStateCoefficient", value=999}} }, 
            { text="基础心境 +999", actions={{kind="modifier", prop="MindStateBaseValue", value=999}} },    
            { text="调整心情对心境的影响 +999", actions={{kind="modifier", prop="SpeedOfMindStateCoefficientByMoods", value=999}} },
            { text="调整加成: 灵气吸收速度 +999", actions={{kind="modifier", prop="LingAbsorbSpeed", value=999}} },
            { text="调整基础灵气 +999", actions={{kind="modifier", prop="_SPECIAL_NOADD_NpcLingMaxValue", value=999}} },
            { text="调整 NPC 最大灵力 +999", actions={{kind="modifier", prop="NpcLingMaxValue", value=999}} },
            { text="调整潜力加成 +999", actions={{kind="modifier", prop="PotentialOfBasepracticeAddValue", value=999}} },           
            { text="调整天劫惩罚加成 +999", actions={{kind="modifier", prop="GodPenaltyAddV", value=999}} }, 
            { text="调整心境稳定度 +999", actions={{kind="modifier", prop="SpeedOfMindStateCoefficient", value=999}} }, 
            { text="提升寿元 +999", actions={{kind="modifier", prop="MaxAge", value=999}} },
            { text="调整倍率: 突破瓶颈几率 +999", actions={{kind="modifier", prop="PracticeRateAddPFromDan", value=999}} },
            { text="调整速度: 历练飞行速度 +999", actions={{kind="modifier", prop="WorldMapFlySpeed", value=999}} },
            { text="调整加成: 历练飞行速度 +999", actions={{kind="modifier", prop="WorldMapFlySpeedAddP", value=999}} },
            { text="调整倍率: 历练瓶颈时间 +999", actions={{kind="modifier", prop="ExperienceNeckTimeCostCoefficient", value=999}} },            
            { text="调整瓶颈倒数前的延迟时间 +999", actions={{kind="modifier", prop="NeckCountdownAddV", value=999}} },
            { text="调整最大秘藏秘籍数量 +999", actions={{kind="modifier", prop="EsotericaNum", value=999}} },
            { text="调整数值: 额外修炼之力 +999", actions={{kind="modifier", prop="AbilityLvAddV", value=999}} }, 
            { text="调整倍率: 历练声望 +999", actions={{kind="modifier", prop="ExperiencePrestigeAddP", value=999}} }, 
            { text="调整速度: 历练探索速度 +999", actions={{kind="modifier", prop="ExperienceFindSpeedAddV", value=999}} },
            { text="调整比率: 真元获取效率 +999", actions={{kind="modifier", prop="NutritionToJingYuanK", value=999}} },
            { text="调整灵气吸收效率 +999", actions={{kind="modifier", prop="NutritionWaterAutoRecover", value=999}} },
            { text="装备护盾转化加成 +999", actions={{kind="modifier", prop="NpcFight_ShieldConversionEquipAdd", value=999}} },
            { text="调整倍率: 法宝灵力恢复 +999", actions={{kind="modifier", prop="NpcFight_FabaoLingRecoverK", value=999}} },
            { text="调整加成: 法宝威力 +999", actions={{kind="modifier", prop="NpcFight_FabaoPowerAddP", value=999}} },           
            { text="调整加成: 法宝灵力恢复 +999", actions={{kind="modifier", prop="NpcFight_FabaoLingRecoverAddP", value=999}} }, 
            { text="调整加成: 法宝攻击速度 +999", actions={{kind="modifier", prop="NpcFight_FabaoCoolDownAddP", value=999}} }, 
            { text="学习速度 +999", actions={{kind="modifier", prop="IntelligenceSkillEXPConstant", value=999}} },
            { text="调整法阵容量 +999", actions={{kind="modifier", prop="NpcFight_ZhenEnginePower", value=999}} },
            { text="调整悟性 +999", actions={{kind="modifier", prop="InspirationCoefficient", value=999}} },
            
            { text="调整加成: 修炼速度 +999", actions={{kind="modifier", prop="DeepPracticeSpeedSpecialCoefficient", value=999}} },
            { text="调整加成: 筑基速度 +999", actions={{kind="modifier", prop="BasepracticeSpeedCoefficient", value=999}} },            
            { text="调整基础工作速度", actions={{kind="modifier", prop="BaseWorkSpeed", value=999}} },
            { text="调整经验获取加成", actions={{kind="modifier", prop="LeadExperienceAddtion", value=999}} },           
            { text="整体工作效率 +999", actions={{kind="modifier", prop="GlobalEfficiency", value=999}} }, 
 

            
        }

        elseif page == "combat" then
        return {
            { text="提升最大气血 +999", actions={{kind="modifier", prop="MaxHp", value=999}} },
            { text="提升命中几率 +999", actions={{kind="modifier", prop="NpcFight_BaseHitChance", value=999}} },
            { text="提升闪避几率 +999", actions={{kind="modifier", prop="NpcFight_BaseDodgeChance", value=999}} },
            { text="提升法宝攻击威力", actions={{kind="modifier", prop="NpcFight_FabaoPowerAddP", value=999}} },
            { text="提升护盾护甲 +999", actions={{kind="modifier", prop="NpcFight_ShieldConversionRateAddP", value=999}} },
            { text="增加5个法宝栏位", actions={{kind="modifier", prop="NpcFight_FabaoNum", value=5}} },
            { text="提升法术威力 +999", actions={{kind="modifier", prop="NpcFight_SpellPowerAddP", value=999}} },
            { text="提升视野范围 +999", actions={{kind="modifier", prop="VisionRadius", value=999}} },
            { text="提升法宝飞行速度", actions={{kind="modifier", prop="NpcFight_FabaoFlySpeedAddP", value=999}} }, 
            { text="提升法宝转向速度", actions={{kind="modifier", prop="NpcFight_FabaoTurnSpeedAddP", value=999}} },
            { text="提升法宝击退抗性", actions={{kind="modifier", prop="NpcFight_FabaoRepelResist", value=999}} },            
            { text="提升法宝尾迹长度", actions={{kind="modifier", prop="NpcFight_FabaoTrailingLengthAddP", value=999}} },
            { text="提升法术施法时间", actions={{kind="modifier", prop="NpcFight_SpellCastTimeAddP", value=999}} },           
            { text="提升隐匿值", actions={{kind="modifier", prop="NpcFight_SneakValue", value=999}} }, 
            { text="调整加成: 法宝最大灵力 +999", actions={{kind="modifier", prop="NpcFight_FabaoMaxLingAddP", value=999}} },
            { text="调整加成: 法宝击退距离 +999", actions={{kind="modifier", prop="NpcFight_FabaoRepelDistanceAddV", value=999}} }, 
            { text="调整加成: 功法灵力消耗 +999", actions={{kind="modifier", prop="NpcFight_SpellLingCostAddP", value=999}} },
            { text="调整功法攻击威力", actions={{kind="modifier", prop="NpcFight_SpellPowerAddP", value=999}} },            
            { text="调整加成: 功法冷却 +999", actions={{kind="modifier", prop="NpcFight_SpellCoolDownAddP", value=999}} },
            { text="调整加成: 能量护盾强度 +999", actions={{kind="modifier", prop="NpcFight_ShieldConversionRate", value=999}} },           
            { text="调整倍率: 能量护盾强度 +999", actions={{kind="modifier", prop="NpcFight_ShieldConversionRateAddP", value=999}} }, 
            { text="调整法阵范围", actions={{kind="modifier", prop="NpcFight_ZhenKeyPointNum", value=999}} }, 
            
            
            
            
            
        }
        
        
         
        
        
        
        
        elseif page == "cancel" then
        return {
            { text="调整加成: 丹炉上限 +999", actions={{kind="modifier", prop="MaxAccumulativeLingAddV", value=999}} },
            { text="调整加成: 法宝炼制速度 +999", actions={{kind="modifier", prop="FabaoMake_SpeedAddV", value=999}} }, 
            { text="调整加成: 法宝炼制成功率 +999", actions={{kind="modifier", prop="FabaoMake_SuccessRateAddV", value=999}} },
            { text="调整加成: 法宝品阶 +999", actions={{kind="modifier", prop="FabaoMake_LingInheritRateAddV", value=999}} },            
            { text="调整加成: 法宝品质 +999", actions={{kind="modifier", prop="FabaoMake_QualityAddV", value=999}} },
            { text="调整基础神器铸造成功率", actions={{kind="modifier", prop="FabaoMake_TwelveRateChance", value=999}} },           
            { text="调整速度: 炼丹 +999", actions={{kind="modifier", prop="DanMake_Speed", value=999}} }, 
            { text="调整加成: 炼丹速度 +999", actions={{kind="modifier", prop="DanMake_SpeedAddV", value=999}} },
            { text="调整加成: 炼丹技能成功率 +999", actions={{kind="modifier", prop="DanMake_SuccessRate", value=999}} },
            { text="调整加成: 炼丹成功率 +999", actions={{kind="modifier", prop="DanMake_SuccessRateAddV", value=999}} },
            { text="调整加成: 炼丹技能产量 +999", actions={{kind="modifier", prop="DanMake_Yield", value=999}} }, 
            { text="调整加成: 丹药产量 +999", actions={{kind="modifier", prop="DanMake_YieldAddP", value=999}} },
            

        }
        
        
        elseif page == "more" then
        return {
            { text="1. 增加: 信徒数量转化为力量", actions={{kind="modifier", prop="GodPractice_LingConvert", value=999}} },
            { text="2. 增加信徒数量", actions={{kind="modifier", prop="GodCity_MaxResident", value=9999}} },            
            { text="3. 调整核心信徒上限", actions={{kind="modifier", prop="GodCity_MaxCoreBeliever", value=999}} },
            { text="4. 调整神系天劫", actions={{kind="modifier", prop="GodCity_ThunderAddion", value=999}} },           
            { text="5. 增加神国信仰获取加成", actions={{kind="modifier", prop="GodCity_PracticeEffect", value=999}} },
            { text="6. 调整天神护卫属性倍率", actions={{kind="modifier", prop="GodCity_GuardEffect", value=5}} },
            { text="7. 调整成神加成", actions={{kind="modifier", prop="GodPractice_GodPowerAddV", value=999}} },
        }
    elseif page == "cancel" then
        return {
            { text="1. 关闭困难模式", actions={
                {kind="modifier", prop="RecoveryPower", value=-999},
                {kind="modifier", prop="MagicDamageRecoveryPowerAddV", value=-9999},
                {kind="modifier", prop="LingAbsorbSpeed", value=-1000},
                {kind="modifier", prop="NutritionToJingYuanK", value=-1000},
                {kind="modifier", prop="NutritionWaterAutoRecover", value=-1000},
            }},
            { text="2. 重置 进食/饮水/疲惫", actions={
                {kind="modifier", prop="FatigueConsumeConstant", value=10},
                {kind="modifier", prop="WaterConsumeConstant", value=10},
                {kind="modifier", prop="HappyConsumeConstant", value=10},
                {kind="modifier", prop="NutritionConsumeConstant", value=10},
                {kind="modifier", prop="PracticeFoodConsumeConstant", value=10},
            }},
            { text="3. 重置 天赋最高", actions={
                {kind="modifier", prop="IntelligenceSkillEXPConstant", value=-999},
                {kind="modifier", prop="PotentialOfBasepracticeAddValue", value=-1000},
                {kind="modifier", prop="BasepracticeSpeedCoefficient", value=-1000},
                {kind="modifier", prop="DeepPracticeSpeedSpecialCoefficient", value=-1000},
                {kind="modifier", prop="MindStateBaseValue", value=-1000},
                {kind="modifier", prop="SpeedOfMindStateCoefficient", value=-1000},
                {kind="modifier", prop="SpeedOfMindStateCoefficientByMoods", value=1000},
                {kind="modifier", prop="InspirationCoefficient", value=-1000},
            }},
            { text="4. 重置 力量战斗", actions={
                {kind="modifier", prop="NpcFight_BaseHitChance", value=-1000},
                {kind="modifier", prop="NpcFight_BaseDodgeChance", value=-1000},
                {kind="modifier", prop="NpcFight_FabaoNum", value=-5},
                {kind="modifier", prop="NpcFight_FabaoPowerAddP", value=-1000},
                {kind="modifier", prop="NpcFight_SpellPowerAddP", value=-1000},
            }},
            { text="5. 重置 工作速度", actions={
                {kind="modifier", prop="GlobalEfficiency", value=-100000},
                {kind="modifier", prop="BaseWorkSpeed", value=-999},
            }},
            { text="6. ◀ 返回", page="main" },
        }

    elseif page == "more" then
        return {
            
            { text="1. 立即突破", actions={{kind="breakthrough"}} },
            { text="2. 复活 NPC", actions={{kind="addmodifier", id="Modifier_YinYangShuangYu76"}} },
            { text="3. 妖兽/敌人", page="beast" },
            { text="4. 夺取 NPC 秘宝", actions={{kind="addmodifier", id="Dan_BaiYanLang76"}} },
            { text="5. 提升全部五项属性", actions={{kind="addmodifier", id="QuanBu76"}} },
            { text="6. 推迟天劫", actions={{kind="addmodifier", id="Dan_ZhongLi76"}} },
            { text="7. 更改游戏时间", page="Xaou_1" },
            
            { text="10. 下一页 ▶", page="more1" },
        }
        
    elseif page == "more1" then
        return {
            
            { text="9. ◀ 返回", page="more" },
            { text="3. 下一页 ▶", page="more" },
            
            
        }

    elseif page == "world" then
        return {
            { text="1. 时间 / 季节 / 天气", actions={{kind="story", story="TQSJJJXG"}} },
            
            
            { text="4. 开启地图迷雾", actions={{kind="message", title="系统", text="开启迷雾功能已绑定至主文件的 Toggle/OpenFog"}} },
            { text="5. 原版时间调整菜单", actions={{kind="story", story="BuildMode_ChangeTime"}} },
            { text="6. 菜单天气原", actions={{kind="story", story="BuildMode_ChangeWeather"}} },
            { text="7. ◀ 返回", page="more" },
        }

    elseif page == "beast" then
        return {
            { text="1. 召唤妖兽 : 青龙", actions={{kind="addmodifier", id="Dan_ChiHuo76"}} },
            { text="2. 召唤妖兽 : 火凤凰", actions={{kind="addmodifier", id="Dan_Huoji76"}} },
            { text="3. 召唤妖兽 : 火龙", actions={{kind="addmodifier", id="Dan_YuMu76"}} },
            { text="4. 随机召唤妖兽", actions={{kind="addmodifier", id="Dan_KaoRou76"}} },
            { text="5. 召唤山贼", actions={{kind="addmodifier", id="Dan_MiMi76"}} },
            { text="6. 高级山贼", actions={{kind="addmodifier", id="Dan_SuperMiMi76"}} },
            
            { text="10. ◀ 返回", page="more" },
        }

   

    elseif page == "system" then
        return {
            
            { text="3. 打开物品生成器", actions={{kind="raw", code="Xaou_OpenIconItemSpawner();"}} },
            { text="4. GitHub 开发者", actions={{kind="url", url="https://github.com/xaouxaou009-debug/Mod"}} },
            { text="5. 模组信息", actions={{kind="message", title="XAOU", text="开发者: xaouxaou009\n系统: XAOU Mod Center"}} },
            { text="6. ◀ 返回", page="more" },
        }
    elseif page == "Xaou_1" then
        return {
            { text="1. 清晨", actions={{kind="changetime", hour=5}} },
            { text="2. ☀ 正午", actions={{kind="changetime", hour=11}} },
            { text="3. 傍晚", actions={{kind="changetime", hour=17}} },
            { text="4. 深夜", actions={{kind="changetime", hour=1}} },
            { text="5. 收获季天气", actions={{kind="changeweather", weather="HarvestAir"}} },
            { text="6. ◀ 返回", page="more" },
        }

    elseif page == "jianghu" then
        return Xaou_BuildJianghuNpcCommands(1)

    elseif Xaou_IsJianghuPagedPage(page) then
        local pno = tonumber(string.match(tostring(page), "jianghu_p(%d+)")) or 1
        return Xaou_BuildJianghuNpcCommands(pno)

    elseif page == "jianghu_all" then
        return Xaou_BuildJianghuNpcRawList(9999)

    elseif string.sub(tostring(page), 1, 6) == "jhnpc_" then
        return Xaou_BuildJianghuNpcActionPage(page)

    elseif page == "debug" then
        local lines = Xaou_BuildNpcDebugLines(Xaou_CurrentNpcTarget)
        local list = {}
        for i, line in ipairs(lines) do
            table.insert(list, { text=tostring(i) .. ". " .. tostring(line), actions=nil })
        end
        table.insert(list, { text="◀ 返回", page="main" })
        return list
    end

    return {}
end
