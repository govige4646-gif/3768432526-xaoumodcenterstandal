-- Shared TH/EN localization for every Xaou standalone window.

Xaou_ModCenter_Language = Xaou_ModCenter_Language or "th"

local XAOU_EN = {
    ["全部"]="All", ["食物"]="Food", ["丹药"]="Pills", ["药物"]="Medicine",
    ["符箓"]="Talismans", ["武器"]="Weapons", ["材料"]="Materials", ["其他"]="Other",
    ["快捷"]="Quick", ["角色"]="Character", ["战斗"]="Combat", ["移除增益"]="Remove Buffs",
    ["更多"]="More", ["世界"]="World", ["季节"]="Season", ["天气"]="Weather",
    ["主菜单"]="Main Menu", ["工作"]="Work", ["宗门"]="Sect", ["世界/时间"]="World / Time",
    ["妖兽"]="Beasts", ["小世界"]="Mini Universe", ["系统"]="System",
    ["特殊建筑"]="Special Buildings", ["秘籍"]="Manuals", ["秘籍书册"]="Manual Books",
    ["解锁功法"]="Unlock Arts", ["传送"]="Teleport", ["状态"]="Status",
    ["刷新"]="Refresh", ["关闭"]="Close", ["返回 Mod 中心"]="Back to Mod Center",
    ["◀ 上一页"]="◀ Previous", ["下一页 ▶"]="Next ▶", ["◀ 返回"]="◀ Back",
    ["选择 NPC"]="Select NPC", ["就绪"]="Ready", ["可学习功法"]="Ready to learn",
    ["无法读取"]="Unavailable", ["已启用"]="Enabled", ["已禁用"]="Disabled",
    ["已打开"]="Opened", ["未打开"]="Not opened", ["未知"]="Unknown",
    ["在场"]="Present", ["已死亡"]="Deceased", ["已离开"]="Left",

    ["管理 NPC"]="Manage NPC", ["选择需要的指令"]="Choose a command",
    ["快捷设置"]="Quick Settings", ["炼丹"]="Alchemy", ["其他宗门 NPC"]="Other Sect NPCs",
    ["正在执行指令"]="Running command", ["成功"]="Success", ["失败"]="Failed",
    ["游戏未确认结果"]="The game did not confirm the result",
    ["该指令在新窗口中暂不支持"]="This command is not supported in the new window",

    ["自动学习功法"]="Automatic Learning", ["学习宗门全部功法"]="Learn All Sect Arts",
    ["学习当前功法"]="Learn Current Art", ["学习书阁全部秘籍"]="Learn All Library Manuals",
    ["全部功法"]="All Arts", ["当前功法"]="Current Art", ["书阁秘籍"]="Library Manuals",
    ["开始学习"]="Start Learning", ["当前功法学习成功"]="Current art learned successfully",
    ["书阁全部秘籍学习成功"]="All library manuals learned successfully",
    ["宗门全部功法学习成功"]="All sect arts learned successfully",
    ["正在学习功法，请稍候..."]="Learning arts. Please wait...",
    ["未找到可学习的功法"]="No learnable arts found",
    ["未找到可学习的功法，或部分数据不受支持"]="No learnable arts were found, or some data is unsupported",

    ["秘籍菜单"]="Manual Menu", ["Xaou 秘籍中心"]="Xaou Book Center",
    ["选择需要的秘籍指令"]="Choose a manual command",
    ["用作秘籍与功法指令接收者"]="Recipient for manuals and cultivation-art commands",
    ["打开指令"]="Opened command",
    ["全部主系功法"]="Unlock All Main Arts", ["随机天阶功法×20"]="Random Heaven-Tier Arts ×20",
    ["传送1"]="Teleport", ["指令已打开"]="Command opened", ["传送菜单已打开"]="Teleport menu opened",
    ["传送地图已打开"]="Teleport map opened", ["未找到目标 NPC"]="Target NPC not found",
    ["未找到指令"]="Command not found", ["该指令没有 Story 条目"]="This command has no Story entry",

    ["将秘籍存入书阁"]="Store Manuals in Library", ["地图上的秘籍"]="Manuals on the Map",
    ["用作自动登记秘籍入书阁"]="Used to register manuals in the library automatically",
    ["▶ 存入秘籍"]="▶ Store Manuals", ["正在存入秘籍，请稍候..."]="Storing manuals. Please wait...",
    ["确认将地图上全部秘籍存入书阁吗？"]="Store every manual on the map in the library?",
    ["原因不明"]="Unknown reason", ["秘籍已成功存入书阁"]="Manuals stored successfully",

    ["建造工具"]="Construction Tools", ["控制 Xaou 辅助建造系统"]="Xaou construction assistance",
    ["建造状态"]="Construction Status", ["▶ 建造工具"]="▶ Build Tools",
    ["快速建造"]="Quick Build", ["免费建造"]="Free Build", ["选择建造模式"]="Choose Construction Mode",
    ["点击按钮开启或关闭，系统会立即显示最新状态"]="Tap a button to toggle it. The latest state appears immediately.",
    ["全部工具关闭"]="Disable All Tools", ["刷新状态"]="Refresh Status",
    ["未找到建筑列表"]="Building definitions not found", ["状态修改失败"]="Failed to change state",
    ["工具关闭失败"]="Failed to disable tools",

    ["控温炉"]="Temperature Furnace", ["设定房间的目标温度"]="Set the target temperature for this room",
    ["降低10°C"]="Decrease 10°C", ["降低1°C"]="Decrease 1°C", ["升高1°C"]="Increase 1°C",
    ["升高10°C"]="Increase 10°C", ["复位20°C"]="Reset to 20°C", ["常用温度"]="Common Temperatures",
    ["选择预设值或逐度调整，然后点击保存"]="Choose a preset or adjust the value, then save.",
    ["未找到目标建筑"]="Target building not found",
    ["Xaou009 建筑系统"]="Xaou009 Building System",
    ["只学习 NPC 正在修习的功法，并解锁其支持的秘籍与功法分支"]="Learn only the NPC's current art and unlock its supported manuals and branches.",
    ["通过游戏真实学习系统学习书阁中每一本秘籍，跳过已学习的秘籍"]="Learn every library manual through the game's real learning system and skip manuals already learned.",
    ["学习宗门全部功法，自动跳过游戏不支持的功法或节点"]="Learn all sect arts and automatically skip unsupported arts or nodes.",

    ["世界与物品工具"]="World and Item Tools", ["公共工具"]="Shared Tools",
    ["设置 FPS"]="Frame Rate Settings", ["设置帧率"]="Frame Rate Settings",
    ["为手机屏幕设定帧率"]="Set the frame rate for the mobile display",
    ["帧率"]="Frame Rate", ["目标帧率"]="Target Frame Rate",
    ["实测帧率"]="Measured Frame Rate", ["正在测量..."]="Measuring...",
    ["省电"]="Power Saving", ["均衡"]="Balanced", ["流畅"]="Smooth", ["最高"]="Maximum",
    ["选择帧率"]="Choose Frame Rate", ["自动"]="Automatic",
    ["实际效果取决于屏幕、设备与散热限制"]="Actual performance depends on the display, device, and thermal limits.",
    ["实际效果取决于屏幕与设备"]="Actual performance depends on the display and device.",
    ["此设置不会改变游戏时间流速与物理系统"]="This setting does not change game speed or physics.",
    ["帧率设置失败"]="Failed to set frame rate",
    ["物品"]="Items", ["迷雾"]="Fog", ["自动收纳"]="Auto Storage",
    ["开启"]="On", ["关闭"]="Off", ["返回 Mod 中心"]="Back to Mod Center",

    ["生成物品"]="Spawn Items", ["选择物品"]="Select Item", ["点击物品查看详情"]="Tap an item to view details",
    ["选择分类与所需物品"]="Choose a category and an item",
    ["数量"]="Amount", ["分类"]="Category", ["条目"]="items", ["搜索"]="Search",
    ["物品生成成功"]="Items spawned successfully", ["物品生成失败"]="Failed to spawn items",
    ["未找到物品"]="Item not found", ["未找到可放置位置"]="No valid drop position found",
    ["未找到生成物品窗口"]="Item Spawner window not found", ["窗口打开失败"]="Failed to open window",

    ["其他宗门 NPC"]="Other Sect NPCs", ["状态: -\n好感: -\n警惕: -\n敞开心扉: -"]="Status: -\nFavor: -\nVigilance: -\nHeart: -",
    ["选择角色以敞开心扉或提升好感度"]="Select a character to open their heart or increase favor.",
    ["敞开心扉"]="Open Heart", ["敞开心扉+好感拉满"]="Open Heart + Max Favor",
    ["测试按钮"]="Test button", ["召唤神兽"]="Summon divine beast",
    ["召唤神兽失败"]="Failed to summon divine beast", ["精英敌人已生成"]="Elite enemies created",
    ["生成精英敌人失败"]="Failed to create elite enemies", ["未找到 GameUlt.CallBoss"]="GameUlt.CallBoss not found",
    ["召唤首领"]="Summon Boss", ["召唤首领失败"]="Failed to summon boss",

    ["时间 / 季节 / 天气"]="Time / Season / Weather",
    ["选择时段，或打开季节与天气设置页"]="Choose a time of day, season, or weather setting.",
    ["清晨"]="Morning", ["正午"]="Noon", ["傍晚"]="Evening", ["夜晚"]="Night",
    ["选择季节"]="Choose Season", ["选择天气"]="Choose Weather",
    ["物品工具"]="Item Tools", ["先选择地面的物品，再打开 Xaou 工具使用这些指令"]="Select an item on the ground, then use a Xaou tool.",
    ["物品数量×2"]="Double Item Stack ×2", ["炼妖/提升品阶"]="Demon Refining / Raise Tier",
    ["炼灵"]="Spirit Refining", ["灵力充满"]="Fill Spiritual Energy",
    ["法宝天劫×36"]="36 Artifact Tribulations",
    ["世界工具"]="World Tools", ["控制地图、迷雾与自动收纳"]="Control the map, fog, and automatic storage.",
    ["开启地图全部地点"]="Reveal All Map Locations", ["开启/关闭地图迷雾"]="Toggle Map Fog",
    ["开启/关闭自动收纳"]="Toggle Automatic Storage", ["立即收纳进库"]="Store Items Now",
    ["将世界日期移动到所选季节的起点"]="Move the world date to the beginning of the selected season.",
    ["春季"]="Spring", ["夏季"]="Summer", ["秋季"]="Autumn", ["冬季"]="Winter",
    ["通过游戏 BuildModeHelper 更改当前天气"]="Change current weather through the game's BuildModeHelper.",
    ["晴朗"]="Clear Weather", ["小雨/小雪"]="Light Rain / Snow", ["大雨/大雪"]="Heavy Rain / Snow",
    ["沙尘暴"]="Dust Storm", ["永夜"]="Permanent Night", ["雷暴"]="Lightning Storm",
    ["Xaou 特殊建筑"]="Xaou Special Buildings", ["从特殊建筑分类中建造，再选择建筑使用其专属按钮"]="Build from Special Buildings, then select the building to use its controls.",
    ["灵力传输法阵"]="Spiritual Energy Transfer Array",
    ["正在处理所选物品"]="Managing Selected Item", ["Xaou 为游戏原版系统提供的辅助工具"]="Xaou tools for the original game systems",

    ["青龙"]="Azure Dragon", ["火凤"]="Flame Phoenix", ["烛龙"]="Zhulong",
    ["飞廉灾兽"]="Fei Calamity", ["精英敌人"]="Elite Enemy", ["测试消息"]="Message Test",
    ["空位1"]="Empty Slot 1", ["空位2"]="Empty Slot 2", ["空位3"]="Empty Slot 3",
    ["龙系首领/召唤系统测试\n用于测试按钮与战斗"]="Dragon boss / summon-system test\nUse it to test the controls and combat.",
    ["火系首领/适合测试战斗效果\n通过 GameUlt.CallBoss 召唤"]="Fire boss / suitable for combat-effect tests\nSummoned through GameUlt.CallBoss.",
    ["高级测试首领\n若 ID 与游戏版本不符，可能无法召唤"]="High-level test boss\nThe summon may fail if this ID differs in your game build.",
    ["通过 Map:AddGodAnimal 召唤神兽飞廉\n与 CallBoss 使用不同系统"]="Summon divine beast Fei through Map:AddGodAnimal\nThis uses a different system from CallBoss.",
    ["在地图边缘生成精英敌人\n适合一般战斗测试"]="Create elite enemies at the map edge\nSuitable for general combat tests.",
    ["仅测试按钮\n点击后显示消息，不真正召唤首领"]="Test button only\nShows a message without summoning a boss.",
    ["为将来新增首领预留"]="Reserved for a future boss.",
    ["未找到 FairyGUI / GRoot"]="FairyGUI / GRoot not found", ["无法打开 XaouUI/BossSummon"]="Could not open XaouUI/BossSummon",
}

