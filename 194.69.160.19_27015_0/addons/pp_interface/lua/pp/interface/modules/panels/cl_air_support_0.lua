-- oink.industries
-- lua source: addons/pp_interface/lua/pp/interface/modules/panels/cl_air_support.lua
local UI=PP.UI
local S=UI.Scale
local H=UI.HUD
local airHelp={
    "Clic gauche : tirer · Clic droit / déplacement : orienter · Molette : zoom · R : vision thermique",
    "1 à 4 : armement · Touche chat : discuter · Échap : terminer la liaison"
}
local layoutCache
function UI.AirConsoleLayout(w,h,weapons)
    local keys={w,h,UI.Font("caption"),UI.Font("micro"),S(1)}
    for _,weapon in ipairs(weapons or {}) do keys[#keys+1]=weapon.name or weapon.Name or "Armement" end
    local key=table.concat(keys,"|")
    if layoutCache and layoutCache.key==key then return layoutCache end
    local pad,gap=S(24),S(8)
    local count=math.max(1,#(weapons or {}))
    local slot=(w-pad*2-gap*(count-1))/count
    local weaponHeight=S(78)
    for _,weapon in ipairs(weapons or {}) do
        local lines,lh=UI.Wrap(weapon.name or weapon.Name or "Armement","caption",math.max(S(30),slot-S(48)))
        weaponHeight=math.max(weaponHeight,#lines*lh+S(46))
    end
    local help,height={},0
    for _,text in ipairs(airHelp) do
        local lines,lh=UI.Wrap(text,"micro",w-pad*2)
        help[#help+1]={lines=lines,lh=lh,y=height}
        height=height+#lines*lh
    end
    local footerHeight=weaponHeight+height+S(30)
    local top=S(76)
    local footerY=h-footerHeight
    layoutCache={key=key,w=w,h=h,pad=pad,gap=gap,slot=slot,weaponHeight=weaponHeight,weaponY=footerY+height+S(20),
        footerY=footerY,footerHeight=footerHeight,help=help,
        view={x=0,y=top,w=w,h=math.max(1,footerY-top)}}
    return layoutCache
end
function UI.AirAimAllowed(x,y,w,h,weapons)
    local view=UI.AirConsoleLayout(w,h,weapons).view
    return x>=view.x and x<=view.x+view.w and y>view.y and y<view.y+view.h
end

local function tacticalAction(parent,label,accent,callback)
    local button=UI.Button(parent,label,nil,accent=="danger" and "danger" or nil)
    button:SetKeyboardInputEnabled(false)
    button.DoClick=function()
        if callback then callback() end
    end
    button.Paint=function(p,w,h)
        local focused=p:IsHovered()
        H.Panel(0,0,w,h,accent,focused and 1 or .88,focused and "raised" or "background")
        H.Text(label,"caption",w*.5,h*.5,"text",TEXT_ALIGN_CENTER,TEXT_ALIGN_CENTER)
        return true
    end
    return button
end

function UI.AirConsole(weapons,provider,actions)
    local f=UI.Create("DFrame")
    f:SetSize(ScrW(),ScrH()) f:SetPos(0,0) f:SetTitle("") f:ShowCloseButton(false) f:SetDraggable(false) f:MakePopup()
    f:SetKeyboardInputEnabled(true)
    local requestExit=actions.escape or actions.stop
    f.PPEscapeNavigate=function()
        if not requestExit then return end
        requestExit()
        return true
    end
    local weaponButtons={}
    for i,weapon in ipairs(weapons) do
        local b=UI.Button(f,"",nil)
        b:SetKeyboardInputEnabled(false)
        b.DoClick=function() if actions.select then actions.select(i) end end
        b.Paint=function(p,w,h)
            local data=provider() or {}
            local heat=math.Clamp(tonumber((data.heat or {})[i]) or 0,0,100)
            local locked=(data.locked or {})[i]
            local selected=data.weapon==i
            local focused=p:IsHovered()
            local tint=locked and "danger" or selected and "cyan" or "secondary"
            H.Panel(0,0,w,h,(selected or locked) and tint or nil,focused and 1 or .9,
                (selected or focused) and "raised" or "surface")
            H.Text(tostring(i),"mono",S(12),S(10),tint)
            local row=p.PPAirWeaponLabel
            local font=UI.Font("caption")
            if not row or row.w~=w or row.font~=font then
                local lines,lh=UI.Wrap(weapon.name or weapon.Name or "Armement","caption",math.max(S(30),w-S(48)))
                row={w=w,font=font,lines=lines,lh=lh}
                p.PPAirWeaponLabel=row
            end
            for index,line in ipairs(row.lines) do
                H.Text(line,"caption",S(36),S(10)+(index-1)*row.lh,locked and "danger" or "text")
            end
            local heatTint=locked and "danger" or heat>75 and "amber" or tint
            H.Bar(S(12),h-S(25),w-S(24),S(2),heat/100,heatTint)
            H.Text(locked and "Refroidissement" or "Chauffe "..math.Round(heat).." %","micro",
                S(12),h-S(19),heatTint)
            return true
        end
        weaponButtons[i]=b
    end
    local stop=tacticalAction(f,"Terminer","danger",actions.stop)
    local chat=tacticalAction(f,"Chat","cyan",actions.chat)
    f.PerformLayout=function(p,w,h)
        local r=UI.AirConsoleLayout(w,h,weapons) p.PPAirLayout=r
        for i,b in ipairs(weaponButtons) do b:SetPos(r.pad+(i-1)*(r.slot+r.gap),r.weaponY) b:SetSize(r.slot,r.weaponHeight) end
        stop:SetPos(w-r.pad-S(134),S(18)) stop:SetSize(S(134),S(38))
        chat:SetPos(w-r.pad-S(220),S(18)) chat:SetSize(S(78),S(38))
    end
    f.Paint=function(p,w,h)
        local data=provider() local r=UI.AirConsoleLayout(w,h,weapons)
        surface.SetDrawColor(UI.Color("black")) surface.DrawRect(0,0,w,h)
        if not data then return end
        if data.material and data.rendered then
            surface.SetMaterial(data.material) surface.SetDrawColor(UI.Color("white"))
            surface.DrawTexturedRect(0,0,w,h)
        end
        if data.phase=="active" and actions.sensors then actions.sensors(data,w,h,r.view) end
        H.Fill(0,0,w,r.view.y,"background",249)
        H.Fill(0,r.footerY,w,r.footerHeight,"background",246)
        H.Fill(0,r.view.y-1,w,1,"secondary",90)
        H.Fill(0,r.footerY,w,1,"secondary",90)
        H.Text("AC-130","medium",r.pad,S(14),"text")
        local status=data.stopRequested and "Fermeture de liaison…" or ("Liaison "..string.ToMinutesSeconds(math.max(0,data.remaining or 0)))
        H.Text(status.." · Opérateur exposé au sol","caption",r.pad,S(43),data.stopRequested and "amber" or "secondary")
        if not data.stopRequested then
            for _,block in ipairs(r.help) do
                for i,line in ipairs(block.lines) do
                    H.Text(line,"micro",r.pad,r.footerY+S(9)+block.y+(i-1)*block.lh,"secondary")
                end
            end
        end
        if data.phase=="active" and not data.stopRequested then
            local x,y=gui.MousePos()
            if UI.AirAimAllowed(x,y,w,h,weapons) then
                UI.DrawIcon("target",x-S(19),y-S(19),S(38),UI.Color((data.locked or {})[data.weapon] and "danger" or "text",235))
            end
            local modeRight,modeY=w-r.pad,r.view.y+S(9)
            H.Panel(modeRight-S(132),modeY,S(132),S(24),data.thermal and "amber" or nil,.84,"background")
            H.Text(data.thermal and "R · Thermique" or "R · Optique","mono",modeRight-S(7),modeY+S(12),
                data.thermal and "amber" or "text",TEXT_ALIGN_RIGHT,TEXT_ALIGN_CENTER)
        end
        if actions.sequence then actions.sequence(data,w,h,r.view) end
    end
    f.PPWeaponButtons,f.PPStop,f.PPChat=weaponButtons,stop,chat
    f:InvalidateLayout(true)
    return f
end
function UI.AirSequence(phase,progress,reason,bootSeconds,stages,w,h)
    if phase=="active" then return end
    local t=math.Clamp(tonumber(progress) or 0,0,1)
    if phase=="arrival" or phase=="exit" then
        local label=phase=="arrival" and "Connexion à la plateforme" or "Retour opérateur"
        local width=math.min(S(560),w-S(64))
        local contentWidth=width-S(40)
        local title,lh=UI.Wrap(label,"medium",contentWidth)
        local detail=phase=="exit" and (reason or "Déconnexion des armements") or "Transfert de la liaison optique"
        local sub,sh=UI.Wrap(detail,"caption",contentWidth)
        local height=#title*lh+#sub*sh+S(54)
        local x,y=(w-width)/2,(h-height)/2
        local accent=phase=="exit" and "amber" or "cyan"
        H.Panel(x,y,width,height,accent,.96,"surface")
        local textY=y+S(15)
        for _,line in ipairs(title) do
            H.Text(line,"medium",w/2,textY,"text",TEXT_ALIGN_CENTER)
            textY=textY+lh
        end
        textY=textY+S(6)
        for _,line in ipairs(sub) do
            H.Text(line,"caption",w/2,textY,"secondary",TEXT_ALIGN_CENTER)
            textY=textY+sh
        end
        H.Bar(x+S(20),y+height-S(17),contentWidth,S(2),t,accent)
        return {x=(w-width)/2,y=h*.5,w=width}
    end
    local width=math.min(S(660),w-S(64))
    local current=math.min(#stages,math.floor(t*#stages)+1)
    local rows,height={},S(65)
    for i,label in ipairs(stages) do
        local lines,lh=UI.Wrap(label,"caption",width-S(78))
        rows[i]={lines=lines,lh=lh,y=height}
        height=height+math.max(S(27),#lines*lh+S(8))
    end
    height=height+S(54)
    local x,y=(w-width)/2,(h-height)/2
    H.Panel(x,y,width,height,"cyan",1,"surface")
    H.Text("Initialisation des systèmes","medium",x+S(22),y+S(20),"text")
    for i,row in ipairs(rows) do
        local tint=i<current and "success" or i==current and "cyan" or "muted"
        if i==current then H.Fill(x+S(12),y+row.y-S(3),width-S(24),math.max(S(24),#row.lines*row.lh+S(6)),tint,25) end
        UI.DrawIcon(i<current and "check" or i==current and "refresh" or "minus",x+S(22),y+row.y,S(16),UI.Color(tint))
        for j,line in ipairs(row.lines) do H.Text(line,"caption",x+S(54),y+row.y+(j-1)*row.lh,tint) end
    end
    H.Bar(x+S(22),y+height-S(41),width-S(44),S(2),t,"cyan")
    H.Text("Armements verrouillés · "..math.ceil((1-t)*bootSeconds).." s","micro",x+S(22),y+height-S(28),"amber")
    return {x=x,y=y,w=width,h=height,current=current}
end
function UI.AirCameraTarget(name,w,h)
    local rt=GetRenderTargetEx(name.."_depth_v2",w,h,RT_SIZE_NO_CHANGE,
        MATERIAL_RT_DEPTH_SEPARATE,bit.bor(2,256),0,IMAGE_FORMAT_RGBA8888)
    local mat=CreateMaterial(name.."_material","UnlitGeneric",{["$ignorez"]=1,["$vertexcolor"]=1})
    mat:SetTexture("$basetexture",rt)
    return rt,mat
end
function UI.RenderAirCamera(rt,view,w,h)
    if UI.RenderingAirCamera then return false,"camera_recursive" end
    local blend=render.GetBlend() local r,g,b=render.GetColorModulation()
    UI.RenderingAirCamera=true
    render.PushRenderTarget(rt) render.Clear(0,0,0,255,true,true)
    local in2D=false
    local ok,err=xpcall(function()
        local camera={origin=view.origin,angles=view.angles,fov=view.fov,x=0,y=0,w=w,h=h,
            aspect=view.width/view.height,aspectratio=view.width/view.height,drawhud=false,drawviewmodel=false,
            drawviewer=false,drawmonitors=false,dopostprocess=false,viewid=VIEW_MONITOR,znear=4,zfar=32768}
        if PPClientPerformance and PPClientPerformance.Fog then camera=PPClientPerformance.Fog.ApplyView(camera) end
        local culling=PPPerformanceCulling
        if culling and culling.RenderEvaluationEnabled and culling.RenderEvaluationEnabled() then
            local rendered,failure=culling.WithRenderView(camera,"pp.air.camera","air_camera",{},function() render.RenderView(camera) end)
            if not rendered then error(failure,0) end
        else render.RenderView(camera) end
        if view.thermal then
            cam.Start2D() in2D=true
            DrawColorModify({["$pp_colour_addr"]=0,["$pp_colour_addg"]=0,["$pp_colour_addb"]=0,
                ["$pp_colour_brightness"]=-.12,["$pp_colour_contrast"]=1.6,["$pp_colour_colour"]=0,
                ["$pp_colour_mulr"]=0,["$pp_colour_mulg"]=0,["$pp_colour_mulb"]=0})
        end
    end,debug.traceback)
    if in2D then cam.End2D() end
    render.SetStencilEnable(false) render.SuppressEngineLighting(false)
    render.MaterialOverride() render.BrushMaterialOverride() cam.IgnoreZ(false)
    render.SetBlend(blend) render.SetColorModulation(r,g,b)
    render.PopRenderTarget()
    UI.RenderingAirCamera=false
    return ok,err
end
local hot=Material("models/debug/debugwhite")
function UI.AirThermalModels(drawModels)
    local r,g,b=render.GetColorModulation() local blend=render.GetBlend()
    render.MaterialOverride(hot) render.SuppressEngineLighting(true)
    render.SetColorModulation(1,1,1) render.SetBlend(1)
    local ok,err=xpcall(drawModels,debug.traceback)
    render.MaterialOverride(nil) render.SuppressEngineLighting(false)
    render.SetColorModulation(r,g,b) render.SetBlend(blend)
    return ok,err
end
function UI.AirRoutePreview(preview,samples,points)
    render.DrawWireframeSphere(preview,24,10,6,UI.Color("success",190),true)
    if samples then for i=2,#samples do render.DrawLine(samples[i-1].pos,samples[i].pos,UI.Color("secondary",160),true) end end
    for _,pos in ipairs(points or {}) do render.DrawWireframeSphere(pos,45,10,6,UI.Color("amber",190),true) end
end
function UI.AirRouteSettings(distance,onChange)
    local base=UI.Tools.StylePanel(UI.FormSection(nil,"Trajet AC-130","Placez de 3 à 16 points au-dessus du terrain. Le circuit se referme automatiquement ; évitez murs et plafonds."))
    UI.Label(base,"Le point de prévisualisation est placé devant vos yeux, même dans le vide. Aucun prop à viser.","caption")
    local range=UI.Range(base,"Distance devant vous",32,512,distance,{decimals=0})
    range.OnValueChanged=function(_,value) onChange(value) end
    UI.Label(base,"Sans circuit valide, l'appui est indisponible. Sauvegarde par map ; modification bloquée pendant la mission.","caption","muted")
    base.PPDistance=range
    return base
end

