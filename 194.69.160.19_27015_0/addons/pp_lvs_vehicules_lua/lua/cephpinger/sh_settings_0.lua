-- oink.industries
-- lua source: addons/pp_lvs_vehicules_lua/lua/cephpinger/sh_settings.lua
CEPHPINGER = CEPHPINGER or {}

local P = CEPHPINGER
local SERVER_FLAGS = { FCVAR_ARCHIVE, FCVAR_REPLICATED, FCVAR_NOTIFY }

P.UnitsPerMetre = 1 / 0.01905

P.PingerSettings = {
	{ cv = "health", name = "Points de vie", def = 7700, min = 1000, max = 50000, dec = 0, help = "S’applique aux prochains Pingers." },
	{ cv = "damage_mul", name = "Dégâts des armes (×)", def = 1, min = 0.25, max = 5, dec = 2, help = "Concerne les canons à plasma, le plasma chargé et l’onde IEM." },
	{ cv = "speed_mul", name = "Vitesse de marche et de course (×)", def = 1, min = 0.5, max = 2, dec = 2, help = "S’applique aux prochains Pingers." },
	{ cv = "ping_radius", name = "Rayon de l’onde IEM (m)", def = 27, min = 5, max = 80, dec = 0 },
	{ cv = "ping_cooldown", name = "Recharge de l’onde IEM (s)", def = 14, min = 2, max = 120, dec = 0 },
	{ cv = "emp_time_mul", name = "Durée du brouillage IEM (×)", def = 1, min = 0.25, max = 4, dec = 2, help = "À 1, l’effet dure de 4 à 9 secondes selon la distance." },
	{ cv = "wreck_time", name = "Durée de vie de l’épave (s)", def = 120, min = 5, max = 1800, dec = 0 },
	{ cv = "dodge", name = "Autoriser les esquives", def = 1, bool = true, help = "Appuyez deux fois sur la touche de déplacement latéral ou de recul." },
}

P.AISettings = {
	{ cv = "ai_scare", name = "Intimider les joueurs avant d’attaquer", def = 1, bool = true, help = "Le Pinger suit les joueurs à pied, rugit, simule une charge et tire en l’air. Il riposte aussitôt si on lui tire dessus." },
	{ cv = "ai_patience", name = "Patience (s)", def = 25, min = 5, max = 180, dec = 0, help = "Temps passé à intimider un joueur qui reste sur place." },
	{ cv = "ai_accuracy", name = "Précision (×)", def = 1, min = 0.25, max = 3, dec = 2 },
	{ cv = "ai_range", name = "Portée de détection (m)", def = 115, min = 20, max = 400, dec = 0 },
	{ cv = "ai_grudge", name = "Durée de la poursuite (s)", def = 30, min = 5, max = 300, dec = 0, help = "Temps pendant lequel l’IA poursuit son agresseur." },
	{ cv = "ai_radius", name = "Rayon de patrouille (m)", def = 85, min = 10, max = 1000, dec = 0, help = "Le point de départ sert de centre à la patrouille." },
	{ cv = "ai_patrol", name = "Patrouiller au repos", def = 1, bool = true },
	{ cv = "ai_heavy", name = "Utiliser le plasma chargé", def = 1, bool = true },
	{ cv = "ai_ping", name = "Utiliser l’onde IEM", def = 1, bool = true },
	{ cv = "ai_dodge", name = "Esquiver après un impact", def = 1, bool = true },
	{ cv = "ai_roar", name = "Rugir", def = 1, bool = true },
}

P.cv = P.cv or {}

for _, List in ipairs( { P.PingerSettings, P.AISettings } ) do
	for _, D in ipairs( List ) do
		P.cv[ D.cv ] = CreateConVar( "cephpinger_"..D.cv, tostring( D.def ), SERVER_FLAGS, "Pinger ceph · "..D.name, D.bool and 0 or D.min, D.bool and 1 or D.max )
	end
end

function P.Get( Name )
	local cv = P.cv[ Name ]

	return cv and cv:GetFloat() or 1
end

function P.On( Name )
	local cv = P.cv[ Name ]

	return not cv or cv:GetBool()
end

if CLIENT then
	P.cvHUD = CreateClientConVar( "cephpinger_hud", "1", true, false, "Pinger ceph · Affichage de style Crysis (0 pour l’interface LVS)", 0, 1 )
	P.cvScreenFX = CreateClientConVar( "cephpinger_screen_fx", "1", true, false, "Pinger ceph · Éclair, teinte et givre à l’écran lors d’une IEM", 0, 1 )
	P.cvPrints = CreateClientConVar( "cephpinger_footprints", "1", true, false, "Pinger ceph · Empreintes sur sol meuble", 0, 1 )
	P.cvShake = CreateClientConVar( "cephpinger_shake", "1", true, false, "Pinger ceph · Secousses de la caméra à chaque pas", 0, 1 )
end

