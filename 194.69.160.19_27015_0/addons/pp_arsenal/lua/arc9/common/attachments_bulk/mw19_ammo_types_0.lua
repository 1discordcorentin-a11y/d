-- oink.industries
-- lua source: addons/pp_arsenal/lua/arc9/common/attachments_bulk/mw19_ammo_types.lua
local ATT = {}
//////////////////////////////////////////////// -- Ammo Types
/////////////////////////// -- Shared

//////////////////////////////////////////////// -- General Ammo Types
/////////////////////////// -- cod2019_ammo_ap
ATT = {}

ATT.PrintName = "Armor Piercing Rounds"
ATT.CompactName = "AP"
ATT.Description = "Ammunition made of hard material designed to pierce armor.\nHigh penetrating capabilities, but wounding potential is reduced."
ATT.SortOrder = 0

ATT.Icon = Material("entities/attachs/cod2019_ammo_tmj.png", "mips smooth")
ATT.MenuCategory = "ARC9 - MW2019 Attachments"
ATT.AutoStats = true
ATT.Free = false

ATT.Category = "cod2019_ammo"

ATT.DamageMaxMult = 0.94
ATT.DamageMinMult = 0.96
ATT.DamageType = DMG_BULLET + DMG_AIRBOAT

ATT.PenetrationMult = 1.35
ATT.ArmorPiercingAdd = 0.135

ATT.PPVehicleDamageMult = 1.83
ATT.PPPlayerRound = {1.065, 1.18}
ARC9.LoadAttachment(ATT, "cod2019_ammo_ap")

/////////////////////////// -- cod2019_ammo_hr
ATT = {}

ATT.PrintName = "High Ricochet Rounds"
ATT.CompactName = "HR"
ATT.Description = "Ammunition made of soft material designed to ricochet of surfaces.\nHigh ricochet capabilities, but less damage output."
ATT.SortOrder = 0.1

ATT.Icon = Material("entities/attachs/cod2019_ammo_ricochet.png", "mips smooth")
ATT.MenuCategory = "ARC9 - MW2019 Attachments"
ATT.AutoStats = true
ATT.Free = false
ATT.Category = "cod2019_ammo"

ATT.DamageMaxMult = 0.91
ATT.DamageMinMult = 0.89

ATT.RicochetChanceOverride = 0.35
ATT.RicochetAngleMaxOverride = 85
ATT.PPRicochetRound = true

ATT.PPVehicleDamageMult = 0.6
ATT.PPPlayerRound = {1.095, 1.22}
ARC9.LoadAttachment(ATT, "cod2019_ammo_hr")

/////////////////////////// -- cod2019_ammo_fra
ATT = {}

ATT.MenuCategory = "ARC9 - MW2019 Attachments"
ATT.PrintName = "Hollow Point Rounds"
ATT.CompactName = "HP"
ATT.Icon = Material("entities/attachs/cod2019_ammo_jhp.png", "mips smooth")
ATT.Description = "Ammunition with a hollow tip that expands when hitting its target, incapacitating them more easily.\nWidely used in police and civilian markets due to its inability to penetrate and ricochet."
ATT.SortOrder = 0.2

ATT.Free = false
ATT.Category = "cod2019_ammo"

ATT.SpreadMult = 1.09
ATT.DamageMaxMult = 1.075
ATT.DamageMinMult = 0.77
ATT.PenetrationMult = 0
ATT.ArmorPiercingMult = 0.25
ATT.RicochetChanceMult = 0
ATT.RangeMinMult = 0.72

ATT.PPVehicleDamageMult = 0.42
ATT.PPPlayerRound = {1.03, 1.28}
ARC9.LoadAttachment(ATT, "cod2019_ammo_fra")

/////////////////////////// -- cod2019_ammo_subsonic
ATT = {}

ATT.MenuCategory = "ARC9 - MW2019 Attachments"
ATT.PrintName = "Low Profile Rounds"
ATT.CompactName = "LP"
ATT.Icon = Material("entities/attachs/cod2019_ammo_sub.png", "mips smooth")
ATT.Description = "Ammunition that reduced powder load rounds made for easier weapon handling.\nRecoil and firing report is reduced at the cost of ballistics."
ATT.SortOrder = 0.3

ATT.Free = false
ATT.Category = "cod2019_ammo"

ATT.TracerNum = 0
ATT.RangeMaxMult = 0.85
ATT.PenetrationMult = 0.75
ATT.ShootVolumeMult = 0.9
ATT.RecoilMult = 0.9
ATT.VisualRecoilMult = 0.9

ATT.PPVehicleDamageMult = 0.77
ATT.PPPlayerRound = {1, 1.145}
ARC9.LoadAttachment(ATT, "cod2019_ammo_subsonic")



/////////////////////////// -- cod2019_ammo_db
ATT = {}

