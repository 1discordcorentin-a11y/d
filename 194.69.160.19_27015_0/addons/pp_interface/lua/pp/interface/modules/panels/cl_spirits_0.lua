-- oink.industries
-- lua source: addons/pp_interface/lua/pp/interface/modules/panels/cl_spirits.lua
local UI=PP.UI
local H,V,W=UI.HUD,UI.Vision,UI.World
local S=UI.Scale
local glow=Material("sprites/light_glow02_add")
local shadow=Material("models/debug/debugwhite")
local gold
local corona = Material("pp_ui/effects/aureole.png","smooth mips")
local tones = UI.Themes.visions
local up = Vector(0,0,1)
local function goldenMaterial()
    if not gold then gold=CreateMaterial("PP.UI.Spirit.Gold2","VertexLitGeneric",{
        ["$basetexture"]="models/debug/debugwhite",["$model"]="1",["$phong"]="1",["$phongboost"]="0.5",["$rimlight"]="1",["$rimlightexponent"]="3",
        ["$envmap"]="env_cubemap",["$envmaptint"]="[0.15 0.11 0.05]"
    }) end
    return gold
end
local function drawModel(model,alpha,color,material,unlit)
    if not IsValid(model) then return false end
    local blend=render.GetBlend()
    local r,g,b=render.GetColorModulation()
    local ok,err=xpcall(function()
        if unlit then render.SuppressEngineLighting(true) end
        if material then render.MaterialOverride(material) end
        render.SetColorModulation(color[1],color[2],color[3]) render.SetBlend(alpha)
        model:DrawModel()
    end,debug.traceback)
    if material then render.MaterialOverride() end
    if unlit then render.SuppressEngineLighting(false) end
    render.SetColorModulation(r,g,b) render.SetBlend(blend)
    if not ok then error(err,0) end
    return true
end
function W.AngelModel(model,fade)
    local color=tones.light
    return drawModel(model,.89*math.Clamp(fade or 0,0,1),{color.r/255,color.g/255,color.b/255},goldenMaterial(),false)
end
function W.SpiritGhost(model,alpha)
    return drawModel(model,math.Clamp(alpha or 0,0,1),{.2,.16,.08},nil,false)
end
function W.AngelHalo(center,fade,presence)
    local reduced=UI.ReducedMotion()
    local pulse=reduced and 1 or .94+.06*math.sin(CurTime()*1.8)
    local size=(presence and 76 or 86)*pulse
    local pivot=center+up*5
    render.SetMaterial(glow)
    render.DrawSprite(pivot,size*1.12,size*1.38,UI.Color(tones.aura,47*fade))
    if corona:IsError() or EyePos():DistToSqr(pivot)<15^2 then return end
    render.SetMaterial(corona)
    render.DrawSprite(pivot,size,size,UI.Color(tones.light,186*fade))
end

function W.AngelAura(pos,fade,radius,kind)
    if fade<=.001 then return end
    local presence=kind=="presence"
    local intensity=presence and .72 or 1
    local strength=fade*intensity
    local rising=UI.ReducedMotion() and 0 or CurTime()
    local foot=pos+up*2
    render.SetMaterial(glow)
    render.DrawSprite(foot+up*25,113,172,UI.Color(tones.aura,42*strength))
    if kind=="scout" then return end
    if not corona:IsError() then
        render.SetMaterial(corona)
        local size=math.min(radius*1.6,136)
        render.DrawQuadEasy(foot,up,size,size,UI.Color(tones.aura,93*strength),rising*4)
    end
    if EyePos():DistToSqr(pos)>1350^2 then return end
    -- Une périphérie discontinue conserve le repère du champ d’origine.
    render.SetMaterial(glow)
    local rays=presence and 9 or 12
    local tint=UI.Color(tones.light)
    tint=Color(tint.r,tint.g,tint.b)
    for i=1,rays do
        local angle=i*math.pi*2/rays+rising*.085
        local lift=(i*.618+rising*.16)%1
        local point=foot+Vector(math.cos(angle)*radius,math.sin(angle)*radius,3+lift*17)
        tint.a=(57+79*math.sin(math.pi*lift))*strength
        render.DrawSprite(point,3+lift*3,7+lift*4,tint)
        render.DrawSprite(point-up*(lift*8),1.6,9,tint)
    end
