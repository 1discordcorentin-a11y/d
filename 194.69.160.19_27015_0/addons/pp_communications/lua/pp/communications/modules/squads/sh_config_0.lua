-- oink.industries
-- lua source: addons/pp_communications/lua/pp/communications/modules/squads/sh_config.lua
SquadSystem.Config = {}

SquadSystem.Config.Theme = {
    primary = Color(48,226,255),
}

SquadSystem.Config.Key = nil

SquadSystem.Config.Language = "fr"

SquadSystem.Config.Sideboard = {
    showAvatars = true,
}

SquadSystem.Config.BlockDamage = false

SquadSystem.Config.XPRewards = {
    enabled = false,
    frequency = 25,
    amount = 100,
    notify = true,
}

SquadSystem.Config.NPCModels = {
    creator = "models/mossman.mdl",
    publicList = "models/mossman.mdl",
}

SquadSystem.Config.Positions = {
    [1] = {
        name = "Chef d'escouade",
        imgur = "XVgS82g",
    },
    [2] = {
        name = "Chef adjoint",
        imgur = "BaG6mmo",
    },
    [3] = {
        name = "Médecin",
        imgur = "K9NmqdQ",
    },
    [4] = {
        name = "Tireur de précision",
        imgur = "YoUuuxs",
    },
    [5] = {
        name = "Mitrailleur",
        imgur = "yDobdHS",
    },
    [6] = {
        name = "Fusilier",
        imgur = "LbFCAVG",
    },
}

SquadSystem.Config.Communications = {
    ["Need healing"] = {
        label = "Besoin de soins",
        chatMsg = "%PLAYER% demande une prise en charge médicale !",
        overheadMsg = "DEMANDE DES SOINS",
        imgur = "Ew1RYeq",
        color = Color(255,145,145),
        time = 10,
    },
    ["Watching here"] = {
        label = "Je surveille cette zone",
        chatMsg = "%PLAYER% surveille cette zone !",
        overheadMsg = "SURVEILLE CETTE ZONE",
        imgur = "tPjRhA7",
        color = Color(0,238,255),
        time = 5,
    },
    ["Need support"] = {
        label = "Besoin de renforts",
        chatMsg = "%PLAYER% demande des renforts !",
        overheadMsg = "DEMANDE DES RENFORTS",
        imgur = "8h72EhA",
        color = Color(255,0,255),
        time = 5,
    },
    ["On position"] = {
        label = "En position",
        chatMsg = "%PLAYER% est en position !",
        overheadMsg = "EN POSITION",
        imgur = "4MDnmqR",
        color = Color(0,212,28),
        time = 5,
    },
    ["Awating commands"] = {
        label = "En attente d'ordres",
        chatMsg = "%PLAYER% est en attente d'ordres !",
        overheadMsg = "EN ATTENTE D'ORDRES",
        imgur = "nDzyJwx",
        color = Color(255,0,0),
        time = 5,
    },
    ["Sector is clear"] = {
        label = "Secteur sécurisé",
        chatMsg = "%PLAYER% signale que le secteur est sécurisé !",
        overheadMsg = "SECTEUR SÉCURISÉ",
        imgur = "MKQiStY",
        color = Color(0,255,115),
        time = 5,
    },
    ["Ping (Normal)"] = {
        label = "Désigner une position",
        chatMsg = "%PLAYER% a désigné une position !",
        overheadMsg = "POSITION DÉSIGNÉE",
        imgur = "7PwxRm0",
        color = Color(255,166,0),
        time = 5,
        callbackSv = function(ply)
            ply:SquadPing("normal")
        end,
    },
    ["Ping (Enemy)"] = {
        label = "Désigner un ennemi",
        chatMsg = "%PLAYER% a repéré un ennemi !",
        overheadMsg = "ENNEMI REPÉRÉ",
        imgur = "tciaGfe",
        color = Color(255,0,34),
        time = 5,
        callbackSv = function(ply)
            ply:SquadPing("enemy")
        end,
    },
}

SquadSystem.Config.Commands = {
    ["Assemble!"] = {
        label = "Rassemblement !",
        chatMsg = "%PLAYER% ordonne : rassemblement !",
        color = Color(255,255,255),
        imgur = "LQMO027",
    },
    ["All-around defense!"] = {
        label = "Défense circulaire !",
        chatMsg = "%PLAYER% ordonne : défense circulaire !",
        color = Color(255,255,255),
        imgur = "LQMO027",
    },
    ["Defend position!"] = {
        label = "Défendez la position !",
        chatMsg = "%PLAYER% ordonne : défendez la position !",
        color = Color(255,255,255),
        imgur = "LQMO027",
    },
    ["All units! Attack!"] = {
        label = "Attaque générale !",
        chatMsg = "%PLAYER% ordonne : toutes les unités, attaquez !",
        color = Color(255,255,255),
        imgur = "LQMO027",
    },
    ["Cease fire!"] = {
        label = "Cessez le feu !",
        chatMsg = "%PLAYER% ordonne : cessez le feu !",
        color = Color(255,255,255),
        imgur = "LQMO027",
    },
    ["Retreat!"] = {
        label = "Repli !",
        chatMsg = "%PLAYER% ordonne : repliez-vous !",
        color = Color(255,255,255),
        imgur = "LQMO027",
    },
    ["Spread out!"] = {
        label = "Dispersez-vous !",
        chatMsg = "%PLAYER% ordonne : dispersez-vous !",
        color = Color(255,255,255),
        imgur = "LQMO027",
    },
    ["Seek cover!"] = {
        label = "À couvert !",
        chatMsg = "%PLAYER% ordonne : mettez-vous à couvert !",
        color = Color(255,255,255),
        imgur = "LQMO027",
    },
}

