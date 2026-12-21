-- oink.industries
-- lua source: gamemodes/darkrp/entities/weapons/weapon_socket_placer.lua
if SERVER then AddCSLuaFile() end

SWEP.PrintName = "Socket placer (32u)"
SWEP.Author = ""
SWEP.Purpose = "Install rp_power_socket on a wall exactly 32 units above the floor"
SWEP.Instructions = "LMB: place | sockets_save: export VMF (admin only)"
SWEP.Category = "RP Sockets"
SWEP.Spawnable = true
SWEP.AdminOnly = true
SWEP.UseHands = true
SWEP.ViewModel = "models/weapons/c_toolgun.mdl"
SWEP.WorldModel = "models/weapons/w_toolgun.mdl"
SWEP.HoldType = "revolver"
SWEP.DrawAmmo = false
SWEP.DrawCrosshair = true
SWEP.Slot = 5
SWEP.SlotPos = 3

SWEP.Primary.ClipSize = -1
SWEP.Primary.DefaultClip = -1
SWEP.Primary.Automatic = false
SWEP.Primary.Ammo = "none"
SWEP.Secondary.ClipSize = -1
SWEP.Secondary.DefaultClip = -1
SWEP.Secondary.Automatic = false
SWEP.Secondary.Ammo = "none"

function SWEP:Initialize()
    self:SetHoldType(self.HoldType)
end

local function message(ply, msg)
    if IsValid(ply) then ply:ChatPrint("[Sockets] " .. msg) end
end

-- Every calculation is performed on the server: one placement per click.
function SWEP:PrimaryAttack()
    self:SetNextPrimaryFire(CurTime() + 0.25)
    if CLIENT then return end

    local ply = self:GetOwner()
    if not IsValid(ply) or not ply:IsPlayer() or not ply:IsAdmin() then return end

	local cfg = RP_SOCKET or {
		MaxUseDistance = 256, MaxWallTilt = .05, FloorProbeOffset = 4,
		MaxFloorDrop = 256, MinFloorNormal = .7, Height = 32, WallProbeOffset = 8, WallGap = .02,
	}

    -- Only world/brush surfaces: ignore props, players and previously installed sockets.
    local eye = ply:EyePos()
    local wall = util.TraceLine({
        start = eye,
        endpos = eye + ply:GetAimVector() * cfg.MaxUseDistance,
        mask = MASK_SOLID_BRUSHONLY,
        filter = ply
    })

    if not wall.Hit or not wall.HitWorld or math.abs(wall.HitNormal.z) > cfg.MaxWallTilt then
        message(ply, "Aim at a vertical part of the map wall (world brush).")
        return
    end

    local normal = wall.HitNormal

    -- Probe for the closest WALKABLE world floor underneath the aimed X/Y position.
    -- Shift slightly into the room to avoid tracing down inside a wall brush.
    local probeXY = wall.HitPos + normal * cfg.FloorProbeOffset
    local floorTr = util.TraceLine({
        start = probeXY + Vector(0, 0, 16),
        endpos = probeXY - Vector(0, 0, cfg.MaxFloorDrop),
        mask = MASK_SOLID_BRUSHONLY,
        filter = ply
    })

    if not floorTr.Hit or not floorTr.HitWorld or floorTr.HitNormal.z < cfg.MinFloorNormal then
        message(ply, "No walkable world floor below that wall location.")
        return
    end

    -- Shift to the desired elevation and retrace the wall at THAT elevation.
    -- Necessary when the player clicks high above the intended socket position.
    local desiredZ = floorTr.HitPos.z + cfg.Height
    local wallAnchor = Vector(wall.HitPos.x, wall.HitPos.y, desiredZ)
    local wallAtHeight = util.TraceLine({
        start = wallAnchor + normal * cfg.WallProbeOffset,
        endpos = wallAnchor - normal * cfg.WallProbeOffset,
        mask = MASK_SOLID_BRUSHONLY,
        filter = ply
    })

    if not wallAtHeight.Hit or not wallAtHeight.HitWorld
        or math.abs(wallAtHeight.HitNormal.z) > cfg.MaxWallTilt
        or wallAtHeight.HitNormal:Dot(normal) < 0.97 then
        message(ply, "There is no matching vertical wall 32 units above that floor.")
        return
    end

	-- The origin is the center of the back plane; local +X faces the room.
	local facing = wallAtHeight.HitNormal
	local socket = ents.Create("rp_power_socket")
    if not IsValid(socket) then
        message(ply, "Could not create " .. cfg.Class)
        return
    end

	if not util.IsValidModel(socket.Model) then
		message(ply, "Missing compiled model: " .. socket.Model)
		socket:Remove()
		return
	end

	socket:SetPos(wallAtHeight.HitPos + facing * cfg.WallGap)
	socket:SetAngles(facing:Angle())
    socket:Spawn()
    socket:Activate()
    if not IsValid(socket) then
        message(ply, "Entity failed to spawn.")
        return
    end

    ply:EmitSound("buttons/button14.wav", 60, 105, 0.45)
end

function SWEP:SecondaryAttack()
    self:SetNextSecondaryFire(CurTime() + 0.3)
end

