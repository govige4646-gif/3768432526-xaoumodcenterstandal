-- Standalone Jianghu relations feature for XaoCtr.
-- Require this file, then call Xaou_OpenJianghuRelationsWindow().

pcall(require, 'Scripts/Xaou_JianghuRelations_Window.lua')

local function xjr_message(text)
    if Xaou_LocalizeText then text = Xaou_LocalizeText(text) end
    local shown=false
    pcall(function()
        CS.Wnd_Message.Show(tostring(text),1,nil,true,"Xaou 其他宗门 NPC",0,0,"")
        shown=true
    end)
    if not shown then pcall(function() world:ShowMsgBox(tostring(text)) end) end
end

local function xjr_manager()
    local mgr=nil
    pcall(function() mgr=JianghuMgr end)
    if not mgr then pcall(function() mgr=CS.XiaWorld.JianghuMgr.Instance end) end
    return mgr
end

function Xaou_OpenHeartBySeed(seed,addFavor)
    local ok,err=pcall(function()
        if seed==nil then error("未找到 NPC 编号") end
        seed=tonumber(seed) or seed
        local mgr=xjr_manager();if not mgr then error("未找到 JianghuMgr") end

        -- Follow Magic_BrokeHeartLock: create the persistent relationship record
        -- first, then let JHNpcData perform the real heart unlock.
        mgr:AddKnowNpcData(seed)
        local data=mgr:GetKnowNpcData(seed)
        if not data then error("无法创建 NPC 关系数据") end

        data:UnlockHeart()
        if addFavor==true then
            local current=tonumber(data.favour) or 0
            local delta=100-current
            if delta>0 then
                local added=false
                pcall(function()
                    mgr:AddKnowNpcData(seed,CS.XiaWorld.g_emJHNpcDataType.None,delta,nil)
                    added=true
                end)
                -- Compatibility fallback for a Mobile build that hides the enum.
                if not added then data.favour=100 end
            end
        end
    end)
    if ok then
        xjr_message(addFavor and "敞开心扉并提升关系成功" or "敞开心扉成功")
        return true
    end
    xjr_message("操作失败\n"..tostring(err))
    return false
end

function Xaou_OpenJianghuRelationsWindow()
    if not Xaou_OpenJianghuNpcWindow then
        xjr_message("加载其他宗门 NPC 窗口失败")
        return false
    end
    local ok,result,detail=pcall(Xaou_OpenJianghuNpcWindow)
    if not ok or result==false then
        xjr_message("窗口打开失败\n"..tostring(detail or result))
        return false
    end
    return true
end
