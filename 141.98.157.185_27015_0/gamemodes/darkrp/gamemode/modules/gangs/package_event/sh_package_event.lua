-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/gangs/package_event/sh_package_event.lua
Gangs.PackageEvent = Gangs.PackageEvent or {}

nw.Register "gangPackageCarrier"
	:Write(net.WriteBool)
	:Read(net.ReadBool)
	:SetLocalPlayer()

function PLAYER:IsGangPackageCarrier()
	return self:GetNetVar("gangPackageCarrier") and true or false
end

Gangs.PackageEvent.QueueDuration = 2700
-- Seconds after the package spawns; event ends automatically if no delivery (15 minutes).
Gangs.PackageEvent.MaxRuntime = 900
Gangs.PackageEvent.CrownMaxRuntime = 600
-- kingcap.mdl ships a .phy (king_boos_crown.mdl had none, so it floated with no physics).
Gangs.PackageEvent.CrownModel = "models/sinful/smo/kingcap.mdl"
-- Precache so the model is ready on first crown spawn (util.IsValidModel is unreliable for
-- mounted-but-not-yet-precached models, which made the entity fall back to the box).
util.PrecacheModel(Gangs.PackageEvent.CrownModel)
Gangs.PackageEvent.MinPointSeparation = 9000
Gangs.PackageEvent.PickupUseRange = 96
Gangs.PackageEvent.DropoffRadius = 160
Gangs.PackageEvent.DeliveryCredits = 1
Gangs.PackageEvent.LongestHoldCredits = 2
-- Delay before longest-hold Turfs.Notify so it does not overlap the delivery or timeout banner (~6s on screen).
Gangs.PackageEvent.LongestHoldNotifyDelay = 7
-- Hunter circle2x2.mdl: approximate outer diameter at scale 1 (Hammer units). Scale chosen so ring size
-- matches the sphere used for delivery (DistToSqr vs DropoffRadius), unlike the larger turf ring.
Gangs.PackageEvent.DropoffCircleModelBaseDiameter = 128
Gangs.PackageEvent.DropoffCircleScale = (2 * Gangs.PackageEvent.DropoffRadius) / Gangs.PackageEvent.DropoffCircleModelBaseDiameter
Gangs.PackageEvent.DropoffCircleColor = Color(40, 255, 100, 200)
Gangs.PackageEvent.DebuffWeapons = {
	bhop_swep = true,
	weapon_lightsaber = true,
	grappling_hook = true,
	weapon_rocket_jumper = true,
	weapon_cg_snowball_blaster = true,
	plank = true,
	sw_lightsaber = true,
	m9k_sledge_hammer = true,
	m9k_machete = true,
	weapon_rebel_axe = true,
}

-- Two pools per map: each run, one pool is package pickup and the other is drop-off (~50% swap).
Gangs.PackageEvent.FixedSpawnPairs = Gangs.PackageEvent.FixedSpawnPairs or {}
Gangs.PackageEvent.FixedSpawnPairs[Cloud.MapName] = {
	pool_a = {
		Vector(33.315632, -5356.682129, -200),
		Vector(-2746.111328, -5312.747070, -200),
		Vector(-2008.179443, -4537.629395, -200),
	},
	pool_b = {
		Vector(1723.564087, 6132.226074, -200),
		Vector(569.892761, 7278.991699, -200),
		Vector(2236.236816, 7279.415527, -200),
	},
}
