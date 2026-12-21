-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/playerstats/stats/weed.lua
AddCSLuaFile()

C.Name = "weed"
C.Base = "base_float"
C.PrintName = "Marijuana"
C.HUDLetter = "w"
C.b_replicate = true

if SERVER then

	function C:Think()
		self:Add(-0.2)
		return CurTime()+1
	end

	function C:OnChange( amt )
		if amt > 0 and self:Get()>60 then
			--self.player:Ignite(5+math.random(4))
		end
	end

else -- CLIENT

	function C:IsVisible()
		return self:Get()>0
	end

	function C:GetColor()
		return HSVToColor((CurTime()*50)%360,0.5,1)
	end

	function C:GetText()
		local a = self:Get()

		if a > 60 then return DarkRP.getPhrase("stat_weed3")
		elseif a > 30 then return DarkRP.getPhrase("stat_weed2")
		else return DarkRP.getPhrase("stat_weed1") end
	end


	-- Parts of mblur were borrowed from garry's mod post porcessing
	local tex_MotionBlur	= render.GetMoBlurTex0()
	local mat_MotionBlur	= Material( "pp/motionblur" )
	local mat_ScreenBlur = CreateMaterial("pp/weedfx2"..math.random(1337),"Refract",{
		["$basetexture"] = "_rt_fullframefb",-- tex_MotionBlur:GetName(),
		["$refractamount"] = 0.01,
		["$normalmap"] = "nature/water_coast01_normal",
		["$bluramount"] = 0.01,
		["$translucent"] = 0,
		["$noz"] = 1
	})
	local mat_Screen		= Material( "pp/fb" )

	local mtx_transform = Matrix()
	local last_draw = 0
	hook.Add("PostDrawEffects","weed", function()
		if LocalPlayer():GetNWBool("playerstats_isolated") then return end

		local amt = LocalPlayer():GetStat"weed":Get()

		if amt <= 0 then return end

		local amt_wave = amt * (0.5 + math.sin(RealTime()*0.1)*0.5 )

		--DrawMotionBlur(1/math.max(1,amt),1,0) -- Use custom
		render.UpdateScreenEffectTexture()

		--[[
		if RealTime() - last_draw > 0.5 then -- Refresh mblur after long time not drawing
			mat_Screen:SetFloat( "$alpha", 1 )

			render.PushRenderTarget( tex_MotionBlur )
				render.SetMaterial( mat_Screen )
				render.DrawScreenQuad()
			render.PopRenderTarget()
		end--]]

		mtx_transform:Identity()
		mtx_transform:Translate(Vector(math.sin(RealTime()*0.05),0,0))

		mat_MotionBlur:SetFloat( "$alpha", 1 )
		mat_MotionBlur:SetTexture( "$basetexture", tex_MotionBlur )
		mat_ScreenBlur:SetMatrix( "$bumptransform", mtx_transform )
		if RealTime() - last_draw > 0.5 then
			mat_Screen:SetFloat( "$alpha", 1 )
		else
			mat_Screen:SetFloat( "$alpha", 1/math.max(1,amt_wave+1) )
		end
		render.PushRenderTarget( tex_MotionBlur )
			render.SetMaterial( mat_Screen )
			render.DrawScreenQuad()
			render.UpdateScreenEffectTexture()
			render.ClearDepth()
			render.SetMaterial( mat_ScreenBlur )
			render.DrawScreenQuad()
		render.PopRenderTarget()

		render.SetMaterial( mat_MotionBlur )
		render.DrawScreenQuad()
		render.ClearDepth()

		DrawBloom(0.1,math.min(1,amt),10,10,12,1.1,1,1,1)


		last_draw = RealTime()
	end)

	--[[local next_face_update
	hook.Add("PrePlayerDraw","weed", function( ply )
		if not ply.weed_last_seen or RealTime() - ply.weed_last_seen > 1 then
			local weed_face = {}
			for i=0,ply:GetFlexNum()-1 do
				weed_face[i]=math.random()
			end
			ply.weed_face = weed_face
		end
		ply.weed_last_seen = RealTime()
		--[[if next_face_update and next_face_update > RealTime() then return end
		next_face_update = RealTime() + 1]]
		--[[for i,v in pairs(ply.weed_face) do
			ply:SetFlexWeight(i,v)
		end
		ply:SetFlexScale(3)
	end)]]

end

