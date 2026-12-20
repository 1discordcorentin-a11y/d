-- oink.industries
-- lua source: gamemodes/darkrp/entities/entities/durgz_pcp/shared.lua
ENT.Type = "anim"
ENT.Base = "durgz_base"
ENT.PrintName = "PCP"
ENT.Nicknames = {"PCP"}
ENT.OverdosePhrase = {"overdosed on", "was like \"HOLY SHIT I THINK I CAN PUNCH THROUGH THIS WALL WITH MY DICK GUYS CHECK ME OUT\" while on" }
ENT.Author = "Jared DeVries edited by Roast"
ENT.Spawnable = true
ENT.AdminSpawnable = true 
ENT.Information	 = "GODLIKE!!!" 
ENT.Category = "Drugs"
ENT.TRANSITION_TIME = 150

--function for high visuals

if(CLIENT)then
	local TRANSITION_TIME = ENT.TRANSITION_TIME; --transition effect from sober to high, high to sober, in seconds how long it will take etc.
	local HIGH_INTENSITY = 0.40; --1 is max, 0 is nothing at all
	
	net.Receive("Drugs.PCP", function()
		local tab = {}
		tab[ "$pp_colour_addr" ] = 0
		tab[ "$pp_colour_addg" ] = 0
		tab[ "$pp_colour_addb" ] = 0
		//tab[ "$pp_colour_brightness" ] = 0
		//tab[ "$pp_colour_contrast" ] = 1
		tab[ "$pp_colour_mulr" ] = 0
		tab[ "$pp_colour_mulg" ] = 0
		tab[ "$pp_colour_mulb" ] = 0
		local s = CurTime()
		local end_time = s + 180
		hook.Add("RenderScreenspaceEffects", "durgz_pcp_high", function()
			local e
			local c = CurTime();
			local pf
			if c > end_time then
				e = s - TRANSITION_TIME
				pf = (c-s) / (e-s);
			else
				e = s + TRANSITION_TIME;
				pf = 1 - (c-s) / (e-s);
			end

			tab[ "$pp_colour_colour" ] =   1 + pf*1
			tab[ "$pp_colour_brightness" ] = -pf*0.19
			tab[ "$pp_colour_contrast" ] = 1 + pf*5.31
			DrawBloom(0.65, (pf^2)*0.1, 9, 9, 4, 7.7,255,255,255)
			DrawColorModify( tab )
			if pf < 0 then
				hook.Remove("RenderScreenspaceEffects", "durgz_pcp_high")
			end
		end)
	end)
end


