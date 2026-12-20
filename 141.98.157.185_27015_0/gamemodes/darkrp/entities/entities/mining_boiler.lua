-- oink.industries
-- lua source: gamemodes/darkrp/entities/entities/mining_boiler.lua
AddCSLuaFile()
ENT.Type = "anim"
ENT.PrintName = "Boiler"
ENT.Category = "Roast"
ENT.Spawnable = false
ENT.Model = "models/props_forest/sawmill_boiler.mdl"

if SERVER then
	function ENT:Initialize()
		self:SetModel(self.Model)
		self:SetSolid(SOLID_OBB)
		self:SetMoveType(MOVETYPE_NONE)
		self:SetCollisionGroup(COLLISION_GROUP_WEAPON)
		self:SetUseType(SIMPLE_USE)
	end

	function ENT:Use(_, caller)
		local shaft = self:GetParent()
		if not IsValid(shaft) or not IsValid(caller) or not caller:IsPlayer() then return end
		if not Fishing.Power.CanAccess(shaft, caller) then
			Cloud.Message.Send(caller, "You cannot access this boiler.", Mining.MessageID)
			return
		end

		shaft:LoadCoal(caller)
	end

	return
end

local textColor = Color(230, 230, 230, 245)
local mutedColor = Color(180, 180, 180, 220)
local fireSound = "cg/mine_shaft/boiler_fire.wav"

function ENT:EmitSmoke()
	self.Emitter = self.Emitter or ParticleEmitter(self:GetPos())
	local p = self.Emitter:Add("particle/smokesprites_000" .. math.random(1, 9), self:LocalToWorld(Mining.Shaft.BoilerStack * Mining.Shaft.Scale))
	if not p then return end

	p:SetVelocity(Vector(math.Rand(-4, 4), math.Rand(-4, 4), math.Rand(25, 40)))
	p:SetDieTime(math.Rand(2.5, 4))
	p:SetStartAlpha(90)
	p:SetEndAlpha(0)
	p:SetStartSize(6)
	p:SetEndSize(28)
	p:SetRoll(math.Rand(0, 360))
	p:SetRollDelta(math.Rand(-0.5, 0.5))
	p:SetColor(70, 70, 70)
	p:SetAirResistance(20)
end

function ENT:UpdateFireSound(play, volume)
	if not play then
		if self.FireSound then
			self.FireSound:Stop()
			self.FireSound = nil
		end
		return
	end

	if not self.FireSound then
		self.FireSound = CreateSound(self, fireSound)
		self.FireSound:SetSoundLevel(65)
	end
	if not self.FireSound:IsPlaying() then
		self.FireSound:PlayEx(volume, 100)
		self.FireVolume = volume
	elseif self.FireVolume ~= volume then
		self.FireSound:ChangeVolume(volume, 0.5)
		self.FireVolume = volume
	end
end

function ENT:Think()
	local shaft = self:GetParent()
	if not IsValid(shaft) or not shaft.IsLit then
		self:UpdateFireSound(false)
		return
	end

	local state = shaft:GetState()
	local working = state ~= Mining.Shaft.States.Idle
	local active = shaft:IsLit(state) and LocalPlayer():GetPos():DistToSqr(self:GetPos()) < 1440000
	self:UpdateFireSound(active, working and 1 or 0.6)

	if not active or CurTime() < (self.NextSmoke or 0) then return end
	self.NextSmoke = CurTime() + (working and 0.12 or 0.4)
	self:EmitSmoke()
end

function ENT:Draw()
	self:DrawModel()

	local shaft = self:GetParent()
	if not IsValid(shaft) or not shaft.IsLit then return end

	local s = Mining.Shaft.Scale
	if shaft:IsLit(shaft:GetState()) then
		local light = DynamicLight(self:EntIndex())
		if light then
			light.pos = self:LocalToWorld(Mining.Shaft.BoilerFire * s)
			light.r = 255
			light.g = 120
			light.b = 40
			light.brightness = 2
			light.Decay = 1000
			light.Size = 160
			light.DieTime = CurTime() + 0.2
		end
	end

	if LocalPlayer():GetPos():DistToSqr(self:GetPos()) > 90000 then return end

	local ang = LocalPlayer():EyeAngles()
	ang:RotateAroundAxis(ang:Forward(), 90)
	ang:RotateAroundAxis(ang:Right(), 90)

	cam.Start3D2D(self:LocalToWorld(Vector(-57, 54, 175) * s), ang, 0.15)
		draw.SimpleText("Boiler", "dank_ui.small", 0, 0, textColor, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		draw.SimpleText("Fuel: " .. shaft:GetFuel() .. " trips", "dank_ui.small", 0, 18, mutedColor, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		draw.SimpleText("Press E to load coal", "dank_ui.small", 0, 36, mutedColor, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	cam.End3D2D()
end

function ENT:OnRemove()
	self:UpdateFireSound(false)
	if self.Emitter then
		self.Emitter:Finish()
	end
end

