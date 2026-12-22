-- oink.industries
-- lua source: addons/pp_interface/lua/pp/interface/modules/panels/cl_lighting_transitions.lua
local UI=PP.UI
local S=UI.Scale
local rects={transitions={240/1040,60/380,500/1040,310/380},parameters={750/1040,60/380,280/1040,310/380}}

function UI.LightingEditorSection(parent,slot,title,options)
    options=options or {}
    local root=UI.Canvas(parent)
    local function place() UI.PlaceLightingArea(root,parent,slot,rects[slot]) end
    root.Think=place place()
    root.Paint=function(_,w,h) UI.Surface(0,0,w,h,"background") end
    local header=UI.Canvas(root) header:Dock(TOP) header:SetTall(S(38))
    local buttons={}
    for _,action in ipairs(options.actions or {}) do
        local button=UI.IconControl(header,action.icon,action.run,function()
            return not IsValid(root) or (options.valid and not options.valid())
                or (action.enabled and not action.enabled()) or false
        end,options.feedback)
        button:SetTooltip(action.label) buttons[#buttons+1]=button
    end
    header.PerformLayout=function(p,w,h)
        local size=math.min(S(28),h-S(6),w/math.max(1,#buttons+4))
        local x=w-S(6)
        for i=#buttons,1,-1 do x=x-size buttons[i]:SetPos(x,(h-size)/2) buttons[i]:SetSize(size,size) end
        p.PPTextWidth=math.max(1,x-S(12))
    end
    header.Paint=function(p,w,h)
        UI.World.Lighting.Text(title,S(8),S(5),p.PPTextWidth or w*.4,h-S(10),"text")
        UI.Divider(0,h-1,w)
    end
    local footer=UI.Canvas(root) footer:Dock(BOTTOM) footer:SetTall(0)
    local list=UI.Scroll(root) list:Dock(FILL) list:DockMargin(S(4),S(4),S(4),S(4))
    root.PPHeader,root.PPButtons,root.PPList,root.PPFooter=header,buttons,list,footer
    return root
end

function UI.LightingTiming(parent,changed)
    parent:SetTall(S(64))
    local fade=UI.NumericStrip(parent,1,50,2,function(v) changed("time",v) end,true)
    local hold=UI.NumericStrip(parent,0,50,0,function(v) changed("holdtime",v) end,true)
    parent.PerformLayout=function(_,w,h)
        local gap=S(8) local width=(w-gap*3)/2
        fade:SetPos(gap,S(27)) fade:SetSize(width,h-S(31))
        hold:SetPos(width+gap*2,S(27)) hold:SetSize(width,h-S(31))
    end
    parent.Paint=function(_,w)
        UI.Divider(0,0,w)
        UI.World.Lighting.Text("Fondu ×100 ms",S(8),S(5),w/2-S(16),S(18),"secondary")
        UI.World.Lighting.Text("Maintien ×100 ms",w/2+S(4),S(5),w/2-S(12),S(18),"secondary")
    end
    return fade,hold
end

function UI.LightingTransitionRow(parent,id,read,selected,onSelect,onRemove,feedback)
    local row=UI.Create("DButton",parent) row:SetText("") row:Dock(TOP) row:DockMargin(0,0,S(4),S(3))
    local remove=UI.IconControl(row,"trash",onRemove,nil,feedback)
    remove:SetTooltip("Retirer cette étape") row.RemoveButton=remove
    row.DoClick=function(p)
        if not IsValid(p) then return end
        if feedback then feedback() else UI.Sound("select") end
        if onSelect then onSelect() end
    end
    local function layout(p,w)
        local data=read() or {}
        local detail="Fondu "..math.Round((data.time or 0)*.1,1).." s · Maintien "..math.Round((data.holdtime or 0)*.1,1).." s"
        local count=data.count or 0
        detail=detail.." · "..count.." réglage(s)"
        local key=detail..":"..w..":"..UI.Font("micro")
        if p.PPKey~=key then
            p.PPKey=key p.PPLines,p.PPLineH=UI.Wrap(detail,"micro",math.max(1,w-S(28)))
            p:SetTall(S(40)+#p.PPLines*p.PPLineH)
        end
        p.PPColor=data.color
        p:SetTooltip(data.tooltip or detail)
        remove:SetPos(w-S(32),S(4)) remove:SetSize(S(28),S(28))
    end
    row.PerformLayout=layout
    row.Paint=function(p,w,h)
        layout(p,w)
        local active=selected and selected()==id
        if active or p:IsHovered() then UI.Surface(0,0,w,h,active and "raised" or "hover") end
        if active then UI.Surface(0,S(8),2,h-S(16),"text") end
        local x=S(12)
        if p.PPColor then UI.Surface(x,S(12),S(9),S(9),p.PPColor) x=x+S(17) end
        UI.Text(string.format("Étape %02d",id),"caption",x,S(7),"text")
        for i,line in ipairs(p.PPLines) do UI.Text(line,"micro",S(12),S(31)+(i-1)*p.PPLineH,"secondary") end
        UI.Divider(S(12),h-1,w-S(24))
        return true
    end
    return row
end

function UI.LightingParameter(parent,title,onRemove,valid,feedback)
    local row=UI.FormSection(parent) row:DockMargin(S(4),0,S(4),S(10))
    local header=UI.FormSection(row) header:DockMargin(0,0,0,S(4))
    local label=UI.Label(header,title,"caption","text") label:DockMargin(0,S(5),S(32),S(6))
    local remove=UI.IconControl(header,"trash",onRemove,function() return valid and not valid() or false end,feedback)
    remove:SetTooltip("Retirer ce réglage")
    local layout=header.PerformLayout
    header.PerformLayout=function(p,w,h)
        layout(p,w,h) remove:SetPos(math.max(0,w-S(28)),0) remove:SetSize(S(26),S(26))
    end
    local content=UI.FormSection(row) content:DockMargin(0,0,0,0)
    row.PPTitle,row.PPContent,row.RemoveButton=label,content,remove
    return row
end

function UI.LightingParameterNumber(parent,minimum,maximum,initial,changed)
    local control=UI.NumericStrip(parent,minimum,maximum,initial,changed,true)
    control:Dock(TOP) control:SetTall(S(32))
    return control
end

function UI.LightingParameterPalette(parent,items,selected,choose,valid,feedback)
    local grid=UI.Canvas(parent) grid:Dock(TOP) grid.PPItems={}
    local names={} for _,item in ipairs(items) do names[item.id]=item.name or tostring(item.id) end
    local selection=UI.Label(parent,"","micro","secondary")
    selection.Think=function(p)
        local text=names[selected()] or "Aucun choix"
        if p.PPCurrent~=text then p.PPCurrent=text p:SetText(text) end
    end
    selection:Think()
    for _,item in ipairs(items) do
        local tile=UI.Create("DButton",grid) tile:SetText("")
        tile:SetTooltip(tostring(item.name or item.id)..(item.allowed==false and " · Rang requis" or ""))
        tile.DoClick=function(p)
            if not IsValid(p) or (valid and not valid()) then return end
            if feedback then feedback() else UI.Sound("select") end
            if choose then choose(item.id) end
        end
        tile.Paint=function(p,w,h)
            local active=selected()==item.id
            UI.Surface(0,0,w,h,active and "raised" or p:IsHovered() and "hover" or "surface")
            local pad=S(4)
            if item.color then
                UI.Surface(pad,pad,w-pad*2,h-pad*2,item.color)
                local bright=item.color.r*.299+item.color.g*.587+item.color.b*.114
                UI.Text(tostring(item.id),"micro",w/2,h/2,bright>140 and "background" or "text",TEXT_ALIGN_CENTER,TEXT_ALIGN_CENTER)
            elseif item.material then
                surface.SetDrawColor(UI.Color("white")) surface.SetMaterial(item.material)
                surface.DrawTexturedRect(pad,pad,w-pad*2,h-pad*2)
            else
                UI.DrawIcon("lighting",pad,pad,math.min(w,h)-pad*2,UI.Color("secondary"))
            end
            if item.allowed==false then
                UI.Surface(0,0,w,h,"background",190) UI.DrawIcon("lock",w/2-S(8),h/2-S(8),S(16),UI.Color("muted"))
            end
            if active then UI.Surface(S(4),h-S(5),w-S(8),S(3),"cyan") end
            return true
        end
        grid.PPItems[item.id]=tile
    end
    grid.PerformLayout=function(p,w)
        local gap=S(4) local cols=math.max(1,math.floor((w+gap)/(S(44)+gap)))
        local width=math.max(1,(w-gap*(cols-1))/cols) local height=math.min(width,S(48))
        for i,item in ipairs(items) do
            local tile=p.PPItems[item.id]
            tile:SetPos(((i-1)%cols)*(width+gap),math.floor((i-1)/cols)*(height+gap))
            tile:SetSize(width,height)
        end
        p:SetTall(math.max(0,math.ceil(#items/cols)*(height+gap)-gap))
    end
    grid.PPSelection=selection
    return grid
end

function UI.LightingTimelineLane(parent,state,options)
    options=options or {}
    local lane=UI.Canvas(parent) lane:Dock(TOP) lane:DockMargin(S(8),0,S(8),S(10)) lane:SetTall(S(110))
    local function valid() return IsValid(lane) and (not options.valid or options.valid()) end
    local function feedback() if options.feedback then options.feedback() else UI.Sound("select") end end
    local port=UI.Create("DButton",lane) port:SetText("")
    port.BlockID,port.PortName,port.HightlightProblem=state.kind,state.name,1
    port:SetTooltip(tostring(state.name or "").." · "..tostring(state.kindName or ""))
    port.DoClick=function() if valid() then options.selectPort() feedback() end end
    port.Paint=function(p,w,h)
        local selected=options.selection() or {}
        UI.Surface(0,0,w,h,selected.port==state.id and "raised" or p:IsHovered() and "hover" or "surface")
        if p.HightlightProblem and p.HightlightProblem<1 then
            p.HightlightProblem=math.min(1,p.HightlightProblem+FrameTime())
            UI.Surface(0,0,w,h,"danger",math.abs(math.sin(CurTime()*10))*65)
        end
        UI.World.Lighting.Text(p.PortName,S(8),S(3),w-S(16),h-S(6),"text")
        return true
    end
    local choice=UI.Choice(lane,"Sélectionner un bloc…")
    local track=UI.Canvas(lane)
    lane.PPItems={}
    local elapsed=0 local maxTime=math.max(1,tonumber(state.limit) or 1)
    local labels={}
    for _,data in ipairs(state.items or {}) do
        local duration=math.max(0,tonumber(data.duration) or 0)
        local extra=math.max(0,tonumber(data.extra) or 0)
        local item=UI.Create("DButton",track) item:SetText("")
        item.timelineitemid,item.ActionBlockID,item.blockname=data.id,data.block,data.name
        item.mode,item.restart=data.mode,data.restart
        item.PPStart,item.PPDuration,item.PPExtra=elapsed,duration,extra
        item.dur,item.extratime=math.Round(duration*.1,2).." s",math.Round(extra*.1,2).." s"
        elapsed=elapsed+duration+extra
        local detail=string.format("%02d · %s · %s",data.id,tostring(data.name or ""),item.dur)
        if extra>0 then detail=detail.." + "..item.extratime.." de délai" end
        if data.restart then detail=detail.." · Reprise" end
        labels[data.id]=detail choice:AddChoice(detail,data.id) item:SetTooltip(detail)
        item.DoClick=function()
            if valid() then options.selectItem(data.id) feedback() end
        end
        item.Paint=function(p,w,h)
            local selected=options.selection() or {}
            local active=selected.port==state.id and selected.item==p.timelineitemid
            UI.Surface(0,0,w,h,active and "raised" or p:IsHovered() and "hover" or "surface")
            if p.PPExtra>0 then
                local extraW=w*p.PPExtra/math.max(.001,p.PPDuration+p.PPExtra)
                UI.Surface(w-extraW,0,extraW,h,"background")
                UI.Surface(w-extraW,0,1,h,"muted")
            end
            UI.Surface(0,0,w,active and 2 or 1,active and "text" or selected.block==p.ActionBlockID and "secondary" or "muted")
            if w>S(30) then
                UI.World.Lighting.Text(p.blockname,S(5),S(4),w-S(10),h*.55,"text")
                UI.World.Lighting.Text(p.dur,S(5),h*.6,w-S(10),h*.3,"secondary",true)
            end
            return true
        end
        lane.PPItems[data.id]=item
    end
    maxTime=math.max(maxTime,elapsed)
    lane.PPDuration,lane.PPHorizon=elapsed,maxTime
    choice.OnSelect=function(_,_,_,id)
        if valid() and lane.PPItems[id] then options.selectItem(id) feedback() end
    end
    choice.Think=function(p)
        local selected=options.selection() or {}
        local id=selected.port==state.id and selected.item or -1
        local label=labels[id] or (#(state.items or {})>0 and "Sélectionner un bloc…" or "Piste vide")
        if p.PPLabel~=label then p.PPLabel=label p:SetValue(label) p:SetTooltip(label) end
    end
    track.PerformLayout=function(p,w,h)
        for _,item in pairs(lane.PPItems) do
            local x=w*item.PPStart/maxTime
            local size=w*(item.PPDuration+item.PPExtra)/maxTime
            item:SetPos(x,S(20)) item:SetSize(math.max(1,size-1),math.max(1,h-S(20)))
            item.blocksize,item.extrasize=size,w*item.PPExtra/maxTime
        end
    end
    track.Paint=function(_,w,h)
        for n=0,4 do
            local x=w*n/4
            local align=n==0 and TEXT_ALIGN_LEFT or n==4 and TEXT_ALIGN_RIGHT or TEXT_ALIGN_CENTER
            UI.Text(math.Round(maxTime*.1*n/4,2).." s","micro",x,0,"muted",align)
        end
        UI.Divider(0,h-1,w)
        if elapsed==0 then UI.World.Lighting.Text("Ajoutez une séquence à cette piste.",0,S(24),w,h-S(28),"muted") end
    end
    lane.PerformLayout=function(_,w,h)
        local gap=S(8) local header=S(32) local portW=math.min(w*.32,S(220))
        port:SetPos(0,0) port:SetSize(portW,header)
        choice:SetPos(portW+gap,0) choice:SetSize(math.max(1,w-portW-gap),header)
        track:SetPos(0,header+S(6)) track:SetSize(w,h-header-S(6))
    end
    lane.PortIcon,lane.PPChoice,lane.PPTrack=port,choice,track
    return lane
end