ATT.MenuCategory = "ARC9 - MW2019 Attachments"
ATT.PrintName = "Fire Rounds"
ATT.CompactName = "FR"
ATT.Icon = Material("entities/attachs/cod2019_ammo_db.png", "mips smooth")
ATT.Description = "Incendiary ammunition engulfs targets in a wall of fire and sparks. 3000 °F magnesium shards torch enemies, dealing heavy damage over time while ignited."
ATT.SortOrder = 0.5

ATT.Free = false
ATT.Category = {"cod2019_ammo", "cod2019_ammo_special"}

ATT.DamageType = DMG_BULLET + DMG_BURN + DMG_SLOWBURN
ATT.DamageTypeOverride = DMG_BULLET + DMG_BURN + DMG_SLOWBURN

ATT.DamageMaxMult = 0.89
ATT.DamageMinMult = 0.8
ATT.RicochetChance = 0
ATT.Penetration = 0

ATT.TracerEffect = "Tracer"

ATT.CustomPros = {
    [ ARC9:GetPhrase("mw19_ammo_stat_ignite_chance") ] = "18%",
}

local function incendiaryHit(duration, chance)
	return function(wep, data)
		if CLIENT then return end
		local target = data.tr.Entity
		if not IsValid(target) or not (target:IsNPC() or target:IsPlayer() or target:IsNextBot()
			or PPTabletDevices and PPTabletDevices.CanBurn(target)) then return end
		if PPStaffSafety and PPStaffSafety.HasStatusImmunity(target) then return end
		if PPLimbo and PPLimbo.BlockDamage(target, wep:GetOwner(), wep) then return end
		if chance and math.Rand(0, 1) > chance then return end

		if vFireInstalled then
			CreateVFire(target, data.tr.HitPos, data.tr.HitNormal, data.dmg:GetDamage() * 0.02)
		else
			target:Ignite(duration, 0)
		end
	end
end

ATT.Hook_BulletImpact = incendiaryHit(1.65, 0.18)
ATT.PPVehicleDamageMult = 0.59
ATT.PPPlayerRound = {1.09, 1.295}
ARC9.LoadAttachment(ATT, "cod2019_ammo_db")

/////////////////////////// -- cod2019_ammo_he <-- For SNIPERS Only

ATT = {}

ATT.MenuCategory = "ARC9 - MW2019 Attachments"
ATT.PrintName = "High Explosive"
ATT.CompactName = "HE"
ATT.Icon = Material("entities/attachs/cod2019_ammo_he.png", "mips smooth")
ATT.Description = "Explosive ammunition that sacrifice direct damage in favor of dealing damage in a radius around the impact point.\nThe effect is spectacular, but little explosive filler can be put inside most bullets."
ATT.SortOrder = 0.6

ATT.Free = false
ATT.Category = {"cod2019_ammo_sniper","cod2019_ammo_special"}

ATT.RicochetChance = 0
ATT.Penetration = 0

ATT.DamageMaxOverride = 76
ATT.DamageMinOverride = 56
ATT.ExplosionRadiusOverride = 112
ATT.ExplosionDamageOverride = 64
ATT.PPPlayerBlast = 0.15
ATT.ExplosionEffect = "Explosion" -- placeholder

ATT.ImpactDecal = "Dark"

ATT.Override_DamageType = DMG_BLAST + DMG_AIRBOAT
ATT.DamageType = DMG_BLAST + DMG_AIRBOAT

ATT.PPVehicleDamageMult = 1.29
ARC9.LoadAttachment(ATT, "cod2019_ammo_he")

//////////////////////////////////////////////// -- Shotgun Ammo
/////////////////////////// -- cod2019_ammo_sg_magnum
ATT = {}

ATT.MenuCategory = "ARC9 - MW2019 Attachments"
ATT.PrintName = "8.5mm Magnum Buckshot"
ATT.CompactName = "MAG"
ATT.Icon = Material("entities/attachs/cod2019_ammo_sg_magnum.png", "mips smooth")
ATT.Description = "High-power buckshot load with fewer larger lead pellets.\nProvides better close range power, but range and precision is worse."
ATT.SortOrder = 1

ATT.Free = false
ATT.Category = {"cod2019_ammo_sg"}


ATT.NumOverride = 5

ATT.RecoilKickMult = 1.25
ATT.RecoilAutoControlMult = 0.75

ATT.SpreadMult = 1.21

ATT.DamageMaxMult = 1.1
ATT.DamageMinMult = 0.88

ATT.PPVehicleDamageMult = 1.14
ARC9.LoadAttachment(ATT, "cod2019_ammo_sg_magnum")

/////////////////////////// -- cod2019_ammo_sg_slug

ATT = {}

