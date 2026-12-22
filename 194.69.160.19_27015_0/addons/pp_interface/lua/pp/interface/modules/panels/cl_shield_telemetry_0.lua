-- oink.industries
-- lua source: addons/pp_interface/lua/pp/interface/modules/panels/cl_shield_telemetry.lua
local UI=PP.UI
local W=UI.World
local owners=setmetatable({},{__mode="k"})
local pool={}
local RT_W,RT_H,MAX_SLOTS=1024,512,3
local function noise(n) return (math.sin(n*12.9898)*43758.5453)%1 end
local function pass3D(pos,ang,scale,paint)
    cam.Start3D2D(pos,ang,scale)
    local ok,err=xpcall(paint,debug.traceback)
    cam.End3D2D()
    if not ok then error(err,0) end
end

local palette = UI.Themes.shield
local layouts = {}
function W.ShieldReadoutLayout(data)
    local profile = data.palisade and tostring(data.profile or "Régénération") or ""
    local cached = layouts[profile]
    if cached then return cached end
    local lines, lineH = UI.Wrap(profile, "worldSmall", 556)
    local layout = {w=640, h=362 + (data.palisade and math.min(2,#lines)*lineH or 0), profile=lines, lineH=lineH}
    layouts[profile] = layout
    return layout
end

local function meter(top, name, icon, ratio, value, tint, alpha)
    local y = top + 23
    ratio = math.Clamp(tonumber(ratio) or 0, 0, 1)
    UI.DrawIcon(icon,-286,y-14,28,UI.Color(tint,alpha))
    UI.Text(name,"worldCaption",-241,y,UI.Color(palette.text,alpha),TEXT_ALIGN_LEFT,TEXT_ALIGN_CENTER)
    draw.RoundedBox(4,-36,y-4,188,8,UI.Color(palette.line,alpha*.3))
    if ratio>0 then draw.RoundedBox(4,-36,y-4,188*ratio,8,UI.Color(tint,alpha)) end
    UI.Text(value,"worldBody",286,y,UI.Color(palette.ink,alpha),TEXT_ALIGN_RIGHT,TEXT_ALIGN_CENTER)
end

function W.ShieldReadout(data, now, layout)
    layout=layout or W.ShieldReadoutLayout(data)
    local alpha=255*UI.Ease(math.Clamp((tonumber(data.age) or 0)/.72,0,1))
    if alpha<1 then return end
    local p, top = palette, -layout.h*.5
    local power=math.Clamp(tonumber(data.energy) or 0,0,1)
    local health=math.Clamp(tonumber(data.integrity) or 100,0,100)
    local low=math.min(power,health/100)
    local tone=low>.3 and p.success or low>.1 and p.warning or p.danger
    local status=low>.3 and "Opérationnel" or low>.1 and "Dégradé" or "Critique"
    draw.RoundedBox(20,-320,top,640,layout.h,UI.Color(p.background,alpha*.93))
    draw.RoundedBox(14,-307,top+12,614,76,UI.Color(p.raised,alpha*.67))
    UI.DrawIcon("shield",-289,top+27,43,UI.Color(p.accent,alpha))
    UI.Text(data.palisade and "Palissade" or "Bouclier","worldTitle",-231,top+48,UI.Color(p.text,alpha),TEXT_ALIGN_LEFT,TEXT_ALIGN_CENTER)
    UI.Text(status,"worldCaption",286,top+49,UI.Color(tone,alpha),TEXT_ALIGN_RIGHT,TEXT_ALIGN_CENTER)

    meter(top+101,"Énergie","eye_battery",power,math.floor(power*100+.5).." %",power>.3 and p.accent or tone,alpha)
    local value = data.palisade and data.regen or data.reserve
    local fraction = data.palisade and data.regenFraction or data.reserveFraction
    meter(top+154,data.palisade and "Régénération" or "Réserve","refresh",fraction,
        tostring(math.floor((value or 0)+.5))..(data.palisade and "/s" or ""),data.saturated and p.danger or p.cyan,alpha)
    meter(top+207,"Structure","shield_generator",health/100,math.floor(health+.5).." %",
        health<60 and p.danger or health<85 and p.warning or p.success,alpha)
    surface.SetDrawColor(UI.Color(p.line,alpha*.44))
    surface.DrawRect(-286,top+267,572,2)
    local runtime=math.max(0,tonumber(data.runtime) or 0)
    local valueText = data.palisade and ("Cœur  "..(data.core and math.floor(data.core*100+.5).." %" or "N/D"))
        or string.format("Autonomie  %d:%02d",math.floor(runtime/60),runtime%60)
    local danger = data.palisade and data.core and data.core<=.25 or not data.palisade and runtime<20
    UI.Text(valueText,"worldCaption",286,top+292,UI.Color(danger and p.warning or p.secondary,alpha),TEXT_ALIGN_RIGHT)
    UI.Text(tostring(data.blocked or 0).." tirs arrêtés","worldCaption",-286,top+292,UI.Color(p.secondary,alpha))
    local count = tonumber(data.breaches) or 0
    local info = count>0 and (count..(count==1 and " brèche" or " brèches")) or "Aucune brèche"
    if data.saturated then info = info .. "  ·  Saturation" end
    UI.Text(info,"worldSmall",-286,top+322,UI.Color((count>0 or data.saturated) and p.warning or p.muted,alpha))
    if data.palisade then
        for i=1,math.min(2,#layout.profile) do
            UI.Text(layout.profile[i],"worldSmall",-286,top+350+(i-1)*layout.lineH,UI.Color(p.secondary,alpha))
        end
    end
end

local function acquire(owner,state)
    if state.slot and state.slot.owner==owner then return state.slot end
    for i=1,MAX_SLOTS do
        local slot=pool[i]
        if slot and IsValid(slot.owner) then continue end
        if not slot then
            local name="pp_ui_shield_"..i
            local target=GetRenderTargetEx(name.."_depth_v2",RT_W,RT_H,RT_SIZE_NO_CHANGE,
                MATERIAL_RT_DEPTH_NONE,bit.bor(2,256),0,IMAGE_FORMAT_RGBA8888)
            if not target then return end
            local material=CreateMaterial(name,"UnlitGeneric",{
                ["$basetexture"]=target:GetName(),["$translucent"]="1",["$vertexalpha"]="1",
                ["$vertexcolor"]="1",["$nolod"]="1"
            })
            material:SetTexture("$basetexture",target)
            slot={target=target,material=material} pool[i]=slot
        end
        slot.owner=owner slot.next=0 slot.key=nil state.slot=slot
        return slot
    end
end

function W.ShieldTelemetry(owner,origin,forward,now,data,options)
    if not IsValid(owner) then return end
    options=options or {}
    local state=owners[owner]
    if not state then
        local pos=origin+Vector(0,0,26)
        local dir=pos-EyePos() dir.z=0
        if dir:LengthSqr()<1 then dir=Vector(forward) dir.z=0 end
        if dir:LengthSqr()<1 then dir=Vector(1,0,0) end
        state={dir=dir:GetNormalized()} owners[owner]=state
    end
    -- Garder le texte du côté du spectateur lorsqu’il contourne le socle.
    local facing=origin-EyePos()
    facing.z=0
    if facing:LengthSqr()>16 then state.dir=facing:GetNormalized() end
    local pos=origin+Vector(0,0,26)-state.dir*14
    local ang=state.dir:Angle()
    ang:RotateAroundAxis(ang:Up(),-90) ang:RotateAroundAxis(ang:Forward(),72)
    local scale=(26/640)*(data.palisade and .62 or 1)
    local layout=W.ShieldReadoutLayout(data)
    local slot=options.cached and layout.h<=RT_H and acquire(owner,state) or nil
    if not slot then
        pass3D(pos,ang,scale,function() W.ShieldReadout(data,now,layout) end)
        return "direct"
    end
    local key=layout.w..":"..layout.h..":"..UI.Font("worldSmall")
    if now>=slot.next or slot.key~=key then
        local pushed,camera,matrix=false,false,false
        local ok,err=xpcall(function()
            render.PushRenderTarget(slot.target) pushed=true
            render.OverrideAlphaWriteEnable(true,true)
            render.Clear(0,0,0,0,false,false)
            render.OverrideBlend(true,BLEND_SRC_ALPHA,BLEND_ONE_MINUS_SRC_ALPHA,BLENDFUNC_ADD,
                BLEND_ONE,BLEND_ONE_MINUS_SRC_ALPHA,BLENDFUNC_ADD)
            cam.Start2D() camera=true
            local transform=Matrix() transform:Translate(Vector(layout.w/2,layout.h/2,0))
            cam.PushModelMatrix(transform) matrix=true
            W.ShieldReadout(data,now,layout)
        end,debug.traceback)
        if matrix then cam.PopModelMatrix() end
        if camera then cam.End2D() end
        render.OverrideBlend(false) render.OverrideAlphaWriteEnable(false)
        if pushed then render.PopRenderTarget() end
        if not ok then error(err,0) end
        slot.key=key slot.next=now+1/math.max(1,tonumber(options.hz) or 15)
    end
    local gain=tonumber(options.gain) or 1
    if slot.gain~=gain then slot.gain=gain slot.material:SetVector("$color2",Vector(gain,gain,gain)) end
    render.OverrideBlend(true,BLEND_ONE,BLEND_ONE_MINUS_SRC_ALPHA,BLENDFUNC_ADD)
    local ok,err=xpcall(function()
        pass3D(pos,ang,scale,function()
            surface.SetMaterial(slot.material) surface.SetDrawColor(255,255,255,255)
            surface.DrawTexturedRectUV(-layout.w/2,-layout.h/2,layout.w,layout.h,0,0,layout.w/RT_W,layout.h/RT_H)
        end)
    end,debug.traceback)
    render.OverrideBlend(false)
    if not ok then error(err,0) end
    return "cached"
end

function W.ShieldDanger(origin,radius,baseRadius,now,intensity,inside)
    local alpha=255*math.Clamp(intensity,0,1)*(inside or 1)*(.7+.3*math.sin(now*math.pi*3.2))
    local z=radius*.15
    local r=math.sqrt(math.max(1,radius*radius-z*z))
    for i=0,3 do
        local theta=i*math.pi*.5+now*.1
        local pos=origin+Vector(r*math.cos(theta),r*math.sin(theta),z)
        pass3D(pos,Angle(0,math.deg(theta)+90,90),.18*radius/math.max(1,baseRadius),function()
            UI.DrawIcon("alert",-18,-18,36,UI.Color("danger",alpha))
            UI.Text("Champ instable","worldSmall",0,25,UI.Color("danger",alpha),TEXT_ALIGN_CENTER)
        end)
    end
end
function W.ShieldPanelWarning(pos,angles,scale,life,now,seed,label)
    seed=seed+math.floor(now*30)
    if noise(seed)<.15 then return end
    local alpha=(140+noise(seed+1.3)*115)*math.Clamp(life*1.5,0,1)
    if alpha<1 then return end
    pass3D(pos,angles,.18*scale,function()
        UI.DrawIcon("alert",-14,-14,28,UI.Color("danger",alpha))
        if label then
            UI.Text(label=="DANGER" and "Critique" or "Instable","worldSmall",0,18,UI.Color("danger",alpha),TEXT_ALIGN_CENTER)
        end
    end)
end

