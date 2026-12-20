-- oink.industries
-- lua source: addons/darkrpmodification/lua/darkrp_customthings/jobs.lua
-- ==========================================
--          PULSE - JOBS DARKRP
-- ==========================================

-- Modèle par défaut pour les métiers sans skin (CHANGE-LE par le skin que tu veux)
local DEFAULT_MODEL = ""

-- CIVIL
TEAM_CITOYEN = DarkRP.createJob("Citoyen", {
    color = Color(180, 180, 180),
    model = { DEFAULT_MODEL },
    description = "Un habitant de la ville.",
    weapons = {"pulse_inventory","weapon_pulse_phone","pulse_portefeuille"},
    command = "citoyen",
    max = 0,
    salary = 5,
    admin = 0,
    vote = false,
    hasLicense = false,
    category = "Civil"
})


-- CIVIL
TEAM_MECHANIC = DarkRP.createJob("Mécanicien", {
    color = Color(180, 180, 180),
    model = { DEFAULT_MODEL },
    description = "Un habitant de la ville, habilité a réparer des véhicules.",
    weapons = {"glide_repair","pulse_inventory","weapon_pulse_phone","pulse_portefeuille"},
    command = "mecanicien",
    max = 4,
    salary = 5,
    admin = 0,
    vote = false,
    hasLicense = false,
    category = "Civil"
})


TEAM_AVOCAT = DarkRP.createJob("Avocat", {
    color = Color(110, 90, 160),
    model = { DEFAULT_MODEL },
    description = "Un professionnel du droit qui défend les citoyens devant la justice.",
    weapons = {"pulse_inventory","weapon_pulse_phone","pulse_portefeuille"},
    command = "avocat",
    max = 3,
    salary = 5,
    admin = 0,
    vote = false,
    category = "Civil"
})

TEAM_TAXI = DarkRP.createJob("Chauffeur de taxi", {
    color = Color(230, 190, 40),
    model = { DEFAULT_MODEL },
    description = "Un chauffeur qui transporte les habitants dans toute la ville.",
    weapons = {"pulse_inventory","weapon_pulse_phone","pulse_portefeuille"},
    command = "taxi",
    max = 3,
    salary = 5,
    admin = 0,
    vote = false,
    category = "Civil"
})

--TEAM_METH = DarkRP.createJob("Fabricant de Meth", {
--    color = Color(180, 70, 70),
--    model = { DEFAULT_MODEL },
--    description = "Un fabricant de produits illégaux.",
--    weapons = {"weapon_ch_atm_card","pulse_inventory"},
--    command = "fabricantmeth",
--    max = 8,
--    salary = 5,
--    admin = 0,
--    vote = false,
--    category = "Illégal"
--})


TEAM_COCAINE = DarkRP.createJob("Fabricant de Cocaine", {
    color = Color(180, 70, 70),
    model = { DEFAULT_MODEL },
    description = "Un fabricant de produits illégaux.",
    weapons = {"pulse_inventory","weapon_pulse_phone","pulse_portefeuille"},
    command = "fabricantcocaine",
    max = 8,
    salary = 5,
    admin = 0,
    vote = false,
    category = "Illégal"
})


-- POLICE
TEAM_POLICIER = DarkRP.createJob("Policier", {
    color = Color(50, 100, 190),
    model = {"models/eliot/lssd/male/male_01.mdl","models/eliot/lssd/male/male_02.mdl","models/eliot/lssd/male/male_03.mdl","models/eliot/lssd/male/male_04.mdl","models/eliot/lssd/male/male_05.mdl","models/eliot/lssd/male/male_06.mdl","models/eliot/lssd/male/male_07.mdl","models/eliot/lssd/male/male_08.mdl","models/eliot/lssd/male/male_09.mdl","models/eliot/lssd/male/male_10.mdl","models/eliot/lssd/male/male_11.mdl"},
    description = "Un agent chargé de faire respecter la loi.",
    weapons = {"tfa_ins2_glock_19","weapon_rpt_stungun","weapon_rpt_finebook","weapon_rpt_handcuff","pulse_inventory","weaponchecker","weapon_pulse_phone","weapon_mdt_tablet","pulse_portefeuille"},
    command = "policier",
    max = 20,
    salary = 15,
    admin = 0,
    vote = false,
    hasLicense = false,
    category = "Services"
})