local XAOU_PREFIX = {
    {"目标 NPC: ", "Target NPC: "}, {"操作者: ", "Operator: "},
    {"开发者: ", "Developer: "}, {"宗门: ", "Sect: "}, {"修炼阶段: ", "Stage: "},
    {"当前功法: ", "Current art: "}, {"页 ", "Page "}, {"数量: ", "Amount: "},
    {"分类: ", "Category: "}, {"搜索: ", "Search: "}, {"已打开指令: ", "Opened command: "},
    {"正在执行指令: ", "Running command: "}, {"成功: ", "Success: "}, {"失败: ", "Failed: "},
    {"目标温度: ", "Target temperature: "}, {"当前房间温度: ", "Room temperature: "},
    {"已保存 ", "Save "}, {"温度已设置为 ", "Temperature set to "},
    {"全部存入 ", "Store all "}, {"确认全部存入 ", "Confirm storing all "},
    {"地图上发现秘籍: ", "Manuals found on map: "}, {"本", " manuals"},
    {"已召唤首领: ", "Summoned boss: "}, {"召唤首领失败: ", "Failed to summon boss: "},
    {"状态: ", "Status: "}, {"好感: ", "Favor: "}, {"警惕: ", "Vigilance: "},
    {"敞开心扉: ", "Heart: "}, {"心境: ", "Heart: "},
    {"迷雾: ", "Fog: "}, {"自动收纳: ", "Auto Storage: "},
    {"快速建造: ", "Quick Build: "}, {"免费建造: ", "Free Build: "},
    {"实测帧率: ", "Measured frame rate: "},
    {"领取20本秘籍，第", "Receive 20 Manuals, Set "},
    {"系统会在清除地面物品前先将秘籍存入书阁", "The game adds each manual to the library before removing it from the ground."},
    {"每个房间可独立设置", "Each room has an independent setting."},
}

