-- oink.industries
-- lua source: addons/pp_arsenal/lua/arc9/shared/sh_0_precache.lua
-- credits : feusg for some things

local function CacheAModel(mdl)
    if SERVER then
        if util.IsValidModel(tostring(mdl)) then -- apparently isvalidmodel precaches
            -- local cmdl = ents.Create("prop_dynamic")
            -- cmdl:SetModel(mdl)
            -- cmdl:Spawn()
            -- cmdl:Remove()
        end
    end
end

function ARC9.CacheAttsModels()
    if SERVER then
        if !ARC9.AttMdlPrecached then
            print("ARC9: Starting caching all attachments models assets.")
            for i, mdl in ipairs(ARC9.ModelToPrecacheList) do
                timer.Simple(i * 0.01, function()
                    CacheAModel(mdl)
                end)
            end

            ARC9.AttMdlPrecached = true
            print("ARC9: Done caching attachments models. Pretty heavy isn't it?")
        end
    end
end

ARC9.PrecachedWepSounds = {}

local WepPossibleSfx = {
    "BreathInSound",
    "BreathOutSound",
    "BreathRunOutSound",
    "FirstShootSound",
    "FirstShootSoundSilenced",
    "FirstDistantShootSound",
    "FirstDistantShootSoundSilenced",
    "ShootSound",
    "LayerSound",
    "ShootSoundSilenced",
    "LayerSoundSilenced",
    "ShootSoundIndoor",
    "LayerSoundIndoor",
    "ShootSoundSilencedIndoor",
    "LayerSoundSilencedIndoor",
    "DistantShootSound",
    "DistantShootSoundSilenced",
    "DistantShootSoundIndoor",
    "DistantShootSoundSilencedIndoor",
    "ShootSoundTail",
    "ShootSoundTailIndoor",
    "FiremodeSound",
    "ToggleAttSound",
    "DryFireSound",
    "EnterSightsSound",
    "ExitSightsSound",
    "MeleeHitSound",
    "MeleeHitWallSound",
    "MeleeSwingSound",
    "BackstabSound",
    "TriggerDownSound",
    "TriggerUpSound",
    "ShellSounds",
    "RicochetSounds",
}

local soundHook = "ARC9.PPSoundPrecache"
local soundQueue = ARC9.PPSoundPrecacheQueue or {jobs = {}, emitters = {}}
local soundHookActive = false
ARC9.PPSoundPrecacheQueue = soundQueue

local function retireSoundEmitter(emitter, row)
    if not row.expired or row.jobs > 0 then return end
    soundQueue.emitters[emitter] = nil
    if IsValid(emitter) then emitter:Remove() end
end

local function finishSoundJob(class, job)
    soundQueue.jobs[class] = nil
    if job.emitter then
        job.emitter.jobs = job.emitter.jobs - 1
        retireSoundEmitter(job.entity, job.emitter)
    end
end

local function processSounds()
    local now = CurTime()
    local deadline = SysTime() + .002
    local remaining = 32
    for class, job in pairs(soundQueue.jobs) do
        if not IsValid(job.entity) then
            finishSoundJob(class, job)
        else
            local item = job.sounds[job.first]
            while item and now >= item.due and remaining > 0 do
                job.first = job.first + 1
                remaining = remaining - 1
                job.entity:EmitSound(item.path, 0, 100, .001, CHAN_WEAPON)
                item = job.sounds[job.first]
                if SysTime() >= deadline then break end
            end
            if not item then finishSoundJob(class, job) end
        end
        if remaining == 0 or SysTime() >= deadline then break end
    end
    if not next(soundQueue.jobs) then
        hook.Remove("Tick", soundHook)
        soundHookActive = false
    end
end

local function startSoundQueue()
    if SERVER and not soundHookActive and next(soundQueue.jobs) then
        soundHookActive = true
        hook.Add("Tick", soundHook, processSounds)
    end
end

local function appendSound(sounds, path, due)
    if not isstring(path) then return end
    local ext = string.GetExtensionFromFilename(path)
    if ext ~= "ogg" and ext ~= "wav" and ext ~= "mp3" then return end
    path = string.Replace(path, "sound\\", "")
    path = string.Replace(path, "sound/", "")
    sounds[#sounds + 1] = {path = path, due = due}
end

function ARC9.CacheWepSounds(wep, class, cmdl)
    if ARC9.PrecachedWepSounds[class] then return end
    ARC9.PrecachedWepSounds[class] = true
    if CLIENT or soundQueue.jobs[class] then return end

    local entity = cmdl or wep
    if not IsValid(entity) then return end
    local sounds = {}
    local now, index = CurTime(), 0
    for _, field in ipairs(WepPossibleSfx) do
        local sfx = wep[field]
        if istable(sfx) then
            for _, path in ipairs(sfx) do
                index = index + 1
                appendSound(sounds, path, now + index * .01)
            end
        elseif isstring(sfx) then
            index = index + 1
            appendSound(sounds, sfx, now + index * .01)
        end
    end
    if #sounds == 0 then return end

    local emitter = soundQueue.emitters[entity]
    if emitter then emitter.jobs = emitter.jobs + 1 end
    soundQueue.jobs[class] = {entity = entity, emitter = emitter, sounds = sounds, first = 1}
    startSoundQueue()
end

startSoundQueue()

function ARC9.CacheWeaponsModels()
    if !ARC9.WepMdlPrecached then
        print("ARC9: Precaching all weapon models!")

        for i, wep in ipairs(weapons.GetList()) do
            if weapons.IsBasedOn(wep.ClassName, "arc9_base") then
                if wep.ViewModel then
                    timer.Simple(i * 0.01, function()
                        CacheAModel(wep.ViewModel)
                    end)
                end
            end
        end

        ARC9.WepMdlPrecached = true
        print("ARC9: Finished caching all weapon models, pretty heavy!")
    end
end

function ARC9.CacheAllSounds()
    if game.SinglePlayer() and CLIENT then return end
    local cmdl
    if SERVER then
        cmdl = ents.Create("prop_dynamic")
        if IsValid(cmdl) then
            local row = {jobs = 0}
            soundQueue.emitters[cmdl] = row
            timer.Simple(5, function()
                row.expired = true
                retireSoundEmitter(cmdl, row)
            end)
        end
    end

    for i, wep in ipairs(weapons.GetList()) do
        if weapons.IsBasedOn(wep.ClassName, "arc9_base") then
            if wep.ViewModel then
                ARC9.CacheWepSounds(wep, wep.ClassName, cmdl)
            end
        end
    end
    
end

timer.Simple(1, function() 
    if SERVER then
        if GetConVar("arc9_precache_wepmodels_onstartup"):GetBool() then
            ARC9.CacheWeaponsModels()
        end
        
        if GetConVar("arc9_precache_attsmodels_onstartup"):GetBool() then
            ARC9.CacheAttsModels()
        end
    else
        RunConsoleCommand("arc9_dev_benchgun", "0") -- meow
    end

    if GetConVar("arc9_precache_allsounds_onstartup"):GetBool() then
        ARC9.CacheAllSounds()
    end
end)


concommand.Add("arc9_precache_allsounds", ARC9.CacheAllSounds)
concommand.Add("arc9_precache_wepmodels", ARC9.CacheWeaponsModels)
concommand.Add("arc9_precache_attsmodels", ARC9.CacheAttsModels)


