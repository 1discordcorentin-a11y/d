-- oink.industries
-- lua source: addons/pp_lvs/lua/entities/pp_parachute_canopy.lua
AddCSLuaFile()
ENT.Type="anim"
ENT.Base="base_anim"
ENT.Spawnable=false
ENT.DoNotDuplicate=true
function ENT:Initialize()
    self:SetModel("models/props_survival/parachute/chute.mdl")
    self:SetMoveType(MOVETYPE_NONE) self:SetSolid(SOLID_NONE)
end
function ENT:Think()
    local p=self:GetOwner()
    if not IsValid(p) or not p:Alive() or not p:GetNWBool("pt_parachute",false) then
        if SERVER then self:Remove() end
        return
    end
    self:SetPos(p:GetPos()) self:SetAngles(Angle(0,p:EyeAngles().y-90,0))
    if SERVER then self:NextThink(CurTime()) return true end
end
function ENT:Draw()
    local p=self:GetOwner()
    if not IsValid(p) or not p:GetNWBool("pt_parachute",false) then return end
    self:SetRenderOrigin(p:GetPos()) self:SetRenderAngles(Angle(0,p:EyeAngles().y-90,0))
    self:DrawModel()
end

