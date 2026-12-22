-- oink.industries
-- lua source: addons/pp_interface/lua/pp/interface/modules/panels/cl_relations.lua
local UI=PP.UI
local S=UI.Scale

function UI.RelationshipsWindow(data,onSave,onRemove,onHealth)
    local f=UI.Graphite.Frame("Relations des PNJ",1100,760)
    local feedback=UI.Label(f,"","caption","secondary") feedback:Dock(BOTTOM)
    function f:SetFeedback(text,color,duration)
        self.PPFeedbackUntil=CurTime()+(duration or 5)
        feedback:SetText(text) feedback:SetTextColor(UI.Color(color or "secondary"))
    end
    feedback.Think=function(p)
        if f.PPFeedbackUntil and f.PPFeedbackUntil<CurTime() then
            f.PPFeedbackUntil=nil p:SetText("")
        end
    end
    local content=UI.Canvas(f) content:Dock(FILL)
    local left=UI.Scroll(content) left:Dock(LEFT) left:DockMargin(0,0,S(22),0)
    local right=UI.Scroll(content) right:Dock(FILL)
    content.PerformLayout=function(_,w) left:SetWide(math.floor(w*.52)) end
    UI.Label(left,"Relations configurées","medium","text")
    UI.Label(left,"Règles sauvegardées pour toutes les cartes","micro","muted")
    local search=UI.Entry(left,"Rechercher une règle…") search:Dock(TOP) search:DockMargin(0,S(8),0,S(12))
    local list=UI.FormSection(left)
    UI.Label(right,"Configurer une relation","medium","text")
    local choices={}
    local refreshHealth
    for _,field in ipairs({
        {id="npcClass",title="Classe du PNJ",rows=data.npcs},
        {id="targetID",title="Population ciblée",rows=data.targets},
        {id="relation",title="Comportement",rows=data.relations}
    }) do
        local section=UI.FormSection(right,field.title)
        local choice=UI.Choice(section,"Sélectionner") choice:Dock(TOP)
        for _,row in ipairs(field.rows or {}) do choice:AddChoice(row.name or row.id,row.id) end
        choice.OnSelect=function(_,_,_,id)
            choice.PPValue=id
            if field.id=="npcClass" and refreshHealth then refreshHealth() end
        end
        choices[field.id]=choice
    end
    function f:GetRule()
        return {npcClass=choices.npcClass.PPValue,targetID=choices.targetID.PPValue,relation=choices.relation.PPValue}
    end
    function f:ChooseRule(row)
        for key,choice in pairs(choices) do
            local id=row[key]
            choice.PPValue=id
            local name=key=="npcClass" and row.npcName or key=="targetID" and row.targetName or row.relationName
            choice:SetValue(name or id or "Sélectionner")
        end
        if refreshHealth then refreshHealth() end
    end
    local save=UI.NavButton(right,"Sauvegarder et appliquer","check",function()
        if IsValid(f) then onSave(f:GetRule(),f) end
    end)
    if onHealth then
        local section=UI.FormSection(right,"Équilibrage automatique des PV","Ce réglage s’applique à tous les PNJ de la classe sélectionnée.")
        local healthBalance=data.healthBalance or {}
        local status=UI.Label(section,"","caption","secondary")
        local action=UI.NavButton(section,"Activer","check",function()
            if not IsValid(f) then return end
            local class=choices.npcClass.PPValue
            if class then onHealth(class,healthBalance[class]~=true) end
        end)
        refreshHealth=function()
            local class=choices.npcClass.PPValue
            local enabled=healthBalance[class]==true
            status:SetText(class and (enabled and "Activé pour cette classe" or "Désactivé pour cette classe") or "Sélectionnez une classe de PNJ.")
            action:SetText(enabled and "Désactiver" or "Activer")
            action:SetEnabled(class~=nil)
        end
        for _,row in ipairs(data.npcs or {}) do
            if row.id==data.selectedNPC then
                choices.npcClass.PPValue=row.id
                choices.npcClass:SetValue(row.name or row.id)
                break
            end
        end
        f.PPHealthSave=action
        refreshHealth()
    end
    local function refresh()
        list:Clear() f.PPRows={}
        local query=string.lower(string.Trim(search:GetValue()))
        for _,row in ipairs(data.configured or {}) do
            local text=(row.npcName or row.npcClass).." "..row.npcClass.." "..(row.targetName or row.targetID).." "..(row.relationName or row.relation)
            if query~="" and not string.find(string.lower(text),query,1,true) then continue end
            local box=UI.FormSection(list)
            local card=UI.DetailCard(box,function()
                local color=row.relation=="hostile" and "danger" or row.relation=="fear" and "amber" or "secondary"
                return row.npcName or row.npcClass,row.npcClass.." · "..(row.targetName or row.targetID),row.relationName or row.relation,color
            end)
            local actions=UI.ActionStrip(box,{
                {label="Modifier",icon="edit",run=function() if IsValid(f) then f:ChooseRule(row) end end},
                {label="Supprimer",icon="trash",kind="danger",run=function(button)
                    if not IsValid(f) or not IsValid(button) or button.PPSubmitted then return end
                    if not button.PPConfirmUntil or button.PPConfirmUntil<CurTime() then
                        button.PPConfirmUntil=CurTime()+4 button:SetText("Confirmer ?")
                        return
                    end
                    button.PPSubmitted=true button.PPSubmittedUntil=CurTime()+.5 button:SetEnabled(false)
                    button:SetText("Transmission…")
                    onRemove(row,f)
                end}
            })
            local remove=actions.PPButtons[2]
            remove.Think=function(p)
                if p.PPSubmittedUntil and p.PPSubmittedUntil<CurTime() then
                    p.PPSubmittedUntil=nil p.PPSubmitted=nil p.PPConfirmUntil=nil
                    p:SetEnabled(true) p:SetText("Supprimer")
                end
                if p.PPConfirmUntil and p.PPConfirmUntil<CurTime() and not p.PPSubmitted then
                    p.PPConfirmUntil=nil p:SetText("Supprimer")
                end
            end
            box.PPData,box.PPCard,box.PPButtons=row,card,actions.PPButtons
            f.PPRows[#f.PPRows+1]=box
        end
        if #f.PPRows==0 then UI.Empty(list,query=="" and "Aucune relation configurée." or "Aucune règle correspondante.") end
        list:InvalidateLayout(true)
    end
    search.OnValueChange=function() refresh() end
    f.PPChoices,f.PPSave,f.PPFeedback,f.PPSearch,f.PPList=choices,save,feedback,search,list
    f.PPContent,f.PPLeft,f.PPRight=content,left,right
    refresh()
    return f
end

function UI.AlertLevelsWindow(entries,current,onSelect,page)
    local G=UI.Graphite
    local f=page or G.Frame("Codes d’alerte",760,math.min(740,190+#(entries or {})*86))
    UI.Label(f,"Choisissez le statut à appliquer.","caption","secondary")
    local list=UI.Scroll(f) list:Dock(FILL)
    f.PPLevels={}
    for _,entry in ipairs(entries or {}) do
        local row=UI.Canvas(list) row:Dock(TOP) row:DockMargin(0,0,S(6),S(6))
        local action=UI.StateAction(row,function()
            local active=current()==entry.id
            return {id=entry.id,label=active and "Actif" or "Activer",icon=false,kind="secondary",enabled=not active}
        end,function(id,button)
            if not IsValid(f) or button.PPSubmitted then return end
            button.PPSubmitted=true button:SetEnabled(false) onSelect(id,f)
        end)
        action.PPActionRole="caption" row.PPAction=action
        row.PerformLayout=function(p,w)
            local available=math.max(S(40),w-S(206))
            p.PPName,p.PPNameH=UI.Wrap(entry.name,"body",available)
            p.PPDescription,p.PPDescriptionH=UI.Wrap(entry.description or "","micro",available)
            local height=math.max(S(70),#p.PPName*p.PPNameH+#p.PPDescription*p.PPDescriptionH+S(23))
            if p:GetTall()~=height then p:SetTall(height) end
            action:SetSize(S(110),S(40)) action:SetPos(w-S(122),(height-S(40))/2)
        end
        row.Paint=function(p,w,h)
            if not p.PPName then p:PerformLayout(w) end
            local active=current()==entry.id
            local hovered=p:IsHovered() or action:IsHovered()
            local target=active and .32 or hovered and .18 or 0
            p.PPAlertEmphasis=UI.Approach(p.PPAlertEmphasis or 0,target,24)
            G.Row(0,0,w,h,p.PPAlertEmphasis)
            local color=entry.color or G.Text
            local iconY=(h-S(38))/2
            if UI.HUD and UI.HUD.AlertGlyph then
                UI.HUD.AlertGlyph(S(14),iconY,color,active and 255 or 215)
            else
                UI.DrawIcon("alert",S(14),iconY,S(38),color)
            end
            local y=S(10)
            for _,line in ipairs(p.PPName) do UI.Text(line,"body",S(64),y,G.Text) y=y+p.PPNameH end
            y=y+S(3)
            for _,line in ipairs(p.PPDescription) do UI.Text(line,"micro",S(64),y,"secondary") y=y+p.PPDescriptionH end
        end
        f.PPLevels[#f.PPLevels+1]=row
    end
    if #(entries or {})==0 then UI.Empty(list,"Aucun statut configuré.") end
    return G.StylePanel(f)
end

