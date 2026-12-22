-- oink.industries
-- lua source: addons/pp_clinic/lua/pp/clinic/modules/reprinting/sh_character_boot.lua
local R = PPReprint

function R.IsDownedHUD(ply)
    return IsValid(ply) and PPChar.ReadPlayerState(ply,"PPChar_CharacterID", 0) > 0
        and not PPChar.ReadPlayerState(ply,"PPChar_NoActiveCharacter", false)
        and (CLIENT and R.PrintPhase(ply) or ply:GetNW2Int("PPReprint_State", 0)) == 0
        and not ply:GetNWBool("WZM_IsSleeping", false)
        and (not ply:Alive() or ply:GetNWBool("PP_Medic_Downed", false)
            or ply:GetNW2Bool("CH_AdvMedic_IsUnconscious", false))
end

if SERVER then
    util.AddNetworkString("PPReprint.HUDBoot")
    util.AddNetworkString("PPReprint.HUDRecovery")
    function R.StartHUDRecovery(ply, kind, duration)
        if not IsValid(ply) then return end
        local id = PPChar.ReadPlayerState(ply,"PPChar_CharacterID", 0)
        local ends = CurTime() + math.Clamp(tonumber(duration) or 10, 0, 60)
        ply:SetNW2Float("PPHUD_RecoveryEnd", ends)
        ply:SetNW2Int("PPHUD_RecoveryCharacter", id)
        net.Start("PPReprint.HUDRecovery")
        net.WriteUInt(id, 32) net.WriteFloat(ends) net.WriteString(kind)
        net.Send(ply)
    end
    local function clearRecovery(ply)
        if IsValid(ply) and ply:GetNW2Float("PPHUD_RecoveryEnd", 0) > CurTime() then
            R.StartHUDRecovery(ply, "", 0)
        end
    end
    hook.Add("PlayerSpawn", "PPReprint.ClearHUDRecovery", clearRecovery)
    hook.Add("PlayerDeath", "PPReprint.ClearHUDRecovery", clearRecovery)
    hook.Add("Aden_DC_BeforeCharacterSelected", "PPReprint.ClearHUDRecovery", clearRecovery)
    hook.Add("PreCleanupMap", "PPReprint.ClearHUDRecovery", function()
        for _, ply in ipairs(player.GetAll()) do clearRecovery(ply) end
    end)
    local function start(ply, kind)
        if not IsValid(ply) or not Aden_DC then return end
        local id = tonumber(Aden_DC:GetCharacterUniqueID(ply)) or 0
        if id <= 0 then return end
        ply.PPHUDBootSerial = (ply.PPHUDBootSerial or 0) % 2147483646 + 1
        PPChar.SetGameplayField(ply, "PPHUD_BootCharacter", id)
        PPChar.SetGameplayField(ply, "PPHUD_BootKind", kind)
        PPChar.SetGameplayField(ply, "PPHUD_BootSerial", ply.PPHUDBootSerial)
        net.Start("PPReprint.HUDBoot")
        net.WriteUInt(ply.PPHUDBootSerial, 32) net.WriteUInt(id, 32)
        net.WriteString(kind) net.Send(ply)
    end
    hook.Add("Aden_DC_CharacterSelected", "PPReprint.CharacterHUDBoot", function(ply) start(ply, "character") end)

    hook.Add("CH_AdvMedic.PlayerRevived", "PPReprint.MedicalHUDBoot", function(ply, _, method)
        if method == "lutter contre la mort" then R.StartHUDRecovery(ply, "death_fight", 10)
        elseif method ~= "angel_return" then start(ply, "medical") end
    end)
    return
end

local MAX_HUD_WAIT = 2
local BOOT_LIFETIME = 90
local boot = {}
local recovery = {}
net.Receive("PPReprint.HUDRecovery", function()
    recovery.character = net.ReadUInt(32)
    recovery.ends = net.ReadFloat()
    recovery.kind = net.ReadString()
end)
R.CharacterHUDBoot = boot
local function clear()
	boot.pending, boot.started, boot.duration, boot.readyAt, boot.awaiting = nil, nil, nil, nil, nil
	boot.deadline, boot.hideUntil = nil, nil
end
local function menuVisible()
    local menu = Aden_DC and Aden_DC.ClientSideMenu
	return menu and (menu.isExit or IsValid(menu.frame) and menu.frame:IsVisible() or IsValid(menu.playerRagdoll))
end
local function receive(serial, id, kind)
    if serial <= (boot.serial or 0) or id <= 0 then return end
    clear()
    boot.serial, boot.character, boot.kind = serial, id, kind
	boot.pending, boot.deadline = true, RealTime() + BOOT_LIFETIME
	boot.hideUntil = RealTime() + MAX_HUD_WAIT
end
net.Receive("PPReprint.HUDBoot", function()
    receive(net.ReadUInt(32), net.ReadUInt(32), net.ReadString())
end)
function R.ArmCharacterHUDBoot()
    if (tonumber(R.Config.CharacterBootDuration) or 5) <= 0 then return end

    if not boot.pending then
        clear()
        boot.pending, boot.awaiting, boot.kind = true, true, "character"
		boot.deadline = RealTime() + BOOT_LIFETIME
		boot.hideUntil = RealTime() + MAX_HUD_WAIT
    end
    boot.readyAt = nil
