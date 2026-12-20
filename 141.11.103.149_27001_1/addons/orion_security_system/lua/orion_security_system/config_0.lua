-- oink.industries
-- lua source: addons/orion_security_system/lua/orion_security_system/config.lua
OSS = OSS or {}
OSS.Config = {}

OSS.Config.Version = "1.0.0"

-- 0 = désactivé | 1 = résultats des caméras | 2 = toutes les informations
OSS.Config.Debug = 0

OSS.Config.AdminGroups = { "superadmin" }

OSS.Config.AlertCooldown = 5

OSS.Config.CameraModel = "models/wasted/wasted_kobralost_camera.mdl"
OSS.Config.CameraFOV   = 90
OSS.Config.CameraRange = 1200 -- Distance max de détection en unités Hammer

-- Phrases par type de lieu, détecté depuis le nom de la caméra.
-- La clé est un mot-clé (insensible à la casse) cherché dans le nom de la caméra.
-- "default" est utilisé si aucun mot-clé ne correspond.
OSS.Config.AlertMessages = {

	banque = {
		"Coup de feu détecté à proximité de la banque. Risque de braquage en cours, toutes les unités disponibles doivent intervenir immédiatement.",
		"Tir enregistré par la caméra de la banque. Sécurisez les accès et évacuez les civils.",
		"Incident balistique à la banque. Présence possible d'individus armés, approche avec prudence.",
	},

	magasin = {
		"Tir détecté dans un commerce. Possible tentative de vol à main armée, intervention requise.",
		"Coup de feu repéré dans un magasin. Sécurisez le périmètre et vérifiez la présence de victimes.",
		"Incident armé dans un commerce. Les unités proches doivent se rendre sur place.",
	},

	parking = {
		"Tir détecté dans le parking. Individu armé potentiellement présent, procédez avec prudence.",
		"Coup de feu enregistré au parking. Vérifiez les niveaux et sécurisez la zone.",
		"Incident balistique au parking. Restez vigilants, visibilité réduite.",
	},

	rue = {
		"Tir détecté en voie publique. Sécurisez le secteur et éloignez les civils.",
		"Coup de feu repéré dans la rue. Patrouilles à proximité, veuillez intervenir.",
		"Incident armé en pleine rue. Risque pour les civils, intervention urgente.",
	},

	entrepot = {
		"Tir détecté dans un entrepôt. Zone peu éclairée, approche tactique recommandée.",
		"Coup de feu enregistré dans l'entrepôt. Individu armé possible, renforts conseillés.",
		"Incident balistique dans un entrepôt. Sécurisez les issues avant d'entrer.",
	},

	default = {
		"Un tir a été détecté par la caméra de surveillance. Restez vigilant.",
		"Coup de feu repéré par la caméra. Intervention recommandée.",
		"Tir enregistré dans le champ de vision de la caméra. Procédez avec prudence.",
		"Incident balistique détecté. Unités disponibles, veuillez intervenir.",
		"Tir capté par la caméra. L'individu est potentiellement toujours dans la zone.",
	},
}

