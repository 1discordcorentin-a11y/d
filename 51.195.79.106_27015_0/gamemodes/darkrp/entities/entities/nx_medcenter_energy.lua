-- oink.industries
-- lua source: gamemodes/darkrp/entities/entities/nx_medcenter_energy.lua
AddCSLuaFile()
local manual, oldent
if not ENT then
	oldent = ENT
	ENT = {}
	manual = true
end

ENT.PrintName = DarkRP.getPhrase("nx_medcenter_energy")

ENT.Type 			= "anim"
ENT.Base 			= "base_anim"

ENT.Spawnable 		= false
ENT.AdminOnly		= true
ENT.CanPocket = true

if SERVER then
	function ENT:Initialize()
		self:SetModel(self.Model or "models/healthvial.mdl")
		self:PhysicsInit(SOLID_VPHYSICS)
		self:SetMoveType(MOVETYPE_VPHYSICS)
		self:SetSolid(SOLID_VPHYSICS)
		self:SetUseType(SIMPLE_USE)

		local phys = self:GetPhysicsObject()
		self.DoNotDuplicate = true

		phys:Wake()
	end

	function ENT:Use( activator )
		if not IsValid(activator) or not activator:IsPlayer() then return end
		local med = activator:GetWeapon("nx_medcenter")

		if IsValid(med) and med:Clip1() <= 0 then
			med:SetClip1(1000)
			activator:EmitSound("items/itempickup.wav",50,100,0.5,CHAN_ITEM)
			self:Remove()
		else
			activator:EmitSound("player/suit_denydevice.wav",50,100,0.5,CHAN_ITEM)
		end
	end
end

if manual then
	scripted_ents.Register( ENT, "nx_medcenter_energy" )
	ENT = oldent
end