end
function R.UpdateCharacterHUDBoot()
    local ply = LocalPlayer()
    if not IsValid(ply) then clear() return end
    local serial = PPChar.ReadPlayerState(ply,"PPHUD_BootSerial", 0)

    if serial > (boot.serial or 0) then
        receive(serial, PPChar.ReadPlayerState(ply,"PPHUD_BootCharacter", 0), PPChar.ReadPlayerState(ply,"PPHUD_BootKind", "character"))
    end
    if not boot.pending and not boot.started then return end
	if R.PrintPhase(ply) > 0 then clear() return end
    if boot.started then
        if not ply:Alive() or menuVisible() or PPChar.ReadPlayerState(ply,"PPChar_CharacterID", 0) ~= boot.character
            or RealTime() >= boot.started + boot.duration then clear() end
        return
    end
    local duration = math.max(0, tonumber(R.Config.CharacterBootDuration) or 5)
    if duration == 0 or RealTime() > boot.deadline then clear() return end
    if boot.awaiting or not ply:Alive() or R.IsDownedHUD(ply) or menuVisible()
        or PPChar.ReadPlayerState(ply,"PPChar_NoActiveCharacter", false)
        or PPChar.ReadPlayerState(ply,"PPChar_CharacterID", 0) ~= boot.character
        or (PP and PP.HUD and PP.HUD.IsGameplayHUDVisible and not PP.HUD.IsGameplayHUDVisible(ply)) then
        boot.readyAt = nil
        return
    end
    boot.readyAt = boot.readyAt or RealTime() + 0.05
    if RealTime() < boot.readyAt then return end
    boot.started, boot.duration, boot.pending = RealTime(), duration, nil
	-- Le code peut se synchroniser après la fin des effets visuels.
	boot.characterStart = boot.kind == "character" and boot.serial or nil
end
local function waitingForBoot(ply)
	return boot.pending and IsValid(ply) and ply:Alive() and RealTime() < boot.hideUntil
end

function R.GetHUDBootContext()
    local ply = LocalPlayer()
    if not IsValid(ply) then return 0, 0, false end
    if PPSpiritBond and PPSpiritBond.GetCalmHUD then
        local strength,progress=PPSpiritBond.GetCalmHUD(ply)
        if strength>0 then return strength,progress*60,false,"divine" end
    end

    if PPAngelReturn and PPAngelReturn.GetHUDStrength then
        local angel = PPAngelReturn.GetHUDStrength(ply)
        if angel > 0 then

            local progress=1-angel*(.35/.65)
            if PPAngelReturn.IsActive(ply) then
				local phase = PPAngelReturn.Phase(ply)
				local started = PPAngelReturn.PhaseStart(ply)
				progress = phase == 2 and PPAngelReturn.Progress(started, PPAngelReturn.Config.ReturnDuration) * 0.65 or 0
            end
            return angel,progress*60,false,"angel"
        end
    end
    local ends = recovery.ends or ply:GetNW2Float("PPHUD_RecoveryEnd", 0)
    local character = recovery.ends and recovery.character or ply:GetNW2Int("PPHUD_RecoveryCharacter", -1)
    if ply:Alive() and ends > CurTime() and character == PPChar.ReadPlayerState(ply,"PPChar_CharacterID", 0) then
        return math.max(0.15, math.Clamp((ends-CurTime())/10, 0, 1)*0.9), 0, false, "recovery"
    end
    if PPRaven and PPRaven.GetHUDStrength then
        local raven=PPRaven.GetHUDStrength()
        if raven>0 then return raven,0,false,"raven" end
    end

    R.UpdateCharacterHUDBoot()
    local strength = R.GetSensoryStrength and R.GetSensoryStrength() or 0
    if strength > 0 then

        local elapsed = CurTime() - R.PrintTime(ply, "started", CurTime())
        return strength, elapsed * 60 / math.max(1, R.ActiveDuration(ply)), R.IsPrinting(ply), "reprint"
    end
    if R.IsDownedHUD(ply) then return 0.85, 0, false, "downed" end
	-- Une notification retardée ne doit pas masquer les modules d'un personnage déjà jouable.
	if waitingForBoot(ply) then
		return 1, 0, true, "pending"
	end
    if boot.started and ply:Alive() and PPChar.ReadPlayerState(ply,"PPChar_CharacterID", 0) == boot.character then
        local progress = (RealTime() - boot.started) / boot.duration
        if progress >= 0 and progress < 1 then
            return 1 - progress * 0.85, progress * 60, true, "boot"
        end
    end
    if PP and PP.CyberPsychosis and PP.CyberPsychosis.GetHUDSignal then
        local cyber=PP.CyberPsychosis.GetHUDSignal()
        if cyber>0 then return cyber,0,false,"cyber" end
    end
    return 0, 0, false
end
function R.IsHUDBootActive() return R.GetHUDBootContext() > 0 end
function R.IsQuickHUDBootActive()
    R.UpdateCharacterHUDBoot()
	return waitingForBoot(LocalPlayer()) == true or boot.started ~= nil
end
hook.Add("Think", "PPReprint.CharacterHUDBoot", R.UpdateCharacterHUDBoot)
hook.Add("PPChar_CharacterMenuOpened", "PPReprint.CharacterHUDBoot", clear)
hook.Add("PPChar_SelectionAnimationFinished", "PPReprint.CharacterHUDBoot", function() boot.readyAt = nil end)
hook.Add("PreCleanupMap", "PPReprint.CharacterHUDBoot", clear)
hook.Add("ShutDown", "PPReprint.CharacterHUDBoot", clear)
local function clearRecovery() recovery = {} end
hook.Add("PPChar_CharacterMenuOpened", "PPReprint.RecoveryClear", clearRecovery)
hook.Add("PreCleanupMap", "PPReprint.RecoveryClear", clearRecovery)
hook.Add("ShutDown", "PPReprint.RecoveryClear", clearRecovery)

