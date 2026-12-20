-- oink.industries
-- lua source: gamemodes/darkrp/entities/entities/shield_projector/shared.lua
ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Shield Projector"
ENT.Author = "Cloud Gaming"
ENT.Category = "Cloud Gaming"
ENT.Spawnable = false
ENT.AdminSpawnable = false
ENT.PhysgunDisabled = true
ENT.DisableDuplicator = true
ENT.m_tblToolsAllowed = {}

ENT.Model = "models/cg/medic/shield_dome.mdl"
ENT.SpikeModel = "models/cg/medic/shield_projector.mdl"
ENT.Radius = 120
ENT.ShieldHealth = 2000
ENT.UpgradedShieldHealth = 3000
ENT.StrainFraction = 0.25
ENT.Lifetime = 30
ENT.UpgradedLifetime = 90
ENT.Cooldown = Cloud.QAMode && 10 || 240
ENT.UpgradedCooldown = 180
ENT.DeployTime = 0.9
ENT.GrowDelay = 0.4
ENT.GrowTime = 1
ENT.SinkTime = 1.25
ENT.BurnoutTime = 0.8
ENT.RemoveDelay = 1.5
ENT.HitEffectsPerSecond = 15
ENT.TimedSounds = {{0.27, "ShieldProjector.Open"}, {0.4, "ShieldProjector.DomeUp"}, {1.4, "ShieldProjector.Hum"}}

local function AddSound(name, file, volume, level, pitch, channel)
	sound.Add({name = name, channel = channel || CHAN_AUTO, volume = volume, level = level, pitch = pitch || {97, 103}, sound = "cg/medic/" .. file})
end

AddSound("ShieldProjector.Draw", "sp_draw.wav", 0.8, 60)
AddSound("ShieldProjector.SpinUp", "sp_spinup.wav", 0.6, 60, {95, 110})
AddSound("ShieldProjector.Ring", "sp_ring.wav", 0.9, 60)
AddSound("ShieldProjector.Swing", "fs_swing.wav", 0.6, 60, {82, 90})
AddSound("ShieldProjector.Bite", "sp_bite.wav", 1, 75)
AddSound("ShieldProjector.Open", "sp_open.wav", 0.8, 70)
AddSound("ShieldProjector.DomeUp", "sp_domeup.wav", 0.9, 80, {88, 92})
AddSound("ShieldProjector.Hum", "sp_hum.wav", 0.6, 70, {100, 100}, CHAN_STATIC)
AddSound("ShieldProjector.Crackle", "sp_crackle.wav", 0.7, 70, {100, 100}, CHAN_STATIC)
AddSound("ShieldProjector.Shatter", "sp_shatter.wav", 1, 85)
AddSound("ShieldProjector.PowerDown", "sp_powerdown.wav", 0.8, 70)
AddSound("ShieldProjector.Sink", "sp_sink.wav", 0.9, 75)

function ENT:SetupDataTables()
	self:NetworkVar("Entity", 0, "owning_ent")
	self:NetworkVar("Float", 0, "StartTime")
	self:NetworkVar("Float", 1, "EndTime")
	self:NetworkVar("Float", 2, "Duration")
	self:NetworkVar("Bool", 0, "Strained")
	self:NetworkVar("Bool", 1, "Broken")
end

function ENT:IsEnding()
	return self:GetEndTime() > 0
end

function ENT.IsBattleMedicTeam(team)
	return team == TEAM_BATTLEMEDIC
end

