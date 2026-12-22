-- oink.industries
-- lua source: addons/pp_admin/lua/pp/admin/modules/warnings/cl_warnings.lua
PPWarnings=PPWarnings or {}
PPWarnings.UI=PPWarnings.UI or {}
if not PP.UI or not PP.UI.Loaded then include("darkrp/gamemode/core/bootstrap.lua").RequirePhase("ui") end
local U=PP.UI
local state=PPWarnings.UI
state.Pending={}
local requestOpen
local function theme()
    return PP.UI.Modern or PP.UI
end
local function attached(frame)
    if not IsValid(frame) then return false end
    local host=frame.PPHost
    return not host or (IsValid(host) and frame:GetParent()==host)
end
local function matches(frame,actor,version)
    return state.Frame==frame and attached(frame) and PPWarnings.IsActor(LocalPlayer(),actor)
        and (version==nil or version==state.TargetVersion)
end
local function visible(frame)
    if not attached(frame) then return false end
    local panel=frame
    while IsValid(panel) do
        if panel.Active==false or panel.PPWindowClosing or (panel.IsVisible and not panel:IsVisible()) then return false end
        panel=panel.GetParent and panel:GetParent() or nil
    end
    return true
end
local function owned(frame,actor,version)
    return matches(frame,actor,version) and visible(frame)
end
local function closeDialogs()
    for _,key in ipairs({"ReasonDialog","ConfirmDialog","Dossier"}) do
        if IsValid(state[key]) then state[key]:Remove() end
        state[key]=nil
    end
end
local function replaceBody(frame,make)
    if IsValid(frame.PPBody) then frame.PPBody:Remove() end
    frame.PPBody=make(frame)
    frame.PPBody:Dock(FILL)
    return frame.PPBody
end
local function openStatus(frame,message,retry)
    local UI=theme(frame)
    local body=replaceBody(frame,UI.Scroll)
    UI.Empty(body,message)
    if retry then UI.NavButton(body,"Réessayer","refresh",function() requestOpen(frame) end) end
end
local function requestFailed(ctx,message)
    if ctx.action~=0 and ctx.action~=2 then return end
    if not matches(ctx.frame,ctx.actor,ctx.view) then return end
    if ctx.frame.PPHost and not visible(ctx.frame) then
        ctx.frame.PPDeferredError={ctx=ctx,message=message}
        return
    end
    if ctx.action==0 then
        openStatus(ctx.frame,message,true)
    elseif ctx.action==2 then
        state.Waiting=false state.Error=message
        state.RefreshWarnings()
    end
end
local function sendRequest(action,first,second,page,openingFrame)
    local actor=PPWarnings.Actor(LocalPlayer())
    local frame=openingFrame
    if action~=0 then frame=state.Frame end
    if not actor or (frame and not owned(frame,state.Actor)) or (action~=0 and not frame) then return false end
    PPWarnings.ClientNonce=(PPWarnings.ClientNonce or 0)+1
    if PPWarnings.ClientNonce>2147483647 then return false end
    local ctx={actor=actor,id=PPWarnings.ClientNonce,action=action,frame=frame,view=state.TargetVersion}
    state.Pending[action]=ctx
    PPWarnings.WriteHeader('PPWarnings.Request',ctx)
    if first~=nil then net.WriteString(tostring(first)) end
    if second~=nil then net.WriteString(tostring(second)) end
    if action==2 then
        page=page or {direction=0}
        net.WriteUInt(page.direction or 0,2)
        if (page.direction or 0)>0 then net.WriteUInt(page.time,32) net.WriteString(page.id) end
        state.PageRequest=page
    end
    net.SendToServer()
    timer.Simple(15,function()
        if state.Pending[action]~=ctx then return end
        state.Pending[action]=nil
        if action==0 then requestFailed(ctx,"Les avertissements ne répondent pas.")
        elseif action==2 then requestFailed(ctx,"Réponse non reçue. Réessayez de consulter le dossier.") end
    end)
    return true
end
requestOpen=function(frame)
    if state.Frame~=frame or not visible(frame) or state.Pending[0] then return end
    state.Actor=PPWarnings.Actor(LocalPlayer())
    state.Pending={}
    frame.PPDeferredError=nil
    state.TargetVersion=(state.TargetVersion or 0)+1
    closeDialogs()
    if not state.Actor then
        openStatus(frame,"Les avertissements seront disponibles après le chargement de votre session.",true)
        return
    end
    openStatus(frame,"Chargement des avertissements…")
    if not sendRequest(0,nil,nil,nil,frame) then openStatus(frame,"Les avertissements sont indisponibles.",true) end
