-- oink.industries
-- lua source: addons/pp_clinic/lua/pp/clinic/modules/reprinting/sh_config.lua
PPReprint.Config = {
    Enabled = true,
    Duration = 30,
    RecoveryDuration = 10,
    CharacterBootDuration = 5,
    ExitGrace = 10,
    CapsuleModel = "models/cyberpod/cyberpod.mdl",
    SeatOffset = Vector(4, 0, 8),
    SeatAngles = Angle(0, 0, 0),
    BodyOffset = Vector(4, 0, 10),
    BodyAngles = Angle(0, 0, 0),
    CameraOffset = Vector(4, 0, 74),
    CameraAngles = Angle(0, 0, 0),
    Forces = {FIM=true, FIS=true, EM=true},
    AmbientSound = "ambient/machines/combine_shield_loop3.wav",
    Stages = {
        {at=0, label="RÉCUPÉRATION DE LA CONSCIENCE", status="ARCHIVE NEURALE · LIAISON ÉTABLIE", sound="ambient/machines/combine_terminal_idle2.wav"},
        {at=4, label="INITIALISATION DE LA MATRICE", status="ERREUR 0x04 · INTÉGRITÉ CORPORELLE INCOMPLÈTE", sound="ambient/levels/labs/teleport_preblast_suckin1.wav"},
        {at=10, label="IMPRESSION ORGANIQUE", status="RECONSTRUCTION TISSULAIRE · EN COURS", sound="ambient/machines/combine_terminal_idle4.wav"},
        {at=17, label="TRANSFERT NEUROSYNAPTIQUE", status="AVERTISSEMENT · PERCEPTION DÉSYNCHRONISÉE", sound="ambient/energy/zap1.wav"},
        {at=23, label="CALIBRATION SENSORIELLE", status="FIMNet · REDÉMARRAGE DES INTERFACES", sound="buttons/combine_button7.wav"},
        {at=28, label="VALIDATION DU NOUVEAU CORPS", status="CONTRÔLE BIOMÉTRIQUE · CONFORME", sound="buttons/button14.wav"}
    }
}

