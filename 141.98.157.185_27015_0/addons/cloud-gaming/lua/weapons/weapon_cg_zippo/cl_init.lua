-- oink.industries
-- lua source: addons/cloud-gaming/lua/weapons/weapon_cg_zippo/cl_init.lua
include("shared.lua")

local FLAME_COLOR = Color(254, 216, 146)
local GLOW_COLOR = Color(255, 150, 60, 160)
local LIGHT_COLOR = Color(255, 150, 60)

local glowMaterial = CreateMaterial("cg_zippo_glow", "UnlitGeneric", {
	["$basetexture"] = "sprites/light_glow03",
	["$additive"] = "1",
	["$vertexcolor"] = "1",
	["$vertexalpha"] = "1",
})

local function Flicker(seed)
	return math.sin(CurTime() * 19 + seed) * 0.5 + math.sin(CurTime() * 31 + seed * 2) * 0.3
end

function SWEP:StartFlame(vm, index)
	if self.FlameViewModel == vm || Cloud.Season ~= "halloween" then return end

	self.FlameViewModel = vm
	ParticleEffectAttach("zpn_candle", PATTACH_POINT_FOLLOW, vm, index)
end

function SWEP:StopFlame()
	if IsValid(self.FlameViewModel) then
		self.FlameViewModel:StopParticles()
	end

	self.FlameViewModel = nil
end

function SWEP:OnRemove()
	self:StopFlame()
end

function SWEP:FlameLight(pos)
	local light = DynamicLight(self:EntIndex())
	if !light then return end

	light.pos = pos
	light.r = LIGHT_COLOR.r
	light.g = LIGHT_COLOR.g
	light.b = LIGHT_COLOR.b
	light.brightness = 1 + Flicker(1) * 0.2
	light.Decay = 1000
	light.Size = 150
	light.DieTime = CurTime() + 0.1
end

function SWEP:PostDrawViewModel(vm)
	if CurTime() < self:GetReady() then return end

	local index = vm:LookupAttachment("flame")
	local attachment = index > 0 && vm:GetAttachment(index)
	if !attachment then return end

	self:StartFlame(vm, index)

	local size = 3 + Flicker(0) * 0.4
	render.SetMaterial(glowMaterial)
	render.DrawSprite(attachment.Pos, size, size, GLOW_COLOR)
	self:FlameLight(attachment.Pos)
end

function SWEP:GripTransform()
	local owner = self:GetOwner()
	local bone = IsValid(owner) && owner:LookupBone("ValveBiped.Bip01_R_Hand")
	local matrix = bone && owner:GetBoneMatrix(bone)
	if !matrix then return end

	return LocalToWorld(self.GripPos, self.GripAng, matrix:GetTranslation(), matrix:GetAngles())
end

function SWEP:DrawWorldModel(flags)
	local pos, ang = self:GripTransform()

	self:SetRenderOrigin(pos)
	self:SetRenderAngles(ang)
	self:DrawModel(flags)
end

function SWEP:DrawWorldModelTranslucent(flags)
	if CurTime() < self:GetReady() then return end

	local pos, ang = self:GripTransform()
	if !pos then return end

	local flame = LocalToWorld(self.FlameOffset, angle_zero, pos, ang)
	local flicker = Flicker(self:EntIndex())

	render.SetMaterial(glowMaterial)
	render.DrawSprite(flame, 2.5 + flicker * 0.3, 3.5 + flicker * 0.4, FLAME_COLOR)
	render.DrawSprite(flame, 16 + flicker * 2, 16 + flicker * 2, GLOW_COLOR)
end

