-- oink.industries
-- lua source: gamemodes/darkrp/entities/entities/npc_cp_computer.lua
AddCSLuaFile()
ENT.Type = "anim"
ENT.PrintName = "CP Computer"
ENT.Author = "roast"
ENT.Base = "base_useable_ent"
ENT.Spawnable = true
ENT.Category = "Roast"
ENT.Freeze = true

ENT.Model = "models/props_combine/combine_intmonitor001.mdl"
ENT.ModelScale = 1
ENT.Name = "Civil Protection"

if SERVER then
	function ENT:Use(activator, caller)
		self:AcceptInput("Use", activator, caller, nil)
	end

	function ENT:AcceptInput(name, activator, caller, data)
		if caller.TokensSpam && caller.TokensSpam > CurTime() then
			return
		end
		caller.TokensSpam = CurTime() + 1
		if caller:isCP() then
			JobLevels.SendOpenUI(caller, {"police", "swat", "swat_medic"})
		end
	end
	Cloud.NPC.Register("cp_computer", Vector(-2388.093750, 1093.312500, 56.531250), Angle(1.884, 0, 0))
end
