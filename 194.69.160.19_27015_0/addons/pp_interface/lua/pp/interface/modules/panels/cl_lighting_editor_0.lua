-- oink.industries
-- lua source: addons/pp_interface/lua/pp/interface/modules/panels/cl_lighting_editor.lua
local UI=PP.UI
local S=UI.Scale

local areas={ports={.8,.5625,.2,.4375},blocks={0,.075,.3,.475},timeline={0,.5625,1190/1500,.4375},properties={460/1500,.075,1040/1500,.475}}
function UI.PlaceLightingArea(pane,parent,slot,fallback)
    if not IsValid(pane) or not IsValid(parent) then return false end
    local rect=parent.PPLightingAreas and parent.PPLightingAreas[slot] or fallback or areas[slot]
    if not rect then return false end
    local w,h=parent:GetWide(),parent:GetTall()
    local x,y,rw,rh=rect[1]*w,rect[2]*h,rect[3]*w,rect[4]*h
    local key=x..":"..y..":"..rw..":"..rh
    if pane.PPBoundsKey==key then return false end
    pane.PPBoundsKey=key pane:SetPos(x,y) pane:SetSize(rw,rh)
    return true
end
function UI.LightingPane(parent,slot,options)
    options=options or {}
    local pane=UI.Canvas(parent)
    pane:DockPadding(S(2),S(6),S(2),S(4))
    pane.Paint=function(_,w,h) UI.Surface(0,0,w,h,"background") end
    local header=UI.FormSection(pane)
    header:DockMargin(S(8),0,S(8),S(6))
    local title=UI.Label(header,options.title or "","caption","text")
    local controls=UI.Canvas(header) controls:Dock(TOP) controls:SetTall(S(32))
    local actions={}
    for _,action in ipairs(options.actions or {}) do
        local button=UI.IconControl(controls,action.icon,action.run,function()
            return (options.valid and not options.valid()) or (action.enabled and not action.enabled()) or false
        end,options.feedback)
        button:SetTooltip(action.label)
        actions[#actions+1]=button
    end
    local choice
    if options.choices then
        choice=UI.Choice(controls,options.placeholder)
        for _,data in ipairs(options.choices) do choice:AddChoice(data.label,data.id) end
    end
    controls.PerformLayout=function(p,w,h)
        local size=math.min(S(30),h,w/math.max(1,#actions+(choice and 3 or 0)))
        local right=w
        for i=#actions,1,-1 do
            right=right-size
            actions[i]:SetPos(right,0) actions[i]:SetSize(size,h)
        end
        if choice then choice:SetPos(0,0) choice:SetSize(math.max(1,right-S(8)),h) end
    end
    local content=UI.Scroll(pane) content:Dock(FILL)
    local function place()
        UI.PlaceLightingArea(pane,parent,slot)
    end
    pane.Think=place place()
    pane.PPHeader,pane.PPTitle,pane.PPControls,pane.PPButtons,pane.PPChoice,pane.PPList=header,title,controls,actions,choice,content
    return pane
end

function UI.LightingPortGrid(parent,step,onDrop)
    local grid=UI.Create("DTileLayout",parent)
    grid:SetMinHeight(step*4) grid:SetPos(0,0) grid:SetSize(step*4,step*4)
    grid:SetBaseSize(step) grid:SetSelectionCanvas(true)
    grid:Receiver("zld_CM_Dragbase",function(p,panels,commit,command,x,y)
        if IsValid(p) and onDrop then onDrop(p,panels,commit,command,x,y) end
    end)
    grid.Paint=function() end
    return grid
end

function UI.LightingPortTile(parent,step,state,selected,onSelect,feedback)
    local button=UI.Create("DButton",parent)
    button:SetText("") button:SetSize(step,step)
    button:Droppable("zld_CM_Dragbase") button:SetSelectable(true)
    button.portid,button.portname,button.blockid=state.id,state.name,state.kind
    button.linkedmachines=state.linked or 0 button.HightlightProblem=1
    button:SetTooltip(tostring(state.name or "").." · "..tostring(state.kindName or "").." · "..button.linkedmachines.." appareil(s)")
    button.DoClick=function(p)
        if not IsValid(p) then return end
        if onSelect then onSelect(p.portid) end
        if feedback then feedback() else UI.Sound("select") end
    end
    button.Paint=function(p,w,h)
        local active=selected and selected()==p.portid
        UI.Surface(2,2,w-4,h-4,active and "raised" or p:IsHovered() and "hover" or "surface")
        if active or p:IsSelected() then
            UI.Surface(2,2,w-4,h-4,"cyan",30)
            UI.Surface(6,h-6,w-12,3,"cyan")
        end
        if p.HightlightProblem and p.HightlightProblem<1 then
            p.HightlightProblem=math.min(1,p.HightlightProblem+FrameTime())
            UI.Surface(2,2,w-4,h-4,"danger",math.abs(math.sin(CurTime()*10))*65)
        end
        local pad=math.max(3,w*.07)
        local footer=math.max(12,h*.23)
        UI.World.Lighting.Text(p.portname,pad,pad,w-pad*2,h-footer-pad*2,"text")
        UI.World.Lighting.Text(tostring(p.linkedmachines).." lié(s)",pad,h-footer,w-pad*2,footer-pad,
            p.linkedmachines>0 and "secondary" or "muted",true)
        return true
    end
    return button
end

function UI.LightingEditorShell(frame,scale,options)
    options=options or {}
    frame:SetTitle("") frame:SetDraggable(false) frame:SetSizable(false) frame:ShowCloseButton(false)
    frame.Paint=function(p,w,h) UI.Blur(p) UI.Surface(0,0,w,h,"background") end
    local header=UI.Canvas(frame)
    header:SetPos(0,0)
    header.Paint=function(_,w,h)
        UI.Surface(0,0,w,h,"surface")
        UI.World.Lighting.Text("Éclairage · Régie",S(16),S(10),header.PPTextWidth or w*.3,h-S(20),"text")
        UI.Divider(0,h-1,w)
    end
    local function valid() return not options.valid or options.valid() end
    local function playing() return options.playing and options.playing() or false end
    local function close()
        if frame.PPClosing or not IsValid(frame) then return end
        frame.PPClosing=true
        if options.close then options.close() else frame:Remove() end
    end
    local buttons={}
    local specs={
        {icon="audio",hint="Radio personnalisée",run=options.radio},
        {icon=function() return playing() and "stop" or "play" end,hint="Démarrer / arrêter le spectacle",run=options.toggle},
        {icon="library",hint="Bibliothèque de spectacles",run=options.library,editable=true},
        {icon="trash",hint="Vider le spectacle",run=options.clear,editable=true},
        {icon="close",hint="Fermer et transmettre",run=close,always=true},
    }
    for _,spec in ipairs(specs) do
        local button=UI.IconControl(header,spec.icon,spec.run,function()
            return not spec.always and (not valid() or (spec.editable and playing())) or false
        end,options.feedback)
        button:SetTooltip(spec.hint) buttons[#buttons+1]=button
    end
    local choice=UI.Choice(header,options.noRadio or "Aucune radio")
    for _,data in ipairs(options.radios or {}) do choice:AddChoice(data.label,data.id) end
    choice.OnSelect=function(_,_,_,id) if valid() and options.selectRadio then options.selectRadio(id) end end
    header.PerformLayout=function(p,w,h)
        local size=h*.75 local gap=h*.1
        local x=w-gap
        for i=#buttons,1,-1 do
            x=x-size buttons[i]:SetPos(x,(h-size)/2) buttons[i]:SetSize(size,size) x=x-gap
        end
        local radioW=math.min(w*.25,S(240))
        choice:SetPos(x-radioW,(h-size)/2) choice:SetSize(radioW,size)
        p.PPTextWidth=math.max(1,x-radioW-S(36))
    end
    frame.OnKeyCodePressed=function(_,key) if key==KEY_ESCAPE then UI.HandleEscape() end end
    frame.Close=close
    local function resize()
        local w,h=ScrW(),ScrH()
        frame:SetSize(w,h)
        frame:SetPos(0,0)
        local top=S(60) local gap=S(8)
        header:SetSize(w,top) frame.PPLightingHeaderHeight=top
        local bodyH=h-top-gap*2
        local bottom=math.max(S(180),bodyH*.29) local mainH=bodyH-bottom-gap
        local left=math.min(S(260),w*.23)

        local ports=math.min(w*.32,math.max(S(275),280*scale+S(24)))
        frame.PPLightingAreas={
            blocks={gap/w,(top+gap)/h,(left-gap)/w,mainH/h},
            properties={(left+gap)/w,(top+gap)/h,(w-left-gap*2)/w,mainH/h},
            timeline={gap/w,(top+mainH+gap*2)/h,(w-ports-gap*2)/w,bottom/h},
            ports={(w-ports)/w,(top+mainH+gap*2)/h,(ports-gap)/w,bottom/h},
        }
    end
    -- La bibliothèque mesure la fenêtre au début de l'animation d'ouverture.
    resize()
    UI.RegisterWindow(frame,close)
    frame:MakePopup()
    frame.PPLightingRelayout=resize
    local nativeThink=frame.Think
	local width, height, unit = ScrW(), ScrH(), S(100)
	frame.Think = function(p)
		if nativeThink then nativeThink(p) end
		if not IsValid(p) then return end
		if width ~= ScrW() or height ~= ScrH() or unit ~= S(100) then
			width, height, unit = ScrW(), ScrH(), S(100)
			resize()
		end
	end
    return {header=header,choice=choice,radio=buttons[1],toggle=buttons[2],library=buttons[3],clear=buttons[4],close=buttons[5]}
end

function UI.LightingPlaybackOverlay(parent,message)
    local panel=UI.Canvas(parent)
    local function layout()
        local y=parent.PPLightingHeaderHeight or parent:GetTall()*.075
        local w, h = parent:GetWide(), parent:GetTall() - y
        if panel:GetWide() == w and panel:GetTall() == h and panel:GetY() == y then return end
        panel:SetPos(0,y)
        panel:SetSize(w,h)
    end
    panel.Think=layout layout()
    panel:SetZPos(1000) panel:SetMouseInputEnabled(true)
    panel.Paint=function(_,w,h)
        UI.Surface(0,0,w,h,"background")
		local x, y = math.floor(w / 2), math.floor(h / 2)
		UI.Text(message, "title", x, y, "secondary", TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    return panel
end

local modes={[0]="Simultané",[1]="Décalé",[2]="Délai régulier",[3]="Délai rempli",[4]="Délai aléatoire"}

function UI.LightingProperties(parent,scale,state,options)
    options=options or {}
    local root=UI.Canvas(parent)
    UI.PlaceLightingArea(root,parent,"properties")
    root.Paint=function(_,w,h) UI.Surface(0,0,w,h,"surface") end
    local header=UI.Canvas(root) header:SetSize(root:GetWide(),50*scale)
    local title=UI.Canvas(header) title:SetPos(50*scale,0) title:SetSize(root:GetWide()-60*scale,50*scale)
    title.PPText=state and state.name or "Sélectionnez une séquence"
    function title:SetText(text) self.PPText=tostring(text or "") end
    title.Paint=function(p,w,h) UI.World.Lighting.Text(p.PPText,0,5*scale,w,h-10*scale,"text") end
    local rename=UI.IconControl(header,"edit",options.rename,function()
        return not state or (options.valid and not options.valid())
    end,options.feedback)
    rename:SetPos(7.5*scale,7.5*scale) rename:SetSize(35*scale,35*scale) rename:SetTooltip("Renommer la séquence")
    root.PPHeader,root.PPTitle,root.PPRename=header,title,rename
    root.PerformLayout=function(p,w,h)
        local gap=S(8) local top=S(48)
        header:SetSize(w,top)
        rename:SetPos(gap,(top-S(30))/2) rename:SetSize(S(30),S(30))
        title:SetPos(S(46),0) title:SetSize(math.max(1,w-S(54)),top)
        if IsValid(p.PPEmpty) then p.PPEmpty:SetPos(0,top) p.PPEmpty:SetSize(w,math.max(1,h-top)) end
        if IsValid(p.PPSettings) then
            p.PPSettings:SetPos(gap,top+gap) p.PPSettings:SetSize(math.max(1,w*.22-gap*2),math.max(1,h-top-gap*2))
        end
        if IsValid(p.PPPreview) then p.PPPreview:SetTall(math.max(S(100),w*.22-gap*2)) end
        p.PPLightingAreas={
            transitions={.23,(top+gap)/h,.46,(h-top-gap*2)/h},
            parameters={.70,(top+gap)/h,(w*.30-gap)/w,(h-top-gap*2)/h},
        }
    end
    root.Think=function(p)
        if UI.PlaceLightingArea(p,parent,"properties") then p:PerformLayout(p:GetWide(),p:GetTall()) end
    end
    root:PerformLayout(root:GetWide(),root:GetTall())
    if not state then
        local empty=UI.Canvas(root) empty:SetPos(0,50*scale) empty:SetSize(root:GetWide(),root:GetTall()-50*scale)
        UI.Empty(empty,"Choisissez une séquence dans la liste pour la modifier.")
        root.PPEmpty=empty root:PerformLayout(root:GetWide(),root:GetTall())
        return root
    end
    local settings=UI.Scroll(root) settings:SetPos(10*scale,55*scale) settings:SetSize(220*scale,315*scale)
    local function valid() return IsValid(root) and (not options.valid or options.valid()) end
    local restart=UI.CheckRow(settings,"Redémarrer le spectacle depuis le début après cette séquence",function(value)
        if valid() and options.restart then options.restart(value) end
    end)
    restart:SetChecked(state.restart==true)
    root.PPSettings,root.PPRestart=settings,restart
    root:PerformLayout(root:GetWide(),root:GetTall())
    if state.generic then return root end
    UI.Label(settings,"Lecture","caption")
    local choice=UI.Choice(settings,modes[state.mode or 0] or modes[0]) choice:Dock(TOP)
    for id=0,4 do choice:AddChoice(modes[id],id) end
    choice.OnSelect=function(_,_,_,id) if valid() and options.mode then options.mode(id) end end
    root.PPMode=choice
    if (state.mode or 0)>=2 then
        local delay=UI.Range(settings,"Délai · unités de 100 ms",0,10,state.delay or 0,{decimals=0})
        delay.OnValueChanged=function(_,value) if valid() and options.delay then options.delay(value) end end
        root.PPDelay=delay
    end
    local preview=UI.Canvas(settings) preview:Dock(TOP) preview:DockMargin(0,S(12),0,0) preview:SetTall(220*scale)
    preview.Paint=function(_,w,h) UI.Surface(0,0,w,h,"background") end
    root.PPPreview=preview
    root:PerformLayout(root:GetWide(),root:GetTall())
    return root
end
function UI.LightingSequenceRow(parent,state,selected,onSelect,feedback)
    local button=UI.Create("DButton",parent)
    button:SetText("") button:Dock(TOP) button:DockMargin(S(6),0,S(6),S(4))
    button.name,button.blockid,button.machinetype=state.name,state.kind,state.kindName
    button.duration,button.restart,button.mode=state.duration or 0,state.restart==true,state.mode or 0
    button.PPId=state.id
    button.DoClick=function(p)
        if not IsValid(p) then return end
        if onSelect then onSelect(state.id) end
        if feedback then feedback() else UI.Sound("select") end
    end
    local function layout(p,w)
        local key=tostring(p.name)..":"..tostring(p.machinetype)..":"..p.duration..":"..p.mode..":"..tostring(p.restart)..":"..w..":"..UI.Font("body")
        if key==p.PPSequenceKey then return end
        p.PPSequenceKey=key
        p.PPNameLines,p.PPNameHeight=UI.Wrap(p.name,"body",math.max(1,w-S(24)))
        local detail=tostring(p.machinetype or "").." · "..math.Round(p.duration*.1,1).." s"
        local mode=modes[p.mode] or modes[0]
        if p.restart then mode=mode.." · Reprise" end
        p.PPDetailLines,p.PPDetailHeight=UI.Wrap(detail.."\n"..mode,"micro",math.max(1,w-S(24)))
        p:SetTall(S(22)+#p.PPNameLines*p.PPNameHeight+#p.PPDetailLines*p.PPDetailHeight)
    end
    button.PerformLayout=layout
    button.Paint=function(p,w,h)
        layout(p,w)
        local active=selected and selected()==p.PPId
        if active or p:IsHovered() then UI.Surface(0,0,w,h,active and "raised" or "hover") end
        if active then UI.Surface(0,S(10),2,h-S(20),"text") end
        local y=S(10)
        for _,line in ipairs(p.PPNameLines) do UI.Text(line,"body",S(12),y) y=y+p.PPNameHeight end
        for _,line in ipairs(p.PPDetailLines) do UI.Text(line,"micro",S(12),y,"secondary") y=y+p.PPDetailHeight end
        UI.Divider(S(12),h-1,w-S(24))
        return true
    end
    return button
end

