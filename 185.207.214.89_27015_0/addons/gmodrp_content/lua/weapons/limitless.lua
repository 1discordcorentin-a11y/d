-- oink.industries
-- lua source: addons/gmodrp_content/lua/weapons/limitless.lua
SWEP.PrintName = "JJK: Limitless"
SWEP.Author = "minwool"
SWEP.Instructions = "the honored one"

SWEP.Spawnable = true
SWEP.AdminOnly = false

SWEP.Category = "Jujutsu Kaisen"
SWEP.HoldType = "normal"
SWEP.UseHands = true

SWEP.ViewModel = 'models/weapons/c_arms_citizen.mdl'
SWEP.WorldModel = ''

SWEP.Primary.ClipSize = -1
SWEP.Primary.DefaultClip = -1
SWEP.Primary.Automatic = false
SWEP.Primary.Ammo = "none"

SWEP.Secondary.ClipSize = -1
SWEP.Secondary.DefaultClip = -1
SWEP.Secondary.Automatic = false
SWEP.Secondary.Ammo = "none"

SWEP.redCooldown    = false
SWEP.domainActive   = false

local defaultHoldType = 'fist'

function SWEP:Initialize()
    self:SetHoldType(defaultHoldType)
end

function SWEP:Holster()
    local pl = self:GetOwner()
    if not IsValid(pl) then
        return
    end

    if SERVER then
        pl:SetGravity(1)
        pl:SetWalkSpeed(pl.lastLimitlessSpeed)
        pl:SetJumpPower(pl.lastLimitlessJump)
    end

    return true
end

function SWEP:Deploy()
    local pl = self:GetOwner()
    if not IsValid(pl) then
        return
    end

    if SERVER then
        pl.lastLimitlessSpeed = pl:GetWalkSpeed()
        pl.lastLimitlessJump = pl:GetJumpPower()

        pl:SetGravity(0.6)
        pl:SetWalkSpeed(800)
        pl:SetJumpPower(400)
    end

    return true
end

function SWEP:Reload()
    -- reversal red
    if self.redCooldown then
        return
    end

    self.redCooldown = true

    local ply = self:GetOwner()
    ply:EmitSound("limitless/red_v2.mp3", 500, 100, 1, CHAN_AUTO)

    self:SetHoldType('magic')

    if SERVER then
        -- vfx
        local core = ents.Create("env_sprite")
        local glow = ents.Create("env_sprite")

        if not IsValid(core) or not IsValid(glow) then
            return
        end

        core:SetKeyValue("rendercolor", "255 255 255")
        core:SetKeyValue("GlowProxySize", "3")
        core:SetKeyValue("HDRColorScale", "1")
        core:SetKeyValue("renderfx", "20")
        core:SetKeyValue("rendermode", "9")
        core:SetKeyValue("renderamt", "255")
        core:SetKeyValue("model", "sprites/light_glow02.vmt")
        core:SetKeyValue("scale", "0.2")
        core:Spawn()

        glow:SetKeyValue("rendercolor", "255 44 90")
        glow:SetKeyValue("GlowProxySize", "3")
        glow:SetKeyValue("HDRColorScale", "1")
        glow:SetKeyValue("renderfx", "20")
        glow:SetKeyValue("rendermode", "9")
        glow:SetKeyValue("renderamt", "255")
        glow:SetKeyValue("model", "sprites/light_glow01.vmt")
        glow:SetKeyValue("scale", "1")
        glow:Spawn()

        -- parenting

        glow:SetParent(core)
        glow:SetLocalPos(Vector(0,0,0))

        timer.Create('follow', 0, 100, function()
            if not IsValid(core) or not IsValid(ply) then
                return
            end

            local trace = {}
            trace.start = ply:EyePos()
            trace.endpos = trace.start + ply:GetAimVector() * 135
            trace.filter = ply

            local tr = util.TraceLine(trace)
            local newPos = tr.HitPos

            core:SetPos(newPos)
        end)

        local inc = 0

        timer.Create('create', 0.04, 100, function()
            if not IsValid(glow) then
                return
            end

            inc = inc + 1
            glow:SetKeyValue("scale", inc)
        end)

        timer.Simple(1, function()
            if not IsValid(core) or not IsValid(ply) then
                return
            end

            self:SetHoldType(defaultHoldType)

            -- Explosion sound
            local hitPos = core:GetPos()
            local effectdata = EffectData()
            effectdata:SetOrigin(hitPos)
            util.Effect("Explosion", effectdata)

            local entities = ents.FindInSphere(core:GetPos(), 120)

            for _, ent in ipairs(entities) do
                if ent:IsPlayer() then
                    ent:ScreenFade(SCREENFADE.PURGE, Color(230, 28, 72), 0.1, 0.1)
                end
            end

            for _, ent in ipairs(entities) do
                if IsValid(ent) and ent ~= ply and ent ~= core and (ent:IsPlayer()) then
                    local dir = (ent:GetPos() - core:GetPos()):GetNormalized()
                    local force = 3
                    local phys = ent:GetPhysicsObject()

                    if IsValid(phys) then
                        phys:SetVelocity(dir * force)
                    end

                    ent:TakeDamage(500)
                end
            end

            core:Remove()
        end)

        timer.Simple(3, function()
            if IsValid(core) then
                core:Remove()
            end

            self.redCooldown = false
        end)
    end
