-- oink.industries
-- lua source: gamemodes/darkrp/entities/weapons/door_ram/shared.lua
AddCSLuaFile()

if CLIENT then
    SWEP.PrintName = "Battering Ram"
    SWEP.Slot = 5
    SWEP.SlotPos = 1
    SWEP.DrawAmmo = false
    SWEP.DrawCrosshair = false
end

-- Variables that are used on both client and server
DEFINE_BASECLASS("weapon_base")

SWEP.Author = "DarkRP Developers"
SWEP.Instructions = "Left click to break open doors/unfreeze props or get people out of their vehicles\nRight click to raise"
SWEP.Contact = ""
SWEP.Purpose = ""
SWEP.IsDarkRPDoorRam = true

SWEP.IconLetter = ""

SWEP.ViewModelFOV = 62
SWEP.ViewModelFlip = false
SWEP.ViewModel = Model("models/weapons/c_rpg.mdl")
SWEP.WorldModel = Model("models/weapons/w_rocket_launcher.mdl")
SWEP.AnimPrefix = "rpg"

SWEP.UseHands = true

SWEP.Spawnable = true
SWEP.AdminOnly = true
SWEP.Category = "DarkRP (Utility)"

SWEP.Sound = Sound("physics/wood/wood_box_impact_hard3.wav")

SWEP.Primary.ClipSize = -1      -- Size of a clip
SWEP.Primary.DefaultClip = 0        -- Default number of bullets in a clip
SWEP.Primary.Automatic = false      -- Automatic/Semi Auto
SWEP.Primary.Ammo = ""

SWEP.Secondary.ClipSize = -1        -- Size of a clip
SWEP.Secondary.DefaultClip = 0     -- Default number of bullets in a clip
SWEP.Secondary.Automatic = false     -- Automatic/Semi Auto
SWEP.Secondary.Ammo = ""

function SWEP:SetupDataTables()
    self:NetworkVar("Bool", 0, "Ironsights")
end

/*---------------------------------------------------------
Name: SWEP:Initialize()
Desc: Called when the weapon is first loaded
---------------------------------------------------------*/
function SWEP:Initialize()
    if CLIENT then self.LastIron = CurTime() end
    self:SetHoldType("normal")
end

function SWEP:Holster()
    self.dt.Ironsights = false

    return true
end

-- Check whether an object of this player can be rammed
local function canRam(ply)
	if !IsValid(ply) then
		return true
	end
    if (ply.warranted == true or ply:isWanted() or ply:isArrested()) then
		return true
	end
	if SERVER then
		for group_id, v in pairs(DarkRP.GroupWarrants) do
			if table.HasValue(DarkRP.DoorGroups[group_id], ply:Team()) then
				return true
			end
		end
	end
end

local function ramDoor(ply, ent, owner)
    local allowed = false

	if SERVER && ent:DoorGetGroup() && DarkRP.GroupWarrants[ent:DoorGetGroup()] then
		allowed = true
	end

	if IsValid(owner) && !owner:isCP() then
		allowed = true
	end

	if ent:DoorGetOwner() and not ent:DoorOwnedBy(ply) then
		local co_owners = ent:DoorGetCoOwners()
		if canRam(ent:DoorGetOwner()) then
			allowed = true
		elseif co_owners then
			for k, v in ipairs(co_owners) do
				if canRam(v) then
					allowed = true
					break
				end
			end
		end
	end

    if CLIENT then return allowed end

    -- Do we have a warrant for this player?
    if not allowed then
        DarkRP.notify(ply, 1, 5, DarkRP.getPhrase("warrant_required"))

        return false
    end

    ent:DoorLock(false)
    ent:Fire("open", "", .6)
    ent:Fire("setanimation", "open", .6)

    return true
end