end
function W.SpiritLight(id,pos,fade,radius,scout)
    local light=DynamicLight(id)
    if not light then return end
    local tone=scout and tones.light or tones.aura
    light.pos=pos light.r=tone.r light.g=tone.g light.b=tone.b
    light.brightness=(scout and 1.8 or 1.25)*fade light.Size=scout and 455 or radius*1.38
    light.Decay=scout and 1000 or 600 light.DieTime=CurTime()+(scout and .2 or .15)
end
function W.AngelParticles(pos,phase,progress,fade)
    if fade<=0 or EyePos():DistToSqr(pos)>1400^2 then return end
    local emitter=ParticleEmitter(pos)
    if not emitter then return end
    local ok,err=xpcall(function()
        local reduced=UI.ReducedMotion()
        local tint=phase==1 and tones.mist or tones.aura
        for _=1,reduced and 1 or 3 do
            local offset=VectorRand()*math.Rand(12,phase==1 and (30+progress*50) or 55)
            local p=emitter:Add(phase==1 and "particle/particle_smokegrenade" or "sprites/light_glow02_add",pos+offset+Vector(0,0,25))
            if p then
                local swirl=Vector(-offset.y,offset.x,0)*.27
                p:SetVelocity((swirl+up*(phase==1 and 9 or 23))*(reduced and .25 or 1))
                p:SetDieTime(phase==1 and 2.5 or 1.5)
                p:SetStartAlpha((phase==1 and (28+progress*53) or 140)*fade) p:SetEndAlpha(0)
                p:SetStartSize(phase==1 and (10+progress*22) or 1.5) p:SetEndSize(phase==1 and 50 or 0)
                p:SetColor(tint.r,tint.g,tint.b)
                p:SetRoll(math.Rand(-math.pi,math.pi)) p:SetAirResistance(30)
            end
        end
    end,debug.traceback)
    emitter:Finish()
    if not ok then error(err,0) end
end
function V.BeginSpiritShadow()
    local r,g,b=render.GetColorModulation()
    render.MaterialOverride(shadow) render.SetColorModulation(.015,.012,.007)
    return {r,g,b}
end
function V.EndSpiritShadow(previous)
    render.MaterialOverride() render.SetColorModulation(unpack(previous or {1,1,1}))
end
function V.AngelSenses(data)
    local f,phase,elapsed=data.strength or 0,data.phase or 0,data.elapsed or 0
    local glare,intensity=data.glare or 0,data.intensity or 0
    local amount=math.Clamp(intensity,0,1)
    local level=f*(.23+.77*amount)
    local reduced=UI.ReducedMotion()
    local warmth=phase==3 and .062 or .032
    local light=math.min(.065,glare*.1)*amount
    local dim=(phase==1 and .18 or phase==2 and .135*math.Clamp(1-elapsed/25,0,1) or .045)*level
    DrawColorModify({
        ["$pp_colour_addr"]=level*warmth,["$pp_colour_addg"]=level*warmth*.58,["$pp_colour_addb"]=level*.009,
        ["$pp_colour_brightness"]=-dim+light,["$pp_colour_contrast"]=1+.055*level,["$pp_colour_colour"]=1-.62*level,
        ["$pp_colour_mulr"]=.06*level,["$pp_colour_mulg"]=.02*level,["$pp_colour_mulb"]=0
    })
    if not reduced and glare*amount>.15 then DrawBloom(.78,glare*.32*amount,4,4,1,1,1,.9,.72) end
end

local captionCache={}
function H.SpiritCaptionLayout(role,text)
    role=role=="raven" and "raven" or "angel"
    local width=math.min(S(760),ScrW()-S(56))
    local key=tostring(text)..":"..width..":"..ScrH()..":"..UI.Font("body")
    local cached=captionCache[role]
    if cached and cached.key==key then return cached end
    local lines,lineH=UI.Wrap(tostring(text or ""),"body",width-S(32))
    local maxH=role=="angel" and ScrH()*.2-S(24) or ScrH()*.28
    local content=#lines*lineH
    local scale=math.min(1,math.max(1,maxH-S(34))/math.max(1,content))
    local textW=0 for _,line in ipairs(lines) do textW=math.max(textW,UI.Measure(line,"body")) end
    local layout={key=key,lines=lines,lineH=lineH,scale=scale,w=math.min(width,math.max(S(160),textW*scale+S(32))),
        h=S(34)+content*scale,role=role}
    captionCache[role]=layout
    return layout
end
function H.SpiritCaptionY(role,height)
    local anchor=ScrH()*.80
    return role=="raven" and anchor-height-S(8) or anchor
