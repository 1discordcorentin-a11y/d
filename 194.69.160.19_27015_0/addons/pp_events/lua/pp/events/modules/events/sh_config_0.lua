-- oink.industries
-- lua source: addons/pp_events/lua/pp/events/modules/events/sh_config.lua
PPMiniEvents = PPMiniEvents or {}

PPMiniEvents.Config = {
    EnabledMaps = {
        ["rp_widows_nest"] = true
    },

    MinimumDelay = 60 * 60,
    MaximumDelay = 2 * 60 * 60,
    RetryWithoutPlayers = 5 * 60,
    EventOrder = { "recon_drone", "fire_outbreak", "gas_leak", "power_outage" },
    PathDataFile = "pp_mini_events/drone_paths.json",
    FirePointDataFile = "pp_mini_events/fire_points.json",
    GasPointDataFile = "pp_mini_events/gas_points.json",

    RespiratoryProtection = {
        Bodygroup = "Lunettes et Masques",
        CanineModels = {
            ["models/pp/fim/k9/fim_k9_germanshepherd.mdl"]=true,
            ["models/pp/fim/k9/fim_k9_greatdane.mdl"]=true,
        },
        Models = {
            -- M50, NRBC et Lambda. La variante Spectre (7 sur les modèles
            -- unifiés, 6 police, 5 ghillie) est une protection balistique.
            ["models/pp/fim/male/fim_operator.mdl"] = {[3]=true,[4]=true,[5]=true},
            ["models/pp/fim/female/fim_operator_female.mdl"] = {[3]=true,[4]=true,[5]=true},
            ["models/scp/fim/fim_medical.mdl"] = {[3]=true,[4]=true,[5]=true},
            ["models/scp/fim/fim_operator.mdl"] = {[3]=true,[4]=true,[5]=true},
            ["models/scp/fis/fis_spectre_operator.mdl"] = {[1]=true,[3]=true,[4]=true},
            ["models/scp_female/fim/fim_medical_female.mdl"] = {[3]=true,[4]=true,[5]=true},
            ["models/scp_female/fim/fim_medical_female_balaclava.mdl"] = {[3]=true,[4]=true,[5]=true},
            ["models/scp_female/fim/fim_operator_female.mdl"] = {[3]=true,[4]=true,[5]=true},
            ["models/scp_female/fim/fim_operator_female_balaclava.mdl"] = {[3]=true,[4]=true,[5]=true},
            ["models/scp/fim/fim_police_militaire.mdl"] = {[3]=true,[4]=true},
            ["models/scp/fim/fim_ghillie.mdl"] = {[3]=true,[4]=true},
            ["models/scp_female/fim/fim_police_militaire_female.mdl"] = {[3]=true,[4]=true},
            ["models/scp_female/fim/fim_police_militaire_female_balaclava.mdl"] = {[3]=true,[4]=true},
            ["models/scp_female/fim/fim_ghillie_female.mdl"] = {[3]=true,[4]=true},
            ["models/scp_female/fim/fim_ghillie_female_balaclava.mdl"] = {[3]=true,[4]=true},
            ["models/scp_female/fis/fis_spectre_operator_female.mdl"] = {[1]=true,[3]=true,[4]=true},
            ["models/scp_female/fis/fis_spectre_operator_female_balaclava.mdl"] = {[1]=true,[3]=true,[4]=true},

            ["models/scp_female/fim/fim_alpha_1_female.mdl"] = 3,
            ["models/scp_female/fim/fim_alpha_1_female_balaclava.mdl"] = 3,
            ["models/scp_female/fim/fim_alpha_1_inspecteur_female.mdl"] = 3,
            ["models/scp_female/fim/fim_alpha_1_inspecteur_female_balaclava.mdl"] = 3,
            ["models/scp_female/fim/fim_alpha_1_medical_female.mdl"] = 3,
            ["models/scp_female/fim/fim_alpha_1_medical_female_balaclava.mdl"] = 3,
            ["models/scp_female/fim/fim_alpha_1_police_militaire_female.mdl"] = 3,
            ["models/scp_female/fim/fim_alpha_1_police_militaire_female_hood.mdl"] = 3,
            ["models/scp_female/fim/fim_base_female.mdl"] = 3,
            ["models/scp_female/fim/fim_base_female_balaclava.mdl"] = 3,
            ["models/scp_female/fim/fim_beta_7_female.mdl"] = 3,
            ["models/scp_female/fim/fim_beta_7_female_balaclava.mdl"] = 3,
            ["models/scp_female/fim/fim_beta_7_incendiaire_female.mdl"] = 3,
            ["models/scp_female/fim/fim_beta_7_incendiaire_female_balaclava.mdl"] = 3,
            ["models/scp_female/fim/fim_beta_7_medical_female.mdl"] = 3,
            ["models/scp_female/fim/fim_beta_7_medical_female_balaclava.mdl"] = 3,
            ["models/scp_female/fim/fim_beta_7_nrbc_female.mdl"] = 3,
            ["models/scp_female/fim/fim_beta_7_nrbc_female_balaclava.mdl"] = 3,
            ["models/scp_female/fim/fim_delta_45_engineer_female.mdl"] = 3,
            ["models/scp_female/fim/fim_delta_45_engineer_female_balaclava.mdl"] = 3,
            ["models/scp_female/fim/fim_delta_45_female.mdl"] = 3,
            ["models/scp_female/fim/fim_delta_45_female_balaclava.mdl"] = 3,
            ["models/scp_female/fim/fim_delta_45_medical_female.mdl"] = 3,
            ["models/scp_female/fim/fim_delta_45_medical_female_balaclava.mdl"] = 3,
            ["models/scp_female/fim/fim_delta_45_pilot_female.mdl"] = 3,
            ["models/scp_female/fim/fim_delta_45_pilot_female_balaclava.mdl"] = 3,
            ["models/scp_female/fim/fim_delta_4_female.mdl"] = 3,
            ["models/scp_female/fim/fim_delta_4_female_balaclava.mdl"] = 3,
            ["models/scp_female/fim/fim_delta_4_infiltration_female.mdl"] = 3,
            ["models/scp_female/fim/fim_delta_4_infiltration_female_balaclava.mdl"] = 3,
            ["models/scp_female/fim/fim_delta_4_medical_female.mdl"] = 3,
            ["models/scp_female/fim/fim_delta_4_medical_female_balaclava.mdl"] = 3,
            ["models/scp_female/fim/fim_delta_4_reconnaissance_female.mdl"] = 3,
            ["models/scp_female/fim/fim_delta_4_reconnaissance_female_balaclava.mdl"] = 3,
            ["models/scp_female/fim/fim_nu_7_female.mdl"] = 4,
            ["models/scp_female/fim/fim_nu_7_female_balaclava.mdl"] = 4,
            ["models/scp_female/fim/fim_nu_7_genie_female.mdl"] = 4,
            ["models/scp_female/fim/fim_nu_7_genie_female_balaclava.mdl"] = 4,
            ["models/scp_female/fim/fim_nu_7_infanterie_mecanisee_female.mdl"] = 4,
            ["models/scp_female/fim/fim_nu_7_infanterie_mecanisee_female_hood.mdl"] = 4,
            ["models/scp_female/fim/fim_nu_7_medical_female.mdl"] = 4,
            ["models/scp_female/fim/fim_nu_7_medical_female_balaclava.mdl"] = 4,
            ["models/scp_female/fim/fim_sigma_66_female.mdl"] = 3,
            ["models/scp_female/fim/fim_sigma_66_female_balaclava.mdl"] = 3,
            ["models/scp_female/fim/fim_sigma_66_medical_female.mdl"] = 3,
            ["models/scp_female/fim/fim_sigma_66_medical_female_balaclava.mdl"] = 3,
            ["models/scp_female/fis/fis_spectre_executor_female.mdl"] = 1,
            ["models/scp_female/fis/fis_spectre_executor_female_balaclava.mdl"] = 1,
            ["models/scp_female/fis/fis_spectre_female.mdl"] = 1,
            ["models/scp_female/fis/fis_spectre_female_balaclava.mdl"] = 1,
            ["models/scp_female/fis/fis_spectre_ghost_ghillie_female.mdl"] = 1,
            ["models/scp_female/fis/fis_spectre_ghost_ghillie_female_balaclava.mdl"] = 1,
            ["models/scp_female/fis/fis_spectre_medical_female.mdl"] = 1,
            ["models/scp_female/fis/fis_spectre_medical_female_balaclava.mdl"] = 1,
            ["models/scp_female/fis/fis_spectre_spirits_female.mdl"] = 1,
            ["models/scp_female/fis/fis_spectre_spirits_female_balaclava.mdl"] = 1,
            ["models/scp/fim/fim_base.mdl"] = 3,
            ["models/scp/fim/fim_alpha_1.mdl"] = 3,
            ["models/scp/fim/fim_alpha_1_inspecteur.mdl"] = 3,
            ["models/scp/fim/fim_alpha_1_medical.mdl"] = 3,
            ["models/scp/fim/fim_alpha_1_police_militaire.mdl"] = 3,
            ["models/scp/fim/fim_beta_7.mdl"] = 3,
            ["models/scp/fim/fim_beta_7_incendiaire.mdl"] = 3,
            ["models/scp/fim/fim_beta_7_medical.mdl"] = 3,
            ["models/scp/fim/fim_beta_7_nrbc.mdl"] = 3,
            ["models/scp/fim/fim_delta_4.mdl"] = 3,
            ["models/scp/fim/fim_delta_4_infiltration.mdl"] = 3,
            ["models/scp/fim/fim_delta_4_medical.mdl"] = 3,
            ["models/scp/fim/fim_delta_4_reconnaissance.mdl"] = 3,
            ["models/scp/fim/fim_delta_45.mdl"] = 3,
            ["models/scp/fim/fim_delta_45_engineer.mdl"] = 3,
            ["models/scp/fim/fim_delta_45_medical.mdl"] = 3,
            ["models/scp/fim/fim_delta_45_pilot.mdl"] = 3,
            ["models/scp/fim/fim_nu_7.mdl"] = 4,
            ["models/scp/fim/fim_nu_7_genie.mdl"] = 4,
            ["models/scp/fim/fim_nu_7_infanterie_mecanisee.mdl"] = 4,
            ["models/scp/fim/fim_nu_7_medical.mdl"] = 4,
            ["models/scp/fim/fim_sigma_66.mdl"] = 3,
            ["models/scp/fim/fim_sigma_66_medical.mdl"] = 3,
            ["models/scp/fis/fis_spectre.mdl"] = 1,
            ["models/scp/fis/fis_spectre_executor.mdl"] = 1,
            ["models/scp/fis/fis_spectre_ghost_ghillie.mdl"] = 1,
            ["models/scp/fis/fis_spectre_medical.mdl"] = 1,
            ["models/scp/fis/fis_spectre_spirits.mdl"] = 1,
        },
    },

    GasLeak = {
        Name = "Bombe chimique", Radius = 320, MaximumDuration = 15 * 60,
        RepairDuration = 30, SpecialistRepairDuration = 10,

        FailureExposure = 30,
        MiniGameTimeout = 180,
        RepairRange = 125, LethalExposure = 300, RecoveryPerSecond = 2,

        Model = "models/props_c17/canister01a.mdl",
        SpecialistJobs = {beta7_nrbc = true, spectre_spirits = true},
        Hallucinations = {Enabled = true, Chat = true, Gestures = true, MaxModels = 3},

        IgnitionClasses = {
            ["env_fire"] = true, ["entityflame"] = true,
            ["pp_minievent_fire"] = true,
            ["arc9_cod2019_fire_pool"] = true,
            ["arc9_cod2019_thermite"] = true,
            ["arc9_cod2019_thrownmolotov"] = true,
            ["arc9_cod2019_proj_40mm_inc"] = true,
        },
    },
    PowerOutage = {

        Name = "Coupure de courant", RepairDuration = 30, RepairRange = 150,
        RepairJobs = {spectre_spirits = true, delta45_ingenieur = true},
        MiniGameTimeout = 240,
        HoldUse = false,
        ShakeRadius = 50000, ShakeAmplitude = 6, ShakeFrequency = 12, ShakeDuration = 4,

        InitiallyPowered = true,
    },

    SAM = {
        Category = "Projet Patate",
        ForcePermission = "pp_minievent_force",
        BlockPermission = "pp_minievent_block",
        PathPermission = "pp_minievent_path",
        FirePointPermission = "pp_minievent_fire_points",
        GasPointPermission = "pp_minievent_gas_points"
    },

    Sounds = {
        Warning = "ambient/alarms/klaxon1.wav",
        WarningTick = "ambient/alarms/warningbell1.wav",
        Scan = "npc/scanner/scanner_scan1.wav",
        Detection = "npc/scanner/scanner_photo1.wav",
        DroneLoop = "thrusters/jet03.wav",
        HelicopterLoop = "mw_infil/sas1_veh1_ext_ster_pan.wav",
        FireAlarm = "ambient/alarms/alarm1.wav"
    },

    ReconDrone = {
        Name = "Drone de reconnaissance ennemi",
        WarningDuration = 10,
        Duration = 30,

        Model = "models/vehicles/aircraft/bo_veh_air_blackbird.mdl",
        ModelScale = 1,

        AngleOffset = Angle(0, -90, 0),
        AltitudeBelowSky = 500,
        FlightDistance = 14000,
        FadeDuration = 2,
        DroneSoundVolume = 0.32,
        DroneSoundLevel = 140,
        DroneSoundAttenuation = 0.8,
        DroneSoundPitch = 100,

        ScanInterval = 0.25,
        ScanPulseInterval = 4,
        MovementSpeedThreshold = 18,

        Flare = {
            EntityClass = "mw_infil_flare_thrown",
            Lifetime = 50,
                SoundVolume = 0.35
        },

        Deployment = {

            HelicopterClass = "mw_infil",
            HelicopterLifetime = 36.8,

            HelicoptersPerWave = 3,
            WaveInterval = 10,
            NPCLifetime = 20 * 60,

            PilotBodyBone = "body_animate_jnt",
            PilotLocalPosition = Vector(118, -27, -122),
            PilotLocalAngle = Angle(0, 0, 0),
            NPCClasses = {
                "npc_pp_cmo_soldier",
                "npc_pp_cmo_soldier",
                "npc_pp_cmo_medic"
            },
            NPCDefinitions = {
                ["npc_pp_gi_soldier"] = {
                    Model = "models/eft/bosses/black_division.mdl",
                    Weapons = {"weapon_vj_m16a1", "weapon_vj_spas12"}
                },
                ["npc_pp_gi_medic"] = {
                    Model = "models/eft/bosses/black_division.mdl",
                    Visual = {BodygroupChoices = {[7] = {1}}},
                    Weapons = {"weapon_vj_smg1", "weapon_vj_glock17"}
                }
            }
        }
    },

    FireOutbreak = {
        Name = "Incendie",
        WarningDuration = 0,
        MaximumDuration = 10 * 60,
        MinimumSpacing = 72,
        ExtinguisherHits = 4,
        FireSize = 110,
        FireAttack = 2,
        DamageScale = 3,
        RemovePointRadius = 256,
        FireAlarmVolume = 0.42,

        FireAlarmSoundLevel = 95,

        Smoke = {
            Radius = 420,
            Height = 480,
            BaseSpread = 110,
            Rate = 24,
            Speed = 42,
            StartSize = 100,
            EndSize = 340,
            JetLength = 320,
            Color = "68 72 76",
            Alpha = 210
        },

        Oxygen = {
            ExtinguisherCapacity = 60,
            ExtinguisherRechargeDuration = 30,
            DefaultCapacity = 5,
            DefaultRechargeDuration = 5,
            SuffocationPercentPerSecond = 0.01
        }
    }
}

