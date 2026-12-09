-- Xaou FGUI window for collecting map manuals without opening the NPC selector.

local XBE_View,XBE_Target,XBE_Entries=nil,nil,nil
local XBE_Confirm,XBE_Busy=false,false
local XBE_Status,XBE_StatusKind=nil,nil

local function child(view,name)
    local value=nil;pcall(function() value=view:GetChild(name) end);return value
end
local function set_text(obj,value)
    if not obj then return end
    if Xaou_LocalizeText then value=Xaou_LocalizeText(value) end
    pcall(function() obj.text=tostring(value or "") end)
    pcall(function() obj.title=tostring(value or "") end)
end
local function set_visible(obj,value)
    if not obj then return end
    pcall(function() obj.visible=value==true end)
    pcall(function() obj.touchable=value==true end)
end
local function set_enabled(obj,value)
    if not obj then return end
    pcall(function() obj.enabled=value==true end)
    pcall(function() obj.touchable=value==true end)
    pcall(function() obj.alpha=value==true and 1 or 0.45 end)
end
local function npc_name(npc)
    if Xaou_SafeNpcName then return Xaou_SafeNpcName(npc) end
    local value="NPC";pcall(function() value=tostring(npc.Name or npc:GetName()) end);return value
end
local function real_npc(npc)
    if Xaou_GetRealNpcObject then
        local ok,value=pcall(function() return Xaou_GetRealNpcObject(npc) end)
        if ok and value~=nil then return value end
    end
    return npc
end
local function set_status(text,kind)
    XBE_Status=tostring(text or "");XBE_StatusKind=kind
end

function Xaou_CloseBulkEsotericaWindow()
    if XBE_View then
        pcall(function() XBE_View:RemoveFromParent() end)
        pcall(function() XBE_View:Dispose() end)
        XBE_View=nil
    end
end

local function refresh(view)
    local count=XBE_Entries and #XBE_Entries or 0
    set_text(child(view,"title"),"将秘籍存入书阁")
    set_text(child(view,"subtitle"),"操作者: "..npc_name(XBE_Target).." | 开发者: Xaou009")
    set_text(child(view,"sectionTitle"),"地图上的秘籍")
    set_text(child(view,"brand"),"Xaou Bulk Esoterica")
    set_text(child(view,"btnLanguage"),"返回 Mod 中心")

    local status=XBE_Status
    if status==nil or status=="" then
        status="地图上发现秘籍: "..count.." 本 系统会在清除地面物品前先将秘籍存入书阁"
    end
    set_text(child(view,"description"),status)
    local field=child(view,"description")
    if field and CS and CS.UnityEngine then
        pcall(function()
            if XBE_StatusKind=="success" then field.color=CS.UnityEngine.Color(0.13,0.42,0.20,1)
            elseif XBE_StatusKind=="error" then field.color=CS.UnityEngine.Color(0.68,0.12,0.10,1)
            else field.color=CS.UnityEngine.Color(0.30,0.27,0.20,1) end
        end)
    end

    local real=real_npc(XBE_Target)
    local icon="";pcall(function() icon=tostring(real.Race.TexPath or real.Race.Rolepaint or "") end)
    local portrait=child(view,"npcPortrait");pcall(function() portrait.url=icon end);set_visible(portrait,icon~="")
    set_text(child(view,"npcName"),npc_name(XBE_Target))
    set_text(child(view,"npcStatus"),"用作自动登记秘籍入书阁")

    set_text(child(view,"menuQuick"),"▶ 存入秘籍")
    set_visible(child(view,"menuQuick"),true)
    set_visible(child(view,"menuNpc"),false)
    set_visible(child(view,"menuBook"),false)
    set_visible(child(view,"menuWorld"),false)
    set_visible(child(view,"menuDeveloper"),false)

    if XBE_Confirm then
        set_text(child(view,"feature1"),"确认全部存入 "..count.." 本")
    else
        set_text(child(view,"feature1"),"全部存入 "..count.." 本")
    end
    set_text(child(view,"feature2"),"返回 Mod 中心")
    set_visible(child(view,"feature1"),true);set_visible(child(view,"feature2"),true)
    set_enabled(child(view,"feature1"),not XBE_Busy and count>0)
    for i=3,8 do set_visible(child(view,"feature"..tostring(i)),false) end
end

local function collect(view)
    if XBE_Busy then return end
    if not XBE_Confirm then
        XBE_Confirm=true
        set_status("确认将地图上全部秘籍存入书阁吗？",nil)
        refresh(view)
        return
    end

    XBE_Busy=true;set_status("正在存入秘籍，请稍候...",nil);refresh(view)
    local ok,result=pcall(function() return Xaou_CollectAllMapEsoterica(real_npc(XBE_Target),XBE_Entries) end)
    XBE_Busy=false;XBE_Confirm=false
    if ok and result and result.ok==true then
        set_status("秘籍已成功存入书阁 | "..tostring(result.summary or ""),"success")
        XBE_Entries={}
    else
        local reason=result
        if type(result)=="table" then reason=result.reason or result.summary end
        set_status("失败: "..tostring(reason or "原因不明"),"error")
        local entries=nil;pcall(function() entries=Xaou_ScanMapEsoterica() end)
        if entries~=nil then XBE_Entries=entries end
    end
    refresh(view)
end

function Xaou_OpenBulkEsotericaWindow(npc)
    Xaou_CloseBulkEsotericaWindow()
    XBE_Target=npc or Xaou_CurrentNpcTarget
    XBE_Confirm=false;XBE_Busy=false;set_status(nil,nil)
    local entries,scanError=Xaou_ScanMapEsoterica()
    XBE_Entries=entries or {}
    if entries==nil then set_status("失败: "..tostring(scanError),"error") end

    local pkg=UIPackage or (CS.FairyGUI and CS.FairyGUI.UIPackage)
    local root=(GRoot and GRoot.inst) or (CS.FairyGUI and CS.FairyGUI.GRoot.inst)
    if not pkg or not root then return false,"FairyGUI unavailable" end
    pcall(function() pkg.AddPackage("UI/XaoCtr") end)
    local view=nil;local ok,err=pcall(function() view=pkg.CreateObject("XaoCtr","XaouModCenterWindow") end)
    if not ok or not view then return false,tostring(err or "CreateObject returned nil") end
    XBE_View=view;root:AddChild(view);view.x=(root.width-view.width)/2;view.y=(root.height-view.height)/2

    local start=child(view,"feature1");if start then start.onClick:Add(function() collect(view) end) end
    local function back()
        local target=XBE_Target;Xaou_CloseBulkEsotericaWindow()
        if Xaou_OpenStandaloneModCenter then Xaou_OpenStandaloneModCenter(target) end
    end
    local backButton=child(view,"feature2");if backButton then backButton.onClick:Add(back) end
    local footer=child(view,"btnLanguage");if footer then footer.onClick:Add(back) end
    local close=child(view,"btnClose");if close then close.onClick:Add(Xaou_CloseBulkEsotericaWindow) end
    refresh(view);return true
end
