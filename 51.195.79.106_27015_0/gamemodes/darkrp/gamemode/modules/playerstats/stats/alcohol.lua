-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/playerstats/stats/alcohol.lua
AddCSLuaFile()

C.Name = "alcohol"
C.Base = "base_float"
C.PrintName = "Alcohol"
C.HUDLetter = "I"
C.b_replicate = true

if SERVER then

	function C:Think()
		self:Add(-0.2)
		return CurTime()+1
	end

	function C:OnChange( amt )
	end

else -- CLIENT

	function C:IsVisible()
		return false
	end

	--[[
	function C:GetColor()
		return HSVToColor(math.random(0, 360),1,1)
	end
	]]

	function C:GetText()
		local a = self:Get()

		if a > 50 then return DarkRP.getPhrase("stat_weed3")
		elseif a > 30 then return DarkRP.getPhrase("stat_weed2")
		else return DarkRP.getPhrase("stat_weed1") end
	end

	local amt_transition = 0
	--TRANSITION_TIME = 6

	hook.Add("RenderScreenspaceEffects", "alcohol", function()
		if LocalPlayer():GetNWBool("playerstats_isolated") then amt_transition = 0 return end

		local amt = LocalPlayer():GetStat"alcohol":Get()
		amt_transition = Lerp(FrameTime() * 2, amt_transition, amt)

		if amt_transition <= 0.001 then return end

		local pf = amt_transition/60
		DrawMotionBlur( 0.03, pf, 0);
	end)

	--[[
	ENT.LASTINGEFFECT = 45; --how long the high lasts in seconds


	local function shouldnt_do_that_shit(pl)
	    return pl == NULL or not pl or pl == nil or not pl:GetActiveWeapon() or pl:GetDrugz("durgz_alcohol_high_end") < CurTime()
	end

	function ENT:High(activator,caller)
		--self:Say(activator,"waitt, wait. guysss. i need to tells u abuot micrsfoft excel!11!")

		--does random stuff while higH!
		local commands = {"left", "right", "moveleft", "moveright", "attack"}
		local thing = math.random(1,3)

		local TRANSITION_TIME = self.TRANSITION_TIME;

		for i = 1,thing do
			timer.Simple(math.Rand(5,10), function()
				if activator and activator:GetDrugz("durgz_alcohol_high_end") - TRANSITION_TIME > CurTime() then
					local cmd = commands[math.random(1, #commands)]
					activator:ConCommand("+"..cmd)
					timer.Simple(1, function()
						activator:ConCommand("-"..cmd)
					end)
				end
			end)
		end

		--takes out the pistol and then shoots randomly
		local oldwep = activator:GetActiveWeapon():GetClass()



		if not oldwep then return end
		for id,wep in ipairs(activator:GetWeapons())do
			if( wep:GetClass() == "weapon_pistol" )then
				activator:SelectWeapon("weapon_pistol")
				timer.Simple(0.3, function() if shouldnt_do_that_shit(activator) then return end
					activator:ConCommand("+attack")
					timer.Simple(0.1, function() if activator == NULL or not activator or activator == nil then return end
						activator:ConCommand("-attack")
						if oldwep and oldwep != nil and oldwep != NULL and activator:Alive() then
	                        activator:SelectWeapon(oldwep)
	                    end
					end)
				end)
			end
		end
	end
	]]
end

