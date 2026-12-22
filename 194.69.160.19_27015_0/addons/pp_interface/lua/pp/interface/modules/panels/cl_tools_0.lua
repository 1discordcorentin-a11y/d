-- oink.industries
-- lua source: addons/pp_interface/lua/pp/interface/modules/panels/cl_tools.lua
local UI=PP.UI
local S=UI.Scale
local H=UI.HUD
UI.Tools=UI.Tools or {}
local T=UI.Tools
function T.StylePanel(panel)
    if not IsValid(panel) or panel.PPToolStyled then return panel end
    panel.PPToolStyled=true panel:DockPadding(S(12),S(12),S(12),S(12))
    panel:DockMargin(0,0,0,S(10))
    panel.Paint=function(_,w,h) UI.Surface(0,0,w,h,"background",245) end
    panel.PPExtraHeight=S(24)
    return panel
end

function T.Form(title,description,fields,hints,parent)
    local base=T.StylePanel(UI.FormSection(parent,title,description))
    base.PPFields={}
    for index,spec in ipairs(fields or {}) do
        local control
        if spec.type=="action" then
            control=UI.Button(base,spec.label,function() if spec.run then spec.run() end end)
            UI.StyleAction(control,spec.label,spec.icon or "refresh")
            control.PPActionRole="caption"
            control:Dock(TOP) control:DockMargin(0,0,0,S(12))
        else
            local value=spec.read and spec.read() or spec.value
            local syncing=false
            local function changed(v)
                if not syncing and spec.changed then spec.changed(v) end
            end
            if spec.type=="key" then
                UI.Label(base,spec.label,"caption","text")
                control=UI.KeyBinder(base,value,changed,spec.default)
                control:Dock(TOP) control:DockMargin(0,0,0,S(14))
            elseif spec.type=="toggle" then
                control=UI.CheckRow(base,spec.label,changed)
                control:SetChecked(value==true)
            elseif spec.type=="number" then
                control=UI.Range(base,spec.label,spec.min,spec.max,value,{decimals=spec.decimals or 0})
                control.OnValueChanged=function(_,v) changed(v) end
            elseif spec.type=="choice" then
                UI.Label(base,spec.label,"caption","text")
                control=UI.Choice(base,spec.placeholder)
                control:Dock(TOP) control:DockMargin(0,0,0,S(14))
                local selected
                for _,item in ipairs(spec.choices or {}) do
                    local id=control:AddChoice(item.label,item.key)
                    if item.key==value then selected=id end
                end
                if selected then control:ChooseOptionID(selected) end
                control.PPToolChoiceValue=value
                control.OnSelect=function(p,_,_,v) p.PPToolChoiceValue=v changed(v) end
            else
                UI.Label(base,spec.label,"caption","text")
                control=UI.Entry(base,spec.placeholder)
                control:Dock(TOP) control:DockMargin(0,0,0,S(14))
                control:SetValue(tostring(value or ""))
                control.OnChange=function(p) changed(p:GetValue()) end
            end
            if spec.read then
                local think=control.Think
                control.Think=function(p)

                    if think then think(p) end
                    if (spec.type=="number" or spec.type=="key") and p:IsEditing() or p:HasFocus() then return end
                    if spec.type=="choice" and IsValid(p.Menu) then return end
                    local current=spec.read()
                    syncing=true
                    if spec.type=="number" or spec.type=="key" then
                        if tonumber(current)~=p:GetValue() then p:SetValue(current,true) end
                    elseif spec.type=="toggle" then
                        p:SetChecked(current==true)
                    elseif spec.type=="choice" then
                        if current~=p.PPToolChoiceValue then
                            local found=false
                            for id,item in ipairs(spec.choices or {}) do
                                if item.key==current then p:ChooseOptionID(id) found=true break end
                            end
                            if not found then p:SetValue(spec.placeholder or "Sélectionner") end
                            p.PPToolChoiceValue=current
                        end
                    elseif tostring(current or "")~=p:GetValue() then p:SetValue(tostring(current or "")) end
                    syncing=false
                end
            end
        end
        if spec.type=="key" or spec.type=="choice" or spec.type=="text" or spec.type==nil then
            control:SetFont(UI.Font("caption")) control:SetTall(S(36))
        end
        base.PPFields[spec.id or index]=control
    end
    for _,hint in ipairs(hints or {}) do UI.Label(base,hint,"caption","muted") end
    return base
