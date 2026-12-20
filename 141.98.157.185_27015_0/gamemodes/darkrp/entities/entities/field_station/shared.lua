-- oink.industries
-- lua source: gamemodes/darkrp/entities/entities/field_station/shared.lua
ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Field Station"
ENT.Author = "Cloud Gaming"
ENT.Category = "Cloud Gaming"
ENT.Spawnable = false
ENT.AdminSpawnable = false
ENT.AutomaticFrameAdvance = true
ENT.PhysgunDisabled = true
ENT.DisableDuplicator = true
ENT.m_tblToolsAllowed = {}

ENT.Model = "models/cg/medic/field_station.mdl"
ENT.Radius = 150
ENT.UpgradedRadius = 200
ENT.HealInterval = 0.25
ENT.UpgradedHealInterval = 1 / 6
ENT.HealCap = 100
ENT.UpgradedArmorCap = 125
ENT.HeightLimit = 72
ENT.OtherPatients = 1
ENT.UpgradedOtherPatients = 3
ENT.MaxCharge = 500
ENT.UpgradedMaxCharge = 750
ENT.RefillDelay = 180
ENT.UpgradedRefillDelay = 90
ENT.UnfoldTime = 1.5
ENT.LightsOnTime = 1.29
ENT.PackTime = 1
ENT.Lifetime = 90
ENT.UpgradedLifetime = 150
ENT.MaxOwnerDistance = 1000
ENT.StationHealth = 200
ENT.UpgradedStationHealth = 350
ENT.DamagedHealth = 75
ENT.ForceFieldHealth = 500
ENT.ForceFieldRadius = 32
ENT.ForceFieldEffectGap = 1 / 15
ENT.RebuildDelay = 120
ENT.Segments = 5

local STATION = ENT

local function AddSound(name, file, volume, level, pitch)
	sound.Add({name = name, channel = CHAN_AUTO, volume = volume, level = level, pitch = pitch || {97, 103}, sound = "cg/medic/" .. file})
end

AddSound("FieldStation.Draw", "fs_draw.wav", 0.8, 60)
AddSound("FieldStation.Switch", "fs_switch.wav", 0.8, 60)
AddSound("FieldStation.Swing", "fs_swing.wav", 0.6, 60, {90, 100})
AddSound("FieldStation.Thunk", "fs_thunk.wav", 0.9, 70)
AddSound("FieldStation.Latch", "fs_latch.wav", 0.8, 65)
AddSound("FieldStation.Lid", "fs_lid.wav", 0.8, 65)
AddSound("FieldStation.Mast", "fs_mast.wav", 0.7, 65, {95, 110})
AddSound("FieldStation.PowerUp", "fs_powerup.wav", 0.8, 65)
AddSound("FieldStation.PowerDown", "fs_powerdown.wav", 0.8, 65)

DarkRP.AddNotifyType("Medic", Color(70, 220, 140))

function ENT:SetupDataTables()
	self:NetworkVar("Entity", 0, "owning_ent")
	self:NetworkVar("Int", 0, "Charge")
	self:NetworkVar("Int", 1, "Capacity")
	self:NetworkVar("Float", 0, "RefillAt")
	self:NetworkVar("Float", 1, "SpawnTime")
	self:NetworkVar("Float", 2, "PackAt")
	self:NetworkVar("Float", 3, "RingRadius")
	self:NetworkVar("Bool", 0, "Damaged")
	self:NetworkVar("Bool", 1, "ForceField")
end

function ENT:IsUnfolded()
	return CurTime() >= self:GetSpawnTime() + self.UnfoldTime
end

function ENT:IsWorking()
	return self:IsUnfolded() && self:GetPackAt() <= 0 && self:GetCharge() > 0
end

function ENT.IsMedicTeam(team)
	return team == TEAM_BATTLEMEDIC || team == TEAM_SWATM
end

function ENT.LitSegments(charge, capacity)
	if capacity <= 0 then return 0 end
	return math.Clamp(math.ceil(charge * STATION.Segments / capacity), 0, STATION.Segments)
end

function ENT.IsGroundTrace(trace)
	return trace.Hit && trace.HitNormal.z > 0.7 && !trace.Entity:IsPlayer()
end

function ENT.HasRoom(ground, mins, maxs)
	local start = ground + Vector(0, 0, 2)
	local trace = util.TraceHull({start = start, endpos = start, mins = mins, maxs = maxs, mask = MASK_SOLID})
	return !trace.Hit
end

function ENT.FindGroundSpot(owner, reach, mins, maxs)
	local eye = owner:GetShootPos()
	local aim = owner:GetAimVector()
	local trace = util.TraceLine({start = eye, endpos = eye + aim * reach, filter = owner, mask = MASK_SOLID})
	local ground = STATION.IsGroundTrace(trace) && trace.HitPos
	if !ground then
		local flat = Vector(aim.x, aim.y, 0)
		flat:Normalize()
		local probe = trace.Hit && trace.HitPos - aim * 16 || eye + flat * reach * 0.6
		local down = util.TraceLine({start = probe, endpos = probe - Vector(0, 0, reach), filter = owner, mask = MASK_SOLID})
		ground = STATION.IsGroundTrace(down) && down.HitPos
	end
	if !ground || !STATION.HasRoom(ground, mins, maxs) then return end
	return ground, Angle(0, owner:EyeAngles().y - 90, 0)
end

