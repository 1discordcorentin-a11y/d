-- oink.industries
-- lua source: gamemodes/darkrp/entities/weapons/nx_spike_strip_wep/shared.lua
local placementRange = 100
local stripModel = "models/nxserv/spikestrip/road_strip.mdl"

SWEP.Base = "weapon_base"
SWEP.PrintName = CLIENT and DarkRP.getPhrase("spike_strip_name") or "Spike strip"
SWEP.Category = "NxRP"
SWEP.Spawnable = false
SWEP.Slot = 1
SWEP.SlotPos = 11
SWEP.DrawAmmo = false
SWEP.DrawCrosshair = true
SWEP.HoldType = "normal"
SWEP.WorldModel = "models/nxserv/spikestrip/w_field_case.mdl"
SWEP.ViewModel = "models/nxserv/spikestrip/v_field_case.mdl"
SWEP.ViewModelFOV = 72

SWEP.ViewModelFlip = false
SWEP.UseHands = true

SWEP.Primary.ClipSize = -1
SWEP.Primary.DefaultClip = -1
SWEP.Primary.Automatic = false
SWEP.Primary.Ammo = "none"
SWEP.Secondary.ClipSize = -1
SWEP.Secondary.DefaultClip = -1
SWEP.Secondary.Automatic = false
SWEP.Secondary.Ammo = "none"

function SWEP:SetupDataTables()
	self:NetworkVar("Float", 0, "IdleAt")
end

function SWEP:Initialize()
	self:SetHoldType(self.HoldType)
end

function SWEP:SecondaryAttack() end

function SWEP:CanPlaceStrip(pl)
	return IsValid(pl) and pl:IsPlayer() and pl:GetActiveWeapon() == self and pl:Alive()
		and not pl:InVehicle() and not pl:IsRPSuspended() and pl:isPolice()
		and pl:GetMoveType() == MOVETYPE_WALK and pl:OnGround()
end

function SWEP:GetPlacementTransform(pl)
	local start = pl:GetShootPos()
	local tr = util.TraceLine({start = start, endpos = start + pl:GetAimVector() * placementRange, filter = pl})
	local normal = tr.HitNormal
	if tr.StartSolid or not tr.HitWorld or tr.HitSky or normal.z < .9 or tr.HitPos.z >= start.z then return end

	-- The strip unfolds along local +Y. Keep that heading tangent to the road.
	local right = Angle(0, pl:EyeAngles().y, 0):Right()
	return tr.HitPos, (right - normal * right:Dot(normal)):AngleEx(normal)
end

function SWEP:PrimaryAttack()
	self:SetNextPrimaryFire(CurTime() + .5)
	if SERVER then self:PlaceStrip() end
end

function SWEP:Deploy()
	self:EmitSound("items/ammocrate_open.wav", 70)
	self:SendWeaponAnim(ACT_VM_DRAW)
	local vm = self:GetOwner():GetViewModel()
	self:SetIdleAt(IsValid(vm) and CurTime() + vm:SequenceDuration() or 0)
	return true
end

function SWEP:Think()
	local idleAt = self:GetIdleAt()
	if idleAt == 0 or CurTime() < idleAt then return end
	self:SetIdleAt(0)
	self:SendWeaponAnim(ACT_VM_IDLE)
end

local function removePreview(self)
	if IsValid(self.previewStrip) then self.previewStrip:Remove() end
	self.previewStrip = nil
end

function SWEP:Holster()
	self:SetIdleAt(0)
	if CLIENT then
		removePreview(self)
		self.placementLean = nil
	end
	return true
end

if SERVER then return end

function SWEP:OnRemove()
	removePreview(self)
	self.placementLean = nil
end

SWEP.HUDControls = {{"+attack", "spike_strip_place_control"}}

function SWEP:DrawHUD()
	DarkRP.drawWeaponControls(self)
end

local wireframe = Material("models/wireframe")
local previousWeapon

local function drawPreview(preview)
	render.MaterialOverride(wireframe)
	preview:DrawModel()
	render.MaterialOverride(nil)
end

-- Update in world space even when the first-person viewmodel isn't drawn.
hook.Add("Think", "NxSpikeStripPreview", function()
	local pl = LocalPlayer()
	local weapon = IsValid(pl) and pl:GetActiveWeapon()
	if IsValid(weapon) and weapon:GetOwner() ~= pl then weapon = nil end

	if IsValid(previousWeapon) and previousWeapon ~= weapon then
		removePreview(previousWeapon)
		previousWeapon.placementLean = nil
	end

	previousWeapon = nil
	if not IsValid(weapon) or weapon:GetClass() ~= "nx_spike_strip_wep" then return end
	previousWeapon = weapon
	local pos, ang
	if weapon:CanPlaceStrip(pl) then pos, ang = weapon:GetPlacementTransform(pl) end
	weapon.placementLean = math.Approach(weapon.placementLean or 0, pos and 1 or 0, RealFrameTime() * (pos and 2 or 1))
	if not pos then return removePreview(weapon) end

	local preview = weapon.previewStrip
	if not IsValid(preview) then
		preview = ClientsideModel(stripModel, RENDERGROUP_OPAQUE)
		if not IsValid(preview) then return end
		preview.RenderOverride = drawPreview
		preview:ResetSequence("idle")
		preview:SetRenderBounds(preview:GetModelBounds())
		weapon.previewStrip = preview
	end

	preview:SetPos(pos)
	preview:SetAngles(ang)
	preview:SetPoseParameter("deploy", (math.sin(CurTime()) + 1) * .5 * weapon.placementLean)
	preview:InvalidateBoneCache()
end)

function SWEP:GetViewModelPosition(pos, ang)
	local lean = self.placementLean or 0
	local eased = (1 - math.cos(lean * math.pi)) * .5
	return pos - ang:Up() * (1.3 * eased), ang + Angle(3 * eased, 0, 0)
end

