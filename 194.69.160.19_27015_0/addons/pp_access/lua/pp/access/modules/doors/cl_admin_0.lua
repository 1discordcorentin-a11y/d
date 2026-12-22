-- oink.industries
-- lua source: addons/pp_access/lua/pp/access/modules/doors/cl_admin.lua
PPAccess=PPAccess or {}
PPAccess.Admin=PPAccess.Admin or {}
if not PP.UI or not PP.UI.Loaded then include("pp/interface/modules/panels/bootstrap.lua") end
local U=PP.UI
local A=PPAccess.Admin
local R=PPAccess.AdminContract
if A.View and IsValid(A.View.frame) then A.View.frame:Remove() end
A.View=nil A.Nonce=A.Nonce or 0 A.LastOpen=A.LastOpen or 0
local function owns(view)
    return A.View==view and not view.closed and IsValid(view.frame) and R.IsActor(LocalPlayer(),view.actor)
end
local function nextNonce()
    if A.Nonce>=4294967295 then return end
    A.Nonce=A.Nonce+1 return A.Nonce
end
local function notify(success,message)
    notification.AddLegacy(message,success and NOTIFY_HINT or NOTIFY_ERROR,5)
    U.Sound(success and "select" or "error")
end
local function selectedMap(values)
    local out={}
    for _,value in ipairs(values or {}) do out[string.lower(tostring(value))]=true end
    return out
