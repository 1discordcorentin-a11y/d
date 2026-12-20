-- oink.industries
-- lua source: addons/cloud-gaming/lua/weapons/grappling_hook/cl_init.lua
include("shared.lua")

SWEP.PrintName       = "Grappling Hook"
SWEP.Slot             = 0
SWEP.SlotPos         = 4
SWEP.DrawAmmo         = false
SWEP.DrawCrosshair     = false

local CableMaterial = Material("cable/cable2")
local HookModel = "models/cg/grapple/grapple_hook.mdl"
local active = {}

function SWEP:DrawHUD()
end

function SWEP:TrackHook()
	if self:GetHooked() then
		active[self] = true
	end
end

function SWEP:DrawWorldModel(flags)
	self:DrawModel(flags)
	self:TrackHook()
end

function SWEP:PreDrawViewModel(vm)
	self:ApplyBodygroups(vm)
	self:TrackHook()
end

function SWEP:Reload()
	if !IsFirstTimePredicted() || (self.NextMenu || 0) > CurTime() then return end
	self.NextMenu = CurTime() + 1
	Cloud.Grapple.RequestMenu()
end

function SWEP:CableStart()
	local owner = self.Owner
	if owner == LocalPlayer() && !owner:ShouldDrawLocalPlayer() then
		local vm = owner:GetViewModel()
		local att = IsValid(vm) && vm:GetAttachment(vm:LookupAttachment("muzzle"))
		if att then return att.Pos end
	end
	local att = self:GetAttachment(self:LookupAttachment("muzzle"))
	return att && att.Pos || owner:GetShootPos()
end

function SWEP:DrawHook()
	local pos = self:GetAnchorPos()
	local start = self:CableStart()
	local dir = (pos - start):GetNormalized()
	if !IsValid(self.HookEnt) then
		self.HookEnt = ClientsideModel(HookModel, RENDERGROUP_OPAQUE)
		if !IsValid(self.HookEnt) then return end
		self.HookEnt:SetNoDraw(true)
	end
	self.HookEnt:SetPos(pos - dir * 1.6)
	self.HookEnt:SetAngles(dir:Angle())
	self.HookEnt:SetSkin(self:HasUpgrade(self.SKY_HOOK) && 1 || 0)
	self.HookEnt:SetupBones()
	self.HookEnt:DrawModel()
	render.SetMaterial(CableMaterial)
	render.DrawBeam(start, pos - dir * 9.2, 0.5, 0, start:Distance(pos) / 24, color_white)
end

function SWEP:OnRemove()
	active[self] = nil
	if IsValid(self.HookEnt) then
		self.HookEnt:Remove()
	end
end

hook.Add("PostDrawTranslucentRenderables", "GrapplingHook.Draw", function(depth, skybox)
	if depth || skybox then return end
	for wep in pairs(active) do
		if !IsValid(wep) || !wep:GetHooked() || !IsValid(wep.Owner) || wep.Owner:GetActiveWeapon() != wep then
			active[wep] = nil
		else
			wep:DrawHook()
		end
	end
end)