ATT.MenuCategory = "ARC9 - MW2019 Attachments"
ATT.PrintName = "70mm Full-bore Slug"
ATT.CompactName = "SLUG"
ATT.Icon = Material("entities/attachs/cod2019_ammo_sg_slug.png", "mips smooth")
ATT.Description = "Single large projectile loaded in the shotshell.\nThe aerodynamic pellet has much higher effective range."
ATT.SortOrder = 3

ATT.Free = false
ATT.Category = {"cod2019_ammo_sg"}

ATT.SpreadMult = 0.85
ATT.SpreadMultSights = 0.25

ATT.RangeMaxMult = 1.85

ATT.NumOverride = 1
ATT.RicochetChanceAdd = 0.04
ATT.ImpactForceMult = 1.55

ATT.DamageMinMult = 1.6
ATT.DamageMaxMult = 0.98


 -- Regular Stats
ATT.BodyDamageMults = {
    [HITGROUP_HEAD] = 1.45,
    [HITGROUP_CHEST] = 1,
    [HITGROUP_STOMACH] = 1,
    [HITGROUP_LEFTARM] = 0.85,
    [HITGROUP_RIGHTARM] = 0.85,
    [HITGROUP_LEFTLEG] = 0.77,
    [HITGROUP_RIGHTLEG] = 0.77,
}


ATT.MuzzleParticleSilenced = "AC_muzzle_shotgun_suppressed"
--ATT.ShootEnt = "arc9_cod2019_proj_slug"
--ATT.ShootEntForce = 3000

ATT.PPVehicleDamageMult = 2.04
ARC9.LoadAttachment(ATT, "cod2019_ammo_sg_slug")

/////////////////////////// -- cod2019_ammo_sg_flechette
ATT = {}

ATT.MenuCategory = "ARC9 - MW2019 Attachments"
ATT.PrintName = "Flechette"
ATT.CompactName = "FLE"
ATT.Icon = Material("entities/attachs/cod2019_ammo_sg_flechette.png", "mips smooth")
ATT.Description = "Load containing thin, dart-shaped projectiles.\nProvides a tighter spread and better range as well as much higher penetration, but much lower stopping power."
ATT.SortOrder = 5

ATT.Free = false
ATT.Category = {"cod2019_ammo_sg"}

ATT.NumAdd = 4

ATT.DamageMaxMult = 0.88
ATT.DamageMinMult = 1.17

ATT.RangeMinMult = 1.2
ATT.RangeMaxMult = 1.32
ATT.PenetrationAdd = 3

ATT.PPVehicleDamageMult = 1.53
ARC9.LoadAttachment(ATT, "cod2019_ammo_sg_flechette")



/////////////////////////// -- cod2019_ammo_sg_rebounder
ATT = {}

ATT.MenuCategory = "ARC9 - MW2019 Attachments"
ATT.PrintName = "10mm Rebounder Rounds"
ATT.CompactName = "RBD"
ATT.Icon = Material("entities/attachs/cod2019_ammo_sg_magnum.png", "mips smooth")
ATT.Description = "Load containing specialized pellets with a high chance to ricochet.\nThe pellet will bounce at any angle, and increases damage dramatically as it ricochets.\nHowever, it does minimal damage on direct impact."
ATT.SortOrder = 7

ATT.Free = false
ATT.Category = {"cod2019_ammo_sg"}

ATT.DamageMinMult = 0.81
ATT.DamageMaxMult = 0.74
ATT.NumOverride = 6

ATT.RicochetChanceOverride = 0.62
ATT.RicochetAngleMaxOverride = 110
ATT.PPRicochetRound = true
ATT.PenetrationDelta = 0.68
ATT.RicochetSeeking = true
ATT.RicochetSeekingRange = 245
ATT.RicochetSeekingAngle = 23

ATT.TracerColor = Color(255, 255, 255, 150)
ATT.TracerSizeAdd = -0.5

ATT.PPVehicleDamageMult = 0.57
ARC9.LoadAttachment(ATT, "cod2019_ammo_sg_rebounder")


/////////////////////////// -- cod2019_ammo_hr
ATT = {}

ATT.MenuCategory = "ARC9 - MW2019 Attachments"
ATT.PrintName = "Dragon's Breath"
ATT.CompactName = "DB"
ATT.Icon = Material("entities/attachs/cod2019_ammo_sg_db.png", "mips smooth")
ATT.Description = "12 gauge incendiary ammunition engulfs targets in a wall of fire and sparks. 3000 °F magnesium shards torch enemies, dealing heavy damage over time while ignited."
ATT.SortOrder = 9

ATT.Free = false
ATT.Category = {"cod2019_ammo_sg"}

ATT.ImpactDecal = "Dark"

ATT.MuzzleParticleSilenced = "AC_muzzle_shotgun_suppressed"
ATT.TracerEffect = "Tracer"

