-- oink.industries
-- lua source: addons/gmodrp_content/lua/effects/dubstep_wub_effect/init.lua
/*============================================================================================

    DubstepGun Addon-recoded: Created By Auzlex

    Under the copyright (C) protection of DMCA.

    My Terms are simply are:

    You can edit and learn the code freely however you shall not claim or be proud for any
    additional modificaitons to the current script, doing so i will have to take serious action of
    punching your face in or simply hunting you and your scripted modified version of this mod like a raccoon in the woods.

    Anyways you will not learn anything from just looking and copying bits of code, I suggest you
    attemp to make a addon/mod that is 100% made by you and that you can be proud of it without the
    shame of using someone else code, in other words learn by building up your skill.

    You shall not:

        - Re-upload to another site or workshop even spamming the description of who oringally made it and a link to the orignal addon.
        - Claim that you made any bit of this script.

    Final and last statement JUST DONT STEAL ANYTHING, and thank you for your great time for reading all
    of this.

============================================================================================*/

local matBulge2 = Material("effects/dsgun/refract_ring") //effects/dsgun/
local matBulge 	= Material("Effects/freeze_unfreeze")
local matBulge3 = Material( "particle/warp_ripple" )

local lighteffect = CreateClientConVar( "cl_dubstepgun_wub_light", "0", true, false )

function EFFECT:Init(data)

    self.Position = data:GetOrigin()
    self.Normal = data:GetNormal()
    self.Ent = data:GetEntity()
    self.KillTime = CurTime() + 0.65
    self:SetRenderBoundsWS(self.Position + Vector()*280,self.Position - Vector()*280)

    timer.Simple( 0.1, function()

    if self.Normal == nil then return end

    local ang = self.Normal:Angle():Right():Angle() -- D :
    local emitter = ParticleEmitter(self.Position)

    /*for i=1,30 do
        local vec = (self.Normal + 1.2*VectorRand()):GetNormalized()
        local particle = emitter:Add("sprites/glow04_noz", self.Position + math.Rand(3,30)*vec)
        particle:SetVelocity(math.Rand(700,800)*vec)
        particle:SetDieTime(math.Rand(0.8,1))
        particle:SetStartAlpha(150)
        particle:SetStartSize(100)
        particle:SetEndSize(0)
        particle:SetStartLength(50)
        particle:SetEndLength(0)
        particle:SetColor( 70*math.sin(RealTime()*3)+180, 120*math.sin(RealTime()/3)+180, 50*math.cos(RealTime()+3)+180 )//SetColor(255,255,255)
        particle:SetGravity(Vector(0,0,-400))
        particle:SetAirResistance(5)
        particle:SetCollide(true)
        particle:SetBounce(0.9)
    end*/

    local size = 270
    local Low, High = Vector( -size, -size, -size ), Vector( size, size, size*2 )//self:WorldSpaceAABB()

    for i=1, 25 do --don't fuck with this or you FPS dies
                local vPos = self.Position + Vector(math.random(Low.x,High.x), math.random(Low.y,High.y), math.random(Low.z,High.z))
                /*local particle = emitter:Add("effects/strider_muzzle", vPos)
                if (particle) then
                        particle:SetColor(60,20,60,0)//
                        particle:SetVelocity(Vector(0,0,-10))
                        particle:SetLifeTime(0)
                        particle:SetDieTime(1)
                        particle:SetStartAlpha(255)
                        particle:SetEndAlpha(0)
                        particle:SetStartSize(10)
                        particle:SetEndSize(0)
                        particle:SetRoll(math.random(0, 360))
                        particle:SetRollDelta(0)
                        particle:SetAirResistance(100)
                        particle:SetCollide(true)
                        particle:SetGravity(Vector(0, 0, -1500))
                        particle:SetBounce(0.3)
                end*/
                local particle = emitter:Add("/effects/laser_tracer", vPos + Vector( 0, 0, 15 ))
                if (particle) then
                        particle:SetColor(120,80,220,128)
                        particle:SetVelocity(Vector(0,0,-1))
                        particle:SetLifeTime(0)
                        particle:SetDieTime(4)
                        particle:SetStartAlpha(0)
                        particle:SetEndAlpha(255)
                        particle:SetStartSize(5)
                        particle:SetStartLength(90)
                        particle:SetEndSize(0)
                        particle:SetEndLength(200)
                        particle:SetRoll( 0 ) //math.random(0, 360)
                        particle:SetRollDelta(0)
                        particle:SetAirResistance(90)
                        particle:SetGravity(Vector(0, 0, -450))
                        particle:SetBounce(0.3)
                end
                local particles = emitter:Add("/effects/laser_tracer", vPos + Vector( 0, 0, 10 ))
                if (particles) then
                        particles:SetColor(60,20,220,128)
                        particles:SetVelocity(Vector(0,0,-1))
                        particles:SetLifeTime(0)
                        particles:SetDieTime(4)
                        particles:SetStartAlpha(0)
                        particles:SetEndAlpha(255)
                        particles:SetStartSize(5)
                        particles:SetStartLength(90)
                        particles:SetEndSize(0)
                        particles:SetEndLength(200)
                        particles:SetRoll( 0 ) //math.random(0, 360)
                        particles:SetRollDelta(0)
                        particles:SetAirResistance(90)
                        particles:SetGravity(Vector(0, 0, -450))
                        particles:SetBounce(0.3)
                end
                local particle2 = emitter:Add("/effects/laser_tracer", vPos)
                if (particle2) then
                        particle2:SetColor(60,0,160,128)
                        particle2:SetVelocity(Vector(0,0,-1))
                        particle2:SetLifeTime(0)
                        particle2:SetDieTime(4)
                        particle2:SetStartAlpha(0)
                        particle2:SetEndAlpha(255)
                        particle2:SetStartSize(5)
                        particle2:SetStartLength(100)
                        particle2:SetEndSize(0)
                        particle2:SetEndLength(200)
                        particle2:SetRoll( 0 ) //math.random(0, 360)
                        particle2:SetRollDelta(0)
                        particle2:SetAirResistance(100)
                        particle2:SetGravity(Vector(0, 0, -500))
                        particle2:SetBounce(0.3)
                end
                local particle3 = emitter:Add("/effects/laser_tracer", vPos + Vector( 0, 0, 0 ))
                if (particle3) then
                        particle3:SetColor(220,20,60,128)
                        particle3:SetVelocity(Vector(0,0,-1))
                        particle3:SetLifeTime(0)
                        particle3:SetDieTime(4)
                        particle3:SetStartAlpha(0)
                        particle3:SetEndAlpha(255)
                        particle3:SetStartSize(5)
                        particle3:SetStartLength(80)
                        particle3:SetEndSize(0)
                        particle3:SetEndLength(150)
                        particle3:SetRoll( 0 ) //math.random(0, 360)
                        particle3:SetRollDelta(0)
                        particle3:SetAirResistance(80)
                        particle3:SetGravity(Vector(0, 0, -500))
                        particle3:SetBounce(0.3)
                end
                //Msg("Bounding Radius: " .. self.mag .. "\n");
        end

    /*for i=1,15 do
        ang:RotateAroundAxis(self.Normal,math.Rand(0,360))
        local vec = ang:Forward()
        local particle = emitter:Add("particle/particle_smokegrenade", self.Position + math.Rand(5,20)*vec)
        particle:SetVelocity(math.Rand(600,1200)*vec)
        particle:SetDieTime(math.Rand(2.5,3))
        particle:SetStartAlpha(math.Rand(16,25))
        particle:SetStartSize(math.Rand(40,50))
        particle:SetEndSize(math.Rand(70,80))
        particle:SetColor( 255, 0, 255 )//SetColor( 255, 241, 232 )
        particle:SetAirResistance(600)
    end

    for i=1,10 do
        local vec = (self.Normal + 0.6*VectorRand()):GetNormalized()
        local particle = emitter:Add("particle/particle_smokegrenade", self.Position + math.Rand(5,20)*vec)
        particle:SetVelocity(math.Rand(1000,1500)*vec)
        particle:SetDieTime(math.Rand(2.5,3))
        particle:SetStartAlpha(math.Rand(16,25))
        particle:SetStartSize(math.Rand(40,60))
        particle:SetEndSize(math.Rand(80,90))
        particle:SetColor( 100, 160, 255 )//SetColor(255,241,232)
        particle:SetGravity(Vector(0,0,100))
        particle:SetAirResistance(500)
    end*/

    emitter:Finish()

    if lighteffect:GetInt() == 1 then

        local dlight = DynamicLight(math.random(2048,4096)) --This works for some reason.  Don't ask.
        dlight.Pos = self.Position
        dlight.Size = 5000
        dlight.DieTime = CurTime() + 0.2
        dlight.r = 70*math.sin(RealTime()*3)+180
        dlight.g = 120*math.sin(RealTime()/3)+180
        dlight.b = 50*math.cos(RealTime()+3)+180
        dlight.Brightness = 1//1
        dlight.Decay = 1000

    end

    end )

