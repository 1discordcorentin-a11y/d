-- oink.industries
-- lua source: addons/pp_events/lua/entities/mw_infil_flare_thrown/shared.lua
ENT.Base = "base_gmodentity"
ENT.Type = "anim"
ENT.Spawnable = false
ENT.RenderGroup = RENDERGROUP_TRANSLUCENT
ENT.Model = "models/items/flare.mdl"
ENT.Sound = "mw_infil/iw8_tactical_insert_lp.wav"

function ENT:Initialize()
    self:SetModel(self.Model)
    if CLIENT then return end
    local recipients=RecipientFilter()
    recipients:AddAllPlayers()
    self.PlayedSound=CreateSound(self,self.Sound,recipients)
    if self.PlayedSound then self.PlayedSound:PlayEx(math.Clamp(tonumber(self.Vol) or .35,0,1),100) end
end

function ENT:OnRemove()
    if self.PlayedSound then self.PlayedSound:Stop() end
end

function ENT:Think()
    if SERVER then return end
    if self:WaterLevel()>2 then return end
    if (self.NextSmoke or 0)>CurTime() then return end
    self.NextSmoke=CurTime()+.08
    local emitter=ParticleEmitter(self:GetPos())
    if not emitter then return end
    local smoke=emitter:Add("particles/smokey",self:GetPos())
    if smoke then
        smoke:SetVelocity(VectorRand()*25+self:GetAngles():Right()*100)
        smoke:SetGravity(Vector(0,0,2000))
        smoke:SetDieTime(math.Rand(.5,1))
        smoke:SetStartAlpha(255)
        smoke:SetEndAlpha(0)
        smoke:SetStartSize(0)
        smoke:SetEndSize(50)
        smoke:SetRoll(math.Rand(-180,180))
        smoke:SetColor(255,140,140)
        smoke:SetAirResistance(150)
        smoke:SetLighting(false)
        smoke:SetCollide(false)
    end
    emitter:Finish()
end