end
function PPWarnings.OpenMenu()
    local frame=state.Frame
    if IsValid(frame) and frame.PPHost and visible(frame) then requestOpen(frame) else sendRequest(0) end
end
local function timestamp(value)
    value=tonumber(value) or 0
    return value>0 and os.date("%d/%m/%Y à %H:%M",value) or "Date inconnue"
end
local function selectedLabel()
    local selected=state.Selected or {}
    local names=istable(selected.names) and selected.names or {}
    return tostring(names[1] or selected.name or selected.steamid64 or "Joueur")
end
local function panelLayer(frame)
    local body=frame.PPBody
    local layer=theme(frame).Canvas(frame)
    layer:Dock(FILL)
    body:SetVisible(false)
    frame:InvalidateLayout()
    layer.OnRemove=function()
        if IsValid(body) then body:SetVisible(true) end
        if IsValid(frame) then frame:InvalidateLayout() end
    end
    return layer
end
local function reasonDialog(title,initial,callback)
    if IsValid(state.ReasonDialog) then state.ReasonDialog:Remove() end
    local owner=state.Frame
    local actor,version=state.Actor,state.TargetVersion
    local function validate(value)
        if #value<3 then return false,"Le motif est trop court." end
        local limit=PPWarnings.Config and PPWarnings.Config.MaxReasonLength or 512
        if #value>limit then return false,"Le motif est trop long." end
        return true
    end
    local frame
    if owner.PPHost then
        local UI=theme(owner)
        frame=panelLayer(owner)
        local body=UI.Scroll(frame) body:Dock(FILL)
        UI.Section(body,title)
        local entry=UI.Entry(body,"Décrire les faits…")
        entry:Dock(TOP) entry:SetMultiline(true) entry:SetTall(UI.Scale(132)) entry:SetValue(initial or "")
        local feedback=UI.Label(body,"","caption","danger")
        UI.ActionStrip(body,{
            {label="Annuler",icon="close",run=function() frame:Remove() end},
            {label="Enregistrer",icon="check",kind="primary",run=function()
                if not IsValid(frame) or state.ReasonDialog~=frame or not owned(owner,actor,version) then return end
                local value=string.Trim(entry:GetValue() or "")
                local ok,message=validate(value)
                if not ok then feedback:SetText(message) return end
                frame:Remove()
                if owned(owner,actor,version) then callback(value) end
            end}
        })
        entry:RequestFocus()
    else
        frame=theme().TextPrompt(title,initial,{description="Motif de l’avertissement",placeholder="Décrire les faits…",validate=validate},
            function(value) if owned(owner,actor,version) then callback(value) end end)
    end
    state.ReasonDialog=frame
    frame.Think=function() if not owned(owner,actor,version) then frame:Remove() end end
    local onRemove=frame.OnRemove
    frame.OnRemove=function(p)
        if onRemove then onRemove(p) end
        if state.ReasonDialog==frame then state.ReasonDialog=nil end
    end
end
local function requestPage(direction,row)
    if not owned(state.Frame,state.Actor) or state.Waiting then return end
    local target=state.Selected and state.Selected.steamid64
    if not target then return end
    local page={direction=direction or 0}
    if page.direction>0 then
        if not row then return end
        page.time=tonumber(row.created_at) or 0 page.id=tostring(row.id or "")
        if page.time<0 or page.time>2147483647 or #page.id<1 or #page.id>64 then return end
    end
    state.Waiting=true state.Error=nil
    sendRequest(2,target,nil,page)
    if state.RefreshWarnings then state.RefreshWarnings() end
