-- oink.industries
-- lua source: addons/pp_interface/lua/pp/interface/modules/panels/cl_raven_visions.lua
local UI=PP.UI
local V,W=UI.Vision,UI.World
local S=UI.Scale
local shadow
local function shadowMaterial()
    if not shadow then shadow=CreateMaterial("PP.UI.Raven.Shadow","VertexLitGeneric",{
        ["$basetexture"]="models/debug/debugwhite",["$model"]="1",["$selfillum"]="1",
        ["$color2"]="[0.009 0.008 0.016]"
    }) end
    return shadow
end
function W.RavenModel(model,alpha)
    if not IsValid(model) then return false end
    local blend=render.GetBlend()
    local r,g,b=render.GetColorModulation()
    local ok,err=xpcall(function()
        render.SuppressEngineLighting(true) render.MaterialOverride(shadowMaterial())
        render.SetBlend(math.Clamp(alpha or 0,0,1)) render.SetColorModulation(.025,.02,.04)
        model:DrawModel()
    end,debug.traceback)
    render.SetBlend(blend) render.MaterialOverride()
    render.SetColorModulation(r,g,b) render.SuppressEngineLighting(false)
    if not ok then error(err,0) end
    return true
end
function W.RavenMist(pos,alpha,travel)
    local emitter=ParticleEmitter(pos)
    if not emitter then return end
    local ok,err=xpcall(function()
        for _=1,travel and 5 or 3 do
            local at=travel and pos+VectorRand()*20+Vector(0,0,40)
                or pos+VectorRand()*16+Vector(0,0,math.Rand(10,75))
            local p=emitter:Add("particle/particle_smokegrenade",at)
            if p then
                p:SetVelocity(VectorRand()*(travel and 20 or 8)+Vector(0,0,travel and 25 or 13))
                p:SetDieTime(travel and 1.4 or 1.2)
                p:SetStartAlpha(travel and 160 or 90*alpha) p:SetEndAlpha(0)
                p:SetStartSize(travel and 24 or 10) p:SetEndSize(travel and 55 or 34)
                p:SetColor(travel and 5 or 4,travel and 4 or 3,travel and 8 or 7)
                if not travel then p:SetRoll(math.Rand(-3,3)) p:SetAirResistance(20) end
            end
        end
    end,debug.traceback)
    emitter:Finish()
    if not ok then error(err,0) end
end
function V.RavenTravel(alpha)
    surface.SetDrawColor(3,2,7,math.Clamp(alpha or 0,0,240))
    surface.DrawRect(0,0,ScrW(),ScrH())
end
function W.RavenFigure(model,pos,angle,scale,alpha,material)
    if not IsValid(model) then return end
    model:SetMaterial(material or "")
    model:SetPos(pos) model:SetAngles(angle) model:SetModelScale(scale,0)
    model:FrameAdvance(math.min(FrameTime(),.05))
    local blend=render.GetBlend()
    local ok,err=xpcall(function()
        render.SetBlend(alpha) model:SetupBones() model:DrawModel()
    end,debug.traceback)
    render.SetBlend(blend)
    if not ok then error(err,0) end
end
function V.RavenViewport(w,h,tint,draw)
    local blend=render.GetBlend()
    local r,g,b=render.GetColorModulation()
    cam.Start3D(vector_origin,angle_zero,68,0,0,w,h,1,2000)
    local ok,err=xpcall(function()
        cam.IgnoreZ(true) render.SuppressEngineLighting(true)
        render.ResetModelLighting(unpack(tint or {1,1,1}))
        render.SetLocalModelLights({})
        draw()
    end,debug.traceback)
    render.SetBlend(blend) render.SetColorModulation(r,g,b) render.MaterialOverride()
    render.ResetModelLighting(1,1,1) render.SuppressEngineLighting(false)
    cam.IgnoreZ(false) cam.End3D()
    if not ok then error(err,0) end