end

function T.Decision(title,message,acceptLabel,onReply)
    local f=UI.Graphite.Frame(title,560,290)
    local resolved=false
    local function resolve(accepted,removing)
        if resolved then return end
        resolved=true
        if onReply then onReply(accepted==true) end
        if not removing and IsValid(f) then f:Close() end
    end
    local footer=UI.ActionStrip(f,{
        {label="Annuler",icon="close",run=function() resolve(false) end},
        {label=acceptLabel or "Confirmer",icon="trash",kind="danger",run=function() resolve(true) end}
    })
    footer:Dock(BOTTOM)
    local body=UI.Scroll(f) body:Dock(FILL)
    UI.Label(body,message,"body")
    f.OnRemove=function() resolve(false,true) end
    f.OnKeyCodePressed=function(_,key) if key==KEY_ESCAPE then UI.HandleEscape() end end
    f.PPButtons=footer.PPButtons
    return f
end

function T.Point(pos,radius,color,height,through)
    if not isvector(pos) then return end
    render.DrawWireframeSphere(pos,radius or 24,12,8,UI.Color(color or "secondary",170),not through)
    if height then render.DrawLine(pos,pos+Vector(0,0,height),UI.Color(color or "secondary",180),true) end
end
local spawnMins, spawnMaxs = Vector(-18,-18,0), Vector(18,18,72)
local spawnMid = Vector(0,0,36)
function T.Spawn(pos,angles,color,direction)
    if not isvector(pos) then return end
    local tint=UI.Color(color or "secondary",185)
    render.DrawWireframeBox(pos,angles or angle_zero,spawnMins,spawnMaxs,tint,true)
    if direction then
        local mid=pos+spawnMid
        render.DrawLine(mid,mid+(angles or angle_zero):Forward()*48,tint,true)
    else
        render.DrawLine(pos+Vector(-28,0,4),pos+Vector(28,0,4),tint,true)
        render.DrawLine(pos+Vector(0,-28,4),pos+Vector(0,28,4),tint,true)
    end
end
function T.Guide(first, second)
    render.DrawLine(first, second, UI.Color("amber", 210), false)
end

-- Même code couleur que World.ZoneVolume pour les prismes non rectangulaires.
function T.Prism(points, low, high, selected, editing)
    if not points or #points == 0 then return end
    local tint = UI.Color(selected and "text" or "cyan", selected and 200 or 140)
    local base = selected and UI.Color("amber", 210) or tint
    local previous = points[#points]
    local a, b = Vector(previous.x, previous.y, low), Vector(previous.x, previous.y, high)
    local c, d = Vector(0, 0, low), Vector(0, 0, high)
    for i, point in ipairs(points) do
        c.x, c.y, d.x, d.y = point.x, point.y, point.x, point.y
        if #points > 2 or i > 1 then
            render.DrawLine(a, c, base, not selected)
            render.DrawLine(b, d, tint, not selected)
        end
        render.DrawLine(c, d, tint, not selected)
        if editing then T.Point(point, 4, i == 1 and "amber" or "cyan", nil, true) end
        a, c, b, d = c, a, d, b
    end
end

function T.Volume(mins,maxs,selected,first,second)
    UI.World.ZoneVolume(vector_origin,angle_zero,mins,maxs,true,selected,true)
    if first then T.Point(first,5,"amber") end
    if second then T.Point(second,5,"text") end
end
function T.Route(startPos,finishPos)
    for i,pos in pairs({[1]=startPos,[2]=finishPos}) do
        if not isvector(pos) then continue end
        local tint=i==1 and "success" or "amber"
        T.Point(pos,42,tint)
        render.DrawLine(pos-Vector(0,0,256),pos+Vector(0,0,256),UI.Color(tint,170),true)
    end
    if isvector(startPos) and isvector(finishPos) then render.DrawLine(startPos,finishPos,UI.Color("text",210),true) end
end
function T.Marker(pos,label,detail,color,icon)
    if not isvector(pos) then return end
    local screen=pos:ToScreen()
    if screen.visible then return H.WorldMarker(screen,label,detail,color or "secondary",icon or "pin") end
end

