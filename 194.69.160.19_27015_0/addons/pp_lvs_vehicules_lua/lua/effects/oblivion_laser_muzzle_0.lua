-- oink.industries
-- lua source: addons/pp_lvs_vehicules_lua/lua/effects/oblivion_laser_muzzle.lua
-- Muzzle flash of the drone guns: big hot flash with a pale blue core, flame streak, sparks, light.
-- Also shakes the camera of the pilot a little for the feeling of power.

local Budget = { t = 0, n = 0 }

function EFFECT:Init( data )
	local Pos = data:GetOrigin()
	local Dir = data:GetNormal()
	local Col = data:GetStart()

	local Now = CurTime()

	if Now - Budget.t > 0.1 then
		Budget.t = Now
		Budget.n = 0
	end

	Budget.n = Budget.n + 1

	local Dist = EyePos():Distance( Pos )
	local Lite = Dist > 3500 or Budget.n > 10

	if Col:IsZero() then
		Col = Vector( 150, 195, 255 )
	end

	local emitter = ParticleEmitter( Pos, false )

	if IsValid( emitter ) then
		-- wide orange bloom
		local bloom = emitter:Add( "sprites/light_glow02_add", Pos + Dir * 6 )

		if bloom then
			bloom:SetDieTime( 0.1 )
			bloom:SetStartAlpha( 190 )
			bloom:SetEndAlpha( 0 )
			bloom:SetStartSize( 130 )
			bloom:SetEndSize( 40 )
			bloom:SetColor( 255, 175, 85 )
		end

		-- white-yellow flash
		local flash = emitter:Add( "sprites/light_glow02_add", Pos + Dir * 4 )

		if flash then
			flash:SetDieTime( 0.07 )
			flash:SetStartAlpha( 255 )
			flash:SetEndAlpha( 0 )
			flash:SetStartSize( 85 )
			flash:SetEndSize( 18 )
			flash:SetColor( 255, 240, 200 )
		end

		-- pale blue core: the colour of the bolt that leaves the barrel
		local core = emitter:Add( "sprites/light_glow02_add", Pos + Dir * 8 )

		if core then
			core:SetDieTime( 0.06 )
			core:SetStartAlpha( 255 )
			core:SetEndAlpha( 0 )
			core:SetStartSize( 42 )
			core:SetEndSize( 6 )
			core:SetColor( Col.x, Col.y, Col.z )
		end

		-- flame streak along the barrel direction
		local streak = not Lite and emitter:Add( "effects/spark", Pos + Dir * 12 )

		if streak then
			streak:SetVelocity( Dir * 900 )
			streak:SetDieTime( 0.07 )
			streak:SetStartAlpha( 255 )
			streak:SetEndAlpha( 0 )
			streak:SetStartSize( 5 )
			streak:SetEndSize( 0 )
			streak:SetStartLength( 110 )
			streak:SetEndLength( 20 )
			streak:SetColor( 255, 235, 190 )
		end

		-- sparks thrown forward in a narrow cone
		for i = 1, Lite and 0 or 7 do
			local p = emitter:Add( "effects/spark", Pos + Dir * 6 )

			if p then
				p:SetVelocity( (Dir + VectorRand() * 0.32):GetNormalized() * math.Rand( 350, 900 ) )
				p:SetDieTime( math.Rand( 0.12, 0.3 ) )
				p:SetStartAlpha( 255 )
				p:SetEndAlpha( 0 )
				p:SetStartSize( 2 )
				p:SetEndSize( 0 )
				p:SetStartLength( math.Rand( 12, 24 ) )
				p:SetEndLength( 2 )
				p:SetColor( 255, 225, 160 )
				p:SetAirResistance( 60 )
			end
		end

		emitter:Finish()
	end

	local dl = ( Dist < 2500 and Budget.n <= 4 ) and DynamicLight( math.random( 3100, 3140 ) )

	if dl then
		dl.pos = Pos + Dir * 20
		dl.r = 255
		dl.g = 215
		dl.b = 150
		dl.brightness = 3
		dl.decay = 4000
		dl.size = 240
		dl.dietime = CurTime() + 0.08
	end

	-- camera kick for the pilot
	local ent = data:GetEntity()
	local ply = LocalPlayer()

	if IsValid( ent ) and IsValid( ply ) and ent.GetDriver and ent:GetDriver() == ply then
		util.ScreenShake( ply:GetPos(), 0.9, 30, 0.12, 300 )

		-- view kick, used by the drone camera (cl_init.lua)
		ent._camKick = math.min( (ent._camKick or 0) + (ent.CamKick or 1), 3 )
	end
end

function EFFECT:Think()
	return false
end

function EFFECT:Render()
end