end


function EFFECT:Think()


    if CurTime() > self.KillTime then return false end
    return true

end


function EFFECT:Render()

    local invintrplt = (self.KillTime - CurTime())/0.15
    local intrplt = 1 - invintrplt

    local size = 200 + 200*intrplt

    self:SetRenderBoundsWS(self.Position + Vector()*size,self.Position - Vector()*size)

    matBulge:SetFloat("$refractamount", math.sin(0.5*invintrplt*math.pi)*0.16)
    render.SetMaterial(matBulge)
    render.UpdateRefractTexture()
    render.DrawSprite(self.Position,size,size,Color(70*math.sin(RealTime()*3)+180, 120*math.sin(RealTime()/3)+180, 50*math.cos(RealTime()+3)+180, 150*invintrplt))

    local invintrplt = (self.KillTime - CurTime())/0.65
    local intrplt = 1 - invintrplt

    local size = 200 + 50*intrplt*10

    self:SetRenderBoundsWS(self.Position + Vector()*size,self.Position - Vector()*size)

    matBulge2:SetFloat("$refractamount", math.sin(0.5*invintrplt*math.pi)*0.16)
    render.SetMaterial(matBulge2)
    render.UpdateRefractTexture()
    render.DrawSprite(self.Position,size,size,Color( 255, 255, 255,150*invintrplt))

    /*matBulge3:SetFloat("$refractamount", math.sin(0.5*invintrplt*math.pi)*0.16)
    render.SetMaterial(matBulge3)
    render.UpdateRefractTexture()
    render.DrawSprite(self.Position,size,size,Color( 255, 255, 255,150*invintrplt))*/

end

