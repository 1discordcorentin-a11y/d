-- oink.industries
-- lua source: gamemodes/darkrp/entities/entities/npc_mayor_computer.lua
AddCSLuaFile()
ENT.Type = "anim"
ENT.PrintName = "Mayor Computer"
ENT.Author = "roast"
ENT.Base = "base_useable_ent"
ENT.Spawnable = true
ENT.Category = "Roast"
ENT.Freeze = true

ENT.Model = "models/props/cs_office/computer_monitor.mdl"
ENT.ModelScale = 1
ENT.Name = "Mayor"
ENT.TitleOffset = 320
ENT.CanHack = true

if SERVER then
	util.AddNetworkString("Mayor.Menu")
	function ENT:Use(activator, caller)
		self:AcceptInput("Use", activator, caller, nil)
	end

	function ENT:AcceptInput(name, activator, caller, data)
		if caller.TokensSpam && caller.TokensSpam > CurTime() then
			return
		end
		caller.TokensSpam = CurTime() + 1
		if caller:isTerrorist() && !CP.MayorHacked then
			-- Restore original flow: allow E-use to start the hack while still requiring a cracker.
			if caller.HasWeapon and caller:HasWeapon("3d2dcracker_weapon") then
				self:Hack(caller)
			else
				DarkRP.NotifyWithID(caller, "You must use a keypad cracker to hack this.", "Terrorist")
			end
			return
		end
		if caller:isCP() && CP.MayorHacked && !self.StopHackInProgress && (!IsValid(self.Hacker) || self.Hacker != caller) then
			self.StopHackInProgress = true
			DarkRP.NotifyWithID(caller, "Removing the virus....", "CP")
			TimedAction.Start(caller, 10, "Terrorist.StopHack", self:GetPos(), function()
				self:EndHack()
				hook.Run("Mayor.Restored", caller)
				DarkRP.NotifyWithID(caller, "You restored the CP main frame.", "CP")
				self.StopHackInProgress = false
			end, function()
				self.StopHackInProgress = false
			end)
			return
		end
		if (caller:isMayor() && !CP.MayorHacked) || (caller:isTerrorist() && CP.MayorHacked) then
			net.Start("Mayor.Menu")
				net.WriteBool(CP.MayorHacked)
			net.Send(caller)
		end
	end

	function ENT:EndHack()
		CP.MayorHacked = false				
	end

	function ENT:Hack(caller)
		if caller:isTerrorist() && !CP.MayorHacked && !self.HackInProgress then
			if CP.MayorNextHack && CP.MayorNextHack > CurTime() then
				DarkRP.NotifyWithID(caller, "You must wait " .. Cloud.TimeLeftString(CP.MayorNextHack - CurTime()) .. " before hacking again.", "Terrorist")
				return
			end
			local speed = hook.Run("Terrorist.HackSpeed", caller) || 10
			self.HackInProgress = true
			TimedAction.Start(caller, speed, "Terrorist.Hack", self:GetPos(), function()
				self.Hacker = caller
				CP.MayorHacked = true
				self.HackInProgress = false
				net.Start("Mayor.Menu")
					net.WriteBool(CP.MayorHacked)
				net.Send(caller)
				timer.Simple(900, function()
					self:EndHack()
					if IsValid(caller) then
						DarkRP.NotifyWithID(caller, "CP mainframe is rebooting...", "Terrorist")
					end
				end)
				CP.MayorNextHack = CurTime() + (Cloud.TestMode && 10 || 1020)
				hook.Run("Mayor.Hacked", caller)
				DarkRP.NotifyWithID(caller, "You have 15 minutes before the CP mainframe reboots.", "Terrorist")
				DarkRP.NotifyWithID(Cloud.GetCPs(), "The mayors computer has been hacked! Go and use it to restore it.", "CP")
			end, function()
				self.HackInProgress = false
			end)
		end
	end
	Cloud.NPC.Register("mayor_computer", Vector(-3259.750000, 817.187500, 98.781250), Angle(0, 90, 0))
end
