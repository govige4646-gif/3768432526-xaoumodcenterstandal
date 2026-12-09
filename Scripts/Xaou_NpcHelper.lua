-- ============================================================
-- XAOU NPC HELPER
-- ============================================================

function Xaou_Show(msg, title)
    if Xaou_LocalizeText then
        msg = Xaou_LocalizeText(msg)
        if title ~= nil then title = Xaou_LocalizeText(title) end
    end
    if world ~= nil and world.ShowMsgBox ~= nil then
        world:ShowMsgBox(tostring(msg), title or "Xaou")
    else
        print("[Xaou] " .. tostring(msg))
    end
end

-- ============================================================
-- V10.5.2 NPC CENTER - integrated target NPC system
-- 配合 NPC 按钮使用: Xaou_OpenNpcControl(bind)
-- ============================================================
Xaou_CurrentNpcTarget = Xaou_CurrentNpcTarget or nil

function Xaou_SafeNpcName(npc)
    if npc == nil then return "尚未选择 NPC" end
    local ok, v = pcall(function()
        if npc.GetName ~= nil then return npc:GetName() end
        return nil
    end)
    if ok and v ~= nil and tostring(v) ~= "" then return tostring(v) end

    ok, v = pcall(function()
        if npc.Name ~= nil then return npc.Name end
        return nil
    end)
    if ok and v ~= nil and tostring(v) ~= "" then return tostring(v) end

    ok, v = pcall(function()
        if npc.def ~= nil and npc.def.ThingName ~= nil then return npc.def.ThingName end
        return nil
    end)
    if ok and v ~= nil and tostring(v) ~= "" then return tostring(v) end

    return tostring(npc)
end


function Xaou_GetRealNpcObject(npc)
    if npc == nil then return nil end

    -- 部分按钮传入的是 Wrapper，需从多条路径尝试寻找真实 object
    local candidates = { npc }
    local function add(v)
        if v ~= nil then table.insert(candidates, v) end
    end

    local ok, v = pcall(function() return npc.npcObj end); if ok then add(v) end
    ok, v = pcall(function() return npc.NpcObj end); if ok then add(v) end
    ok, v = pcall(function() return npc.Npc end); if ok then add(v) end
    ok, v = pcall(function() return npc.npc end); if ok then add(v) end
    ok, v = pcall(function() return npc.thing end); if ok then add(v) end
    ok, v = pcall(function() return npc.bind end); if ok then add(v) end
    ok, v = pcall(function() return npc.obj end); if ok then add(v) end

    -- 若某个对象带有 PropertyMgr，则认为它最适合用于操作
    for _, c in ipairs(candidates) do
        local ok2, pm = pcall(function() return c.PropertyMgr end)
        if ok2 and pm ~= nil then return c end
    end

    -- 若找到匹配的 ModifierProperty，即可直接使用
    for _, c in ipairs(candidates) do
        local ok2, m = pcall(function() return c.ModifierProperty end)
        if ok2 and m ~= nil then return c end
    end

    return candidates[1]
end

function Xaou_TryModifierProperty(npc, prop, value)
    local realNpc = Xaou_GetRealNpcObject(npc)
    if realNpc == nil then
        return false, "寻找 NPC 未找到本体"
    end

    -- PC 版模组的实际调用方式: npc.PropertyMgr:ModifierProperty(prop, value, 0, 0, 0)
    local ok, pm = pcall(function() return realNpc.PropertyMgr end)
    if ok and pm ~= nil then
        local ok2, err = pcall(function()
            pm:ModifierProperty(prop, value, 0, 0, 0)
        end)
        if ok2 then return true end

        -- 兜底：部分 runtime 只接受 2 个参数
        ok2, err = pcall(function()
            pm:ModifierProperty(prop, value)
        end)
        if ok2 then return true end
    end

    -- 兜底：直接调用 npc 上同名的 method
    local ok3, err3 = pcall(function()
        if realNpc.ModifierProperty == nil then error("no direct ModifierProperty") end
        realNpc:ModifierProperty(prop, value)
    end)
    if ok3 then return true end

    return false, "未找到/召唤 ModifierProperty 失败: " .. tostring(prop)
end

function Xaou_TryAddModifier(npc, id)
    local realNpc = Xaou_GetRealNpcObject(npc)
    if realNpc == nil then return false, "寻找 NPC 未找到本体" end

    local ok, err = pcall(function()
        if realNpc.AddModifier == nil then error("no AddModifier") end
        realNpc:AddModifier(id)
    end)
    if ok then return true end

    local ok2, pm = pcall(function() return realNpc.PropertyMgr end)
    if ok2 and pm ~= nil then
        local ok3, err3 = pcall(function()
            if pm.AddModifier == nil then error("no PropertyMgr.AddModifier") end
            pm:AddModifier(id)
        end)
        if ok3 then return true end
    end
    return false, "未找到/召唤 AddModifier 失败: " .. tostring(id)