-- ACU
TEAM_ACU = DarkRP.createJob("ACU", {
    color = Color(50, 100, 190),
    model = {""},
    description = "Un agent chargé d'être en civil et de faire du flagrant délit.",
    weapons = {"tfa_ins2_glock_19","weapon_rpt_stungun","weapon_rpt_handcuff","pulse_inventory","weaponchecker","weapon_pulse_phone","weapon_mdt_tablet","pulse_portefeuille"},
    command = "acu",
    max = 8,
    salary = 10,
    admin = 0,
    vote = false,
    hasLicense = false,
    category = "Services",
    customCheck = function(ply)
        local grades = {
            ["vip"]        = true,
            ["superadmin"] = true,
            ["respstaff"]  = true,
            ["cofonda"]    = true,
            ["directeur"]  = true,
            ["adminsnr"]   = true,
            ["admin"]      = true,
            ["chefmodo"]   = true,
            ["modosnr"]    = true,
        }
        return grades[ply:GetUserGroup()] == true
    end,
    CustomCheckFailMsg = "Ce job est réservé aux VIP."
})




-- SERVICES
TEAM_MEDECIN = DarkRP.createJob("Médecin", {
    color = Color(70, 180, 120),
    model = { "models/player/bbxid/medic/ac_medic_01.mdl", "models/player/bbxid/medic/ac_medic_02.mdl", "models/player/bbxid/medic/ac_medic_03.mdl", "models/player/bbxid/medic/ac_medic_04.mdl", "models/player/bbxid/medic/ac_medic_05.mdl", "models/player/bbxid/medic/ac_medic_06.mdl", "models/player/bbxid/medic/ac_medic_07.mdl", "models/player/bbxid/medic/ac_medic_08.mdl", "models/player/bbxid/medic/ac_medic_09.mdl", "models/player/bbxid/medic/ac_medic_f_01.mdl", "models/player/bbxid/medic/ac_medic_f_02.mdl", "models/player/bbxid/medic/ac_medic_f_03.mdl", "models/player/bbxid/medic/ac_medic_f_04.mdl", "models/player/bbxid/medic/ac_medic_f_05.mdl", "models/player/bbxid/medic/ac_medic_f_06.mdl" },
    description = "Un professionnel de la santé.",
    weapons = {"defibrillator","bandage","first_aid_kit","pulse_inventory","weapon_pulse_phone","pulse_portefeuille"},
    command = "medecin",
    max = 20,
    salary = 15,
    admin = 0,
    vote = false,
    category = "Services"
})

TEAM_SECURITE = DarkRP.createJob("Agent de sécurité", {
    color = Color(80, 120, 160),
    model = { DEFAULT_MODEL },
    description = "Un agent chargé de la sécurité privée.",
    weapons = {"pulse_inventory","weapon_pulse_phone","pulse_portefeuille"},
    command = "agentsecurite",
    max = 8,
    salary = 5,
    admin = 0,
    vote = false,
    hasLicense = false,
    category = "Civil"
})

TEAM_VENDEUR = DarkRP.createJob("Vendeur d'arme", {
    color = Color(100, 140, 100),
    model = { DEFAULT_MODEL },
    description = "Un commerçant spécialisé dans les armes.",
    weapons = {"pulse_inventory","weapon_pulse_phone","pulse_portefeuille"},
    command = "vendeurarme",
    max = 3,
    salary = 5,
    admin = 0,
    vote = false,
    hasLicense = false,
    category = "Civil"
})

TEAM_BANQUIER = DarkRP.createJob("Banquier", {
    color = Color(190, 160, 70),
    model = { DEFAULT_MODEL },
    description = "Un professionnel chargé de gérer les finances.",
    weapons = {"pulse_inventory","weapon_pulse_phone","pulse_portefeuille"},
    command = "banquier",
    max = 4,
    salary = 5,
    admin = 0,
    vote = false,
    category = "Civil"
})


-- ==========================================
-- CONFIGURATION DES EQUIPES
-- ==========================================

-- Métier par défaut des nouveaux joueurs
GAMEMODE.DefaultTeam = TEAM_CITOYEN

-- Métiers appartenant aux forces de l'ordre
GAMEMODE.CivilProtection = {
    [TEAM_POLICIER] = true,
}


