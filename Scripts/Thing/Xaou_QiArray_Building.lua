local tbThing = GameMain:GetMod("ThingHelper"):GetThing("Xaou_QiArray_Building")

local function show(text) pcall(function() world:ShowMsgBox(tostring(text)) end) end
local function selected_npc(callback)
    CS.Wnd_SelectNpc.Instance:Select(WorldLua:GetSelectNpcCallback(function(result)
        if result == nil or result.Count == 0 then return end
        local id = nil; pcall(function() id = result:get_Item(0) end)
        if id == nil then pcall(function() id = result[0] end) end
        local npc = nil; pcall(function() npc = CS.XiaWorld.ThingMgr.Instance:FindThingByID(id) end)
        if npc == nil then pcall(function() npc = ThingMgr:FindThingByID(id) end) end
        if npc ~= nil then callback(npc) end
    end), g_emNpcRank.Disciple, 1, 1, nil, nil, "选择角色")
end

function tbThing:OnPutDown()
    pcall(function() self.it:RemoveBtnData("获取灵力") end)
    pcall(function() self.it:RemoveBtnData("补充灵力") end)
    self.it:AddBtnData("获取灵力", "res/Sprs/ui/icon_hand", "bind.luaclass:GetTable():SelectNpcOut()", "从法阵为 NPC 补充灵力", nil)
    self.it:AddBtnData("补充灵力", "res/Sprs/ui/icon_hand", "bind.luaclass:GetTable():SelectNpcIn()", "将 NPC 一半灵力抽取至法阵", nil)
end

function tbThing:SelectNpcOut() selected_npc(function(npc) self:OutLing(npc) end) end
function tbThing:SelectNpcIn() selected_npc(function(npc) self:InLing(npc) end) end

function tbThing:OutLing(npc)
    local need = math.max(0, math.ceil((tonumber(npc.MaxLing) or 0) - (tonumber(npc.LingV) or 0)))
    local stored = math.max(0, tonumber(self.it.LingV) or 0)
    local amount = math.min(need, stored)
    if amount <= 0 then show("NPC 灵力已满，或法阵无灵力可取") return end
    npc:AddLing(amount); self.it:AddLing(-amount)
    show("已为 " .. tostring(npc.Name) .. " 补充灵力 " .. tostring(amount) .. " 点")
end

function tbThing:InLing(npc)
    local amount = math.max(0, math.ceil((tonumber(npc.LingV) or 0) / 2))
    if amount <= 0 then show("NPC 无可抽取的灵力") return end
    npc:AddLing(-amount); self.it:AddLing(amount)
    show(tostring(npc.Name) .. " 已向法阵注入灵力 " .. tostring(amount) .. " 点")
end