end
local function rebuildWarnings()
    local frame=state.Frame
    local scroll=IsValid(frame) and frame.WarningScroll
    if not IsValid(scroll) then return end
    local U=theme(frame)
    scroll:Clear()
    local page=state.Page or {}
    local rows=state.Warnings or {}
    local actor,version=state.Actor,state.TargetVersion
    local actions={}
    if page.newer then actions[#actions+1]={label="Plus récents",icon="back",run=function() if owned(frame,actor,version) then requestPage(2,rows[1]) end end} end
    actions[#actions+1]={label="Actualiser",icon="refresh",run=function() if owned(frame,actor,version) then requestPage(0) end end}
    if page.older then actions[#actions+1]={label="Plus anciens",icon="next",run=function() if owned(frame,actor,version) then requestPage(1,rows[#rows]) end end} end
    U.ActionStrip(scroll,actions)
    if state.Waiting then U.Empty(scroll,"Chargement du dossier…") return end
    if state.Error then U.Empty(scroll,state.Error) end
    local warnings=istable(state.Warnings) and state.Warnings or {}
    if #warnings==0 then if not state.Error then U.Empty(scroll,(state.PageRequest and state.PageRequest.direction or 0)>0 and "Aucun autre avertissement. Actualisez pour revenir au début." or "Aucun avertissement dans ce dossier.") end return end
    local targetID=state.Selected and state.Selected.steamid64 or ""
    for _,data in ipairs(warnings) do
        local item=U.FormSection(scroll)
        local attribution="Attribué par "..tostring(data.author_name or "Staff")
        if tonumber(data.updated_at or 0)>tonumber(data.created_at or 0) then
            attribution=attribution.."\nModifié le "..timestamp(data.updated_at).." par "..tostring(data.edited_by_name or "Staff")
        end
        U.DetailCard(item,function()
            return "Avertissement · "..timestamp(data.created_at),tostring(data.reason or ""),attribution,"muted"
        end)
        local actions={}
        if state.CanEdit then actions[#actions+1]={label="Modifier",icon="edit",run=function()
            if not owned(frame,actor,version) then return end
            reasonDialog("Modifier l’avertissement",data.reason,function(value) sendRequest(4,data.id,value) end)
        end} end
        if state.CanDelete then actions[#actions+1]={label="Supprimer",icon="trash",kind="danger",run=function()
            if not owned(frame,actor,version) then return end
            if IsValid(state.ConfirmDialog) then state.ConfirmDialog:Remove() end
            local dialog=U.ConfirmOverlay(frame,"Supprimer l’avertissement",
                "Cette suppression est définitive.","Supprimer",function() if owned(frame,actor,version) then sendRequest(5,data.id,targetID) end end)
            state.ConfirmDialog=dialog
            if IsValid(dialog) then
                local think=dialog.Think
                dialog.Think=function(p)
                    if not owned(frame,actor,version) then p:Remove() return end
                    if think then think(p) end
                end
            end
        end} end
        if #actions>0 then U.ActionStrip(item,actions) end
    end
end
state.RefreshWarnings=rebuildWarnings
local function selectTarget(data)
    if not owned(state.Frame,state.Actor) then return end
    closeDialogs()
    if not state.Selected or state.Selected.steamid64~=data.steamid64 then state.Warnings={} end
    state.TargetVersion=(state.TargetVersion or 0)+1
    state.Selected=data state.Waiting=true state.Error=nil state.Page={} state.PageRequest={direction=0}
    rebuildWarnings() sendRequest(2,data.steamid64)
end
local function rebuildResults()
    local frame=state.Frame
    local scroll=IsValid(frame) and frame.ResultScroll
    if not IsValid(scroll) then return end
    local U=theme(frame)
    scroll:Clear()
    if #(state.Results or {})==0 then U.Empty(scroll,"Aucun résultat.") return end
    local actor=state.Actor
    for _,data in ipairs(state.Results or {}) do
        local name=tostring(data.names and data.names[1] or data.steamid64)
        local button=U.ActionRow(scroll,name,
            tostring(data.steamid or data.steamid64).." · "..(data.online and "En ligne" or "Hors ligne"),
            "person",function() if owned(frame,actor) then selectTarget(data) end end)
        if frame.PPHost then
            button.Equipped=function() return state.Selected and state.Selected.steamid64==data.steamid64 end
        end
        if istable(data.names) and #data.names>1 then button:SetTooltip(table.concat(data.names,"\n")) end
    end
end

local function setFrame(frame)
    if IsValid(state.Frame) then state.Frame:Remove() end
    state.Frame=frame
    frame.OnRemove=function()
        if state.Frame~=frame then return end
        closeDialogs()
        state.Frame=nil state.Pending={}
    end
end
function PPWarnings.MountMenu(parent)
    if not IsValid(parent) then return end
    if IsValid(state.Frame) and state.Frame.PPHost==parent and state.Frame:GetParent()==parent then return state.Frame end
    local UI=PP.UI.Modern or PP.UI
    local frame=UI.Canvas(parent)
    frame.PPHost=parent
    frame:Dock(FILL)
    setFrame(frame)
    state.Pending={}
    frame.Think=function(p)
        local deferred=p.PPDeferredError
        if not p.PPAwaitingVisibility and not deferred then return end
        if not visible(p) then return end
        if p.PPAwaitingVisibility then
            p.PPAwaitingVisibility=nil
            requestOpen(p)
        elseif deferred then
            p.PPDeferredError=nil
            requestFailed(deferred.ctx,deferred.message)
        end
    end
    if visible(frame) then
        requestOpen(frame)
    else
        openStatus(frame,"Chargement des avertissements…")
        frame.PPAwaitingVisibility=true
    end
    return frame
end
local function buildFrame(payload,pending)
    local frame=pending and pending.frame
    if not pending and IsValid(state.Frame) and state.Frame.PPHost and visible(state.Frame) then frame=state.Frame end
    if not frame then
        frame=U.Graphite.Frame("Avertissements",1120,800)
        setFrame(frame)
    end
    closeDialogs()
    state.Staff=payload.staff==true
    state.CanAdd=payload.can_add==true state.CanEdit=payload.can_edit==true state.CanDelete=payload.can_delete==true
    state.Actor=PPWarnings.Actor(LocalPlayer()) state.Pending={} state.TargetVersion=(state.TargetVersion or 0)+1
    state.Results={} state.Warnings=payload.warnings or {} state.Waiting=false state.Error=nil
    state.Page=payload.page or {} state.PageRequest={direction=0}
    state.Selected={steamid64=payload.own_steamid64,steamid=payload.own_steamid,names={payload.own_name or "Mon dossier"}}
    local U=theme(frame)
    local body=frame.PPHost and replaceBody(frame,U.Canvas) or frame
    local actor=state.Actor
    if state.Staff then
        local sidebar=U.Sidebar(body,"Recherche","Nom RP ou SteamID 32 / 64")
        local search=U.Entry(sidebar,"Rechercher un joueur…") search:Dock(TOP)
        local searchButton=U.NavButton(sidebar,"Rechercher","search",function() if owned(frame,actor) then sendRequest(1,search:GetValue()) end end)
        search.OnEnter=searchButton.DoClick
        U.NavButton(sidebar,"Mon dossier","identity",function()
            if not owned(frame,actor) then return end
            selectTarget({steamid64=payload.own_steamid64,steamid=payload.own_steamid,names={payload.own_name}})
        end)
        frame.ResultScroll=U.FormSection(sidebar)
        timer.Simple(.25,function() if owned(frame,actor) and not state.Pending[1] then sendRequest(1,"") end end)
    end
    local content=U.Scroll(body) content:Dock(FILL)
    U.DetailCard(content,function()
        local data=state.Selected or {}
        return selectedLabel(),tostring(data.steamid or util.SteamIDFrom64(data.steamid64 or "") or ""),
            state.Staff and "Gestion disciplinaire" or "Consultation personnelle","secondary"
    end)
    if state.CanAdd then U.NavButton(content,"Ajouter un avertissement","plus",function()
        if not owned(frame,actor) then return end
        local targetID=state.Selected and state.Selected.steamid64
        if not targetID then return end
        reasonDialog("Nouvel avertissement · "..selectedLabel(),"",function(value) sendRequest(3,targetID,value) end)
    end) end
    if state.CanAdd then U.NavButton(content,"Détails du joueur","identity",function()
        if not owned(frame,actor) then return end
        local steam=state.Selected and state.Selected.steamid64
        if steam then sendRequest(6,steam) end
    end) end
    frame.WarningScroll=U.FormSection(content)
    rebuildWarnings()
end
local function response(bits,action)
    local ctx=PPWarnings.ReadHeader(bits,LocalPlayer())
    if not ctx or (action~=nil and ctx.action~=action) then return end
    if ctx.id==0 then
        if ctx.action==7 or ctx.action==0 and not state.Pending[0] then return ctx end
        return
    end
    local pending=state.Pending[ctx.action]
    if not pending or pending.id~=ctx.id or not PP_Core.Critical.SameActor(pending.actor,ctx.actor) then return end
    state.Pending[ctx.action]=nil
    if pending.frame and not owned(pending.frame,pending.actor,pending.view) then
        requestFailed(pending,"La consultation a été interrompue.")
        return
    end
    return ctx,pending
end
net.Receive("PPWarnings.Open",function(bits)
    local ctx,pending=response(bits,0)
    if ctx then buildFrame(net.ReadTable() or {},pending) end
end)
net.Receive("PPWarnings.Results",function(bits)
    if not response(bits,1) then return end
    state.Results=net.ReadTable() or {} rebuildResults()
end)
net.Receive("PPWarnings.List",function(bits)
    if not response(bits,2) then return end
    local steamid64=net.ReadString()
    local warnings=net.ReadTable() or {}
    local page=net.ReadTable() or {}

    if not state.Selected or tostring(state.Selected.steamid64 or "")~=steamid64 then return end
    state.Waiting=false state.Error=nil state.Warnings=warnings state.Page=page rebuildWarnings()
end)
net.Receive("PPWarnings.Notify",function(bits)
    local ctx,pending=response(bits)
    if not ctx then return end
    local message,success=net.ReadString(),net.ReadBool()
    if ctx.action==0 and pending and pending.frame then requestFailed(pending,message) return end
    if ctx.action==2 then state.Waiting=false state.Error=message rebuildWarnings() end
    notification.AddLegacy(message,success and NOTIFY_GENERIC or NOTIFY_ERROR,4)
    surface.PlaySound(success and "buttons/button14.wav" or "buttons/button10.wav")
    if success and pending and ctx.action>=3 and ctx.action<=5 then
        local prior=state.Pending[2]
        timer.Simple(.25,function()
            if not owned(pending.frame,pending.actor,pending.view) or state.Pending[2]~=prior then return end
            state.Waiting=true state.Error=nil rebuildWarnings()
            sendRequest(2,state.Selected.steamid64,nil,state.PageRequest)
        end)
    end
end)
net.Receive("PPWarnings.Dossier",function(bits)
    if not response(bits,6) then return end
    local data=net.ReadTable() or {}
    if not state.CanAdd or not IsValid(state.Frame) or not state.Selected or data.steamid64~=state.Selected.steamid64 then return end
    closeDialogs()
    local frame=state.Frame
    local U=theme(frame)
    local f=frame.PPHost and panelLayer(frame) or U.Graphite.Frame("Détails du joueur · "..selectedLabel(),850,720)
    state.Dossier=f
    if frame.PPHost then U.NavButton(f,"Retour aux avertissements","back",function() f:Remove() end) end
    local content=U.Scroll(f) content:Dock(FILL)
    if data.partial then U.Empty(content,'Dossier partiel : certains services ne répondent pas.') end
    local seconds=tonumber(data.playtime)
    U.DetailCard(content,function()
        return data.name or selectedLabel(),"Pseudo Steam : "..tostring(data.steam_name or "Inconnu")
            .."\nSteamID : "..tostring(data.steamid).."\nSteamID64 : "..tostring(data.steamid64),
            (data.online and "En ligne" or "Hors ligne").." · Temps total : "..(seconds and math.floor(seconds/3600).." h "..math.floor(seconds%3600/60).." min" or "Indisponible")
            .."\nDernière connexion : "..timestamp(data.last_join),"secondary"
    end)
    if not data.characters_available then U.Empty(content,"Liste des personnages temporairement indisponible.")
    elseif #(data.characters or {})==0 then U.Empty(content,"Aucun personnage enregistré.") end
    table.SortByMember(data.characters or {},"id",true)
    for _,row in ipairs(data.characters or {}) do
        U.DetailCard(content,function()
            return tostring(row.name or "Personnage").." · #"..tostring(row.id),
                tostring(row.branchName or row.job or "Sans affectation").." · "..tostring(row.specialization or ""),
                tostring((row.gradeName or "")~="" and row.gradeName or "Sans grade"),"secondary"
        end)
    end
    if data.more_characters then U.Empty(content,"Liste limitée à 100 personnages.") end
end)
hook.Add('PP_Critical_ActorChanged','PPWarnings.CloseObsoleteView',function(ply)
    if ply~=LocalPlayer() then return end
    local frame=state.Frame
    if IsValid(frame) and not PPWarnings.IsActor(ply,state.Actor) then
        if frame.PPHost and attached(frame) then
            closeDialogs()
            frame.PPDeferredError=nil
            state.Actor=nil state.Selected=nil state.Warnings={} state.Results={}
            openStatus(frame,"Votre session a changé. Rechargez les avertissements.",true)
        else
            frame:Remove()
        end
    end
    state.Pending={}
end)
concommand.Add("pp_avertissements",PPWarnings.OpenMenu)

