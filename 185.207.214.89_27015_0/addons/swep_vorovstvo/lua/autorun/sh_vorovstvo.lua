-- oink.industries
-- lua source: addons/swep_vorovstvo/lua/autorun/sh_vorovstvo.lua
VOROVSTVO = VOROVSTVO or {}

VOROVSTVO.Debug = false

VOROVSTVO.Config = {
    Distance       = 110,
    Duration       = 3,
    Grace          = 0.6,
    ComboLength    = 4,
    MinBalance     = 25000,
    Percent        = 0.005,
    MaxSteal       = 20000,
    Cooldown       = 60,
    FailCooldown   = 20,
    TargetCooldown = 300,
    DebugCooldown  = 1,
    MinComboTime   = 0.12,
    MaxLag         = 1,
    VictimDelay    = 5
}

VOROVSTVO.Keys = {
    { label = 'W', key = KEY_W },
    { label = 'A', key = KEY_A },
    { label = 'S', key = KEY_S },
    { label = 'D', key = KEY_D }
}

VOROVSTVO.FAIL_KEY    = 1
VOROVSTVO.FAIL_TIME   = 2
VOROVSTVO.FAIL_TARGET = 3
VOROVSTVO.FAIL_MONEY  = 4

function VOROVSTVO.GetCooldown(success)
    local cfg = VOROVSTVO.Config

    if VOROVSTVO.Debug then
        return cfg.DebugCooldown
    end

    return success and cfg.Cooldown or cfg.FailCooldown
end

function VOROVSTVO.GetTargetCooldown()
    local cfg = VOROVSTVO.Config

    if VOROVSTVO.Debug then
        return cfg.DebugCooldown
    end

    return cfg.TargetCooldown
end

function VOROVSTVO.FormatWait(sec)
    sec = math.ceil(sec)

    if sec >= 60 then
        return math.ceil(sec / 60) .. ' мин.'
    end

    return sec .. ' сек.'
end

function VOROVSTVO.GetStealAmount(money)
    local cfg = VOROVSTVO.Config
    return math.Clamp(math.floor(money * cfg.Percent), 1, cfg.MaxSteal)
end

function VOROVSTVO.IsBusy(ply)
    return IsValid(ply) and ply:GetNWBool('VorovstvoActive', false)
end

hook.Add('SetupMove', 'vorovstvo.freeze', function(ply, mv)
    if not VOROVSTVO.IsBusy(ply) then return end

    mv:SetForwardSpeed(0)
    mv:SetSideSpeed(0)
    mv:SetUpSpeed(0)
    mv:SetButtons(bit.band(mv:GetButtons(), bit.bnot(IN_JUMP)))
end)

VOROVSTVO.CrimCategory = 'Криминальные профессии'

VOROVSTVO.JobBlacklist = {
    ['Наёмник']      = true,
    ['Маньяк']       = true,
    ['Наркобарон']   = true,
    ['Ассасин']      = true,
    ['Работорговец'] = true,
    ['Варщик мета']  = true,
    ['Хищник']       = true
}

function VOROVSTVO.CanCarry(job)
    if isnumber(job) then
        job = rp and rp.teams and rp.teams[job]
    end

    if not job then return false end
    if job.category ~= VOROVSTVO.CrimCategory then return false end

    return not VOROVSTVO.JobBlacklist[job.name]
end

function VOROVSTVO.ApplyJobs()
    if not rp or not rp.teams then return end

    for _, job in ipairs(rp.teams) do
        job.weapons = job.weapons or {}

        local has = table.HasValue(job.weapons, 'swep_vorovstvo')

        if VOROVSTVO.CanCarry(job) then
            if not has then
                table.insert(job.weapons, 'swep_vorovstvo')
            end
        elseif has then
            table.RemoveByValue(job.weapons, 'swep_vorovstvo')
        end
    end
end

hook.Add('Initialize', 'vorovstvo.jobs', VOROVSTVO.ApplyJobs)
hook.Add('InitPostEntity', 'vorovstvo.jobs', VOROVSTVO.ApplyJobs)

VOROVSTVO.ApplyJobs()

