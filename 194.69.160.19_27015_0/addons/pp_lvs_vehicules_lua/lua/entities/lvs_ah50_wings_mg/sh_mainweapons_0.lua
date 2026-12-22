-- oink.industries
-- lua source: addons/pp_lvs_vehicules_lua/lua/entities/lvs_ah50_wings_mg/sh_mainweapons.lua
function ENT:InitDriver()
	self.PosTPMissile= {
		Vector(-31,58,21), Vector(-31,-58,21),
	}
	self.DirTPMissile= { 0.2, -0.2, -0.2, 0.2, 0.2, -0.2, -0.2, 0.2 }

	local m260 = {}
	m260.Icon = Material("lvs/weapons/hydra_x7.png")
	m260.UseableByAI = false
	m260.Ammo = 18
	m260.Delay = 0.46
	m260.HeatRateUp = 0
	m260.HeatRateDown = 0
	m260.Attack = function( ent )	
		if not ent.PosTPMissile or not ent.DirTPMissile then return end

		ent._NumTPMissile = ent._NumTPMissile and ent._NumTPMissile + 1 or 1

		if ent._NumTPMissile > 2 then ent._NumTPMissile = 1 end
			
		local Pos = ent:LocalToWorld( ent.PosTPMissile[ ent._NumTPMissile ] )
		local Dir = ent.DirTPMissile[ ent._NumTPMissile]

		local effectdata = EffectData()
		effectdata:SetOrigin( Pos )
		effectdata:SetNormal( ent:GetForward() )
		effectdata:SetEntity( ent )
		util.Effect( "lvs_muzzle", effectdata )
				
		local bullet = {}
		bullet.Src 	= Pos
		bullet.Dir 	= ent:LocalToWorldAngles( Angle(0,-Dir,0) ):Forward()
		bullet.Spread 	= Vector(0,0,0)
		bullet.TracerName = "lvs_tracer_missile_white"
		bullet.Force	= 28000
		bullet.HullSize 	= 7
		bullet.Damage	= 355
		bullet.Callback = function(_, tr, dmginfo)
			if IsValid(tr.Entity) and (tr.Entity:IsPlayer() or tr.Entity:IsNPC() or tr.Entity:IsNextBot()) then
				dmginfo:SetDamage(114)
			end
		end
		bullet.SplashDamage = 95
		bullet.SplashDamageRadius = 134
		bullet.SplashDamageEffect = "lvs_bullet_impact_explosive"
		bullet.Velocity = 8000
		bullet.Attacker 	= ent:GetDriver()
		ent:LVSFireBullet( bullet )
		
		self:EmitSound("crysis2/blackops_heli/rocket_fire_medium.wav")

		ent:TakeAmmo()
	end
	self:AddWeapon( m260 )
end

