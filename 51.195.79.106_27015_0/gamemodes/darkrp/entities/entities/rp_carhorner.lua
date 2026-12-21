-- oink.industries
-- lua source: gamemodes/darkrp/entities/entities/rp_carhorner.lua
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "carhorny"
ENT.AdminSpawnable = true

if SERVER then
	function ENT:Initialize()
		self:SetModel("models/props/de_nuke/emergency_lighta.mdl")
		--self:SetUseType(SIMPLE_USE)
		self:SetMoveType(MOVETYPE_NONE)
		--self:SetSolid(SOLID_VPHYSICS)
		--self:PhysicsInit(SOLID_VPHYSICS)
	end

	function ENT:KeyValue( key, value )
		if key == "doortarget" then
			self.doortarget = value
		elseif key == "radius" then
			self.radius = tonumber(value)
		end
	end

	local detectors
	hook.Add("CarHorn", "rp_carhorner", function(car, pl)
		if car.team == TEAM_POLICE or pl:isCP() then
			detectors = detectors or ents.FindByClass("rp_carhorner")
			for k, detector in next, detectors do
				if car:GetPos():Distance(detector:GetPos()) <= (detector.radius or 512) then
					detector.targets = detector.targets or ents.FindByName(detector.doortarget or "adkads")
					detector:TriggerOutput("OnHorn")
					for k, v in next, detector.targets do
						v:Fire("toggle")
					end
				end
			end
		end
	end)
end
