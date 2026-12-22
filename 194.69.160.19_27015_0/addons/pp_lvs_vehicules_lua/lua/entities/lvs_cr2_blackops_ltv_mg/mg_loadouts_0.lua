-- oink.industries
-- lua source: addons/pp_lvs_vehicules_lua/lua/entities/lvs_cr2_blackops_ltv_mg/mg_loadouts.lua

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
		[2] = { -- pod #1 (driver)
			[1] = { -- weapon #1
				Ammo = 680,
				Delay = 0.104,
				HeatRateUp = 0.25,
				HeatRateDown = 0.3,
				OnSelect = function( ent ) ent:EmitSound("crysis2/weapons/hmg/hmg_select.wav") end,
				OnDeselect = function( ent ) ent:EmitSound("crysis2/weapons/hmg/hmg_deselect.wav") end,
				Attack = function( ent )
					local base = ent:GetVehicle()
					if not IsValid( base ) then return end

					local ID = base:LookupAttachment( "hmg_muzzle" )
					local Muzzle = base:GetAttachment( ID )
					if not Muzzle then return end

					local bullet = {}
					bullet.Src 	= Muzzle.Pos
					bullet.Dir 	= Muzzle.Ang:Forward()
					bullet.Spread 	= Vector(0.01,0.01,0)
					bullet.TracerName = "lvs_tracer_yellow"
					bullet.EnableBallistics = false
					bullet.Force	= 3650
					bullet.Force1km	= 1900
					bullet.HullSize 	= 1
					bullet.Damage	= 58
					bullet.Velocity = 30000
					bullet.SplashDamage = 8
					bullet.SplashDamageRadius = 50
					bullet.Attacker 	= ent:GetDriver()
					ent:LVSFireBullet( bullet )

					local effectdata = EffectData()
					effectdata:SetOrigin( bullet.Src )
					effectdata:SetNormal( bullet.Dir )
					effectdata:SetEntity( ent )
					util.Effect( "lvs_muzzle", effectdata )

					ent:TakeAmmo( 1 )
		
					if not IsValid( base.SND_HMG ) then return end
					base.SND_HMG:Play()
				end,
				FinishAttack = function( ent )
					local base = ent:GetVehicle()
					if not IsValid( base ) then return end
					
					if not IsValid( base.SND_HMG ) then return end
					base.SND_HMG:Stop()
					base.SND_HMGLast:PlayOnce()
				end,
			},
		},
	},
	[1] = { -- loadout bodygroup 0
		[2] = { -- pod #1 (driver)
			[1] = { -- weapon #1
				Ammo = 60,
				Delay = 0.64,
				HeatRateUp = 0.25,
				HeatRateDown = 0.3,
				OnSelect = function( ent ) ent:EmitSound("crysis2/weapons/agl/agl_select.wav") end,
				OnDeselect = function( ent ) ent:EmitSound("crysis2/weapons/agl/agl_deselect.wav") end,
				Attack = function( ent )
					local base = ent:GetVehicle()
					if not IsValid( base ) then return end

					local ID = base:LookupAttachment( "agl_muzzle" )
					local Muzzle = base:GetAttachment( ID )
					if not Muzzle then return end

					local bullet = {}
					bullet.Src 	= Muzzle.Pos
					bullet.Dir 	= Muzzle.Ang:Forward()
					bullet.Spread 	= Vector(0.01,0.01,0)
					bullet.TracerName = "lvs_tracer_mk19"
					bullet.EnableBallistics = true
					bullet.Force	= 5100
					bullet.Force1km	= 3600
					bullet.HullSize 	= 1
					bullet.Damage	= 168
					bullet.Callback = function(_, tr, dmginfo)
						if IsValid(tr.Entity) and (tr.Entity:IsPlayer() or tr.Entity:IsNPC() or tr.Entity:IsNextBot()) then
							dmginfo:SetDamage(100)
						end
					end
					bullet.Velocity = 10000
					bullet.SplashDamage = 75
					bullet.SplashDamageRadius = 118
					bullet.SplashDamageEffect = "lvs_bullet_impact_explosive"
					bullet.SplashDamageType = DMG_BLAST
					bullet.Attacker 	= ent:GetDriver()
					ent:LVSFireBullet( bullet )

					local effectdata = EffectData()
					effectdata:SetOrigin( bullet.Src )
					effectdata:SetNormal( bullet.Dir )
					effectdata:SetEntity( ent )
					util.Effect( "lvs_muzzle", effectdata )

					ent:TakeAmmo( 1 )
		
					if not IsValid( base.SND_AGL ) then return end
					base.SND_AGL:Play()
				end,
				FinishAttack = function( ent )
					local base = ent:GetVehicle()
					if not IsValid( base ) then return end
					
					if not IsValid( base.SND_AGL ) then return end
					base.SND_AGL:Stop()
					base.SND_AGLLast:PlayOnce()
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

