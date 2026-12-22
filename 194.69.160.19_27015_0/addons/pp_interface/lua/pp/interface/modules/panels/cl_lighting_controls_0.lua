-- oink.industries
-- lua source: addons/pp_interface/lua/pp/interface/modules/panels/cl_lighting_controls.lua
local UI=PP.UI
local S=UI.Scale

function UI.IconControl(parent,icon,action,locked,feedback)
    local button=UI.Button(parent,"")
    button:SetSize(S(40),S(40))
    local function isLocked()
        if not isfunction(locked) then return false end
        local ok,value=pcall(locked)
        return not ok or value==true
    end
    button.Paint=function(p,w,h)
        local disabled=not p:IsEnabled() or isLocked()
        if not disabled and p:IsHovered() then UI.Surface(0,0,w,h,"hover") end
        local size=math.min(w,h)*.52
        local glyph=isfunction(icon) and icon() or icon
        UI.DrawIcon(glyph,(w-size)/2,(h-size)/2,size,UI.Color(disabled and "muted" or "text"))
        return true
    end
    button.DoClick=function(p)
        if not IsValid(p) or not p:IsEnabled() or isLocked() or CurTime()<(p.PPNextClick or 0) then return end
        p.PPNextClick=CurTime()+.25
        if feedback then feedback() else UI.Sound("select") end
        if action then pcall(action) end
    end
    return button
end

function UI.NumericStrip(parent,minimum,maximum,initial,changed,entryVisible)
    local decimals=entryVisible and 0 or 5
    local row=UI.Range(parent,"",minimum,maximum,initial,{decimals=decimals})
    row:Dock(NODOCK) row:DockMargin(0,0,0,0) row:SetSize(S(200),S(30))
    local slider,entry=row.PPSlider,row.PPEntry
    row.DefaultValue=initial row.CurrentValue=row:GetValue()
    row.sliderButton=slider row.slider_pnl=slider
    local setValue=row.SetValue
    local syncing=false
    function row:SetValue(value,silent)
        syncing=true
        setValue(self,value,silent~=false)
        self.CurrentValue=self:GetValue()
        self.slideAmount=(slider:GetSlideX() or 0)*100
        syncing=false
    end
    function row:SetDefaultValue(value) self.DefaultValue=value end
    function row:ResetToDefaultValue() self:SetValue(self.DefaultValue,true) end
    row.OnValueChanged=function(p,value)
        p.CurrentValue=value
        if changed then pcall(changed,value) end
    end

    slider.OnValueChanged=function(_,fraction)
        if not syncing then
            row:SetValue(minimum+(maximum-minimum)*math.Clamp(fraction or 0,0,1),false)
        end
    end
    entry:SetVisible(entryVisible==true)
    entry:SetUpdateOnType(true)
    entry.OnValueChange=function(_,value)
        if syncing then return end
        local numeric=tonumber((tostring(value):gsub(",",".")))
        if numeric then row:SetValue(numeric,false) end
    end
    local function commit()
        local value=tonumber((tostring(entry:GetValue()):gsub(",",".")))
        row:SetValue(value or row:GetValue(),false)
        syncing=true entry:SetValue(tostring(row:GetValue())) syncing=false
    end
    entry.OnEnter=commit entry.OnLoseFocus=commit
    row.Paint=function(p,w,h)
        if not entryVisible then
            UI.Text(math.Round(p:GetValue(),2),"micro",w-(p.PPValueWidth or S(60))/2,h/2,"text",TEXT_ALIGN_CENTER,TEXT_ALIGN_CENTER)
        end
    end
    row.PerformLayout=function(p,w,h)
        w,h=w or p:GetWide(),h or p:GetTall()
        local entryW=math.min(S(entryVisible and 76 or 60),w*.35)
        p.PPValueWidth=entryW
        local gap=math.min(S(8),w*.05)
        slider:SetPos(0,0) slider:SetSize(math.max(1,w-entryW-gap),h)
        slider.Knob:SetSize(math.min(S(14),h),h)
        entry:SetPos(w-entryW,0) entry:SetSize(entryW,h)
        entry:SetFont(UI.Font(math.Clamp(math.floor(h/UI.ScaleFactor()*.8),10,18)))
    end
    row:SetValue(initial,true)
    return row
end

function UI.LightingEntry(parent,placeholder,changed)
    local entry=UI.Entry(parent,placeholder)
    entry:SetSize(S(240),S(40))
    entry:SetUpdateOnType(true)
    entry.OnValueChange=function(_,value) if changed then pcall(changed,value) end end
    return entry
end

