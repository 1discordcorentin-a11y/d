-- oink.industries
-- lua source: gamemodes/darkrp/entities/entities/durgz_alcohol/shared.lua
ENT.Type = "anim"
ENT.Base = "durgz_base"
ENT.PrintName = "Alcohol"
ENT.Nicknames = {
    "booze", "beer", "alcohol", "Bud Light", "Coors Light", "Miller Light",
    "shitty light beer", "frat juice", "water"
}
ENT.OverdosePhrase = {"i dont feel good dudez", "yo it litttt", "wtf", "someone help i seek medical attention", "hey guys want to play gmod"}
ENT.Author = "Phillip Penrose and edited by Roast"
ENT.Category = "Drugs"
ENT.Spawnable = true
ENT.AdminSpawnable = true 
ENT.Information	 = "Drink your troubles away... Just kidding, this is light beer. You won't even get a buzz." 

ENT.TRANSITION_TIME = 6

if(CLIENT)then
	
	local TRANSITION_TIME = ENT.TRANSITION_TIME; --transition effect from sober to high, high to sober, in seconds how long it will take etc.
	local HIGH_INTENSITY = 1; --1 is max, 0 is nothing at all

	net.Receive("Drugs.Alcohol", function()
		local s = CurTime()
		local end_time = s + 45
		hook.Add("RenderScreenspaceEffects", "durgz_alcohol_high", function()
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
			DrawMotionBlur( 0.03, pf*HIGH_INTENSITY, 0);	

			if pf < 0 then
				hook.Remove("RenderScreenspaceEffects", "durgz_alcohol_high")
			end
		end)
	end)
	
end

