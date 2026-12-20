-- oink.industries
-- lua source: gamemodes/darkrp/entities/entities/npc_terrorist_computer.lua
AddCSLuaFile()
ENT.Type = "anim"
ENT.PrintName = "Terrorist Levels"
ENT.Author = "roast"
ENT.Base = "base_useable_ent"
ENT.Spawnable = true
ENT.Category = "Roast"
ENT.Freeze = true

ENT.Model = "models/props/cs_office/computer.mdl"
ENT.ModelScale = 1
ENT.Name = "Terrorist Levels"
ENT.TitleOffset = 300

if SERVER then
	function ENT:Use(activator, caller)
		self:AcceptInput("Use", activator, caller, nil)
	end

	function ENT:AcceptInput(name, activator, caller, data)
		if caller.TokensSpam && caller.TokensSpam > CurTime() then
			return
		end
		caller.TokensSpam = CurTime() + 1
		if caller:isTerrorist() then
			JobLevels.SendOpenUI(caller, {"terrorist"})
		end
	end
	Cloud.NPC.Register("terrorist_computer", Vector(-3468.937500, -10975.843750, -458.875000), Angle(0, -90, 0))
end