ATT.DamageType = DMG_BULLET + DMG_BURN + DMG_SLOWBURN
ATT.DamageTypeOverride = DMG_BULLET + DMG_BURN + DMG_SLOWBURN

ATT.DamageMaxMult = 0.87
ATT.DamageMinMult = 0.74

ATT.Hook_BulletImpact = incendiaryHit(1.2)
ATT.PPVehicleDamageMult = 0.59
ARC9.LoadAttachment(ATT, "cod2019_ammo_sg_db")

//////////////////////////////////////////////// -- Crossbow Bolts

//////////////////////////////////////////////// -- Launcher Ammo Types
//////////////////////////////////// -- MGL-32

/////////////////////////// -- cod2019_ammo_gl_flash
ATT = {}

ATT.PrintName = "Flash Nade"
ATT.CompactName = "Flash"
ATT.Description = "Changes the nade type to fire a flashing type nade.\n(Better watch your eyes with this one)"
ATT.SortOrder = 0.5

ATT.Icon = Material("entities/attachs/cod2019_ammo_gl_flash.png", "mips smooth")
ATT.MenuCategory = "ARC9 - MW2019 Attachments"
ATT.AutoStats = true
ATT.Free = false

ATT.ShootEnt = "arc9_cod2019_proj_40mm_flash"
ATT.Category = {"cod2019_ammo_gl"}

ARC9.LoadAttachment(ATT, "cod2019_ammo_gl_flash")

/////////////////////////// -- cod2019_ammo_gl_inc
ATT = {}

ATT.PrintName = "Napalm Nade"
ATT.CompactName = "Napalm"
ATT.Description = "Changes the nade type to a fire type napalm nade that creates an AoE on impact."
ATT.SortOrder = 1

ATT.Icon = Material("entities/attachs/cod2019_ammo_gl_fire.png", "mips smooth")
ATT.MenuCategory = "ARC9 - MW2019 Attachments"
ATT.AutoStats = true
ATT.Free = false

ATT.ShootEnt = "arc9_cod2019_proj_40mm_inc"
ATT.Category = {"cod2019_ammo_gl"}

ARC9.LoadAttachment(ATT, "cod2019_ammo_gl_inc")

/////////////////////////// -- cod2019_ammo_gl_smoke
ATT = {}

ATT.PrintName = "Smoke Nade"
ATT.CompactName = "Smoke"
ATT.Description = "Changes the nade type to fire a smoking type nade."
ATT.SortOrder = 1

ATT.Icon = Material("entities/attachs/cod2019_ammo_gl_smoke.png", "mips smooth")
ATT.MenuCategory = "ARC9 - MW2019 Attachments"
ATT.AutoStats = true
ATT.Free = false

ATT.ShootEnt = "arc9_cod2019_proj_40mm_smoke"
ATT.Category = {"cod2019_ammo_gl"}

ARC9.LoadAttachment(ATT, "cod2019_ammo_gl_smoke")

/////////////////////////// -- cod2019_ammo_gl_gas
ATT = {}

ATT.PrintName = "Gas Nade"
ATT.CompactName = "Gas"
ATT.Description = "Changes the nade type to fire a gas type nade that can cover a section of an area."
ATT.SortOrder = 1

ATT.Icon = Material("entities/attachs/cod2019_ammo_gl_gas.png", "mips smooth")
ATT.MenuCategory = "ARC9 - MW2019 Attachments"
ATT.AutoStats = true
ATT.Free = false

ATT.ShootEnt = "arc9_cod2019_proj_40mm_gas"
ATT.Category = {"cod2019_ammo_gl"}

ARC9.LoadAttachment(ATT, "cod2019_ammo_gl_gas")

/////////////////////////// -- cod2019_ammo_gl_sticky
ATT = {}

ATT.PrintName = "Stick Nade"
ATT.CompactName = "Sticky"
ATT.Description = "Changes the nade type to a stocky type nade that sticks to surfaces before exploding."
ATT.SortOrder = 1

ATT.Icon = Material("entities/attachs/cod2019_ammo_gl_slug.png", "mips smooth")
ATT.MenuCategory = "ARC9 - MW2019 Attachments"
ATT.AutoStats = true
ATT.Free = false

ATT.ShootEnt = "arc9_cod2019_proj_40mm_sticky"
ATT.Category = {"cod2019_ammo_gl"}

ARC9.LoadAttachment(ATT, "cod2019_ammo_gl_sticky")

/////////////////////////// -- cod2019_ammo_gl_mine
ATT = {}

ATT.PrintName = "Mine Nade"
ATT.CompactName = "Mine"
ATT.Description = "Changes the nade type to a mine charge type that sticks to surfaces and explode by a proximity."
ATT.SortOrder = 1

ATT.Icon = Material("entities/attachs/cod2019_ammo_gl_mine.png", "mips smooth")
ATT.MenuCategory = "ARC9 - MW2019 Attachments"
ATT.AutoStats = true
ATT.Free = false

