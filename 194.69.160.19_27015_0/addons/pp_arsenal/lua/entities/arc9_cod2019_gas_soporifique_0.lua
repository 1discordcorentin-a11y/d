-- oink.industries
-- lua source: addons/pp_arsenal/lua/entities/arc9_cod2019_gas_soporifique.lua
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Gaz soporifique"
ENT.Spawnable = false
ENT.GasRadius = 164
ENT.LifeTime = 20
ENT.RenderGroup = RENDERGROUP_TRANSLUCENT

if SERVER then
	function ENT:Initialize()
		self:SetModel("models/dav0r/hoverball.mdl")
		self:SetSolid(SOLID_NONE)
		self:SetMoveType(MOVETYPE_NONE)
		self:DrawShadow(false)
		self.PPExpires = CurTime() + self.LifeTime
		self:EmitSound("MW19.GasExplode")
		PPGM.Sedation.Cloud(self)
		SafeRemoveEntityDelayed(self, self.LifeTime)
	end

	return
end

function ENT:Initialize()
	self:DrawShadow(false)
	self:SetRenderBounds(Vector(-185, -185, -70), Vector(185, 185, 185))
end
function ENT:DrawTranslucent() end

function ENT:Think()
	local viewer = LocalPlayer()
	local visible = IsValid(viewer) and not self:IsDormant()
		and not (PPLimbo and PPLimbo.IsSeparated(viewer, self))
	if not visible then
		if self.loop then self.loop:Stop() self.loop = nil end
	else
		if not self.loop then
			self.loop = CreateSound(self, "MW19.GasLoop")
			if self.loop then self.loop:Play() end
		end

		local pos = self:GetPos()
		local emitter = ParticleEmitter(pos)
		if emitter then
			for i = 1, 6 do
				local dir = Angle(0, math.Rand(0, 360), 0):Forward()
				local part = emitter:Add("particle/smokesprites_000" .. math.random(1, 9), pos + dir * math.Rand(1, 22))
				if not part then continue end
				part:SetDieTime(2.6)
				part:SetVelocity(dir * math.Rand(19, 50) + Vector(0, 0, math.Rand(9, 38)))
				part:SetColor(231, 59, 193)
				part:SetStartAlpha(185)
				part:SetEndAlpha(0)
				part:SetStartSize(math.Rand(18, 32))
				part:SetEndSize(math.Rand(68, 87))
				part:SetRoll(math.Rand(-3, 3))
				part:SetRollDelta(math.Rand(-0.45, 0.45))
				part:SetCollide(true)
			end
			emitter:Finish()
		end
	end
	self:SetNextClientThink(CurTime() + 0.15)
	return true
end
function ENT:OnRemove()
	if self.loop then self.loop:Stop() end
end

