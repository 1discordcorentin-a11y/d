-- oink.industries
-- lua source: gamemodes/darkrp/entities/entities/npc_terrorist_talents.lua
AddCSLuaFile()
ENT.Type = "anim"
ENT.PrintName = "Terrorist Talents"
ENT.Author = "roast"
ENT.Base = "base_useable_ent"
ENT.Spawnable = true
ENT.Category = "Roast"
ENT.Freeze = true

ENT.Model = "models/props_lab/monitor01a.mdl"
ENT.ModelScale = 1
ENT.Name = "Terrorist Talents"
ENT.TitleOffset = 420

if SERVER then
	function ENT:AcceptInput(name, activator, caller, data)
		if caller.TokensSpam && caller.TokensSpam > CurTime() then
			return
		end
		caller.TokensSpam = CurTime() + 1
		if caller:isTerrorist() then
			Terrorist.TalentMenu(caller)
		end
	end
	Cloud.NPC.Register("terrorist_talents", Vector(-3531.875000, -10980.531250, -445.375000), Angle(5.433, -90, 0))
end
