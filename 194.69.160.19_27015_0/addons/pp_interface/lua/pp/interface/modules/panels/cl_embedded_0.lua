-- oink.industries
-- lua source: addons/pp_interface/lua/pp/interface/modules/panels/cl_embedded.lua
local UI=PP.UI
UI.Embedded=UI.Embedded or {}
local B=UI.Embedded
local function background(_,w,h) draw.RoundedBox(0,0,0,w,h,UI.Color("background",255)) end
B.Background=background
function B.HideCursor(panel)
    for _,child in ipairs(panel:GetChildren()) do B.HideCursor(child) end
    panel:SetCursor("blank")
end
function B.Label(parent,text,role,color)
    local p=UI.Label(parent,text,role or "worldSmall",color or "text")
    p:DockMargin(0,0,0,8)
    return p
end
function B.Scroll(parent)
    local p=UI.Scroll(parent) p:GetVBar():SetWide(5)
    return p
end
function B.Button(parent,label,icon,callback,provider)
    local p=UI.Button(parent,label,callback)
    p:SetTall(42)
    p.Paint=function(self,w,h)
        local state=provider and provider() or {}
        local text=state.label or self:GetText()
        local color=not self:IsEnabled() and "muted" or state.off and "muted" or "text"
        draw.RoundedBox(4,0,0,w,h,UI.Color(self:IsHovered() and "hover" or "raised"))
        if icon or state.icon then UI.DrawIcon(state.icon or icon,12,h/2-10,20,UI.Color(color)) end
        local x=(icon or state.icon) and 42 or 12
        local textY=8
        if self.PPCenterText then
            local lines,lineH=UI.Wrap(text,"worldSmall",math.max(20,w-x-12))
            textY=math.max(8,(h-#lines*lineH)/2)
        end
        UI.World.Text(text,"worldSmall",x,textY,math.max(20,w-x-12),color)
        return true
    end
    p.PerformLayout=function(self,w)
        local state=provider and provider() or {}
        local lines=UI.Wrap(state.label or self:GetText(),"worldSmall",math.max(20,w-((icon or state.icon) and 54 or 24)))
        self:SetTall(math.max(42,#lines*(draw.GetFontHeight(UI.Font("worldSmall"))+3)+16))
    end
    return p
end
function B.CloseScreen(panel)
    if not IsValid(panel) or panel.PPClosing then return end
    panel.PPClosing=true panel:SetMouseInputEnabled(false)
    panel:AlphaTo(0,.15,0,function() if IsValid(panel) then panel:Remove() end end)
end
function B.InitializeScreen(panel,noSignal)
    panel.PPEmbeddedScreen=true
    panel:SetSize(640,256)
    local parent=panel:GetParent()
    local child=IsValid(parent) and parent.PPEmbeddedScreen
    panel:SetPaintedManually(not child)
    if child then panel:SetPos(0,0) panel:SetZPos(50) end
    panel:DockPadding(16,16,16,28)
    panel.PaintOver=function(_,w,h)
        if noSignal and noSignal() then
            UI.DrawIcon("alert",w-146,h-23,16,UI.Color("danger"))
            UI.Text("Signal absent","worldSmall",w-122,h-25,"danger")
        end
    end
    panel.main=UI.Canvas(panel) panel.main:Dock(FILL)
    local back=B.Button(panel,"","back",function() B.CloseScreen(panel) end)
    back:SetPos(12,12) back:SetSize(40,40) back:SetVisible(false)
    panel.back=back
    B.HideCursor(panel)
end
function B.ToggleBack(panel,visible)
    panel.back:SetVisible(visible)
    panel.main:DockMargin(visible and 50 or 0,0,0,0)
end
function B.Track(owner,child)
    owner.PPEmbeddedChildren=owner.PPEmbeddedChildren or {}
    for i=#owner.PPEmbeddedChildren,1,-1 do
        if not IsValid(owner.PPEmbeddedChildren[i]) then table.remove(owner.PPEmbeddedChildren,i) end
    end
    for _,existing in ipairs(owner.PPEmbeddedChildren) do if existing==child then return end end
    owner.PPEmbeddedChildren[#owner.PPEmbeddedChildren+1]=child
    if owner.PPEmbeddedTracked then return end
    owner.PPEmbeddedTracked=true
    local removed=owner.OnRemove
    owner.OnRemove=function(p)
        for _,dialog in ipairs(p.PPEmbeddedChildren or {}) do if IsValid(dialog) then dialog:Remove() end end
        if removed then removed(p) end
    end
end
function B.EditValue(owner,value,limit,options,onAccept)
    if not IsValid(owner) then return end
    options=options or {}
    if IsValid(owner.PPTextInput) then return owner.PPTextInput.PPEntry end
    local controls=UI.Modern or UI
    local f=controls.TextPrompt(options.title or "Modifier la valeur",value,{
        width=520,height=270,multiline=false,trim=false,
        description=limit and ("Limite : "..limit.." octets.") or "",
        validate=function(text)
            if limit and #text>limit then return false,"La valeur dépasse la taille autorisée." end
            return true
        end
    },function(text)
        if IsValid(owner) and onAccept then onAccept(text) end
    end)
    owner.PPTextInput=f B.Track(owner,f)
    local root=owner
    while IsValid(root:GetParent()) do root=root:GetParent() if root.PPEmbeddedScreen then root.PPTextInput=f end end
    if options.secret then f.PPEntry:SetPasswordChar("*") end
    f.PPEntry:RequestFocus()
    f.PPEntry.OnEnter=function() f.PPButtons[2]:DoClick() end
    return f.PPEntry
end
function B.HasInput(panel) return IsValid(panel) and IsValid(panel.PPTextInput) end
function B.Field(parent,label,value,secret)
    local p=B.Button(parent,"","edit",function(button)
        B.EditValue(button,button.PPValue,16,{title=label,secret=secret},function(text)
            button:SetValue(text)
        end)
    end)
    p.PPValue=value or ""
    function p:GetValue() return self.PPValue end
    function p:SetValue(text)
        self.PPValue=tostring(text or "")
        self:SetText(label.." · "..(secret and self.PPValue~="" and string.rep("•",utf8.len(self.PPValue) or #self.PPValue) or self.PPValue))
        self:InvalidateLayout()
    end

    p:SetValue(p.PPValue)
    return p
end
function B.Credentials(parent,labels,onList,onSubmit)
    local scroll=B.Scroll(parent) scroll:Dock(FILL)
    B.Label(scroll,labels.title,"worldCaption")
    local id=B.Field(scroll,labels.name,"",false) id:Dock(TOP) id:DockMargin(0,0,0,8)
    local password=B.Field(scroll,labels.password,"",true) password:Dock(TOP) password:DockMargin(0,0,0,8)
    local actions=UI.Canvas(scroll) actions:Dock(TOP) actions:SetTall(42)
    local list=B.Button(actions,labels.list,"radio",function() onList(id) end)
    local submit=B.Button(actions,labels.submit,"check",function() onSubmit(id:GetValue(),password:GetValue()) end)
    actions.PerformLayout=function(_,w)
        local half=(w-8)/2
        list:SetPos(0,0) list:SetWide(half) list:InvalidateLayout()
        submit:SetPos(half+8,0) submit:SetWide(half) submit:InvalidateLayout()
        actions:SetTall(math.max(list:GetTall(),submit:GetTall()))
    end
    return {id=id,password=password,list=list,submit=submit}
end
function B.Choices(parent,groups,onSelect)
    local scroll=B.Scroll(parent) scroll:Dock(FILL)
    local buttons={}
    for _,group in ipairs(groups) do
        if #group.items>0 then
            B.Label(scroll,group.label,"worldCaption","secondary")
            for _,item in ipairs(group.items) do
                local row=B.Button(scroll,item.label,item.locked and "lock" or "radio",function() onSelect(item.id) end)
                row:Dock(TOP) row:DockMargin(0,0,0,6)
                buttons[#buttons+1]=row
            end
        end
    end
    if #buttons==0 then B.Label(scroll,"Aucune fréquence disponible","worldSmall","secondary") end
    return scroll,buttons
end
function B.Alert(panel,title,acknowledge)
    panel:SetSize(panel:GetParent():GetSize()) panel:SetPos(0,0) panel:SetZPos(100)
    panel:DockPadding(24,18,24,18) panel.Paint=background
    local button=B.Button(panel,acknowledge,"check",function() B.CloseScreen(panel) end)
    button:Dock(BOTTOM) button:DockMargin(0,8,0,0)
    local scroll=B.Scroll(panel) scroll:Dock(FILL)
    B.Label(scroll,title,"worldCaption","amber")
    panel.subtxt=B.Label(scroll,"","worldSmall","text")
    panel.PPAcknowledge=button
    B.HideCursor(panel)
end
function B.RadioHome(parent,provider,actions)
    local main=UI.Canvas(parent) main:Dock(FILL)
    local buttons={}
    local states={
        {label="Micro actif",off="Micro coupé",icon="mic",offIcon="mic_off",key="muted",run=actions.micro},
        {label="Écoute active",off="Écoute coupée",icon="radio_speaker_on",offIcon="radio_speaker_off",key="deaf",run=actions.audio}
    }
    for _,item in ipairs(states) do
        local b=B.Button(main,item.label,item.icon,item.run,function()
            local d=provider() or {} local off=item.key and d[item.key]
            return {label=off and item.off or item.label,icon=off and item.offIcon or item.icon,off=off}
        end)
        b.PPCenterText=true b.PerformLayout=function() end
        b.Paint=function(p,w,h)
            local state=provider() or {}
            local off=state[item.key]==true
            local tint=not p:IsEnabled() and "muted" or off and "danger" or "cyan"
            draw.RoundedBox(8,0,0,w,h,UI.Color(p:IsHovered() and "hover" or "raised"))
            draw.RoundedBox(8,3,3,w-6,h-6,UI.Color(tint,p:IsHovered() and 28 or 12))
            local size=math.min(w,h)*.42
            UI.DrawIcon(off and item.offIcon or item.icon,(w-size)/2,h*.38-size/2,size,UI.Color(tint))
            UI.Text(off and item.off or item.label,"worldSmall",w/2,h*.72,tint,TEXT_ALIGN_CENTER,TEXT_ALIGN_CENTER)
            UI.Text(off and "DÉSACTIVÉ" or "ACTIVÉ","worldSmall",w/2,h*.87,tint,TEXT_ALIGN_CENTER,TEXT_ALIGN_CENTER)
            return true
        end
        buttons[#buttons+1]=b
    end
    main.PerformLayout=function(_,w,h)
        local size=math.max(1,math.min(h,(w-20)/2))
        local left=(w-(size*2+20))/2
        for index,button in ipairs(buttons) do
            button:SetPos(left+(index-1)*(size+20),(h-size)/2) button:SetSize(size,size)
        end
    end

    return nil,buttons
end
function B.MemberRow(parent,provider,onMute)
    local row=UI.Canvas(parent) row:Dock(TOP) row:DockMargin(0,0,0,8)
    local name=B.Label(row,"","worldSmall")
    local mute=B.Button(row,"","radio_speaker_on",onMute,function()
        local d=provider() or {} return {icon=d.muted and "radio_speaker_off" or "radio_speaker_on",off=d.muted}
    end)
    local meter=B.Label(row,"","worldSmall","secondary")
    name:SetMouseInputEnabled(false) meter:SetMouseInputEnabled(false)
    name:SetAutoStretchVertical(false) meter:SetAutoStretchVertical(false)
    name:Dock(NODOCK) meter:Dock(NODOCK)
    row.PerformLayout=function(_,w)
        local lines=UI.Wrap(name:GetText(),"worldSmall",math.max(20,w))
        local height=#lines*(draw.GetFontHeight(UI.Font("worldSmall"))+3)
        name:SetPos(0,0) name:SetSize(w,height)
        mute:SetPos(0,height+4) mute:SetSize(40,34)
        meter:SetPos(50,height+10) meter:SetSize(math.max(20,w-50),24)
        row:SetTall(height+48)
    end
    row.Think=function()
        local d=provider()
        if not d then row:Remove() return end
        if name:GetText()~=d.name then name:SetText(d.name) row:InvalidateLayout() end
        name:SetTextColor(UI.Color(d.speaking and "cyan" or "text"))
        meter:SetText(d.distance or "N/D")
    end
    row.plyMeter,row.PPMute=meter,mute
    row:Think()
    return row
end
function B.Cursor(x,y)
    local points={{x=x,y=y},{x=x+4,y=y+18},{x=x+8,y=y+12},{x=x+15,y=y+10}}
    draw.NoTexture() surface.SetDrawColor(UI.Color("text")) surface.DrawPoly(points)
end
function B.Target(name,w,h)
    local rt=GetRenderTargetEx(name.."_depth_v2",w,h,RT_SIZE_NO_CHANGE,MATERIAL_RT_DEPTH_NONE,bit.bor(2,256),0,IMAGE_FORMAT_RGBA8888)
    local mat=CreateMaterial("pp_ui_"..name,"UnlitGeneric",{["$basetexture"]=rt:GetName(),["$translucent"]=1,["$vertexalpha"]=1})
    mat:SetTexture("$basetexture",rt)
    return rt,mat
end
function B.PaintTarget(panel,rt,overlay)
    render.PushRenderTarget(rt)
    render.OverrideAlphaWriteEnable(true,true) render.SetWriteDepthToDestAlpha(false)
    render.Clear(0,0,0,0,false,false)
    cam.Start2D()
    local x,y=panel:GetPos() local matrix=Matrix() matrix:Translate(Vector(-x,-y,0))
    cam.PushModelMatrix(matrix)
    local ok,err=xpcall(function() panel:MoveToFront() panel:PaintManual() if overlay then overlay() end end,debug.traceback)
    cam.PopModelMatrix() cam.End2D()
    render.SetWriteDepthToDestAlpha(true) render.OverrideAlphaWriteEnable(false) render.PopRenderTarget()
    if not ok then ErrorNoHalt("[PP.UI Embedded] "..tostring(err).."\n") end
    return ok
end
function B.ProjectTarget(mat,pos,ang,w,h,scale,tone)
    local previous=render.GetToneMappingScaleLinear()
    render.SetToneMappingScaleLinear(tone or Vector(.67,.67,.67))
    cam.Start3D2D(pos,ang,scale)
    local ok,err=xpcall(function()
        surface.SetMaterial(mat) surface.SetDrawColor(255,255,255,255)
        surface.DrawTexturedRect(-2,0,w,h)
    end,debug.traceback)
    cam.End3D2D() render.SetToneMappingScaleLinear(previous)
    if not ok then ErrorNoHalt("[PP.UI Embedded] "..tostring(err).."\n") end
    return ok
end

