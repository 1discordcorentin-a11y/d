-- oink.industries
-- lua source: addons/pp_lvs_vehicules_lua/lua/entities/lvs_cr_asian_truck_opt3_mg/mg_loadouts.lua

local WeaponsMG = 2

-- values get merged with entity table
local LoadoutsMember = {
	[0] = {
	},
	[1] = {
	},
}

local LoadoutsWeapons = {
	[0] = { -- loadout bodygroup 0
		[3] = { -- pod #1 (driver)
			[1] = { -- weapon #1
				Ammo = 760,
				Delay = 0.117,
				HeatRateUp = 0.15,
				HeatRateDown = 0.3,
				OnOverheat = function( ent ) ent:EmitSound("lvs/overheat.wav") end,
				Attack = function( ent )
					local base = ent:GetVehicle()
					if not IsValid( base ) then return end

					local ID = base:LookupAttachment( "muzzle_shiten" )

					local Muzzle = base:GetAttachment( ID )

					if not Muzzle then return end

					local bullet = {}
					bullet.Src 	= Muzzle.Pos
					bullet.Dir 	= Muzzle.Ang:Forward()
					bullet.Spread 	= Vector(0.01,0.01,0)
					bullet.TracerName = "lvs_tracer_yellow"
					bullet.EnableBallistics = false
					bullet.Force	= 3550
					bullet.Force1km	= 1950
					bullet.HullSize 	= 1
					bullet.Damage	= 51
					bullet.Velocity = 30000
					bullet.SplashDamage = 9
					bullet.SplashDamageRadius = 48
					bullet.Attacker 	= ent:GetDriver()
					ent:LVSFireBullet( bullet )

					local effectdata = EffectData()
					effectdata:SetOrigin( bullet.Src )
					effectdata:SetNormal( bullet.Dir )
					effectdata:SetEntity( ent )
					util.Effect( "lvs_muzzle", effectdata )

					ent:TakeAmmo( 1 )
		
					if not IsValid( base.SND_Shiten ) then return end
					base.SND_Shiten:Play()
				end,
				FinishAttack = function( ent )
					local base = ent:GetVehicle()
					if not IsValid( base ) then return end
					
					if not IsValid( base.SND_Shiten ) then return end
					base.SND_Shiten:Stop()
					base.SND_ShitenLast:PlayOnce()
				end,
			},
		},
	},
	[1] = { -- loadout bodygroup 0
		[3] = { -- pod #1 (driver)
			[1] = { -- weapon #1
				Ammo = 65,
				Delay = 1.04,
				HeatRateUp = 0.15,
				HeatRateDown = 0.3,
				OnOverheat = function( ent ) ent:EmitSound("crysis/weapons/gauss/gauss_reload.wav" ) end,
				Attack = function( ent )
					local base = ent:GetVehicle()

					if not IsValid( base ) then return end

					local ID = base:LookupAttachment( "muzzle_gauss" )

					local Muzzle = base:GetAttachment( ID )

					if not Muzzle then return end

					local bullet = {}
					bullet.Src 	= Muzzle.Pos
					bullet.Dir 	= Muzzle.Ang:Forward()
					bullet.Spread 	= Vector(0,0,0)
					bullet.TracerName = "lvs_tracer_gauss_small"
					bullet.EnableBallistics = false
					bullet.Force	= 12300
					bullet.Force1km	= 9840
					bullet.HullSize 	= 1
					bullet.Damage	= 318
					bullet.Callback = function(_, tr, dmginfo)
						if IsValid(tr.Entity) and (tr.Entity:IsPlayer() or tr.Entity:IsNPC() or tr.Entity:IsNextBot()) then
							dmginfo:SetDamage(128)
						end
					end
					bullet.Velocity = 40000
					bullet.SplashDamage = 48
					bullet.SplashDamageRadius = 74
					bullet.Attacker 	= ent:GetDriver()
					ent:LVSFireBullet( bullet )

					local effectdata = EffectData()
					effectdata:SetOrigin( bullet.Src )
					effectdata:SetNormal( bullet.Dir )
					effectdata:SetEntity( ent )
					util.Effect( "lvs_muzzle_gauss_small", effectdata )

					ent:TakeAmmo( 1 )
		
					if not IsValid( base.SND_Gauss ) then return end
					base.SND_Gauss:PlayOnce()
				end,
				FinishAttack = function( ent )
					local base = ent:GetVehicle()
					if not IsValid( base ) then return end
				end,
			},
		},
	},
}

function ENT:OnWeaponsMGChanged( oldvalue, newvalue )
	local CurLoadout = LoadoutsMember[ newvalue ]

	if CurLoadout then table.Merge( self, CurLoadout ) end

	local UpdateWeapon = LoadoutsWeapons[ newvalue ]

	if istable( UpdateWeapon ) then
		for PodID, data in pairs( UpdateWeapon ) do

			for WeaponID, weaponData in pairs( data ) do

				self:UpdateWeapon( PodID, WeaponID, weaponData )
			end
		end

		if SERVER then
			self:WeaponRestoreAmmo()
		end
	end
end

function ENT:ChangeTurretSound( Emitter, snd, snd_interior )
	if CLIENT then return end

	if not IsValid( Emitter ) then return end

	if snd and not snd_interior then
		Emitter:SetSound( snd )
		Emitter:SetSoundInterior( snd )
	else
		Emitter:SetSound( snd or "" )
		Emitter:SetSoundInterior( snd_interior )
	end
end

if CLIENT then
	function ENT:OnFrame()
		self:HandleWeaponLoadout()
	end
else
	function ENT:OnTick()
		self:HandleWeaponLoadout()
	end
end

local NextCheck = 0
local CheckInterval = 1
function ENT:HandleWeaponLoadout()
	local T = CurTime()

	if T < NextCheck then return end

	NextCheck = T + CheckInterval

	--mg--
	local bodygroup_mg = self:GetBodygroup( WeaponsMG )

	if bodygroup_mg == self._oldWeaponsMG then return end

	local oldvalue = self._oldWeaponsMG or 0

	self:OnWeaponsMGChanged( oldvalue, bodygroup_mg )

	self._oldWeaponsMG = bodygroup_mg
end

