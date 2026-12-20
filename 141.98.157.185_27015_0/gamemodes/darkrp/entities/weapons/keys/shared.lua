-- oink.industries
-- lua source: gamemodes/darkrp/entities/weapons/keys/shared.lua
AddCSLuaFile()

if CLIENT then
    SWEP.PrintName = "Keys"
    SWEP.Slot = 1
    SWEP.SlotPos = 1
    SWEP.DrawAmmo = false
    SWEP.DrawCrosshair = false
end

SWEP.Author = "DarkRP Developers"
SWEP.Instructions = "Left click to lock\nRight click to unlock\nLook at your Go-Kart or Jet Ski to lock it\nReload for door settings or animation menu"
SWEP.Contact = ""
SWEP.Purpose = ""
SWEP.IsDarkRPKeys = true

SWEP.WorldModel = ""

SWEP.ViewModelFOV = 62
SWEP.ViewModelFlip = false
SWEP.AnimPrefix  = "rpg"

SWEP.UseHands = true

SWEP.Spawnable = true
SWEP.AdminOnly = true
SWEP.Category = "DarkRP (Utility)"
SWEP.Sound = "doors/door_latch3.wav"
SWEP.Primary.ClipSize = -1
SWEP.Primary.DefaultClip = 0
SWEP.Primary.Automatic = false
SWEP.Primary.Ammo = ""

SWEP.Secondary.ClipSize = -1
SWEP.Secondary.DefaultClip = 0
SWEP.Secondary.Automatic = false
SWEP.Secondary.Ammo = ""

function SWEP:Initialize()
    self:SetHoldType("normal")
end

function SWEP:Deploy()
    if CLIENT or not IsValid(self:GetOwner()) then return true end
    self:GetOwner():DrawWorldModel(false)
    return true
end

function SWEP:Holster()
    return true
end

function SWEP:PreDrawViewModel()
    return true
end

local function resolveLockable(ply, trace)
	local ent = trace.Entity
	if not IsValid(ent) then return nil end
	local eyepos = ply:EyePos()

	if ent:IsDoor() and eyepos:DistToSqr(trace.HitPos) < 4225 then
		return ent
	end

	-- Vehicles (Go-Kart / Jet Ski): measure to the aimed surface point, not the
	-- entity origin, because the spawned base can sit away from the visible body.
	if SERVER and Cloud and Cloud.Vehicles and Cloud.Vehicles.ResolveRoot and eyepos:DistToSqr(trace.HitPos) < 4225 then
		local root = Cloud.Vehicles.ResolveRoot(ent)
		if IsValid(root) then
			return root
		end
	end

	return nil
end

local function lockUnlockAnimation(ply, snd)
    ply:EmitSound("npc/metropolice/gear" .. math.floor(math.Rand(1,7)) .. ".wav")
    timer.Simple(0.9, function() if IsValid(ply) then ply:EmitSound(snd) end end)
    ply:AnimRestartGesture(GESTURE_SLOT_ATTACK_AND_RELOAD, ACT_GMOD_GESTURE_ITEM_PLACE, true)
end

local function doKnock(ply, sound)
    ply:EmitSound(sound, 100, math.random(90, 110))
    ply:AnimRestartGesture(GESTURE_SLOT_ATTACK_AND_RELOAD, ACT_HL2MP_GESTURE_RANGE_ATTACK_FIST, true)
end

function SWEP:PrimaryAttack()
    local trace = self:GetOwner():GetEyeTrace()

    local ent = resolveLockable(self:GetOwner(), trace)
    if not IsValid(ent) then return end

    self:SetNextPrimaryFire(CurTime() + 0.3)

    if CLIENT then return end
	local ownedBy = (ent:DoorOwnedBy(self:GetOwner()) or ent:DoorHasAccess(self:GetOwner()))

    if ownedBy then
        ent:DoorLock(true) -- Lock the door immediately so it won't annoy people
        lockUnlockAnimation(self:GetOwner(), self.Sound)
    else
        doKnock(self:GetOwner(), "physics/wood/wood_crate_impact_hard2.wav")
    end
end

function SWEP:SecondaryAttack()
    local trace = self:GetOwner():GetEyeTrace()

    local ent = resolveLockable(self:GetOwner(), trace)
    if not IsValid(ent) then return end

    self:SetNextSecondaryFire(CurTime() + 0.3)

    if CLIENT then return end

	local ownedBy = (ent:DoorOwnedBy(self:GetOwner()) or ent:DoorHasAccess(self:GetOwner()))

    if ownedBy then
        ent:DoorLock(false)
        lockUnlockAnimation(self:GetOwner(), self.Sound)
    else
        doKnock(self:GetOwner(), "physics/wood/wood_crate_impact_hard3.wav")
    end
end

if SERVER then
    util.AddNetworkString("DarkRP.KeysMenu")
end

function SWEP:Reload()
    local trace = self:GetOwner():GetEyeTrace()
    if not IsValid(trace.Entity) or (IsValid(trace.Entity) and ((not trace.Entity:isDoor() and not trace.Entity:IsVehicle()) or self.Owner:EyePos():DistToSqr(trace.HitPos) > 40000)) then
        if CLIENT then
            DarkRP.OpenAnimationMenu()
        end
        return
    end
    if SERVER then
        net.Start("DarkRP.KeysMenu")
        net.Send(self:GetOwner())
    end
end