end
function H.SpiritCaption(role,text,alpha)
    alpha=math.Clamp(alpha or 1,0,1)
    if alpha<=0 or not text or text=="" then return end
    local l=H.SpiritCaptionLayout(role,text)
    local x,y=(ScrW()-l.w)/2,H.SpiritCaptionY(l.role,l.h)
    UI.Surface(x,y,l.w,l.h,"background",155*alpha)
    local tint=l.role=="angel" and "amber" or "secondary"
    UI.Text(l.role=="angel" and "L’Ange" or "Le Corbeau","micro",ScrW()/2,y+S(6),UI.Color(tint,230*alpha),TEXT_ALIGN_CENTER)
    local matrix=Matrix() matrix:Translate(Vector(ScrW()/2,y+S(25),0)) matrix:Scale(Vector(l.scale,l.scale,1))
    cam.PushModelMatrix(matrix,true)
    local ok,err=xpcall(function()
        for i,line in ipairs(l.lines) do
            local yy=(i-1)*l.lineH
            UI.Text(line,"body",1,yy+1,UI.Color("black",180*alpha),TEXT_ALIGN_CENTER)
            UI.Text(line,"body",0,yy,UI.Color("text",255*alpha),TEXT_ALIGN_CENTER)
        end
    end,debug.traceback)
    cam.PopModelMatrix()
    if not ok then error(err,0) end
    return {x=x,y=y,w=l.w,h=l.h}
end
function H.AngelStatus(data)
    local scout=data.phase==3
    local title=scout and "Le regard de l’ange" or data.phase==1 and "Au seuil du silence" or "Une présence veille sur vous"
    local detail=scout and (data.status or "Cherchez un lieu pour votre retour")
        or data.phase==1 and "Votre corps s’efface dans la brume" or "Votre souffle retrouve le chemin du corps"
    local hint=scout and "Déplacez-vous · Saut : monter · Accroupi : descendre" or tostring(data.remaining or 0).." s"
    local w=math.min(S(610),ScrW()-S(48))
    local lines,lh=UI.Wrap(detail,"caption",w-S(84))
    local hints,hh=UI.Wrap(hint,"micro",w-S(84))
    local titles,th=UI.Wrap(title,"body",w-S(84))
    local h=S(30)+#titles*th+#lines*lh+#hints*hh
    local x,y=(ScrW()-w)/2,math.min(ScrH()*.63,ScrH()*.78-h-S(10))
    UI.Surface(x,y,w,h,"background",170)
    UI.Gauge(scout and "eye" or "angel",math.Clamp(data.progress or 0,0,1),x+S(32),y+S(34),S(32),{color="amber"})
    local yy=y+S(10)
    for _,line in ipairs(titles) do UI.Text(line,"body",x+S(62),yy) yy=yy+th end
    yy=yy+S(4)
    for _,line in ipairs(lines) do UI.Text(line,"caption",x+S(62),yy,"secondary") yy=yy+lh end
    yy=yy+S(5)
    for _,line in ipairs(hints) do UI.Text(line,"micro",x+S(62),yy,"muted") yy=yy+hh end
    local rect={x=x,y=y,w=w,h=h,frame=FrameNumber()}
    H.rects.angel=rect return rect
end
function V.AngelImpressions(strength)
    local f=math.Clamp(strength or 0,0,1)
    if f<=0 then return end
    local motion=not UI.ReducedMotion()
    if not corona:IsError() then
        local size=ScrH()*.82
        local shift=motion and math.sin(CurTime()*.24)*S(20) or 0
        surface.SetMaterial(corona)
        surface.SetDrawColor(UI.Color(tones.light,46*f))
        surface.DrawTexturedRect(-size*.66,ScrH()*.08+shift,size,size)
        surface.DrawTexturedRect(ScrW()-size*.32,ScrH()*.13-shift,size,size)
    end
    if f>.35 then
        local words={"Ce lieu est-il réel ?","Une ombre vous ressemble…","Vous n’êtes pas seul.","Quelqu’un vous appelle."}
        local alpha=(motion and math.max(0,math.sin(CurTime()*.6)) or .66)*112*f
        local lines,lh=UI.Wrap(words[1+math.floor(CurTime()/8)%#words],"caption",math.min(S(600),ScrW()-S(48)))
        for i,line in ipairs(lines) do UI.Text(line,"caption",ScrW()/2,ScrH()*.27+(i-1)*lh,UI.Color("secondary",alpha),TEXT_ALIGN_CENTER) end
    end
end