end
function V.RavenSenses(intensity,amount,envelope,kind)
    if intensity<=0 or amount<=0 then return end
    local heavy=math.Clamp((intensity-0.55)/0.45,0,1)
    local burst=envelope*(kind==4 and 1 or 0.65)*amount
    local pressure=math.max(heavy*0.55,burst)
    DrawColorModify({
        ["$pp_colour_addr"]=(0.02*intensity+pressure*0.12)*amount,
        ["$pp_colour_addg"]=-0.025*pressure,["$pp_colour_addb"]=0.008*intensity,
        ["$pp_colour_brightness"]=-(intensity*0.10+pressure*0.18)*amount,
        ["$pp_colour_contrast"]=1+(intensity*0.25+pressure*0.8)*amount,
        ["$pp_colour_colour"]=1-(intensity*0.58+pressure*0.2)*amount,
        ["$pp_colour_mulr"]=pressure*0.7,["$pp_colour_mulg"]=0,["$pp_colour_mulb"]=0
    })
    if heavy>0 or burst>0 then DrawMotionBlur(0.18,math.min(0.65,heavy*0.25+burst*0.5),0.035) end
end
function V.RavenWarning(text,power)
    if not text or text=="" or power<=0 then return end
    local width=math.min(S(720),ScrW()-S(64))
    local lines,lh=UI.Wrap(text,"caption",width)
    local textW=0 for _,line in ipairs(lines) do textW=math.max(textW,UI.Measure(line,"caption")) end
    local maxH=ScrH()*.18
    local scale=math.min(1,maxH/math.max(lh,#lines*lh))
    local x,y=(ScrW()-textW*scale)/2,ScrH()*.27
    UI.Surface(x-S(10),y-S(6),textW*scale+S(20),#lines*lh*scale+S(12),"background",100*power)
    local matrix=Matrix() matrix:Translate(Vector(ScrW()/2,y,0)) matrix:Scale(Vector(scale,scale,1))
    cam.PushModelMatrix(matrix,true)
    local ok,err=xpcall(function()
        for i,line in ipairs(lines) do
            UI.Text(line,"caption",1,(i-1)*lh+1,UI.Color("black",180*power),TEXT_ALIGN_CENTER)
            UI.Text(line,"caption",0,(i-1)*lh,UI.Color("text",235*power),TEXT_ALIGN_CENTER)
        end
    end,debug.traceback)
    cam.PopModelMatrix()
    if not ok then error(err,0) end
    return {x=x-S(10),y=y-S(6),w=textW*scale+S(20),h=#lines*lh*scale+S(12)}
end
function V.RavenOverlay(data,drawFigures)
    local intensity,amount,power=data.intensity or 0,data.amount or 0,data.power or 0
    local w,h=ScrW(),ScrH()
    local scene=data.scene
    if intensity>=0.5 and amount>0 then

        local pulse=0.65+0.35*math.sin(CurTime()*1.3)
        surface.SetDrawColor(36,0,5,(intensity-0.45)*55*pulse*amount)
        surface.DrawRect(0,0,w,h)
        for i=1,14 do
            local size=math.min(w,h)*(0.004+i*0.001)
            surface.SetDrawColor(0,0,0,3+intensity*3)
            surface.DrawRect(0,0,w,size*i) surface.DrawRect(0,h-size*i,w,size*i)
        end
    end
    if power>0 then
        surface.SetDrawColor(12,0,3,75*power) surface.DrawRect(0,0,w,h)
        if drawFigures then drawFigures(w,h,power) end

        local age=data.age or 0
        for i=1,(scene.kind==4 and 36 or 12) do
            local x=((i*0.618+scene.sequence*0.13)%1)*w
            local y=((i*0.371+age*(0.12+i%4*0.03))%1)*h
            surface.SetDrawColor(90+120*(i%2),8,15,95*power)
            surface.DrawLine(x,y,x+math.sin(i)*18,y+18+i%17)
        end
        local variant=data.variant or {}
        if scene.variant==6 or scene.variant==2 then

            for i=1,18 do
                local y=((i*0.137+age*0.09)%1)*h
                surface.SetDrawColor(8,12,16,(i%3==0 and 115 or 45)*power)
                surface.DrawRect(0,y,w,2+i%5)
                surface.SetDrawColor(125,145,145,45*power)
                surface.DrawRect((i*0.193%1)*w,y,w*0.08,2)
            end
        elseif scene.variant==1 or scene.variant==3 then

            for i=1,12 do
                local y=h*i/13
                surface.SetDrawColor(4,1,7,180*power)
                for j=0,3 do
                    local reach=w*(0.035+0.04*math.sin(age+i)^2)
                    surface.DrawLine(0,y+j,reach,y+h*0.035+j)
                    surface.DrawLine(w,y+j,w-reach,y+h*0.035+j)
                end
            end
        end
        V.RavenWarning(variant.warning,power)
    end
end
function V.RavenTableau(s,age,power,figure,ravenModel)
    local v=s.variant or 1
    local rush=math.Clamp((age-0.18)/0.55,0,1)
    local charred="models/Humans/Charple01.mdl"
    local skull="models/Gibs/HGIBS.mdl"
    if v==1 then

        for i=1,2 do
            local side=i==1 and -1 or 1
            figure(i,ravenModel,Vector(115,side*(80-rush*34),-68),
                Angle(0,180-side*22,side*12),1.1,power*(1-rush)*0.7)
        end
        figure(3,ravenModel,Vector(Lerp(rush,125,34),math.sin(age*3)*4,-64),
            Angle(0,180,0),1,power)
    elseif v==2 then

        local cut=math.Clamp((age-0.32)/0.12,0,1)
        figure(1,charred,Vector(Lerp(cut,180,38),-4,-68),Angle(0,180,5),1.1,power)
        figure(2,skull,Vector(56,32,-10),Angle(0,180,age*24),2.8,power*cut*0.45)
    elseif v==3 then

        figure(1,skull,Vector(Lerp(rush,130,35),math.sin(age*1.7)*8,-8),
            Angle(8,180,math.sin(age)*12),4.2,power)
        for i=2,4 do
            local a=i*2.1+age
            figure(i,"models/Gibs/HGIBS_rib.mdl",Vector(68,math.cos(a)*35,math.sin(a)*24),
                Angle(age*23,i*80,90),1.7,power*0.65)
        end
    elseif v==4 then

        for i=1,4 do
            local sign=i%2==0 and 1 or -1
            figure(i,charred,Vector(185-i*16-age*7,sign*(20+i*11),-70),
                Angle(0,180+sign*16,0),1.35,power*0.8)
        end
        local reveal=math.Clamp((age-0.5)/0.7,0,1)
        figure(5,"models/Humans/Group01/Male_Cheaple.mdl",Vector(100-reveal*48,0,-120),
            Angle(0,180,0),2,power*reveal,"models/flesh")
        figure(6,ravenModel,Vector(135,60,-64),Angle(0,200,0),1,power*0.4)
    elseif v==5 then

        for i=1,5 do
            local phase=(age*0.45+i*0.19)%1
            local path=i%2==0 and skull or "models/props_debris/concrete_chunk03a.mdl"
            figure(i,path,Vector(70+i*15,math.sin(i*3)*65,100-phase*220),
                Angle(age*40+i*33,i*72,age*32),i%2==0 and 2.8 or 0.6,power*0.8)
        end
        figure(6,charred,Vector(48,0,76-age*13),Angle(0,180,180),1.3,power)
    else

        for i=1,4 do
            local a=i*math.pi/2+age*0.26
            figure(i,charred,Vector(120,math.cos(a)*65,math.sin(a)*36),
                Angle(0,180,180),0.8,power*0.65)
        end
        local reveal=math.Clamp((age-0.38)/0.65,0,1)
        figure(5,"models/Zombie/Fast.mdl",Vector(140-reveal*106,0,-64),
            Angle(0,180,math.sin(age)*9),1.1,power*reveal)
        figure(6,skull,Vector(45,-35,5),Angle(0,180,-15),2,power*(1-reveal))
    end
end

