-- oink.industries
-- lua source: addons/pp_interface/lua/pp/interface/modules/panels/cl_lighting_tools.lua
local UI=PP.UI
local T=UI.Tools
local H=UI.HUD
local S=UI.Scale

function T.LightPortsLayout(name,items,selected)
    local cw,gap=S(300),S(8)
    local limit=math.max(S(100),ScrH()*.62)
    local rows={} local column,y,height=0,S(48),S(48)
    for i,item in ipairs(items) do
        local lines,lh=UI.Wrap(item.label or "","body",cw-S(78))
        local details,dh=UI.Wrap(item.detail or "","micro",cw-S(78))
        local h=math.max(S(42),#lines*lh+#details*dh+S(18))
        if y>S(48) and y+h>limit then column=column+1 y=S(48) end
        rows[#rows+1]={item=item,index=i,selected=selected==i,x=column*(cw+gap),y=y,w=cw,h=h,lines=lines,lh=lh,details=details,dh=dh}
        y=y+h+S(4) height=math.max(height,y)
    end
    local width=(column+1)*cw+column*gap
    local scale=math.min(1,(ScrW()-S(48))/width,(ScrH()-S(80))/height)
    return {rows=rows,w=width,h=height,scale=scale,title=name,x=(ScrW()-width*scale)/2,y=(ScrH()-height*scale)/2}
end

function T.LightPorts(name,items,selected)
    local layout=T.LightPortsLayout(name,items,selected)
    local x,y=H.InertialPoint(layout.x,layout.y)
    local matrix=Matrix() matrix:Translate(Vector(x,y,0)) matrix:Scale(Vector(layout.scale,layout.scale,1))
    cam.PushModelMatrix(matrix)
    local ok,err=xpcall(function()
        H.Text(name,"medium",S(12),S(6),"text")
        for _,row in ipairs(layout.rows) do
            if row.selected then H.Fill(row.x,row.y+S(8),S(2),row.h-S(16),"cyan",225) end
            local tint=row.selected and "text" or "secondary"
            UI.DrawIcon(row.item.audio and "audio" or "network",row.x+S(10),row.y+S(12),S(18),UI.Color(tint))
            local textY=row.y+S(8)
            for _,line in ipairs(row.lines) do H.Text(line,"body",row.x+S(38),textY,tint) textY=textY+row.lh end
            for _,line in ipairs(row.details) do H.Text(line,"micro",row.x+S(38),textY,"secondary") textY=textY+row.dh end
            if row.item.count~=nil then H.Text(tostring(row.item.count),"caption",row.x+row.w-S(12),row.y+S(10),"secondary",TEXT_ALIGN_RIGHT) end
        end
    end,debug.traceback)
    cam.PopModelMatrix()
    if not ok then error(err,0) end
    return layout
end

function T.LightSelection(entities)
    halo.Add(entities,UI.Color("text"),.1,.1,100)
end

function T.LightLinks(lines,points)
    cam.Start3D()
    local ok,err=xpcall(function()
        for _,line in ipairs(lines or {}) do render.DrawLine(line[1],line[2],line[3] or UI.Color("text"),false) end
        for _,point in ipairs(points or {}) do
            render.SetColorMaterial() render.DrawSphere(point[1],5,10,10,point[2] or UI.Color("text"))
        end
    end,debug.traceback)
    cam.End3D()
    if not ok then error(err,0) end
end

function T.PlacementGrid(pos,angles,size,steps)
    cam.Start3D2D(pos,angles,.1)
    local ok,err=xpcall(function()
        surface.SetDrawColor(UI.Color("text",12)) surface.DrawRect(-size/2,-size/2,size,size)
        surface.SetDrawColor(UI.Color("text",135))
        for i=0,steps do
            local p=size/steps*i-size/2
            surface.DrawRect(p-1,-size/2,2,size)
            surface.DrawRect(-size/2,p-1,size,2)
        end
    end,debug.traceback)
    cam.End3D2D()
    if not ok then error(err,0) end
end

function T.PlacementOrientation(pos,angles,mins,maxs,displayPos)
    render.DrawWireframeBox(pos,angles,mins,maxs,UI.Color("text",190),true)
    if not displayPos then return end
    local size=(maxs-mins).y*10
    cam.Start3D2D(displayPos,angles,.1)
    local ok,err=xpcall(function() UI.DrawIcon("direction_up",-size/2,-size/2,size,UI.Color("text",190)) end,debug.traceback)
    cam.End3D2D()
    if not ok then error(err,0) end
end

local wireframe=Material("models/wireframe")
function T.PlacementGhost(drawModel,color)
    color=color or UI.Color("secondary")
    render.MaterialOverride(wireframe) render.SetColorModulation(color.r/255,color.g/255,color.b/255)
    local ok,err=xpcall(drawModel,debug.traceback)
    render.MaterialOverride() render.SetColorModulation(1,1,1)
    if not ok then error(err,0) end
end

function T.PlacementAxes(attachments)
    for _,attachment in ipairs(attachments) do
        render.SetColorMaterial()
        render.DrawLine(attachment.Pos,attachment.Pos+attachment.Ang:Up()*5,UI.Color("text",190),false)
    end
end

function T.ConstructorScreenLayout(data)
    local title=UI.Wrap(data.title or "Constructeur","worldTitle",464)
    local lineH=draw.GetFontHeight(UI.Font("worldBody"))+5
    local titleH=draw.GetFontHeight(UI.Font("worldTitle"))+5
    local y=24+#title*titleH+20
    local rows={}
    for _,item in ipairs(data.controls or {}) do
        local left=UI.Wrap(item.label,"worldBody",288)
        local right=UI.Wrap(item.key,"worldBody",136)
        local h=math.max(64,math.max(#left,#right)*lineH+16)
        rows[#rows+1]={left=left,right=right,y=y,h=h}
        y=y+h
    end
    local detailY=y+16
    local types=data.machineName and UI.Wrap(data.machineName,"worldBody",464) or {}
    local h=math.max(512,detailY+(data.mode==0 and 0 or 230)+#types*lineH+16)
    return {title=title,titleH=titleH,lineH=lineH,rows=rows,detailY=detailY,types=types,h=h,scale=512/h}
end

function T.ConstructorScreen(data,layout)
    layout=layout or T.ConstructorScreenLayout(data)
    for i,line in ipairs(layout.title) do UI.Text(line,"worldTitle",256,30+(i-1)*layout.titleH,"text",TEXT_ALIGN_CENTER) end
    for _,row in ipairs(layout.rows) do
        UI.Divider(24,row.y-8,464,30)
        for i,line in ipairs(row.left) do UI.Text(line,"worldBody",24,row.y+(i-1)*layout.lineH,"secondary") end
        for i,line in ipairs(row.right) do UI.Text(line,"worldBody",488,row.y+(i-1)*layout.lineH,"text",TEXT_ALIGN_RIGHT) end
    end
    local cy=layout.detailY+75
    if data.mode==1 then
        UI.DrawIcon("network",230,cy-62,52)
        UI.Text(tostring(data.selected or 0),"worldTitle",256,cy+4,"text",TEXT_ALIGN_CENTER)
        UI.Text("Appareils sélectionnés","worldBody",256,cy+56,"secondary",TEXT_ALIGN_CENTER)
        for i,line in ipairs(layout.types) do UI.Text(line,"worldBody",256,cy+85+(i-1)*layout.lineH,"secondary",TEXT_ALIGN_CENTER) end
    elseif data.mode==2 then
        if data.health and data.maximum and data.maximum>0 then
            local f=math.Clamp(data.health/data.maximum,0,1)
            local tint=f>.6 and "text" or f>.3 and "amber" or "danger"
            UI.Ring(256,cy,65,4,1,UI.Color("line",50))
            UI.Ring(256,cy,65,4,f,UI.Color(tint))
            UI.DrawIcon("repair",243,cy-39,26,UI.Color(tint))
            UI.Text(math.floor(f*100+.5).."%","worldBody",256,cy+2,"text",TEXT_ALIGN_CENTER)
            UI.Text(math.floor(data.health).." / "..math.floor(data.maximum),"worldBody",256,cy+86,"secondary",TEXT_ALIGN_CENTER)
        else
            UI.DrawIcon("target",238,cy-30,36,UI.Color("muted"))
            UI.Text("Viser un appareil","worldBody",256,cy+24,"secondary",TEXT_ALIGN_CENTER)
        end
    end
end

function T.PaintConstructorScreen(target,material,data)
    if data.mode==2 and data.health and data.maximum and data.maximum>0 then
        local fraction=math.Clamp(data.health/data.maximum,0,1)
        H.WeaponTargetReadout("Durabilité de l’appareil",math.Round(fraction*100).."%",fraction)
    end
    local layout=T.ConstructorScreenLayout(data)
    material:SetTexture("$basetexture",target)
    local pushed,camera,matrix=false,false,false
    local ok,err=xpcall(function()
        render.PushRenderTarget(target) pushed=true
        cam.Start2D() camera=true
        surface.SetDrawColor(UI.Color("background",255)) surface.DrawRect(0,0,512,512)
        local transform=Matrix()
        transform:Translate(Vector((512-512*layout.scale)/2,0,0))
        transform:Scale(Vector(layout.scale,layout.scale,1))
        cam.PushModelMatrix(transform) matrix=true
        T.ConstructorScreen(data,layout)
    end,debug.traceback)
    if matrix then cam.PopModelMatrix() end
    if camera then cam.End2D() end
    if pushed then render.PopRenderTarget() end
    if not ok then error(err,0) end
end

function UI.World.RepairBounds(items)
    cam.Start3D()
    local ok,err=xpcall(function()
        for _,item in ipairs(items) do
            local tint=item.fraction>.6 and "text" or item.fraction>.3 and "amber" or "danger"
            render.DrawWireframeBox(item.pos,item.angles,item.mins,item.maxs,UI.Color(tint),true)
        end
    end,debug.traceback)
    cam.End3D()
    if not ok then error(err,0) end
end

function UI.ToolNotice(message,kind,duration)
    local panel=UI.Canvas()
    panel:SetMouseInputEnabled(false) panel:SetKeyboardInputEnabled(false)
    local start=CurTime()
    local tint=kind=="error" and "danger" or "text"
    local icon=kind=="error" and "alert" or kind=="wait" and "clock" or "check"
    panel.PerformLayout=function(p)
        local w=math.min(S(600),ScrW()-S(48))
        p.PPLines,p.PPLineH=UI.Wrap(message,"body",w-S(76))
        p:SetSize(w,math.max(S(54),#p.PPLines*p.PPLineH+S(24)))
        p:SetPos((ScrW()-w)/2,ScrH()*.14)
    end
    panel:InvalidateLayout(true)
    panel.Paint=function(p,w,h)
        UI.Surface(0,0,w,h,"background",230)
        UI.DrawIcon(icon,S(18),h/2-S(11),S(22),UI.Color(tint))
        for i,line in ipairs(p.PPLines) do UI.Text(line,"body",S(56),S(12)+(i-1)*p.PPLineH,"text") end
    end
    panel.Think=function(p)
        local age=CurTime()-start
        if age>=duration then p:Remove() return end
        p:SetAlpha(255*math.Clamp(math.min(age/.15,(duration-age)/.5),0,1))
        local resolution=ScrW()..":"..ScrH()
        if p.PPResolution~=resolution then p.PPResolution=resolution p:InvalidateLayout(true) end
    end
    panel:SetAlpha(0)
    return panel
end

