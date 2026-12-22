-- oink.industries
-- lua source: addons/pp_interface/lua/pp/interface/modules/panels/cl_refuge.lua
local UI=PP.UI
local W,V,H=UI.World,UI.Vision,UI.HUD
local S=UI.Scale
local stone
local glow=Material("sprites/light_glow02_add")
local tracer=Material("sprites/physbeam")
local function stoneMaterial()
    if not stone then stone=CreateMaterial("PP.UI.Refuge.Stone","UnlitGeneric",{
        ["$basetexture"]="concrete/concretefloor001a",["$vertexcolor"]="1",
        ["$vertexalpha"]="0",["$translucent"]="0",["$alpha"]="1"
    }) end
    return stone
end
function W.RefugeFog()
    render.FogMode(MATERIAL_FOG_LINEAR) render.FogStart(90) render.FogEnd(1150)
    render.FogMaxDensity(.99) render.FogColor(7,7,12)
    return true
end
function W.RefugeRoom(boxes)
    render.Clear(5,5,9,255,true,true)
    cam.IgnoreZ(false) render.DepthRange(0,1)
    local blend=render.GetBlend()
    local r,g,b=render.GetColorModulation()
    local ok,err=xpcall(function()
        render.SetBlend(1) render.SetColorModulation(1,1,1)
        render.OverrideDepthEnable(true,true) render.SetMaterial(stoneMaterial())
        for i,box in ipairs(boxes) do
            render.DrawBox(vector_origin,angle_zero,box.AA,box.BB,
                i==1 and Color(46,45,54,255) or Color(23,24,30,255),false)
        end
    end,debug.traceback)
    render.OverrideDepthEnable(false,false) render.SetBlend(blend) render.SetColorModulation(r,g,b)
    if not ok then ErrorNoHalt("[PP.UI Refuge] "..tostring(err).."\n") end
    render.SetMaterial(glow)
    for i=1,32 do
        local a=i*math.pi/16+CurTime()*.013
        render.DrawSprite(Vector(math.cos(a)*360,math.sin(a)*360,5),20,20,Color(145,120,70,110))
    end
end
function W.RefugeShot(a,b)
    render.SetMaterial(tracer)
    render.DrawBeam(a,b,.8,0,1,Color(210,183,130,110))
end
function W.RefugeOccupants(draw)
    local blend=render.GetBlend()
    local r,g,b=render.GetColorModulation()
    local ok,err=xpcall(function()
        render.SuppressEngineLighting(true) render.ResetModelLighting(.42,.40,.48)
        render.SetLocalModelLights({})
        draw()
    end,debug.traceback)
    render.SetBlend(blend) render.SetColorModulation(r,g,b)
    render.ResetModelLighting(1,1,1) render.SuppressEngineLighting(false)
    if not ok then error(err,0) end
end
function V.RefugeWeaponPass(origin,angles,fov,draw)
    cam.Start3D(origin,angles,fov or 62,0,0,ScrW(),ScrH(),1,2500)
    local ok,err=xpcall(function()
        render.DepthRange(0,.1)
        render.SuppressEngineLighting(true) render.ResetModelLighting(.55,.52,.60)
        draw()
    end,debug.traceback)
    render.ResetModelLighting(1,1,1) render.SuppressEngineLighting(false)
    render.DepthRange(0,1) cam.End3D()
    if not ok then error(err,0) end
end
function V.RefugeScenePass(view,fov,draw)
    cam.Start3D(view.origin,view.angles,view.fov or fov,view.x or 0,view.y or 0,view.w or ScrW(),view.h or ScrH(),view.znear or 2,view.zfar or 2500)
    local ok,err=xpcall(draw,debug.traceback)
    cam.End3D()
    if not ok then error(err,0) end
end
function H.RefugeStatus(gift)
    local title="Refuge des cendres"
    local detail=gift and "Le corbeau veille sur le seuil."
        or "Restez au contact du porteur pour franchir le seuil. Seul, vous ne pouvez pas repartir."
    local width=math.min(S(650),ScrW()-S(56))
    local lines,lh=UI.Wrap(detail,"micro",width)
    local y=ScrH()*.15
    UI.Text(title,"caption",ScrW()/2+1,y+1,UI.Color("black",180),TEXT_ALIGN_CENTER)
    UI.Text(title,"caption",ScrW()/2,y,"secondary",TEXT_ALIGN_CENTER)
    y=y+S(27)
    for i,line in ipairs(lines) do
        UI.Text(line,"micro",ScrW()/2+1,y+(i-1)*lh+1,UI.Color("black",180),TEXT_ALIGN_CENTER)
        UI.Text(line,"micro",ScrW()/2,y+(i-1)*lh,"muted",TEXT_ALIGN_CENTER)
    end
    return {x=(ScrW()-width)/2,y=ScrH()*.15,w=width,h=S(27)+#lines*lh}
end