ATT.ShootEnt = "arc9_cod2019_proj_40mm_mine"
ATT.Category = {"cod2019_ammo_gl"}

ARC9.LoadAttachment(ATT, "cod2019_ammo_gl_mine")

/////////////////////////// -- cod2019_ammo_gl_energy
ATT = {}

ATT.PrintName = "Energy Nade"
ATT.CompactName = "Energy"
ATT.Description = "Changes the nade type to an energy type nade that explodes with disintegration effects."
ATT.SortOrder = 1

ATT.Icon = Material("entities/attachs/cod2019_ammo_gl_energy.png", "mips smooth")
ATT.MenuCategory = "ARC9 - MW2019 Attachments"
ATT.AutoStats = true
ATT.Free = false

ATT.ShootEnt = "arc9_cod2019_proj_40mm_energy"
ATT.RecoilMult = 0.5
ATT.VisualRecoilMult = 0.5
ATT.Category = {"cod2019_ammo_gl"}

ARC9.LoadAttachment(ATT, "cod2019_ammo_gl_energy")

/////////////////////////// -- cod2019_ammo_gl_seeker
ATT = {}

ATT.PrintName = "Seeker Nade"
ATT.CompactName = "Seeker"
ATT.Description = [[Changes the nade type to a Seeker type mini rocket that can lock into enemies while aiming.
The rocket must travel a certain distance to arm itself, or else it won't explode. The unexploded rocket can still deal damage.

(Based and Inspired by the Seeker Six from Killing Floor.)]]
ATT.SortOrder = 1

ATT.Icon = Material("entities/attachs/cod2019_ammo_gl_seeker.png", "mips smooth")
ATT.MenuCategory = "ARC9 - MW2019 Attachments"
ATT.AutoStats = true
ATT.Free = false

ATT.ShootEnt = "arc9_cod2019_proj_40mm_seeker"
ATT.Category = {"cod2019_ammo_gl"}

ATT.Firemodes = {
    {
        Mode = 1,
        PrintName = ARC9:GetPhrase("mw19_firemode_lockon") .. " / " .. ARC9:GetPhrase("mw19_firemode_unguided"),
        LockAttack = true
    },
}

ARC9.LoadAttachment(ATT, "cod2019_ammo_gl_seeker")



//////////////////////////////////// -- RPG-7 Ammo

//////////////////////////////////// -- PILA Ammo
/////////////////////////// -- cod2019_pila_ammo_guided
ATT = {}

ATT.PrintName = "Guided Rocket"
ATT.CompactName = "Guided"
ATT.Description = "Changes the rocket type with a guiding mechanic."
ATT.SortOrder = 1

ATT.Icon = Material("entities/attachs/cod2019_ammo_launcher_guide.png", "mips smooth")
ATT.MenuCategory = "ARC9 - MW2019 Attachments"
ATT.AutoStats = true
ATT.Free = false

ATT.ShootEnt = "arc9_cod2019_proj_jokr_saclos"
ATT.Category = {"cod2019_pila_ammo"}

ATT.Firemodes = {
    {
        Mode = 1,
        PrintName = ARC9:GetPhrase("mw19_firemode_guided"),
        TopAttack = false
    },
}

ARC9.LoadAttachment(ATT, "cod2019_pila_ammo_guided")

//////////////////////////////////// -- JOKR Ammo
/////////////////////////// -- cod2019_jokr_ammo_guided
ATT = {}

ATT.PrintName = "Guided Rocket"
ATT.CompactName = "Guided"
ATT.Description = "Changes the rocket type with a guiding mechanic."
ATT.SortOrder = 1

ATT.Icon = Material("entities/attachs/cod2019_ammo_launcher_guide.png", "mips smooth")
ATT.MenuCategory = "ARC9 - MW2019 Attachments"
ATT.AutoStats = true
ATT.Free = false

ATT.ShootEnt = "arc9_cod2019_proj_jokr_saclos"
ATT.Category = {"cod2019_jokr_ammo"}

ATT.Firemodes = {
    {
        Mode = 1,
        PrintName = ARC9:GetPhrase("mw19_firemode_guided"),
        TopAttack = false
    },
}

ARC9.LoadAttachment(ATT, "cod2019_jokr_ammo_guided")

/////////////////////////// -- cod2019_jokr_ammo_airstrike
ATT = {}

ATT.PrintName = "Cluster Rocket"
ATT.CompactName = "Cluster"
ATT.Description = "Rocket splits into 4 seeking mini-rockets when near the target."
ATT.SortOrder = 1

ATT.Icon = Material("entities/attachs/cod2019_ammo_launcher_cluster.png", "mips smooth")
ATT.MenuCategory = "ARC9 - MW2019 Attachments"
ATT.AutoStats = true
ATT.Free = false

