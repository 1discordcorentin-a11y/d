-- oink.industries
-- lua source: addons/tfa_ray_gun_cold_war/lua/effects/tfa_cd_bocw_raygun_proj_explode/init.lua
AddCSLuaFile()

local Mats_particle = {
	Material( "models/weapons/chtidino/bocw/c_raygun/raygun_proj_ring.vmt" ),
	--Material( "effects/fire_cloud1" ),
	nil
}

function EFFECT:Init( data )

	local Pos = data:GetOrigin()
	local HitPos = data:GetStart()
	local HitNormal = data:GetNormal()
	local NZ_IsPaped = data:GetFlags() == 1 and true or false
	
	local emitter = ParticleEmitter( Pos )
	local emitter1 = ParticleEmitter( Pos, true )
	
	for i = 1, 3 do
		local particle = emitter1:Add( table.Random(Mats_particle), Pos )
		if particle then
			
			--particle:SetPos(particle:GetPos() + (HitNormal * math.random(-25,0)))
			particle:SetAngles( HitNormal:Angle() + Angle(180,0,0) )
			--particle:SetRoll( math.random(-180,180) )
			
			particle:SetVelocity(-HitNormal * (125 - (25*i)))
			
			particle:SetDieTime((1 - (0.1*i)))
			particle:SetLifeTime(0)
			
			particle:SetCollide(true)
			particle:SetBounce(0)
			particle:SetLighting(false)
			
			if NZ_IsPaped then
				particle:SetColor(255,50 + (15*i),0)
			else
				particle:SetColor(50 + (15*i),255,0)
			end
			
			particle:SetStartAlpha(255)
			particle:SetEndAlpha(50)
			
			particle:SetStartSize(4 + (8*i))
			particle:SetEndSize(5)
			
		end
	end
	
	for i = 1, 4 do
		local particlespark = emitter:Add( Material("effects/fire_embers" .. math.random(1,3) ..".vmt"), Pos )
		if particlespark then
			
			--particlespark:SetPos(particlespark:GetPos() + (HitNormal * math.random(-25,0)))
			--particlespark:SetAngles( HitNormal:Angle() + Angle(180,0,0) )
			particlespark:SetRoll( math.random(-180,180) )
			
			particlespark:SetVelocity(Vector(math.random(-1,1)*50,math.random(-1,1)*50,math.random(-1,1)*50))
			
			particlespark:SetDieTime(math.Rand(0.5,1.5))
			particlespark:SetLifeTime(0)
			
			particlespark:SetCollide(true)
			particlespark:SetBounce(1)
			particlespark:SetLighting(false)
			
			if NZ_IsPaped then
				particlespark:SetColor(math.random(245,255),math.random(50,150),math.random(0,20))
			else
				particlespark:SetColor(math.random(50,150),math.random(245,255),math.random(0,20))
			end
			
			particlespark:SetStartAlpha(255)
			particlespark:SetEndAlpha(255)
			
			particlespark:SetStartSize(20)
			particlespark:SetEndSize(5)
			
		end
	end
	
	--[[local mat_splash = CreateMaterial( "tfa_cd_bocw_raygun_proj_explode_splash", "UnlitGeneric", {
	  ["$basetexture"] = "effects/splashwake1",
	  ["$vertexcolor"] = 1,
	  ["$vertexalpha"] = 1,
	  ["$translucent"] = 1,
	  ["$nocull"] = 1,
	} )]]

	local particleNormal = emitter1:Add( Material("models/weapons/chtidino/bocw/c_raygun/raygun_proj_splash"), HitPos )
	if particleNormal then
		
		particleNormal:SetAngles( HitNormal:Angle() + Angle(180,0,0) )
		
		particleNormal:SetDieTime(0.25)
		particleNormal:SetLifeTime(0)
		
		--particleNormal:SetAngleVelocity(Angle(0,180,0))
		
		particleNormal:SetLighting(false)
		
		if NZ_IsPaped then
			particleNormal:SetColor(math.random(245,255),math.random(50,75),math.random(0,20))
		else
			particleNormal:SetColor(math.random(50,75),math.random(245,255),math.random(0,20))
		end
		
		particleNormal:SetStartAlpha(255)
		particleNormal:SetEndAlpha(255)
		
		particleNormal:SetStartSize(10)
		particleNormal:SetEndSize(75)
		
	end
		
	emitter:Finish()
	emitter1:Finish()
	
end

function EFFECT:Think()
	return false
end

function EFFECT:Render()
	return false
end

