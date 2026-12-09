-- Book command data migrated from the original Xaou book menu.

Xaou_NewBookCategories={
    {id="all",text="全部"},
    {id="unlock",text="解锁功法"},
    {id="manual",text="秘籍书册"},
    {id="warp",text="传送"},
}

Xaou_NewBookCommands={
    {text="传送",category="warp",action="warp"},
    {text="全部主系功法",category="unlock",story="Xaou_Unlock_AllGong"},
    {text="随机天阶功法×20",category="unlock",story="Xaou_Unlock_RandomHeavenGong20"},
}

local storyNumbers={500,501,502,503,504,505,506,507,508}
for number=510,524 do storyNumbers[#storyNumbers+1]=number end
for index,number in ipairs(storyNumbers) do
    Xaou_NewBookCommands[#Xaou_NewBookCommands+1]={
        text="领取20本秘籍，第"..tostring(index),
        category="manual",
        story="xaou_xaou"..tostring(number),
    }
end

function Xaou_GetNewBookCommands(category)
    category=tostring(category or "all")
    local result={}
    for _,command in ipairs(Xaou_NewBookCommands) do
        if category=="all" or command.category==category then result[#result+1]=command end
    end
    return result
end

local function xbm_real_npc(npc)
    if Xaou_GetRealNpcObject then
        local ok,value=pcall(function() return Xaou_GetRealNpcObject(npc) end)
        if ok and value~=nil then return value end
    end
    return npc
end

function Xaou_RunNewBookCommand(npc,command)
    if command==nil then return false,"未找到指令" end
    local actor=xbm_real_npc(npc)
    if actor==nil then return false,"未找到目标 NPC" end

    if command.action=="warp" then
        if Xaou_WarpSystem and Xaou_WarpSystem.ShowMap then
            local ok,err=pcall(function() return Xaou_WarpSystem.ShowMap(actor) end)
            return ok,ok and "传送地图已打开" or tostring(err)
        end
        local ok,err=pcall(function() actor:TriggerStory("传送1") end)
        return ok,ok and "传送菜单已打开" or tostring(err)
    end

    local story=tostring(command.story or "")
    if story=="" then return false,"该指令没有 Story 条目" end
    local ok,err=pcall(function()
        if actor.TriggerStory~=nil then actor:TriggerStory(story);return end
        if CS and CS.XiaWorld and CS.XiaWorld.NpcLuaHelper then
            local helper=CS.XiaWorld.NpcLuaHelper(actor)
            if helper and helper.TriggerStory then helper:TriggerStory(story);return end
        end
        error("TriggerStory not found")
    end)
    return ok,ok and "指令已打开" or tostring(err)
end
