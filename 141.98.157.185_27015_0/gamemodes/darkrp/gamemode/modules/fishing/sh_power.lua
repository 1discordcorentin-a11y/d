-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/fishing/sh_power.lua
Fishing.Power = Fishing.Power or {}

Fishing.Power.HackSeconds = 30
Fishing.Power.HackAccessSeconds = 60
Fishing.Power.LockpickNotifyCooldown = 10

function Fishing.Power.GetOwner(ent)
	if not IsValid(ent) then return end

	if CLIENT then
		if ent.Getowning_ent then
			local owner = ent:Getowning_ent()
			if IsValid(owner) then return owner end
		end
		return
	end

	local owner = ent.CPPIGetOwner and ent:CPPIGetOwner()
	if IsValid(owner) then return owner end
	if ent.Getowning_ent then
		owner = ent:Getowning_ent()
		if IsValid(owner) then return owner end
	end
end

Fishing.Power.HackableClasses = {
	power_generator = true,
	fishing_net = true,
}

function Fishing.AssignDeployOwner(ent, ply)
	if CLIENT or not IsValid(ent) or not IsValid(ply) then return end

	if ent.Setowning_ent then
		ent:Setowning_ent(ply)
	end
	if ent.CPPISetOwner then
		ent:CPPISetOwner(ply)
	end
	if ply.SID then
		ent.SID = ply.SID
	end

	if ent:GetClass() == "power_cable" and IsValid(ent.CableEnd) then
		if ent.CableEnd.Setowning_ent then
			ent.CableEnd:Setowning_ent(ply)
		end
		if ent.CableEnd.CPPISetOwner then
			ent.CableEnd:CPPISetOwner(ply)
		end
		if ply.SID then
			ent.CableEnd.SID = ply.SID
		end
	end
end

Fishing.Storage = Fishing.Storage or {}
Fishing.Storage.LockStaleSeconds = 30

