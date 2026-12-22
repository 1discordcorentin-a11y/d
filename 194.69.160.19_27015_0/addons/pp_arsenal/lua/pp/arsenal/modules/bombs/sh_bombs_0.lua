-- oink.industries
-- lua source: addons/pp_arsenal/lua/pp/arsenal/modules/bombs/sh_bombs.lua
local B=PPTacticalBombs
B.Config={MaxPerPlayer=3,MaxTotal=32,ArmingDelay=0,UseDistance=110,
    TimerMin=10,TimerMax=3600,Damage=500,BlastRadius=500,
    Model="models/weapons/w_sb_planted.mdl",ViewModel="models/weapons/v_sb.mdl",WorldModel="models/weapons/w_sb.mdl",
    DefuseTime=4,FailureDetonationChance=.5,Experts={nu7_genie=true,spectre_spirits=true}}
B.Modes={timer="Minuteur"}
B.Games = {"Séquence de sécurité", "Câblage", "Mémoire", "Fréquences", "Priorités"}
B.PreviewStep = 0.68
B.TrainingClass = "weapon_pp_training_bomb"

B.Sounds={Plant="weapons/suicidebomb/c4_plant.mp3",Beep="weapons/suicidebomb/c4_beep1.mp3",
    Click="weapons/suicidebomb/c4_click.mp3",Disarm="weapons/suicidebomb/c4_disarm.mp3",
    Explode="weapons/suicidebomb/c4_explode1.mp3"}
function B.FormatTime(seconds)
    seconds=math.max(0,math.ceil(tonumber(seconds) or 0))
    return string.format("%02d:%02d",math.floor(seconds/60),seconds%60)
end
function B.Operational(p, planting)
    if not IsValid(p) or not p:IsPlayer() or not p:Alive() or p:InVehicle() or PPGM.EMP.Active(p) then return false end
    local move = p:GetMoveType()
    if move ~= MOVETYPE_WALK and move ~= MOVETYPE_NOCLIP then return false end
    -- Le réglage et la pose seuls sont disponibles en noclip. Le désamorçage reste à pied.
    local silent = move == MOVETYPE_NOCLIP or p.PP_CoreStaffNoClipActive == true
        or p:GetNWBool("PP_CoreStaffNoClipActive",false)
    if silent and not planting then return false end
    return not p:GetNWBool("PPChar_NoActiveCharacter",false) and not p:GetNWBool("PPChar_IsK9",false)
        and not p:GetNW2Bool("CH_AdvMedic_IsUnconscious",false)
        and not p:GetNWBool("WZM_IsSleeping",false) and not p:GetNWBool("PP_RopeTravel",false)
        and not p:GetNWBool("PPAC130_Active",false) and not p:GetNWBool("ksus_plySatelCameraIsActive",false)
        and not (PPLimbo and isfunction(PPLimbo.InDimension) and PPLimbo.InDimension(p))
        and not (PPRaven and isfunction(PPRaven.InDimension) and PPRaven.InDimension(p))
        and not (PPAngelReturn and isfunction(PPAngelReturn.IsActive) and PPAngelReturn.IsActive(p))
        and not (PPReprint and isfunction(PPReprint.IsPrinting) and PPReprint.IsPrinting(p)), silent
end
function B.Expert(p)
    return B.Config.Experts[p:GetNWString("PPChar_Specialization","")]==true
end