local roles={
    zld_vgui_font01="display",zld_vgui_font02="title",zld_vgui_font03="medium",
    zld_vgui_font04="body",zld_vgui_font05="caption",zld_vgui_font07="caption",zld_vgui_font08="body",
    zld_linker_font01="body",zld_linker_font02="caption",zld_linker_font03="medium",
    zld_constrct_font01="worldTitle",zld_constrct_font01_small="worldBody",
    zld_constrct_font02="worldTitle",zld_constrct_font03="worldBody",zld_constrct_font03_small="worldBody",
    zld_controller_font01="worldBody",zld_controller_font02="worldSmall",zld_controller_font03="worldTitle",
    zld_notify_font01="body",zld_settings_font01="medium",zld_settings_font02="body",
    zld_barmixer_font01="worldCaption",zld_barmixer_font02="worldSmall",
    zld_barmixer_font03="worldTitle",zld_barmixer_font04="worldTitle",zld_barcounter_font03="worldTitle",
}
function UI.LightingFont(id) return UI.Font(roles[id] or "body") end

function UI.LightingPrompt(title,initial,options)
    options=options or {}
    local frame=UI.Frame(title,660,330)
    local sent=false
    local entry,feedback
    local function submit()
        if sent or not IsValid(frame) then return end
        if options.valid and not options.valid() then frame:Remove() return end
        local value=entry:GetValue() or ""
        if options.validate then
            local ok,message=options.validate(value)
            if not ok then feedback:SetText(message or "Valeur invalide.") return end
        end
        sent=true
        if options.accept then options.accept(value) end
        if IsValid(frame) then frame:Close() end
    end
    local footer=UI.ActionStrip(frame,{
        {label="Annuler",icon="close",run=function() frame:Close() end},
        {label=options.acceptLabel or "Valider",icon="check",run=submit},
    })
    footer:Dock(BOTTOM)
    local content=UI.Scroll(frame) content:Dock(FILL)
    UI.FormSection(content,nil,options.description or "")
    entry=UI.Entry(content,options.placeholder or "")
    entry:Dock(TOP) entry:SetValue(initial or "")
    entry.OnEnter=submit
    feedback=UI.Label(content,"","caption","danger")
    local think=frame.Think
    frame.Think=function(p)
        if options.valid and not options.valid() then p:Remove() return end
        if think then think(p) end
    end
    frame.PPEntry,frame.PPFeedback,frame.PPButtons=entry,feedback,footer.PPButtons
    return frame
end