ATT.ShootEnt = "arc9_cod2019_proj_jokr_airstrike"
ATT.Category = {"cod2019_jokr_ammo"}

ARC9.LoadAttachment(ATT, "cod2019_jokr_ammo_airstrike")

//////////////////////////////////// -- M203 UBGL (Duplicate from MGL-32)

/////////////////////////// -- cod2019_ammo_ubgl_flash
ATT = {}

ATT.PrintName = "Flash Nade"
ATT.CompactName = "Flash"
ATT.Description = "Changes the nade type to fire a flashing type nade.\n(Better watch your eyes with this one)"
ATT.SortOrder = 0.5

ATT.Icon = Material("entities/attachs/cod2019_ammo_gl_flash.png", "mips smooth")
ATT.MenuCategory = "ARC9 - MW2019 Attachments"
ATT.AutoStats = true
ATT.Free = false

ATT.ShootEntUBGL = "arc9_cod2019_proj_40mm_flash"
ATT.Category = {"cod2019_ammo_ubgl"}

ARC9.LoadAttachment(ATT, "cod2019_ammo_ubgl_flash")

/////////////////////////// -- cod2019_ammo_ubgl_inc
ATT = {}

ATT.PrintName = "Napalm Nade"
ATT.CompactName = "Napalm"
ATT.Description = "Changes the nade type to a fire type napalm nade that creates an AoE on impact."
ATT.SortOrder = 1

ATT.Icon = Material("entities/attachs/cod2019_ammo_gl_fire.png", "mips smooth")
ATT.MenuCategory = "ARC9 - MW2019 Attachments"
ATT.AutoStats = true
ATT.Free = false

ATT.ShootEntUBGL = "arc9_cod2019_proj_40mm_inc"
ATT.Category = {"cod2019_ammo_ubgl"}

ARC9.LoadAttachment(ATT, "cod2019_ammo_ubgl_inc")

/////////////////////////// -- cod2019_ammo_ubgl_smoke
ATT = {}

ATT.PrintName = "Smoke Nade"
ATT.CompactName = "Smoke"
ATT.Description = "Changes the nade type to fire a smoking type nade."
ATT.SortOrder = 1

ATT.Icon = Material("entities/attachs/cod2019_ammo_gl_smoke.png", "mips smooth")
ATT.MenuCategory = "ARC9 - MW2019 Attachments"
ATT.AutoStats = true
ATT.Free = false

ATT.ShootEntUBGL = "arc9_cod2019_proj_40mm_smoke"
ATT.Category = {"cod2019_ammo_ubgl"}

ARC9.LoadAttachment(ATT, "cod2019_ammo_ubgl_smoke")

/////////////////////////// -- cod2019_ammo_ubgl_gas
ATT = {}

ATT.PrintName = "Gas Nade"
ATT.CompactName = "Gas"
ATT.Description = "Changes the nade type to fire a gas type nade that can cover a section of an area."
ATT.SortOrder = 1

ATT.Icon = Material("entities/attachs/cod2019_ammo_gl_gas.png", "mips smooth")
ATT.MenuCategory = "ARC9 - MW2019 Attachments"
ATT.AutoStats = true
ATT.Free = false

ATT.ShootEntUBGL = "arc9_cod2019_proj_40mm_gas"
ATT.Category = {"cod2019_ammo_ubgl"}

ARC9.LoadAttachment(ATT, "cod2019_ammo_ubgl_gas")

/////////////////////////// -- cod2019_ammo_ubgl_sticky
ATT = {}

ATT.PrintName = "Stick Nade"
ATT.CompactName = "Sticky"
ATT.Description = "Changes the nade type to a stocky type nade that sticks to surfaces before exploding."
ATT.SortOrder = 1

ATT.Icon = Material("entities/attachs/cod2019_ammo_gl_slug.png", "mips smooth")
ATT.MenuCategory = "ARC9 - MW2019 Attachments"
ATT.AutoStats = true
ATT.Free = false

ATT.ShootEntUBGL = "arc9_cod2019_proj_40mm_sticky"
ATT.Category = {"cod2019_ammo_ubgl"}

ARC9.LoadAttachment(ATT, "cod2019_ammo_ubgl_sticky")

/////////////////////////// -- cod2019_ammo_ubgl_mine
ATT = {}

ATT.PrintName = "Mine Nade"
ATT.CompactName = "Mine"
ATT.Description = "Changes the nade type to a mine charge type that sticks to surfaces and explode by a proximity."
ATT.SortOrder = 1

ATT.Icon = Material("entities/attachs/cod2019_ammo_gl_mine.png", "mips smooth")
ATT.MenuCategory = "ARC9 - MW2019 Attachments"
ATT.AutoStats = true
ATT.Free = false

ATT.ShootEntUBGL = "arc9_cod2019_proj_40mm_mine"
ATT.Category = {"cod2019_ammo_ubgl"}