-- Ram action when ramming a fading door
local function ramFadingDoor(ply, ent, owner)
    local Owner = ent:CPPIGetOwner()

    if CLIENT then return canRam(Owner) end

    if IsValid(owner) && owner:isCP() && !canRam(Owner) then
        DarkRP.notify(ply, 1, 5, DarkRP.getPhrase("warrant_required"))
        return false
    end

    if not ent.fadeActive then
        ent:fadeActivate()
        timer.Simple(5, function() if IsValid(ent) and ent.fadeActive then ent:fadeDeactivate() end end)
    end

    return true
end

-- Ram action when ramming a frozen prop
local function ramProp(ply, ent)
    if CLIENT then return canRam(Owner) end

    local Owner = ent:CPPIGetOwner()
    if not canRam(Owner) then
        DarkRP.notify(ply, 1, 5, DarkRP.getPhrase(GAMEMODE.Config.copscanunweld and "warrant_required_unweld" or "warrant_required_unfreeze"))
        return false
    end

	constraint.RemoveConstraints(ent, "Weld")
	ent:GetPhysicsObject():EnableMotion(true)

    return true
end

function SWEP:PrimaryAttack()
    if not self:GetIronsights() then return end

    local ply = SERVER and self:GetOwner() or LocalPlayer()
    local cooldown = hook.Run("DarkRP.PreDoorRam", ply, trace)
    if !cooldown then cooldown = 5 end
    self:SetNextPrimaryFire(CurTime() + cooldown)

    self:GetOwner():LagCompensation(true)
	local tr = util.TraceLine( {
		start = self.Owner:EyePos(),
		endpos = self.Owner:EyePos() + self.Owner:EyeAngles():Forward() * 100,
		filter = function( ent ) return ent != self.Owner end
	} )
    self:GetOwner():LagCompensation(false)

	local hasRammed = false
	if IsValid(tr.Entity) then
		if tr.Entity:IsProp() && GAMEMODE.Config.copscanunfreeze && GAMEMODE.Config.copscanunweld then
			hasRammed = ramProp(ply, tr.Entity, self.Owner)
		elseif tr.Entity:IsDoor() then
			hasRammed = ramDoor(ply, tr.Entity, self.Owner)
		elseif tr.Entity.fadeActivate then
			hasRammed = ramFadingDoor(ply, tr.Entity, self.Owner)
		end
	end

    if SERVER then
        hook.Call("onDoorRamUsed", GAMEMODE, hasRammed, self:GetOwner(), tr.Entity)
    end

    if not hasRammed then return end

    self:GetOwner():SetAnimation(PLAYER_ATTACK1)
    self:GetOwner():ViewPunch(Angle(-10, 0, 0))
	if SERVER then
    	self:GetOwner():EmitSound(self.Sound)
		if hasRammed && !self.Owner:isCP() then
			self.Uses = (self.Uses || 0) + 1
			self.BlockDrop = true
			if self.Uses >= 3 then
				self.Owner:StripWeapon("door_ram")
			end
		end
	end	
end

function SWEP:SecondaryAttack()
    if CLIENT then self.LastIron = CurTime() end
    self:SetNextSecondaryFire(CurTime() + 0.30)
    self:SetIronsights(not self:GetIronsights())
    if self:GetIronsights() then
        self:SetHoldType("rpg")
    else
        self:SetHoldType("normal")
    end
end

function SWEP:GetViewModelPosition(pos, ang)
    local Mul = 1

    if self.LastIron > CurTime() - 0.25 then
        Mul = math.Clamp((CurTime() - self.LastIron) / 0.25, 0, 1)
    end

    if self:GetIronsights() then
        Mul = 1-Mul
    end

    ang:RotateAroundAxis(ang:Right(), - 15 * Mul)
    return pos,ang
end

Crafting.RegisterRecipe("door_ram", {
    ["junk"] = 5,
    ["plastic"] = 2,
    ["platinum_ore"] = 1,
	["gold_ore"] = 3,
}, "Battering Ram", "Knocks down any door/fading door. 3 uses.", "door_ram", "door_ram", SWEP.WorldModel, "Tools")