function UI.LightingStorage(title,options)
    options=options or {}
    local frame=UI.Frame(title,780,780)
    local body=UI.Scroll(frame) body:Dock(FILL)
    UI.FormSection(body,nil,options.description)
    UI.Label(body,"Nom de la sauvegarde","caption")
    local entry=UI.Entry(body,"Nouvelle sauvegarde")
    entry:Dock(TOP) entry:SetValue(options.initial or "")
    local files,revision={},0
    local catalog,feedback,buttons
    local function valid()
        return IsValid(frame) and (not options.valid or options.valid())
    end
    local function canSave()
        return valid() and (not options.canSave or options.canSave())
    end
    local function cancelDecision()
        if IsValid(frame.PPDecision) then frame.PPDecision:Remove() end
        frame.PPDecision=nil
    end
    local function save()
        if not valid() then if IsValid(frame) then frame:Remove() end return end
        if not canSave() or IsValid(frame.PPDecision) or CurTime()<(frame.PPNextSave or 0) then return end
        frame.PPNextSave=CurTime()+.4
        if options.onSave then options.onSave(entry:GetValue()) end
    end
    local actions=UI.ActionStrip(body,{
        {label="Sauvegarder",icon="save",run=save},
        {label="Actualiser",icon="refresh",run=function()
            if valid() and options.onRefresh then options.onRefresh() end
        end},
    })
    buttons=actions.PPButtons
    feedback=UI.Label(body,"","caption","secondary")
    entry.OnEnter=save
    local function loadFile(id)
        if not valid() or frame.PPSubmitted then return end
        local data=files[id]
        if not data then return end
        local captured=revision
        local function submit()
            if not valid() or frame.PPSubmitted or captured~=revision or files[id]~=data then return end
            frame.PPSubmitted=true
            if options.onLoad then options.onLoad(id) end
            if IsValid(frame) then frame:Close() end
        end
        cancelDecision()
        if options.confirmLoad then
            frame.PPDecision=UI.Tools.Decision("Charger un spectacle",data.name.."\n\n"..options.confirmLoad,"Remplacer",function(accepted)
                if accepted then submit() end
            end)
        else submit() end
    end
    catalog=UI.FileCatalog(body,{
        height=math.max(S(140),frame:GetTall()-S(410)),pageSize=6,
        pickLabel=options.pickLabel or "Charger",
        emptyText=options.emptyText,onPick=loadFile,
        onDelete=function(id)
            if valid() and not frame.PPSubmitted and files[id] and options.onDelete then
                cancelDecision()
                options.onDelete(id)
            end
        end,
    })
    function frame:SetFiles(entries)
        if not IsValid(self) then return end
        cancelDecision() revision=revision+1 files={}
        local rows={}
        for _,data in ipairs(entries or {}) do
            local detail={}
            if data.kind and data.kind~="" then detail[#detail+1]=data.kind end
            if data.duration then detail[#detail+1]=tostring(math.Round(data.duration,2)).." s" end
            detail[#detail+1]=tostring(math.Round((tonumber(data.size) or 0)*.001,2)).." Ko"
            if data.date and data.date~="" then detail[#detail+1]=tostring(data.date) end
            local row={id=data.id,name=tostring(data.name or data.id),detail=table.concat(detail," · ")}
            files[row.id]=row rows[#rows+1]=row
        end
        catalog:SetFiles(rows)
    end
    local oldThink,oldRemove=frame.Think,frame.OnRemove
    frame.Think=function(p)
        if not valid() then p:Remove() return end
        local enabled=canSave() and not IsValid(p.PPDecision)
        buttons[1]:SetEnabled(enabled)
        feedback:SetText(not canSave() and (options.saveUnavailable or "Aucun élément à sauvegarder.") or "")
        if oldThink then oldThink(p) end
    end
    frame.OnRemove=function(p)
        cancelDecision()
        if oldRemove then oldRemove(p) end
    end
    frame.PPEntry,frame.PPCatalog,frame.PPButtons,frame.PPFeedback=entry,catalog,buttons,feedback
    frame:Think()
    return frame
end

function UI.LightingCreator(title,options)
    options=options or {}
    local frame=UI.Frame(title,660,options.initial~=nil and 480 or 400)
    local allowed,selected={},nil
    local entry,feedback,choice,buttons
    local function valid()
        return IsValid(frame) and (not options.valid or options.valid())
    end
    local function submit()
        if not valid() then if IsValid(frame) then frame:Remove() end return end
        if not allowed[selected] or CurTime()<(frame.PPNextSubmit or 0) then return end
        local value=entry and entry:GetValue() or nil
        if options.validate then
            local ok,message=options.validate(selected,value)
            if not ok then feedback:SetText(message or "Sélection invalide.") return end
        end
        frame.PPNextSubmit=CurTime()+.35
        if options.accept then options.accept(selected,value) end
        if options.closeOnAccept~=false and IsValid(frame) then frame:Close() end
    end
    local footer=UI.ActionStrip(frame,{
        {label="Annuler",icon="close",run=function() frame:Close() end},
        {label=options.acceptLabel or "Ajouter",icon="add",run=submit},
    })
    footer:Dock(BOTTOM) buttons=footer.PPButtons
    local body=UI.Scroll(frame) body:Dock(FILL)
    UI.FormSection(body,nil,options.description)
    choice=UI.Choice(body,options.placeholder or "Sélectionner un type")
    choice:Dock(TOP) choice:DockMargin(0,0,0,S(12))
    local selectedName=UI.Label(body,"","caption","secondary")
    choice.OnSelect=function(_,_,label,id)
        if not valid() or not allowed[id] then return end
        selected=id selectedName:SetText(label)
        buttons[2]:SetEnabled(true)
        feedback:SetText("")
        if options.onSelect then options.onSelect(id) end
    end
    if options.initial~=nil then
        UI.Label(body,options.nameLabel or "Nom","caption")
        entry=UI.Entry(body,"") entry:Dock(TOP) entry:SetValue(options.initial)
        entry.OnEnter=submit
    end
    feedback=UI.Label(body,"","caption","danger")
    function frame:SetChoices(rows,initial)
        if not IsValid(self) then return end
        selected=nil allowed={} choice:Clear() choice:SetValue(options.placeholder or "Sélectionner un type")
        selectedName:SetText("") buttons[2]:SetEnabled(false)
        local initialIndex
        for index,data in ipairs(rows or {}) do
            allowed[data.id]=true choice:AddChoice(data.label,data.id)
            if data.id==initial then initialIndex=index end
        end
        feedback:SetText(next(allowed)==nil and (options.emptyText or "Aucun type disponible.") or "")
        if initialIndex then choice:ChooseOptionID(initialIndex) end
    end
    local think=frame.Think
    frame.Think=function(p)
        if not valid() then p:Remove() return end
        if think then think(p) end
    end
    frame.PPEntry,frame.PPChoice,frame.PPButtons,frame.PPFeedback,frame.PPSelectedName=entry,choice,buttons,feedback,selectedName
    return frame
end