end
local function selectedList(values)
    local out={}
    for id,enabled in pairs(values or {}) do if enabled==true then out[#out+1]=id end end
    table.sort(out) return out
end
local function checklist(parent,items,selection,view)
    local scroll=U.Scroll(parent) scroll:Dock(FILL)
    for _,item in ipairs(items) do
        local check=U.CheckRow(scroll,tostring(item.name or item.id),function(value) if owns(view) then selection[item.id]=value end end)
        check:SetChecked(selection[item.id]==true)
    end
    if #items==0 then U.Empty(scroll,"Aucune entrée disponible.") end
end

local function openAdmin(context,data)
    if A.View and IsValid(A.View.frame) then A.View.frame:Remove() end
    local rule,catalogue=data.rule,data.catalogue
    local state={
        blocked=rule.blocked==true,allowAll=rule.allowAll==true,allowEvents=rule.allowEvents==true,
        forceDirect=rule.forceDirect==true,generator=rule.generator==true,
        branches=selectedMap(rule.branches),specializations=selectedMap(rule.specializations),
        grades=table.Copy(rule.grades),minRank=rule.minRank,
        minGrade=string.lower(tostring(rule.minGrade or ""))
    }
    local frame=U.Graphite.Frame("Contrôle d’accès",980,800)
    local view={frame=frame,actor=context.actor,lease=context.lease} A.View=view
    local priorRemove=frame.OnRemove
    frame.OnRemove=function(self)
        if not view.closed then
            view.closed=true view.pending=nil
            if A.View==view then A.View=nil end
            if not view.terminal and R.IsActor(LocalPlayer(),view.actor) then
                local nonce=nextNonce()
                if nonce and R.WriteRequest('close',{actor=view.actor,lease=view.lease,nonce=nonce}) then net.SendToServer() end
            end
        end
        if priorRemove then priorRemove(self) end
    end
    U.DetailCard(frame,function() return data.class,data.id,tostring(data.linkedCount).." porte(s) liée(s)","secondary" end)
    local labelEntry,codeEntry
    local function submit(action,payload)
        if not owns(view) or view.pending then return end
        local nonce=nextNonce()
        if not nonce or not R.WriteRequest(action,{actor=view.actor,lease=view.lease,nonce=nonce},payload) then
            notify(false,"Cette configuration ne peut pas être envoyée. Vérifie ses valeurs ou rouvre le menu.") return
        end
        view.pending={nonce=nonce,deadline=RealTime()+5}
        net.SendToServer()
    end
    local actions=U.ActionStrip(frame,{
        {label="Retirer le contrôle",icon="minus",kind="danger",run=function()
            submit('remove')
        end},
        {label="Sauvegarder l’accès",icon="save",run=function()
            if not owns(view) then return end
            submit('save',{
                label=labelEntry:GetText(),code=codeEntry:GetText(),blocked=state.blocked,
                allowAll=state.allowAll,allowEvents=state.allowEvents,forceDirect=state.forceDirect,
                generator=state.generator,branches=selectedList(state.branches),specializations=selectedList(state.specializations),
                grades=state.grades,minGrade=state.minGrade,minRank=state.minRank
            })
        end}
    })
    actions:Dock(BOTTOM)
    local tabs=U.Tabs(frame,{{id="general",label="Règles"},{id="branches",label="Branches"},{id="specializations",label="Spécialisations"}})
    local general=U.Scroll(tabs.PPPages.general) general:Dock(FILL)
    U.Label(general,"Libellé de l’accès","caption")
    labelEntry=U.Entry(general,"Libellé") labelEntry:SetValue(rule.label or "Personnel Fondation autorisé") labelEntry:Dock(TOP)
    U.Label(general,"Code court","caption")
    codeEntry=U.Entry(general,"Code") codeEntry:SetValue(rule.code or "PPCHAR") codeEntry:Dock(TOP)
    U.Section(general,"Autorisations")
    local toggles={{"Autoriser toutes les branches et spécialisations Fondation","allowAll"},
        {"Autoriser les affectations d’événement","allowEvents"},{"Forcer l’interaction directe avec la porte","forceDirect"},
        {"Condamner cet accès","blocked"}}
    if PPAccess.IsButtonClass(data.class) then toggles[#toggles+1]={"Bouton du générateur : coupure de courant","generator"} end
    for _,entry in ipairs(toggles) do
        local check=U.CheckRow(general,entry[1],function(value) if owns(view) then state[entry[2]]=value end end)
        check:SetChecked(state[entry[2]])
    end
    U.Section(general,"Grade minimum")
    U.Label(general,"Branche OU spécialisation autorisée, puis grade supérieur ou égal. Les affectations d’événement ignorent ce grade.","caption","muted")
    local rank=U.Choice(general,"Aucun · pas de restriction") rank:Dock(TOP)
    rank:AddChoice("Aucun · pas de restriction","")
    local selected=1
    local legacyPower=math.max(0,tonumber(rule.minRank) or 0)
    for _,grade in ipairs(catalogue.grades or {}) do
        local id=string.lower(tostring(grade.id or ""))
        local index=rank:AddChoice(tostring(grade.name or grade.id),id)
        if id~="" and id==state.minGrade then selected=index
        elseif state.minGrade=="" and legacyPower>0 and tonumber(grade.power)==legacyPower then state.minGrade=id state.minRank=0 selected=index end
    end
    rank:ChooseOptionID(selected)
    rank.OnSelect=function(_,_,_,id) if owns(view) then state.minGrade=string.lower(tostring(id or "")) state.minRank=0 end end
    checklist(tabs.PPPages.branches,catalogue.branches or {},state.branches,view)
    checklist(tabs.PPPages.specializations,catalogue.specializations or {},state.specializations,view)
    local priorThink=frame.Think
    frame.Think=function(self)
        if priorThink then priorThink(self) end
        if not owns(view) then if IsValid(frame) then frame:Remove() end return end
        if view.pending and RealTime()>=view.pending.deadline then
            view.pending=nil notify(false,"Réponse absente : vérifie la configuration avant de réessayer.")
        end
        for _,button in ipairs(actions.PPButtons) do button:SetEnabled(view.pending==nil) end
    end
end
net.Receive("pp_access_admin_open",function(bits)
    local context=R.ReadHeader(bits,true)
    if not context or context.nonce~=0 or context.lease<=A.LastOpen or not R.IsActor(LocalPlayer(),context.actor) then return end
    local data=R.ReadOpen(bits,context) if not data then return end
    A.LastOpen=context.lease openAdmin(context,data)
end)
net.Receive("pp_access_admin_result",function(bits)
    local context=R.ReadHeader(bits,true) local view=A.View
    if not context or not view or not owns(view) or not view.pending or context.lease~=view.lease or context.nonce~=view.pending.nonce
        or not PP_Core.Critical.SameActor(context.actor,view.actor) then return end
    local success,terminal,message=R.ReadResult(bits,context) if not isbool(success) then return end
    view.pending=nil notify(success,message)
    if terminal then view.terminal=true view.frame:Remove() end
end)

