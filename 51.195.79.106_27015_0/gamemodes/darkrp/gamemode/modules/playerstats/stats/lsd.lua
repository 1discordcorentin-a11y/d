-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/playerstats/stats/lsd.lua
AddCSLuaFile()

C.Name = "lsd"
C.Base = "base_float"
C.PrintName = "LSD"
C.HUDLetter = "e"
C.b_replicate = true

if SERVER then

	function C:Think()
		self:Add(-0.2)
		return CurTime()+1
	end

	function C:OnChange( amt )
		--print(self:Get())

		if self:Get() > 30 then
			--self.player:SetDSP(11)
			self.player.druggedHearing = true
		elseif self.player.druggedHearing then
			--self.player:SetDSP(0)
			self.player.druggedHearing = nil
		end
	end

else -- CLIENT

	function C:IsVisible()
		return self:Get()>=20
	end

	function C:GetColor()
		return HSVToColor(math.random(0, 360),1,1)
	end

	function C:GetText()
		local a = self:Get()

		if a > 50 then return DarkRP.getPhrase("stat_weed3")
		elseif a > 30 then return DarkRP.getPhrase("stat_weed2")
		else return DarkRP.getPhrase("stat_weed1") end
	end

	local TRANSITION_TIME = 6
	local HIGH_INTENSITY = 0.77


	local tab = {}
	tab[ "$pp_colour_addr" ] = 0
	tab[ "$pp_colour_addg" ] = 0
	tab[ "$pp_colour_addb" ] = 0
	//tab[ "$pp_colour_brightness" ] = 0
	//tab[ "$pp_colour_contrast" ] = 1
	tab[ "$pp_colour_mulr" ] = 0
	tab[ "$pp_colour_mulg" ] = 0
	tab[ "$pp_colour_mulb" ] = 0

	local amt_transition = 0

	hook.Add("RenderScreenspaceEffects", "lsd", function()
		if LocalPlayer():GetNWBool("playerstats_isolated") then amt_transition = 0 return end

		local amt = LocalPlayer():GetStat"lsd":Get()
		amt_transition = Lerp(FrameTime() * 2, amt_transition, amt)

		if amt_transition <= 0.001 then return end

		local pf = amt_transition/60
		tab[ "$pp_colour_colour" ] =   1 + pf*3
		tab[ "$pp_colour_brightness" ] = -pf*0.19
		tab[ "$pp_colour_contrast" ] = 1 + pf*5.31
		DrawBloom(0.65, (pf^2)*0.1, 9, 9, 4, 7.7,255,255,255)
		DrawColorModify( tab )

		/*

		if( pl:GetDrugz("durgz_lsd_high_start") + TRANSITION_TIME > CurTime() )then

			local s = pl:GetDrugz("durgz_lsd_high_start")
			local e = s + TRANSITION_TIME
			local c = CurTime()
			local pf = (c-s) / (e-s)

			-- same code

		elseif( pl:GetDrugz("durgz_lsd_high_end") - TRANSITION_TIME < CurTime() )then

			local e = pl:GetDrugz("durgz_lsd_high_end")
			local s = e - TRANSITION_TIME
			local c = CurTime()
			local pf = 1 - (c-s) / (e-s)

			tab[ "$pp_colour_colour" ] =   1 + pf*3
			tab[ "$pp_colour_brightness" ] = -pf*0.19
			tab[ "$pp_colour_contrast" ] = 1 + pf*5.31
			DrawBloom(0.65, (pf^2)*0.1, 9, 9, 4, 7.7,255,255,255)
			DrawColorModify( tab )

		else


			tab[ "$pp_colour_colour" ] =   1 + 3
			tab[ "$pp_colour_brightness" ] = -0.19
			tab[ "$pp_colour_contrast" ] = 1 + 5.31
			DrawBloom(0.65, 0.1, 9, 9, 4, 7.7,255,255,255)
			DrawColorModify( tab )

		end

		*/
	end)

	--[[
	hook.Add("EntityEmitSound", "lsd", function( t )
		if amt_transition < 20 then return end

		t.SoundLevel = 511
		t.Volume = 1
		t.Pos = LocalPlayer():GetPos()
		t.DSP = 11

		return true
	end)
	]]

	--[[
	local nextt = CurTime() + 1
	local hallu = {
		"physics/wood/wood_crate_impact_hard2.wav",
		"doors/door_latch3.wav",
		"physics/wood/wood_crate_impact_hard3.wav",
		"doors/door_squeek1.wav",
		"doors/metal_move1.wav",
	}

	hook.Add("Think", "lsd", function()
		if amt_transition < 20 then return end

		if CurTime() >= nextt then
			LocalPlayer():EmitSound(table.iRandom(hallu), 100, 100 + (math.random() - 0.5) * 50)
			nextt = CurTime() + 2 + math.random() * 4
		end
	end)
	]]
end

