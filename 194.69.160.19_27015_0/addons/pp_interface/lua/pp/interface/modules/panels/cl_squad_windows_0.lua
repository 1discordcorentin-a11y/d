-- oink.industries
-- lua source: addons/pp_interface/lua/pp/interface/modules/panels/cl_squad_windows.lua
local UI=PP.UI.Modern or PP.UI
local S=UI.Scale
local G=UI.Graphite

function UI.SquadCreator(options)
    local frame=G.Frame(options.title or "Créer une escouade",620,450)
    local submitted=false
    local actions=UI.ActionStrip(frame,{
        {label="Annuler",icon="close",run=function() frame:Close() end},
        {label="Créer",icon="squad",kind="primary",run=function()
            if not IsValid(frame) or submitted then return end
            submitted=true
            local ok,message=options.submit(frame.PPName:GetValue(),frame.PPPublic:GetChecked())
            if ok then frame:Close() else
                submitted=false frame.PPFeedback:SetText(message or "Vérifiez les informations saisies.")
            end
        end}
    })
    actions:Dock(BOTTOM)
    local feedback=UI.Label(frame,"","caption","amber") feedback:Dock(BOTTOM)
    local body=UI.Scroll(frame) body:Dock(FILL)
    UI.Label(body,options.nameLabel or "Nom de l’escouade","caption","secondary")
    local name=UI.Entry(body,options.placeholder or "Nom de l’escouade")
    name:Dock(TOP) name:DockMargin(0,0,0,S(18))
    local public=UI.CheckRow(body,options.publicLabel or "Escouade publique")
    UI.Label(body,"Une escouade publique apparaît dans la liste des groupes disponibles.","caption","muted")
    name.OnEnter=function() actions.PPButtons[2]:DoClick() end
    frame.PPName,frame.PPPublic,frame.PPFeedback,frame.PPButtons=name,public,feedback,actions.PPButtons
    UI.CloseOutside(frame)
    return frame
end

function UI.SquadInvitation(options)
    local frame=G.Frame(options.title or "Invitation d’escouade",680,600)
    local resolved=false
    local function resolve(accept,removing)
        if resolved then return end
        resolved=true
        if accept and options.valid and not options.valid() then accept=false end
        if accept and options.remaining and options.remaining()<=0 then accept=false end
        if options.reply then options.reply(accept==true) end
        if not removing and IsValid(frame) then frame:Close() end
    end
    frame.OnRemove=function() resolve(false,true) end
    function frame:CancelSilently() resolved=true self:Remove() end
    local actions=UI.ActionStrip(frame,{
        {label="Refuser",icon="reject",run=function() resolve(false) end},
        {label=options.acceptLabel or "Rejoindre",icon="squad",kind="primary",run=function() resolve(true) end}
    })
    actions:Dock(BOTTOM)
    local remaining=UI.Label(frame,"","micro","muted") remaining:Dock(BOTTOM)
    local body=UI.Scroll(frame) body:Dock(FILL)
    UI.Label(body,options.squad,"medium","text")
    UI.Label(body,(options.inviter or "Un membre").." vous invite à rejoindre son escouade.","caption","secondary")
    UI.Label(body,"Membres","caption","muted")
    for _,name in ipairs(options.members or {}) do UI.Label(body,name,"body","text") end
    frame.Think=function(p)
        if options.valid and not options.valid() then resolve(false) return end
        local value=options.remaining and options.remaining()
        if value and value<=0 then resolve(false) return end
        local seconds=value and math.ceil(value)
        if p.PPRemaining~=seconds then
            p.PPRemaining=seconds remaining:SetText(seconds and "Invitation disponible · "..seconds.." s" or "")
        end
    end
    frame.OnKeyCodePressed=function(_,key) if key==KEY_ESCAPE then UI.HandleEscape() end end
    frame.PPButtons,frame.PPRemainingLabel=actions.PPButtons,remaining
    return frame
end

function UI.PublicSquadBrowser(options)
    local frame=G.Frame(options.title or "Escouades publiques",820,720)
    local search=UI.Entry(frame,"Rechercher une escouade ou son responsable")
    search:Dock(TOP) search:DockMargin(0,0,0,S(14))
    local feedback=UI.Label(frame,"","caption","amber") feedback:Dock(TOP)
    local list=UI.Scroll(frame) list:Dock(FILL)
    local empty=UI.Empty(list,"Aucune escouade publique disponible.")
    local rows={}
    function frame:Refresh()
        if not IsValid(self) then return end
        local data=options.rows and options.rows() or {}
        local query=string.lower(string.Trim(search:GetValue()))
        local active,count={},0
        for index,entry in ipairs(data) do
            local id=entry.id
            active[id]=true
            local row=rows[id]
            if not IsValid(row) then
                row=UI.FormSection(list) row.PPData=entry rows[id]=row
                local card=UI.DetailCard(row,function()
                    local v=row.PPData
                    return v.name,v.detail,v.current and "Votre escouade" or ""
                end)
                local actions=UI.ActionStrip(row,{{label=options.joinLabel or "Rejoindre",icon="squad",kind="primary",run=function()
                    if not IsValid(frame) or not IsValid(row) or frame.PPSubmitted then return end
                    frame.PPSubmitted=true
                    local ok,message=options.join(id)
                    if ok then frame:Close() else
                        frame.PPSubmitted=false feedback:SetText(message or "Cette escouade est indisponible.")
                    end
                end}})
                row.PPCard,row.PPButtons=card,actions.PPButtons
            end
            row.PPData=entry row:SetZPos(index)
            local match=query=="" or string.find(string.lower((entry.name or "").." "..(entry.detail or "")),query,1,true)~=nil
            row:SetVisible(match)
            if match then count=count+1 end
        end
        for id,row in pairs(rows) do if not active[id] then row:Remove() rows[id]=nil end end
        empty:SetText(query~="" and "Aucun résultat pour cette recherche." or "Aucune escouade publique disponible.")
        empty:SetVisible(count==0)
        self.PPCount=count self.PPNextRefresh=RealTime()+1
        list:InvalidateLayout(true)
    end
    search.OnValueChange=function() frame:Refresh() end
    frame.Think=function(p) if (p.PPNextRefresh or 0)<=RealTime() then p:Refresh() end end
    frame.PPRows,frame.PPFeedback,frame.PPSearch,frame.PPList,frame.PPEmpty=rows,feedback,search,list,empty
    frame:Refresh() UI.CloseOutside(frame)
    return frame
end