-- ==========================================
-- POINTS DE SPAWN PAR METIER
-- ==========================================
if SERVER then
    -- Liste des spawns par défaut (plusieurs points pour éviter que les joueurs se superposent)
    local DEFAULT_POSITIONS = {
        Vector(1857.732666, 671.677368, -39.968750), -- spawn d'origine
        Vector(1787.461670, 580.254578, -39.968758),
        Vector(1802.511963, 795.586853, -39.968758),
        Vector(1975.758301, 796.353149, -39.968758),
        Vector(1977.968506, 561.304199, -39.968758),
        Vector(2129.384766, 559.219482, -39.968758),
        Vector(2139.989014, 784.922424, -39.968758),
    }
    local DEFAULT_ANG = Angle(-0.678044, 179.557816, 0)

    -- Distance minimale à laquelle un autre joueur est considéré comme "sur" le point
    local SPAWN_CHECK_RADIUS = 60

    -- Retourne une position libre parmi la liste (ou une au hasard si toutes sont occupées)
    local function GetFreeSpawn(ply, positions)
        local free = {}
        local radiusSqr = SPAWN_CHECK_RADIUS * SPAWN_CHECK_RADIUS

        for _, pos in ipairs(positions) do
            local occupied = false
            for _, other in ipairs(player.GetAll()) do
                if other ~= ply and other:Alive() and other:GetPos():DistToSqr(pos) < radiusSqr then
                    occupied = true
                    break
                end
            end
            if not occupied then
                free[#free + 1] = pos
            end
        end

        if #free > 0 then
            return free[math.random(#free)]
        end

        return positions[math.random(#positions)]
    end

    -- La table est construite AU MOMENT du spawn (et pas au chargement du fichier),
    -- car TEAM_GARBAGECOLLECTOR est créé par un autre addon, plus tard.
    local function GetJobSpawns()
        local spawns = {}
        local function add(team, pos, ang)
            if team then spawns[team] = { pos = pos, ang = ang } end
        end

        -- Jobs utilisant les spawns par défaut (pos = table de positions)
        add(TEAM_CITOYEN,    DEFAULT_POSITIONS, DEFAULT_ANG)
        add(TEAM_MECHANIC,   DEFAULT_POSITIONS, DEFAULT_ANG)
        add(TEAM_AVOCAT,     DEFAULT_POSITIONS, DEFAULT_ANG)
        add(TEAM_ZMLAB_COOK, DEFAULT_POSITIONS, DEFAULT_ANG)
        add(TEAM_COCAINE,    DEFAULT_POSITIONS, DEFAULT_ANG)
        add(TEAM_SECURITE,   DEFAULT_POSITIONS, DEFAULT_ANG)

        -- Jobs avec un spawn unique (pos = Vector)
        add(TEAM_GARBAGECOLLECTOR, Vector(-3505.809570, 4264.882812, -39.968750), Angle(-0.678044, 179.557816, 0))
        add(TEAM_TAXI,      Vector(-8304.203125, 2753.580566, 63.082161),   Angle(2.328838, -0.675190, 0))
        add(TEAM_ZPIZ_CHEF, Vector(1666.139038, 10685.201172, 200.031250),  Angle(-0.321887, -179.943771, 0))
        add(TEAM_BANQUIER,  Vector(-787.907043, 3065.437988, -39.968750),   Angle(1.535357, -116.217613, 0))
        add(TEAM_VENDEUR,   Vector(-1472.818115, 10043.554688, 192.031250), Angle(0.474075, 178.493805, 0))

        return spawns
    end

    local function TeleportToJobSpawn(ply, delay)
        timer.Simple(delay, function()
            if not IsValid(ply) then return end
            local data = GetJobSpawns()[ply:Team()]
            if not data then return end

            local pos = data.pos
            -- Si c'est une liste de positions, on en choisit une libre
            if istable(pos) then
                pos = GetFreeSpawn(ply, pos)
            end

            ply:SetPos(pos)
            ply:SetEyeAngles(data.ang)
        end)
    end

    -- Respawn après une mort
    hook.Add("PlayerSpawn", "NewG_JobSpawn", function(ply)
        TeleportToJobSpawn(ply, 0)
    end)

    -- Changement de job
    hook.Add("OnPlayerChangedTeam", "NewG_JobSpawnChange", function(ply, oldTeam, newTeam)
        TeleportToJobSpawn(ply, 0.1)
    end)
end
