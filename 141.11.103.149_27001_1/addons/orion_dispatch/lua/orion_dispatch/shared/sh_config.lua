-- oink.industries
-- lua source: addons/orion_dispatch/lua/orion_dispatch/shared/sh_config.lua
OrionDispatch.Config = {
	AddonName  = "Orion Dispatch",
	ChatPrefix = "[Dispatch]",

	Categories = {
		{
			id      = "police",
			label   = "Police",
			color   = Color(80, 140, 255),
			enabled = true,
			icon    = "orion_dispatch/icons/police",
			jobs    = { "Policier" },
		},
		{
			id      = "ems",
			label   = "EMS",
			color   = Color(60, 210, 120),
			enabled = true,
			icon    = "orion_dispatch/icons/ems",
			jobs    = { "Médecin" },
		},
		{
			id      = "fire",
			label   = "Pompiers",
			color   = Color(255, 100, 55),
			enabled = true,
			icon    = "orion_dispatch/icons/fire",
			jobs    = { "Pompier" },
		},
		{
			id      = "tow",
			label   = "Dépanneur",
			color   = Color(255, 195, 50),
			enabled = true,
			icon    = "orion_dispatch/icons/tow",
			jobs    = { "Mécanicien" },
		},
	},

	-- Paramètres des notifications d'alerte
	Alert = {
		MaxVisible   = 2,   -- nombre max de notifs affichées simultanément
		Spacing      = 8,   -- espace en px entre chaque notif
		OffsetRight  = 16,  -- marge depuis le bord droit
		OffsetBottom = 20,  -- marge depuis le bas
		Duration     = 10,  -- durée (secondes) avant disparition automatique d'une notif

		-- Distance à laquelle le waypoint disparaît automatiquement.
		-- 1 unité GMod ≈ 0.01905 m  →  50 unités ≈ 1 m
		-- Exemples : 50 ≈ 1 m | 100 ≈ 2 m | 200 ≈ 4 m | 500 ≈ 9.5 m
		DespawnDist  = 600,
	},
}

