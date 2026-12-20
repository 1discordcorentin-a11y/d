-- oink.industries
-- lua source: gamemodes/darkrp/entities/entities/durgz_weed/shared.lua
ENT.Type = "anim"
ENT.Base = "durgz_base"
ENT.PrintName = "LSD"
ENT.Nicknames = {"LSD", "acid", "a tab", "a few tabs", "an entire vial of LSD", "a glass of LSD"}
ENT.OverdosePhrase = {"saw God whilst on", "peed in their mouth after taking", "drank"}
ENT.Author = "Tin Huynh edited by Roast"
ENT.Spawnable = true
ENT.AdminSpawnable = true 
ENT.Information	 = "Drugzz" 
ENT.Category = "Drugs"

ENT.TRANSITION_TIME = 6

--function for high visuals

if(CLIENT)then
	local TRANSITION_TIME = ENT.TRANSITION_TIME; --transition effect from sober to high, high to sober, in seconds how long it will take etc.
	local HIGH_INTENSITY = 0.77; --1 is max, 0 is nothing at all
	
	net.Receive("Drugs.LSD", function()
		if(!DURGZ_LOST_VIRGINITY)then return; end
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
		local end_time = s + 30
		hook.Add("RenderScreenspaceEffects", "durgz_lsd_high", function()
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

			tab[ "$pp_colour_colour" ] =   1 - pf*0.3 //pf*4*HIGH_INTENSITY + 1
			tab[ "$pp_colour_brightness" ] = -pf*0.11
			tab[ "$pp_colour_contrast" ] = 1 + pf*1.62
			DrawMotionBlur( 0.03, pf*HIGH_INTENSITY, 0);
			DrawColorModify( tab )

			if pf < 0 then
				hook.Remove("RenderScreenspaceEffects", "durgz_lsd_high")
			end
		end)
	end)
end