-- Common command phrases. These run after exact translations so command lists
-- from the original mod also become readable without changing action IDs.
local XAOU_WORDS = {
    {"未打开", "Not Opened"}, {"已打开", "Opened"}, {"未知", "Unknown"},
    {"已死亡", "Deceased"}, {"已离开", "Left"},
    {"提升全部五项属性", "Increase All Five Attributes"},
    {"立即突破", "Break Through Now"}, {"复活 NPC", "Revive NPC"},
    {"夺取 NPC 秘宝", "Claim NPC Secret Treasure"}, {"推迟天劫", "Delay Heavenly Tribulation"},
    {"困难模式", "Survival Mode"}, {"无需进食/饮水/疲惫", "No Hunger / Thirst / Fatigue"},
    {"天赋最高", "Maximum Talent"}, {"战力极限", "Maximum Combat Power"},
    {"修炼加成", "Training Bonuses"}, {"工作效率最高", "Maximum Work Speed"},
    {"妖兽/敌人", "Beasts / Enemies"}, {"神器/神丹炼制", "Divine Artifact / Pill Refining"},
    {"丹药产量×100", "Pill Output ×100"}, {"打开物品生成器", "Open Item Spawner"},
    {"开启地图迷雾", "Enable Map Fog"}, {"模组信息", "Mod Information"},
    {"开发者", "Developer"}, {"炼丹", "Alchemy"}, {"其他宗门", "Other Sects"},
    {"召唤妖兽", "Summon Beast"}, {"随机召唤妖兽", "Summon Random Beast"},
    {"召唤山贼", "Summon Bandits"}, {"高级山贼", "Summon Elite Bandits"},
    {"下一页", "Next Page"}, {"上一页", "Previous"}, {"已是第一页", "First Page"},
    {"已是最后一页", "Last Page"}, {"查看详情", "View Details"},
    {"提升五行抗性", "Increase Five-Element Resistance"},
    {"提升身体恢复", "Increase Body Recovery"}, {"提升移动速度", "Increase Move Speed"},
    {"提升基础心情", "Increase Base Mood"}, {"提升疼痛耐受", "Increase Pain Tolerance"},
    {"提升视野范围", "Increase Sight Range"}, {"提升寿元", "Increase Lifespan"},
    {"提升最大气血", "Increase Maximum Health"}, {"提升法术威力", "Increase Spell Power"},
    {"提升护盾护甲", "Increase Shield Armor"}, {"提升命中几率", "Increase Hit Chance"},
    {"提升闪避几率", "Increase Dodge Chance"}, {"增加5个法宝栏位", "Add 5 Artifact Slots"},
    {"学习速度", "Learning Speed"}, {"整体工作效率", "Global Work Speed"},
    {"基础心境", "Base Mental State"},
    {"法宝攻击速度", "Artifact Attack Speed"},
    {"灵气吸收速度", "Qi Absorption Speed"},
    {"修炼速度", "Cultivation Speed"}, {"筑基速度", "Foundation Training Speed"},
    {"炼丹速度", "Alchemy Speed"}, {"法宝炼制速度", "Artifact Refining Speed"},
    {"历练飞行速度", "Adventure Flight Speed"},
    {"历练飞行速度", "Adventure Flight Speed"}, {"历练探索速度", "Adventure Exploration Speed"},
    {"能量护盾强度", "Energy Shield Strength"}, {"能量护盾强度", "Energy Shield Strength"},
    {"法宝品质", "Artifact Quality"}, {"法宝威力", "Artifact Power"},
    {"法宝最大灵力", "Maximum Artifact Energy"},
    {"法宝灵力恢复", "Artifact Energy Recovery"},
    {"法宝品阶", "Artifact Tier"}, {"法宝击退距离", "Artifact Knockback Range"},
    {"功法冷却", "Spell Cooldown"}, {"功法攻击威力", "Spell Attack Power"},
    {"功法灵力消耗", "Spell Energy Cost"},
    {"潜力", "Potential"}, {"悟性", "Comprehension"},
    {"炼丹成功率", "Alchemy Success Rate"},
    {"法宝炼制成功率", "Artifact Refining Success Rate"},
    {"炼丹技能成功率", "Skill-Based Alchemy Success Rate"},
    {"炼丹技能产量", "Skill-Based Pill Output"},
    {"丹药产量", "Pill Output"}, {"丹炉上限", "Furnace Limit"},
    {"法阵范围", "Formation Area"}, {"法阵容量", "Formation Capacity"},
    {"心境稳定度", "Mental-State Stability"},
    {"心情对心境的影响", "Mood Effect on Mental State"},
    {"NPC 最大灵力", "Maximum NPC Energy"}, {"基础灵气", "Base Qi"},
    {"额外修炼之力", "Additional Cultivation Power"}, {"真元", "True Qi"},
    {"娱乐", "Entertainment"}, {"能量", "Energy"}, {"饮水消耗", "Water Consumption"},
    {"食物消耗", "Food Consumption"}, {"饮水恢复", "Recovery from Drinking"},
    {"食物恢复", "Recovery from Food"}, {"内伤恢复", "Internal-Injury Recovery"},
    {"能量恢复", "Energy Recovery"}, {"最大秘藏秘籍数量", "Maximum Secret Manuals"},
    {"突破瓶颈几率", "Breakthrough Chance"}, {"历练瓶颈时间", "Adventure Bottleneck Time"},
    {"历练声望", "Adventure Reputation"}, {"天劫惩罚", "Heavenly Tribulation"},
    {"基础神器铸造成功率", "Base Divine Artifact Success Rate"},
    {"调整加成: ", "Adjust Bonus: "}, {"调整倍率: ", "Adjust Multiplier: "},
    {"调整比率: ", "Adjust Rate: "}, {"调整速度: ", "Adjust Speed: "},
    {"调整数值: ", "Adjust: "}, {"增加数值: ", "Increase: "}, {"增加威力", "Increase Power: "},
    {"重置 ", "Reset "}, {"关闭", "Disable "}, {"开启", "Enable "},
}

function Xaou_IsEnglish()
    return Xaou_ModCenter_Language == "en"
end

function Xaou_T(thai, english)
    if Xaou_IsEnglish() then return english or XAOU_EN[tostring(thai)] or thai end
    return thai
end

function Xaou_LocalizeText(value)
    local text = tostring(value or "")
    if not Xaou_IsEnglish() then return text end
    if XAOU_EN[text] ~= nil then return XAOU_EN[text] end
    for _, pair in ipairs(XAOU_PREFIX) do
        text = string.gsub(text, pair[1], pair[2])
    end
    for _, pair in ipairs(XAOU_WORDS) do
        text = string.gsub(text, pair[1], pair[2])
    end
    return XAOU_EN[text] or text
end

function Xaou_SetLanguage(language)
    Xaou_ModCenter_Language = tostring(language) == "en" and "en" or "th"
    return Xaou_ModCenter_Language
end