ARC9.LoadAttachment(ATT, "cod2019_ammo_ubgl_mine")

/////////////////////////// -- cod2019_ammo_ubgl_energy
ATT = {}

ATT.PrintName = "Energy Nade"
ATT.CompactName = "Energy"
ATT.Description = "Changes the nade type to an energy type nade that explodes with disintegration effects."
ATT.SortOrder = 1

ATT.Icon = Material("entities/attachs/cod2019_ammo_gl_energy.png", "mips smooth")
ATT.MenuCategory = "ARC9 - MW2019 Attachments"
ATT.AutoStats = true
ATT.Free = false

ATT.ShootEntUBGL = "arc9_cod2019_proj_40mm_energy"
ATT.Category = {"cod2019_ammo_ubgl"}

ARC9.LoadAttachment(ATT, "cod2019_ammo_ubgl_energy")



//////////////////////////////////////////////// -- 12-Gauge Deputy (UB Shotgun) Ammo
/////////////////////////// -- cod2019_ammo_sg_magnum
ATT = {}

ATT.MenuCategory = "ARC9 - MW2019 Attachments"
ATT.PrintName = "8.5mm Magnum Buckshot"
ATT.CompactName = "MAG"
ATT.Icon = Material("entities/attachs/cod2019_ammo_sg_magnum.png", "mips smooth")
ATT.Description = "High-power buckshot load with fewer larger lead pellets.\nProvides better close range power, but range and precision is worse."
ATT.SortOrder = 1

ATT.Free = false
ATT.Category = {"cod2019_ammo_ubgl_sg"}


ATT.NumOverrideUBGL = 6

ATT.RecoilKickMultUBGL = 1.25
ATT.RecoilAutoControlMultUBGL = 0.75

ATT.SpreadMultUBGL = 1.21

ATT.DamageMaxMultUBGL = 1.1
ATT.DamageMinMultUBGL = 0.88

ATT.PPVehicleDamageMultUBGL = 1.14
ARC9.LoadAttachment(ATT, "cod2019_ammo_ubgl_sg_magnum")

/////////////////////////// -- cod2019_ammo_sg_slug

ATT = {}

ATT.MenuCategory = "ARC9 - MW2019 Attachments"
ATT.PrintName = "70mm Full-bore Slug"
ATT.CompactName = "SLUG"
ATT.Icon = Material("entities/attachs/cod2019_ammo_sg_slug.png", "mips smooth")
ATT.Description = "Single large projectile loaded in the shotshell.\nThe aerodynamic pellet has much higher effective range."
ATT.SortOrder = 3

ATT.Free = false
ATT.Category = {"cod2019_ammo_ubgl_sg"}

ATT.SpreadMultUBGL = 0.66

ATT.RangeMaxMultUBGL = 1.85

ATT.NumOverrideUBGL = 1
ATT.RicochetChanceAddUBGL = 0.04
ATT.ImpactForceMultUBGL = 1.55

ATT.DamageMinMultUBGL = 1.6
ATT.DamageMaxMultUBGL = 0.98


ATT.CustomCrosshairUBGL = false

 -- Regular Stats
ATT.BodyDamageMultsUBGL = {
    [HITGROUP_HEAD] = 1.45,
    [HITGROUP_CHEST] = 1,
    [HITGROUP_STOMACH] = 1,
    [HITGROUP_LEFTARM] = 0.85,
    [HITGROUP_RIGHTARM] = 0.85,
    [HITGROUP_LEFTLEG] = 0.77,
    [HITGROUP_RIGHTLEG] = 0.77,
}



ATT.PPVehicleDamageMultUBGL = 2.04
ARC9.LoadAttachment(ATT, "cod2019_ammo_ubgl_sg_slug")

/////////////////////////// -- cod2019_ammo_sg_flechette
ATT = {}

ATT.MenuCategory = "ARC9 - MW2019 Attachments"
ATT.PrintName = "Flechette"
ATT.CompactName = "FLE"
ATT.Icon = Material("entities/attachs/cod2019_ammo_sg_flechette.png", "mips smooth")
ATT.Description = "Load containing thin, dart-shaped projectiles.\nProvides a tighter spread and better range as well as much higher penetration, but much lower stopping power."
ATT.SortOrder = 5

ATT.Free = false
ATT.Category = {"cod2019_ammo_ubgl_sg"}

ATT.NumAddUBGL = 4

ATT.DamageMaxMultUBGL = 0.88
ATT.DamageMinMultUBGL = 1.17

ATT.RangeMinMultUBGL = 1.2
ATT.RangeMaxMultUBGL = 1.32
ATT.PenetrationAddUBGL = 3

ATT.PPVehicleDamageMultUBGL = 1.53
ARC9.LoadAttachment(ATT, "cod2019_ammo_ubgl_sg_flechette")



