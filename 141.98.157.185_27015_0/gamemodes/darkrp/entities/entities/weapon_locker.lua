-- oink.industries
-- lua source: gamemodes/darkrp/entities/entities/weapon_locker.lua
AddCSLuaFile()
ENT.Type = "anim"
ENT.PrintName = "Mission Entity"
ENT.Author = "roast"
ENT.Base = "base_useable_ent"
ENT.Spawnable = true
ENT.Category = "Roast"
ENT.Freeze = true
ENT.Name = "Terrorist Supplies"
ENT.TitleOffset = 350
ENT.WeaponCount = 0
ENT.WeaponClass = "m9k_ak47"

ENT.Model = "models/items/ammocrate_ar2.mdl"

if SERVER then
	function ENT:AcceptInput(name, activator, caller, data)
		if caller.TokensSpam && caller.TokensSpam > CurTime() then
			return
		end
		caller.TokensSpam = CurTime() + 1
		if self.WeaponCount < 1 then
			DarkRP.NotifyWithID(caller, "Empty.", "Terrorist")
			return
		end
		if Terrorist.ActiveMission.status && table.HasValue(Terrorist.ActiveMission.joined, caller) then
			if !Terrorist.ActiveMission.GotWeapon then
				Terrorist.ActiveMission.GotWeapon = {}
			end
			if Terrorist.ActiveMission.GotWeapon[caller] then 
				DarkRP.NotifyWithID(caller, "You already got your weapon.", "Terrorist")
				return 
			end
			caller:Give(self.WeaponClass)
			Terrorist.ActiveMission.GotWeapon[caller] = true
		end
	end
end
