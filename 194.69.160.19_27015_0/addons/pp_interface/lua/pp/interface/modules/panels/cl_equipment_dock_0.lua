-- oink.industries
-- lua source: addons/pp_interface/lua/pp/interface/modules/panels/cl_equipment_dock.lua
local UI=PP.UI
local H=UI.HUD
local S=UI.Scale
local requests={}
local function dockScale() return math.Clamp(tonumber(UI.Config.EquipmentScale) or .9,.5,1) end
local function currentRect(id,frame)
    local rect=H.GetRect(id)
    if rect and rect.frame==frame then return rect end
end
local function clearBottom(x,w,bottom,h,obstacle,gap)
    if not obstacle or x>=obstacle.x+obstacle.w or x+w<=obstacle.x then return bottom end
    if bottom<=obstacle.y or bottom-h>=obstacle.y+obstacle.h then return bottom end
    return obstacle.y-gap
end
function H.EquipmentDockLayout(items,w,h)
    local scale=dockScale()
    local margin=math.min(S(275),w*.28)
    local available=w-margin*2
    local gap=S(10)*scale
    local rows={{items={},w=0,h=0}}
    local right,bottom=H.WeaponReadoutAnchor(w,h)
    local weaponLeft,weaponTop=right,bottom
    local rects={}
    local frame=FrameNumber()
    local instrument=currentRect("instrument",frame) or currentRect("btc",frame)
    local selector=currentRect("weaponSelector",frame)
    for _,item in ipairs(items) do
        local width=math.min(item.w*scale,available)
        if item.weapon then
            local height=item.h*scale
            local x=right-width
            bottom=clearBottom(x,width,bottom,height,instrument,gap)
            bottom=clearBottom(x,width,bottom,height,selector,gap)
            rects[item.id]={x=x,y=bottom-height,w=width,h=height,frame=frame}
            weaponLeft=math.min(weaponLeft,x)
            weaponTop=bottom-height
            bottom=bottom-height-gap
        else
            local row=rows[#rows]
            if #row.items>0 and row.w+gap+width>available then
                row={items={},w=0,h=0} rows[#rows+1]=row
            end
            row.items[#row.items+1]={item=item,w=width}
            row.w=row.w+(#row.items>1 and gap or 0)+width
            row.h=math.max(row.h,item.h*scale)
        end
    end
    if instrument then
        weaponLeft=math.min(weaponLeft,instrument.x)
        weaponTop=math.min(weaponTop,instrument.y)
    end
    local camouflage=currentRect("camouflageEye",frame)
    local biometrics=currentRect("biometrics",frame)
    bottom=h-S(22)
    for index=#rows,1,-1 do
        local row=rows[index]
        local x=(w-row.w)/2
        if x+row.w>weaponLeft then bottom=math.min(bottom,weaponTop-gap) end
        bottom=clearBottom(x,row.w,bottom,row.h,camouflage,gap)
        bottom=clearBottom(x,row.w,bottom,row.h,biometrics,gap)
        for _,cell in ipairs(row.items) do
            rects[cell.item.id]={x=x,y=bottom-row.h,w=cell.w,h=row.h,frame=frame}
            x=x+cell.w+gap
        end
        bottom=bottom-row.h-gap
    end
    return rects
end
function H.QueueEquipment(id,width,height,draw,weapon)
    id=tostring(id)
    local signal=UI.ActiveSignal and UI.ActiveSignal.data
    requests[id]={id=id,w=width,h=height,draw=draw,weapon=weapon==true,frame=FrameNumber(),
        signal=signal and {name=signal.name,strength=signal.strength,elapsed=signal.elapsed,printing=signal.printing,context=signal.context}}
    return H.GetRect("equipment."..id)
end
function H.DrawEquipmentDock()
    if not next(requests) then return end
    if render.GetRenderTarget()~=nil or (ARC9 and (ARC9.OverDraw or ARC9.RTScopeRender)) then return end
    if PP_SquadView and (PP_SquadView.Rendering or PP_SquadView.AudioPlayer and PP_SquadView.AudioPlayer(LocalPlayer())) then return end
    local frame=FrameNumber()
    local items={}
    for id,item in pairs(requests) do
        if item.frame==frame then items[#items+1]=item else requests[id]=nil end
    end
    table.sort(items,function(a,b) return a.id<b.id end)
    local rects=H.EquipmentDockLayout(items,ScrW(),ScrH())
    for _,item in ipairs(items) do
        local r=rects[item.id]

        if not item.drawn then
        item.drawn=true H.rects["equipment."..item.id]=r
        local function paint()

            local scale=dockScale()
            local x,y=H.InertialPoint(r.x,r.y)
            local matrix=Matrix()
            matrix:SetScale(Vector(scale,scale,1))
            matrix:SetTranslation(Vector(x*(1-scale),y*(1-scale),0))
            cam.PushModelMatrix(matrix,true)
            local previousContrast=H.EquipmentTextActive
            H.EquipmentTextActive=true
            local ok,err=xpcall(function()
                local width,height=r.w/scale,r.h/scale
                item.draw(x,y,width,height)
            end,debug.traceback)
            H.EquipmentTextActive=previousContrast
            cam.PopModelMatrix()
            if not ok and (H.NextDockWarning or 0)<=RealTime() then
                H.NextDockWarning=RealTime()+5
                ErrorNoHalt("[PP UI] Indicateur d'équipement : "..tostring(err).."\n")
            end
        end
        if item.signal and UI.DrawSignalModule then
            UI.DrawSignalModule(item.signal,paint)
        else
            -- Le rendu différé ne se trouve plus dans le hook de l'équipement.
            local cyber = PP.CyberPsychosis
            local strength = cyber and cyber.GetHUDSignal and cyber.GetHUDSignal() or 0
            if strength > 0 and UI.DrawSignalModule then
                UI.DrawSignalModule({name = "equipment." .. item.id, context = "cyber", strength = strength}, paint)
            else
                paint()
            end
        end
        end
    end
end
hook.Add("PostDrawHUD","PP.UI.EquipmentDock",H.DrawEquipmentDock)
function H.ClearEquipmentDock() requests={} end
hook.Add("PP.UI.LayoutChanged","PP.UI.EquipmentDockReset",H.ClearEquipmentDock)

function H.EquipmentHint(id,text,progress,icon,title,color)
    text=tostring(text or "")
    local available=ScrW()-math.min(S(275),ScrW()*.28)*2
    local width=math.min(S(438),available/dockScale(),math.max(S(120),
        UI.Measure(text,"body")+S(38),UI.Measure(title or "","caption")+S(38)))
    local lines,lineH=UI.Wrap(text,"body",width-S(38))
    local header=title and S(23) or 0
    local height=header+#lines*lineH+S(progress~=nil and 14 or 8)
    local accent=color or "text"
    return H.QueueEquipment("60.hint."..tostring(id),width,height,function(x,y,w,h)
        local right=x+w-S(31)
        UI.DrawIcon(icon or "equipment",x+w-S(24),y+S(3),S(19),UI.Color(accent))
        if title then H.Text(title,"caption",right,y,"secondary",TEXT_ALIGN_RIGHT,nil,true) end
        local top=y+header
        for i,line in ipairs(lines) do H.Text(line,"body",right,top+(i-1)*lineH,accent,TEXT_ALIGN_RIGHT,nil,true) end
        if progress~=nil then H.Bar(x+S(7),y+h-S(6),w-S(38),S(2),progress,accent) end
    end,id~="air_mobility" and id~="infection")
end

function H.ShieldHint(weapon,primary,secondary,unavailable)
    local action=unavailable or primary
    if not action or action=="" then return end
    return H.EquipmentHint(weapon:GetClass(),action,nil,"shield",weapon.PrintName,
        unavailable and "secondary" or "text")
end

