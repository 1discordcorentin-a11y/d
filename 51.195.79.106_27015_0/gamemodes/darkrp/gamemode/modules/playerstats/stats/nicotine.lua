-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/playerstats/stats/nicotine.lua
AddCSLuaFile()

C.Name = "nicotine"
C.Base = "base_float"
C.PrintName = "Nicotine"
C.HUDLetter = "t"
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

	function C:GetText()
		local a = self:Get()

		if a > 50 then return DarkRP.getPhrase("stat_weed3")
		elseif a > 30 then return DarkRP.getPhrase("stat_weed2")
		else return DarkRP.getPhrase("stat_weed1") end
	end

	local amt_transition = 0
	--TRANSITION_TIME = 4

	hook.Add("RenderScreenspaceEffects", "nicotine", function()
		if LocalPlayer():GetNWBool("playerstats_isolated") then amt_transition = 0 return end

		local amt = LocalPlayer():GetStat"nicotine":Get()
		amt_transition = Lerp(FrameTime() * 2, amt_transition, amt)

		if amt_transition <= 0.001 then return end

		local pf = amt_transition/60
		//DrawBloom( 0.65, pf*5, 0.40, 0.40, 1, 1, 255, 255, 255 )
		DrawSharpen(pf, 1)
	end)

	--[[
	local function DoCigarette()
		if(!DURGZ_LOST_VIRGINITY)then return; end
		local pl = LocalPlayer();
		
		
		
		if( pl:GetDrugz("durgz_cigarette_high_start") && pl:GetDrugz("durgz_cigarette_high_end") > CurTime() )then
			
			local pf = 1;
			
			
			if( pl:GetDrugz("durgz_cigarette_high_start") + TRANSITION_TIME > CurTime() )then
			
				local s = pl:GetDrugz("durgz_cigarette_high_start");
				local e = s + TRANSITION_TIME;
				local c = CurTime();
				pf = (c-s) / (e-s);
			elseif( pl:GetDrugz("durgz_cigarette_high_end") - TRANSITION_TIME < CurTime() )then
			
				local e = pl:GetDrugz("durgz_cigarette_high_end");
				local s = e - TRANSITION_TIME;
				local c = CurTime();
				pf = 1 - (c-s) / (e-s);
			end
			
			local a = pf*255;
			local say = "You smoke. Therefore you are cool."
			draw.DrawText(say, DURGZ_HUD_FONT, ScrW() / 2+1 , ScrH()*0.6+1, Color(255,255,255,a),TEXT_ALIGN_CENTER) 
			draw.DrawText(say, DURGZ_HUD_FONT, ScrW() / 2-1 , ScrH()*0.6-1, Color(255,255,255,a),TEXT_ALIGN_CENTER) 
			draw.DrawText(say, DURGZ_HUD_FONT, ScrW() / 2-1 , ScrH()*0.6+1, Color(255,255,255,a),TEXT_ALIGN_CENTER) 
			draw.DrawText(say, DURGZ_HUD_FONT, ScrW() / 2+1 , ScrH()*0.6-1, Color(255,255,255,a),TEXT_ALIGN_CENTER) 
			draw.DrawText(say, DURGZ_HUD_FONT, ScrW() / 2 , ScrH()*0.6, Color(255,9,9,255),TEXT_ALIGN_CENTER) 
		end
	end
	hook.Add("HUDPaint", "durgz_cigarette_msg", DoCigarette)
	]]
end

