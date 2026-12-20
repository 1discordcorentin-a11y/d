-- oink.industries
-- lua source: gamemodes/darkrp/entities/weapons/stunstick.lua
AddCSLuaFile()

if CLIENT then
    SWEP.PrintName = "Stun Stick"
    SWEP.Slot = 0
    SWEP.SlotPos = 5
    killicon.AddAlias("stunstick", "weapon_stunstick")
end

DEFINE_BASECLASS("stick_base")

SWEP.Instructions = "Left click to discipline\nRight click to kill\nHold reload to threaten"
SWEP.IsDarkRPStunstick = true
SWEP.WorldModel = Model("models/weapons/w_stunbaton.mdl")
SWEP.HoldType = "melee"

SWEP.Spawnable = true
SWEP.Category = "DarkRP (Utility)"
SWEP.Primary.Delay = 0.5
SWEP.Secondary.Delay = 0.5

SWEP.StickColor = Color(0, 0, 255)

SWEP.Hit = {
	Sound("weapons/stunstick/stunstick_impact1.wav"),
	Sound("weapons/stunstick/stunstick_impact2.wav")
}

SWEP.FleshHit = {
	Sound("weapons/stunstick/stunstick_fleshhit1.wav"),
	Sound("weapons/stunstick/stunstick_fleshhit2.wav")
}

function SWEP:DoFlash(ply)
    if not IsValid(ply) or not ply:IsPlayer() then return end

    ply:ScreenFade(SCREENFADE.IN, color_white, 1.2, 0)
end

function SWEP:DoAttack(dmg)
    if CLIENT then return end

    self:GetOwner():LagCompensation(true)
	local trace = util.TraceLine( {
		start = self.Owner:EyePos(),
		endpos = self.Owner:EyePos() + self.Owner:EyeAngles():Forward() * 80,
		filter = function( ent ) return ent != self.Owner end
	} )
    self:GetOwner():LagCompensation(false)
    -- Handlers return true only when they fully consume the hit (no default damage / seize).
    if IsValid(trace.Entity) and trace.Entity.onStunStickUsed then
        local handled = trace.Entity:onStunStickUsed(self:GetOwner())
        if handled == true then return end
    end
    if IsValid(trace.Entity) and trace.Entity:GetClass() == "func_breakable_surf" then
        trace.Entity:Fire("Shatter")
        self:GetOwner():EmitSound(self.Hit[math.random(1,#self.Hit)])
        return
    end

	local effectData = EffectData()
	effectData:SetOrigin(self:GetOwner():GetShootPos() + (self:GetOwner():EyeAngles():Forward() * 45))
	effectData:SetNormal(self:GetOwner():EyeAngles():Forward())
	util.Effect("StunstickImpact", effectData)

    local ent = trace.Entity

    if !IsValid(ent) then return end
    if ent:IsPlayer() and !ent:Alive() then return end

    if !ent:isDoor() then
        ent:SetVelocity((ent:GetPos() - self:GetOwner():GetPos()) * 7)
    end

    if dmg > 0 then
        ent:TakeDamage(dmg, self:GetOwner(), self)
    end

    if ent:IsPlayer() then
        self:DoFlash(ent)
        self:GetOwner():EmitSound(self.FleshHit[math.random(1,#self.FleshHit)])
    else
        self:GetOwner():EmitSound(self.Hit[math.random(1,#self.Hit)])
        local seize_reward = ent.GetSeizeReward and ent:GetSeizeReward() or ent.SeizeReward
        if seize_reward and not ent.beenSeized and not ent.burningup and self:GetOwner():isCP() and (ent.Getowning_ent and self:GetOwner() ~= ent:Getowning_ent() || (ent.NoOwner || Cloud.DevMode)) then
            self:GetOwner():addMoney(seize_reward)
            DarkRP.notify(self:GetOwner(), 1, 4, DarkRP.getPhrase("you_received_x", DarkRP.formatMoney(seize_reward), DarkRP.getPhrase("bonus_destroying_entity")))
            ent.beenSeized = true

            local criminal = ent.Getowning_ent and ent:Getowning_ent() or nil
            if not IsValid(criminal) then criminal = nil end
            hook.Run("Cloud.CPConfiscated", self:GetOwner(), criminal, ent:GetClass() or "contraband", seize_reward)

            hook.Run("DarkRP.EntitySeized", self:GetOwner(), ent)
        	ent:TakeDamage(5000-dmg, self:GetOwner(), self) -- for illegal entities
        end
    end
end

function SWEP:PrimaryAttack()
    BaseClass.PrimaryAttack(self)
	self:SetNextSecondaryFire(self:GetNextPrimaryFire())
	self:DoAttack(0)
end

function SWEP:SecondaryAttack()
    BaseClass.PrimaryAttack(self)
	self:SetNextSecondaryFire(self:GetNextPrimaryFire())
	self:DoAttack(10)
end

function SWEP:Reload()
	if self.NextReload && self.NextReload > CurTime() then return end
	self.NextReload = CurTime() + 0.3
    self:EmitSound("weapons/stunstick/spark" .. math.random(1, 3) .. ".wav", 50)
end