/////////////////////////// -- cod2019_ammo_sg_rebounder
ATT = {}

ATT.MenuCategory = "ARC9 - MW2019 Attachments"
ATT.PrintName = "10mm Rebounder Rounds"
ATT.CompactName = "RBD"
ATT.Icon = Material("entities/attachs/cod2019_ammo_sg_magnum.png", "mips smooth")
ATT.Description = "Load containing specialized pellets with a high chance to ricochet.\nThe pellet will bounce at any angle, and increases damage dramatically as it ricochets.\nHowever, it does minimal damage on direct impact."
ATT.SortOrder = 7

ATT.Free = false
ATT.Category = {"cod2019_ammo_ubgl_sg"}

ATT.DamageMinMultUBGL = 0.81
ATT.DamageMaxMultUBGL = 0.74
ATT.NumOverrideUBGL = 6

ATT.RicochetChanceOverrideUBGL = 0.62
ATT.RicochetAngleMaxOverrideUBGL = 110
ATT.PPRicochetRoundUBGL = true
ATT.PenetrationDeltaUBGL = 0.68
ATT.RicochetSeekingUBGL = true
ATT.RicochetSeekingRangeUBGL = 245
ATT.RicochetSeekingAngleUBGL = 23

ATT.TracerColorUBGL = Color(255, 255, 255, 150)
ATT.TracerSizeAddUBGL = -0.5

ATT.PPVehicleDamageMultUBGL = 0.57
ARC9.LoadAttachment(ATT, "cod2019_ammo_ubgl_sg_rebounder")


/////////////////////////// -- cod2019_ammo_hr
-- ATT = {}

-- ATT.MenuCategory = "ARC9 - MW2019 Attachments"
-- ATT.PrintName = "Dragon's Breath"
-- ATT.CompactName = "DB"
-- ATT.Icon = Material("entities/attachs/cod2019_ammo_sg_db.png", "mips smooth")
-- ATT.Description = "12 gauge incendiary ammunition engulfs targets in a wall of fire and sparks. 3000 °F magnesium shards torch enemies, dealing heavy damage over time while ignited."
-- ATT.SortOrder = 9

-- ATT.Free = false
-- ATT.Category = {"cod2019_ammo_ubgl_sg"}

-- ATT.ExplosionEffectUBGL = "cod2019_muzzle_db"
-- ATT.ImpactDecalUBGL = "Dark"
-- ATT.ImpactEffectUBGL = "cod2019_muzzle_he"

-- ATT.MuzzleParticleUBGL = "muzzleflash_shotgun"
-- ATT.TracerEffectUBGL = "cod2019_tracer_inc"

-- ATT.DamageTypeUBGL = DMG_BURN + DMG_SLOWBURN
-- ATT.DamageTypeOverrideUBGL = DMG_BURN + DMG_SLOWBURN

-- ATT.DamageMaxMultUBGL = 0.9
-- ATT.DamageMinMultUBGL = 0.9

-- local cov = 1 -- ??

-- local badblood = { -- it's actually the good type
    -- [-1] = true,
    -- [3] = true,
-- }

-- ATT.Hook_BulletImpact = function(wep,data)
    -- local ent = data.tr.Entity

    -- local test1 = !(ent:IsNPC() or ent:IsPlayer() or ent:IsNextBot()) and true or false
    -- local test2 = (!ent:GetBloodColor() or badblood[ent:GetBloodColor()]) and true or false

    -- if IsValid(ent) and !test1 then
        -- if vFireInstalled then
            -- CreateVFire(ent, data.tr.HitPos, data.tr.HitNormal, data.dmg:GetDamage() * 0.02)
        -- else
            -- ent:Ignite(1.5, 0)
        -- end
    -- end

    -- if IsValid(ent) and (test1 or test2) then
        -- data.dmg:SetDamage(data.dmg:GetDamage() * cov)
        -- local eff = EffectData()
        -- eff:SetOrigin(data.tr.HitPos)
        -- util.Effect("cball_bounce", eff)
    -- end
-- end

-- ARC9.LoadAttachment(ATT, "cod2019_ammo_ubgl_sg_db")

ATT = {}
ATT.PrintName = "Grenade explosive de 40 mm"
ATT.CompactName = "40 mm HE"
ATT.Description = "Munition explosive de dotation du MGL. Sélection obligatoire avant le tir."
ATT.SortOrder = 1
ATT.Icon = Material("arc9/def_att_icons/ammotype.png", "mips smooth")
ATT.MenuCategory = "ARC9 - MW2019 Attachments"
ATT.Category = {"cod2019_ammo_gl"}
ATT.Free = true
ATT.ShootEnt = "arc9_cod2019_proj_40mm_hel"
ARC9.LoadAttachment(ATT, "cod2019_ammo_gl_he")