end

function Xaou_TryBreakthroughNow(npc)
    local realNpc = Xaou_GetRealNpcObject(npc)
    if realNpc == nil then return false, "寻找 NPC 未找到本体" end

    local practice = nil
    local okPractice = pcall(function() practice = realNpc.PropertyMgr.Practice end)
    if not okPractice or practice == nil then
        return false, "该 NPC 没有修炼系统"
    end

    local neck = nil
    pcall(function() neck = practice.CurNeck end)
    if neck == nil then return false, "NPC 没有可突破的下一阶段" end

    local kind = nil
    pcall(function() kind = neck.Kind end)
    if kind == CS.XiaWorld.g_emGongBottleNeckType.Die then
        return false, "死瓶颈无法强行突破"
    end

    local beforeStage, beforeTouch, beforeGod = nil, nil, nil
    pcall(function() beforeStage = practice.LogicStage end)
    pcall(function() beforeTouch = practice.TouchNeck == true end)
    pcall(function() beforeGod = practice.GodCount end)

    local result = false
    local okBreak, breakErr = pcall(function()
        result = practice:BrokenNeck(false) == true
    end)
    if not okBreak then return false, tostring(breakErr) end
    if not result then return false, "游戏系统拒绝了此次突破" end

    local afterStage, afterTouch, afterGod = nil, nil, nil
    pcall(function() afterStage = practice.LogicStage end)
    pcall(function() afterTouch = practice.TouchNeck == true end)
    pcall(function() afterGod = practice.GodCount end)
    if afterStage ~= beforeStage or afterTouch ~= beforeTouch or afterGod ~= beforeGod then
        return true, "突破成功"
    end
    return false, "游戏返回成功，但未检测到品阶变化"
end

function Xaou_BuildNpcDebugLines(npc)
    local lines = {}
    table.insert(lines, "NPC Debug")
    table.insert(lines, "名称: " .. Xaou_SafeNpcName(npc))
    if npc == nil then
        table.insert(lines, "尚无 target")
        return lines
    end

    local candidates = {
        {"target", function() return npc end},
        {"target.npcObj", function() return npc.npcObj end},
        {"target.NpcObj", function() return npc.NpcObj end},
        {"target.Npc", function() return npc.Npc end},
        {"target.npc", function() return npc.npc end},
        {"target.bind", function() return npc.bind end},
        {"target.thing", function() return npc.thing end},
        {"realNpc", function() return Xaou_GetRealNpcObject(npc) end},
    }

    for _, it in ipairs(candidates) do
        local name, fn = it[1], it[2]
        local ok, obj = pcall(fn)
        if ok and obj ~= nil then
            local hasPM = false
            local hasMod = false
            local hasAdd = false
            pcall(function() hasPM = obj.PropertyMgr ~= nil end)
            pcall(function() hasMod = obj.ModifierProperty ~= nil end)
            pcall(function() hasAdd = obj.AddModifier ~= nil end)
            table.insert(lines, name .. " = OK | PM:" .. tostring(hasPM) .. " | Mod:" .. tostring(hasMod) .. " | Add:" .. tostring(hasAdd))
        else
            table.insert(lines, name .. " = nil")
        end
    end
    return lines
end

function Xaou_RunRawCodeForNpc(npc, code)
    local realNpc = Xaou_GetRealNpcObject(npc)
    local me = realNpc or npc
    local src = tostring(code or "")
    if src == "" then return true end

    local fn = nil
    local err = nil

    if loadstring ~= nil then
        fn, err = loadstring(src)
    elseif load ~= nil then
        fn, err = load(src)
    else
        return false, "Lua runtime 没有 loadstring/load"
    end

    if fn == nil then
        return false, "compile raw lua 失败: " .. tostring(err)
    end

    -- 注入 environment，让 raw lua 可使用 me/world/story/GameMain
    if setfenv ~= nil then
        local env = {}
        if _G ~= nil then
            setmetatable(env, { __index = _G })
        end
        env.me = me
        env.npc = me
        env.target = me
        env.realNpc = realNpc
        pcall(function() env.story = story end)
        setfenv(fn, env)
    end

    local ok, runErr = pcall(fn)
    if not ok then
        return false, tostring(runErr)
    end
    return true
end

function Xaou_ActionMessage(text, title)
    Xaou_Show(tostring(text or ""), title or "Xaou")
    return true
end

function Xaou_OpenUrl(url)
    local ok = pcall(function()
        if CS ~= nil and CS.UnityEngine ~= nil and CS.UnityEngine.Application ~= nil then
            CS.UnityEngine.Application.OpenURL(tostring(url))
        elseif UnityEngine ~= nil and UnityEngine.Application ~= nil then
            UnityEngine.Application.OpenURL(tostring(url))
        else
            error("Application.OpenURL not found")
        end
    end)
    return ok, ok and nil or "开启 URL 失败"
end
