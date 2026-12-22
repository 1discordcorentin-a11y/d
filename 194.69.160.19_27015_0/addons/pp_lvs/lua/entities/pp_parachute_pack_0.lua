-- oink.industries
-- lua source: addons/pp_lvs/lua/entities/pp_parachute_pack.lua
AddCSLuaFile()
ENT.Type="anim"
ENT.Base="base_anim"
ENT.PrintName="Parachute"
ENT.Spawnable=false
ENT.IsPredictedEnt=true
ENT.DoNotDuplicate=true
function ENT:SetupDataTables()
    self:NetworkVar("String",0,"SlotName")
    self:NetworkVar("Entity",0,"ControllingPlayer")
end
function ENT:Initialize()
    self:SetModel("models/props_junk/cardboard_box004a.mdl")
    self:SetMoveType(MOVETYPE_NONE) self:SetSolid(SOLID_NONE) self:DrawShadow(false)
    if SERVER then self:SetSlotName("utility_pack") end
end
function ENT:Draw() end
if SERVER then
    function ENT:Attach(p,forced)
        if not IsValid(p) or not p:IsPlayer() or IsValid(self:GetControllingPlayer()) then return false end
        local old=p:GetNW2Entity("utility_pack")
        if IsValid(old) and old~=self then
            if not forced then return false end
            old:Remove()
        end
        self:SetControllingPlayer(p) self:SetOwner(p) self:SetParent(p)
        self:SetLocalPos(vector_origin) self:SetTransmitWithParent(true)
        p:SetNW2Entity("utility_pack",self) p:DeleteOnRemove(self)
		p.PPParachutePack = self
		p:SetNWBool("PP_ParachuteEquipped", true)
        return true
    end
    function ENT:Think()
        local p=self:GetControllingPlayer()
		if IsValid(p) then
			if not p:Alive() or p:GetNW2Entity("utility_pack") ~= self or self:GetOwner() ~= p then
				self:Remove()
				return
			end
			if p.PPParachutePack ~= self then
				p.PPParachutePack = self
				p:SetNWBool("PP_ParachuteEquipped", true)
			end
		end
        self:NextThink(CurTime()+.25) return true
    end
    function ENT:OnRemove()
        local p=self:GetControllingPlayer()
		if not IsValid(p) then return end
		if p:GetNW2Entity("utility_pack") == self then p:SetNW2Entity("utility_pack", NULL) end
		if p.PPParachutePack ~= self then return end

		p.PPParachutePack = nil
		p:SetNWBool("PP_ParachuteEquipped", false)
		if PPAirMobility then PPAirMobility.CloseParachute(p) end
    end
end