end

SWEP.punch = 0
SWEP.debounce = false
SWEP.kickCooldown = false

function SWEP:DoPunch()
    local owner = self:GetOwner()
    if not IsValid(owner) then
        return
    end

    owner:LagCompensation(true)

    local swings = {Sound('limitless/swing1.mp3'), Sound('limitless/swing2.mp3'), Sound('limitless/swing3.mp3')}
    local hits = {Sound('limitless/punch1.mp3'), Sound('limitless/punch2.mp3'), Sound('limitless/punch3.mp3'), Sound('limitless/punch4.mp3'), Sound('limitless/punch5.mp3')}

    local damage
    local swing
    local hit
    local animations = {'knife','fist'}

    local cooldown = 0.15

    if self.debounce then
        return
    end

    self.debounce = true

    self.punch = self.punch + 1

    damage = 200

    if self.domainActive then
        damage = damage * 2
    end

    swing = swings[math.random(#swings)]
    hit = hits[math.random(#hits)]

    self:SetHoldType(animations[math.random(#animations)])

    local trace = util.TraceLine({
        start = owner:GetShootPos(),
        endpos = owner:GetShootPos() + (owner:GetAimVector() * 200),
        filter = owner
    })

    local function soundComp(swing)
        local soundent = ents.Create("env_sprite")
        soundent:SetKeyValue("rendercolor", "255 255 255 0")
        soundent:SetKeyValue("GlowProxySize", "3")
        soundent:SetKeyValue("HDRColorScale", "1")
        soundent:SetKeyValue("renderfx", "20")
        soundent:SetKeyValue("rendermode", "9")
        soundent:SetKeyValue("renderamt", "255")
        soundent:SetKeyValue("model", "sprites/light_glow02.vmt")
        soundent:SetKeyValue("scale", "0.000000000001")
        soundent:Spawn()

        soundent:SetParent(owner)
        soundent:SetLocalPos(Vector(0,0,0))

        soundent:EmitSound(swing, 340, 100, 1, CHAN_AUTO)

        timer.Simple(SoundDuration(swing), function()
            if not IsValid(soundent) then
                return
            end

            soundent:Remove()
        end)
    end

    self:GetOwner():SetAnimation(PLAYER_ATTACK1)

    if SERVER then
        soundComp(swing)
    end

    util.ScreenShake(owner:GetPos(), 10, 5, 0.05, 300)

    timer.Simple(0.2, function()
        if trace.Hit and IsValid(trace.Entity) and trace.Entity:IsSolid() and trace.Entity:Health() > 0 then
            if SERVER then
                trace.Entity:TakeDamage(damage, owner, self)
            end

            trace.Entity:EmitSound(hit, 340, 100, 2, CHAN_AUTO)
            util.ScreenShake(trace.Entity:GetPos(), 10, 5, 1, 5000)

            if math.random(1,5) == 5 then
                timer.Simple(1, function()
                    if not IsValid(self) or not IsValid(trace.Entity) then
                        return
                    end

                    if SERVER then
                        local blue = ents.Create("env_sprite")

                        blue:SetKeyValue("rendercolor", "59 199 255")
                        blue:SetKeyValue("GlowProxySize", "3")
                        blue:SetKeyValue("HDRColorScale", "1")
                        blue:SetKeyValue("renderfx", "20")
                        blue:SetKeyValue("rendermode", "9")
                        blue:SetKeyValue("renderamt", "255")
                        blue:SetKeyValue("model", "sprites/light_glow01.vmt")
                        blue:SetKeyValue("scale", "10")
                        blue:Spawn()

                        blue:SetParent(trace.Entity)
                        blue:SetLocalPos(Vector(0,0,60))

                        local ScaleFactor = 10

                        timer.Create("implode", 0.06, 20, function()
                            if not IsValid(blue) then
                                return
                            end

                            ScaleFactor = ScaleFactor - 0.5

                            blue:SetKeyValue("scale", ScaleFactor)
                            blue:Activate()
                        end)

                        local implode = Sound("limitless/blue_implosion.mp3")

                        trace.Entity:TakeDamage(damage * 2, owner, self)
                        blue:EmitSound(implode, 340, 100, 2, CHAN_AUTO)
                        util.ScreenShake(blue:GetPos(), 10, 30, 2, 1000)

                        local entities = ents.FindInSphere(blue:GetPos(), 200)

                        for _, ent in ipairs(entities) do
                            if ent:IsPlayer() and ent ~= self:GetOwner() then
                                ent:ScreenFade(SCREENFADE.PURGE, Color(44, 213, 255), 0.1, 0.1)
                            end
                        end

                        timer.Simple(SoundDuration(implode), function()
                            if IsValid(blue) then
                                blue:Remove()
                            end
                        end)
                    end
                end)
            end
        end
    end)

    owner:LagCompensation(false)

    timer.Simple(0.1, function()
        self:SetHoldType(defaultHoldType)
    end)

    timer.Simple(cooldown, function()
        self.debounce = false
    end)

    timer.Simple(3, function()
        self:SetHoldType(defaultHoldType)
    end)
end

function SWEP:PrimaryAttack()
    self:DoPunch()
end

SWEP.teleCooldown = false
function SWEP:SecondaryAttack()
    if self.teleCooldown then
        return
    end

    self.teleCooldown = true

    local teleport = Sound('limitless/teleport.mp3')

    local ply = self:GetOwner()
    if not IsValid(ply) or ply:InVehicle() then
        return
    end

    local tr = ply:GetEyeTrace()

    if tr.HitPos:Distance(ply:GetShootPos()) <= 10000 then -- maximum teleport distance
        local teleportPos = tr.HitPos + tr.HitNormal * 90
        local teleportTrace = util.TraceLine({
            start = ply:GetPos(),
            endpos = teleportPos,
            filter = ply
        })

        if not teleportTrace.Hit then
            if SERVER then
                ply:SetPos(teleportPos)
            end

            ply:EmitSound(teleport)

            local entities = ents.FindInSphere(ply:GetPos(), 600)

            for _, ent in ipairs(entities) do
                if ent:IsPlayer() then
                    ent:ScreenFade(SCREENFADE.PURGE, Color(143, 233, 255), 0.01, 0.01)
                end
            end
        end
    end

    timer.Simple(3, function()
        if IsValid(self) then
            self.teleCooldown = false
        end
    end)
end

local stopRadius = 150
local stoppedEnts = {}
local function checkStopped(ply)
    if not IsValid(ply) then
        return
    end

    local playerPos = ply:GetPos()
    for entity in pairs(stoppedEnts) do
        if IsValid(entity) then
            local distance = entity:GetPos():Distance(playerPos)
            local physObj = entity:GetPhysicsObject()

            if IsValid(physObj) then
                if SERVER then
                    physObj:EnableMotion(true)
                end
                stoppedEnts[entity] = nil
                return
            end

            if distance > stopRadius then
                if IsValid(physObj) and SERVER then
                    physObj:EnableMotion(true)
                end
                stoppedEnts[entity] = nil
            end
        else
            stoppedEnts[entity] = nil
        end
    end
end

function SWEP:Think()
    local ply = self:GetOwner()

    if IsValid(ply) then
        checkStopped(ply)
    end
end

