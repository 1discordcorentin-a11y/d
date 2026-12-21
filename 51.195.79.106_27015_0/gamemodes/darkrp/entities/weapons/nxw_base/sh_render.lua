-- oink.industries
-- lua source: gamemodes/darkrp/entities/weapons/nxw_base/sh_render.lua
SWEP.IronSightsPos = Vector()
SWEP.IronSightsAng = Vector()

SWEP.RunSightsPos = Vector()
SWEP.RunSightsAng = Vector(-9, 20, 0)

local PistolSafePos = Vector(0, 0, 1.203)
local PistolSafeAng = Vector(-15.125, 0, 0)

local RifleSafePos = Vector(0.324, 0.092, -0.621)
local RifleSafeAng = Vector(-8.941, 7.231, -9.535)

SWEP.LerpSights = 0
SWEP.LerpPassive = 0
SWEP.LerpRun = 0
SWEP.KickBack = 0



function SWEP:GetViewModelPosition(pos, ang)
	do
		--return self:FASVMPOS(pos, ang)
	end

	return self:NXVMPOS2(pos, ang)
end


function SWEP:GetIronsightsPosAng()
	local pos, ang = self.IronSightsPos - (self:HasSniperScope() and vector_origin or vector_up * 1), self.IronSightsAng

	if self:GetSights() == 1 then
		pos, ang = self.CompM4Pos, self.CompM4Ang
	elseif self:GetSights() == 3 then
		pos, ang = self.EoTechPos, self.EoTechAng
	elseif self:GetSights() == 4 then
		pos, ang = self.ELCANPos, self.ELCANAng
	elseif self:GetSights() == 5 then
		pos, ang = self.LeupoldPos, self.LeupoldAng
	elseif self:GetSights() == 6 then
		pos, ang = self.PSO1Pos, self.PSO1Ang
	end

	return pos or self.IronSightsPos, ang or self.IronSightsAng
end

local nullvec = Vector()
function SWEP:GetVMStatefulPosAng()
	if self:GetIsReloading() or CurTime() < self:GetStatefulPosLock() then
		return nullvec, nullvec
	end

	if self:GetPassive() then
		local Pos = self.PassiveHoldType == "normal" and PistolSafePos or RifleSafePos
		local Ang = self.PassiveHoldType == "normal" and PistolSafeAng or RifleSafeAng

		return Pos, Ang
	end

	if self:IsRunning() then
		return self.RunSightsPos, self.RunSightsAng
	end


	if self:GetIronsights() then
		local pos, ang = self:GetIronsightsPosAng()
		return pos + Vector(0, -2, 0) * self.KickBack, ang
	end

	return nullvec, nullvec
end


local AccSway = Vector()
local lastEA = Angle()
local dtEA = Angle()

function SWEP:GetVMAffectedPosAng()
	local Pos, Ang = self:GetVMStatefulPosAng()

	local vel = self:GetOwner():GetVelocity()
	local len = self:GetOwner():IsOnGround() and vel:Length() or 0
	local move = math.Clamp(len / self:GetOwner():GetWalkSpeed(), 0, 1)

	local t = RealTime() * (len > 0.2 and 8 or 2)
	local amp = 0

	if self:GetIronsights() then
		amp = move > 0.2 and 0.1 or 0
	else
		amp = (0.2 + move * 0.6)
	end

	if self:GetClass() == "nxw_ragingbull" then
		--amp = amp * 0.5
	end
	amp = amp * 0.5

	Pos = Pos + Vector(math.cos(t) * 0.5, 0, math.sin(2*t)/2) * amp



	dtEA.p = math.AngleDifference(EyeAngles().p, lastEA.p)
	dtEA.y = math.AngleDifference(EyeAngles().y, lastEA.y)

	local max = 5

	if self:GetIronsights() then
		max = 0.2
	end

	AccSway.x = math.Clamp(AccSway.x + dtEA.p * 0.25, -max, max)
	AccSway.y = math.Clamp(AccSway.y + dtEA.y * 0.25, -max, max)
	

	local velRoll = math.Clamp((vel:DotProduct(EyeAngles():Right()) * 0.04) * move, -5, 5)

	Ang = Ang + Vector(AccSway.x, AccSway.y * 2, velRoll - AccSway.y)
	Pos = Pos + Vector(AccSway.y * 0.5, 0, AccSway.x * 0.5)

	AccSway = LerpVector(math.min(1, FrameTime() * 20), AccSway, nullvec)

	lastEA = EyeAngles()

	local vmScale = self.AimPositionScale
	if vmScale and vmScale ~= 1 then
		Pos = Pos * vmScale
	end

	return Pos, Ang
end

local CurPos = Vector()
local CurAng = Vector()

function SWEP:NXVMPOS2(pos, ang)
	self.BobScale = 0
	self.SwayScale = 0

	ang:RotateAroundAxis(ang:Right(), 		CurAng.x)
	ang:RotateAroundAxis(ang:Up(), 		CurAng.y)
	ang:RotateAroundAxis(ang:Forward(), 	CurAng.z)

	pos:Add( ang:Right() * (CurPos.x) )
	pos:Add( ang:Forward() * (CurPos.y) )
	pos:Add( ang:Up() * (CurPos.z) )

	return pos, ang
end

function SWEP:IsFirstPersonView()
	local pl = self:GetOwner()
	return IsValid(pl) and GetViewEntity() == pl and not pl:ShouldDrawLocalPlayer()
end

do
	function SWEP:TranslateFOV(fov)
		if SERVER then return fov end

		if not self:IsFirstPersonView() then
			local pl = self:GetOwner()
			local normalFOV = IsValid(pl) and pl:GetInfoNum("fov_desired", 75) or fov
			self.fFOV = normalFOV
			self.fovStartTime = nil
			self.svFOV = nil
			self.LerpSights = 0
			return normalFOV
		end

		if not self.fovStartTime or self.svFOV ~= math.floor(fov) then
			self.fovStart = self.fFOV or fov
			self.fovStartTime = CurTime()
			self.fovDuration = self:GetIronsights() and self.AimTime or self.AimOutTime
			self.svFOV = math.floor(fov)
		end

		local progress = math.Clamp((CurTime() - self.fovStartTime) / self.fovDuration, 0, 1)
		self.fFOV = Lerp(progress, self.fovStart, self.svFOV)
		return self.fFOV
	end
end

local mat = Material("nxw/laser")
local matLight 		= Material( "sprites/light_ignorez" )
local red = Color(255, 0, 0)
function SWEP:PreDrawViewModel(vm, wep, pl)
	local aiming = self:GetIronsights()
	local sightTarget = aiming and 1 or 0
	local oldSights = self.LerpSights
	self.LerpSights = math.Approach(oldSights, sightTarget, FrameTime() / (aiming and self.AimTime or self.AimOutTime))
	self.LerpPassive = Lerp(FrameTime() * 10, self.LerpPassive, self:GetPassive() and 1 or 0)
	self.LerpRun = Lerp(FrameTime() * 10, self.LerpRun, self:IsRunning() and 1 or 0)
	self.KickBack = Lerp(FrameTime() * 10, self.KickBack, 0)

	local Pos, Ang = self:GetVMAffectedPosAng()
	local poseBlend = math.min(1, FrameTime() * 10)

	if oldSights ~= sightTarget and not self:GetPassive() and not self:IsRunning()
		and not self:GetIsReloading() and CurTime() >= self:GetStatefulPosLock() then
		-- Finish the pose before switching to the scope overlay; keep normal sway afterward.
		poseBlend = math.abs(self.LerpSights - oldSights) / math.abs(sightTarget - oldSights)
	end

	CurPos = LerpVector(poseBlend, CurPos, Pos)
	CurAng = LerpVector(poseBlend, CurAng, Ang)

	--[[
	if true then
		CurPos = Vector(0, -20, -10) * (1 - math.abs(math.sin(RealTime() * 4)))
		CurAng = Vector(0, 100, -60) * (1 - math.abs(math.sin(RealTime() * 4)))
	end
	]]

	if self:HasSniperScope() then
		render.SetBlend(self.LerpSights < 1 and 1 or 0)
	else
		--render.SetBlend(self:GetIronsights() and 0.5 or 1)
		render.SetBlend(1)
	end

	if not self:GetLaser() then return end

	red.a = 200 + math.sin(RealTime()*8) * 55

	render.SetMaterial(mat)
	local start = vm:GetAttachment(1)
	local tr = util.QuickTrace(pl:GetShootPos(), start.Ang:Up() * 99999 --[[pl:GetAimVector() * 99999]], pl)
	local trBeamLength = tr.StartPos:Distance(tr.HitPos)
	if tr.StartPos:Distance(tr.HitPos) > 32 then
		render.DrawBeam(start.Pos, tr.StartPos + (tr.HitPos - tr.StartPos):GetNormalized() * math.min(64, trBeamLength), 1, 0, 0.9, red)
	end



	render.SetMaterial(matLight)
	render.DrawSprite(tr.HitPos, 8, 8, red)

end

function SWEP:PostDrawViewModel()
	render.SetBlend(1)
end

function SWEP:DoFixWorldModel()
	if IsValid(self:GetOwner()) then
		local bone = self:GetOwner():LookupBone("ValveBiped.Bip01_R_Hand")
		if not bone then return false end

		local boneMatrix = self:GetOwner():GetBoneMatrix(bone)
		if not boneMatrix then return false end

		local pos, ang = boneMatrix:GetTranslation(), boneMatrix:GetAngles()

		pos = pos + ang:Forward() * self.Offset.Pos.Forward + ang:Right() * self.Offset.Pos.Right + ang:Up() * self.Offset.Pos.Up
		ang:RotateAroundAxis(ang:Up(), self.Offset.Ang.Up)
		ang:RotateAroundAxis(ang:Right(), self.Offset.Ang.Right)
		ang:RotateAroundAxis(ang:Forward(), self.Offset.Ang.Forward)

		self:SetModelScale(self.Offset.Scale, 0)
		self:SetRenderOrigin(pos)
		self:SetRenderAngles(ang)
	else
		self:SetRenderOrigin(self:GetNetworkOrigin())
		self:SetRenderAngles(self:GetNetworkAngles())
		self:SetModelScale(1, 0)
	end
end

function SWEP:DrawWorldModel()
	if self:DoFixWorldModel() == false then return end

	self:DrawModel()
end

function SWEP:DrawWorldModelTranslucent()
	if not self:GetLaser() then return end

	local pl = self:GetOwner()

	red.a = 200 + math.sin(RealTime()*8) * 55

	render.SetMaterial(mat)

	local start = self:GetAttachment(1).Pos
	local tr

	if pl:EyeAngles().p > -51 and pl:EyeAngles().p < 47 and pl:GetAimVector():Distance(self:GetAttachment(1).Ang:Up()) < 0.2 then
		tr = util.QuickTrace(self:GetAttachment(1).Pos, --[[self:GetAttachment(1).Ang:Up()]] pl:GetAimVector() * 99999, pl)
	else --if tr.StartPos:Distance(tr.HitPos) < 32 then
		tr = util.QuickTrace(self:GetAttachment(1).Pos, self:GetAttachment(1).Ang:Up() * 99999, pl)
	end

	local trBeamLength = tr.StartPos:Distance(tr.HitPos)
	if trBeamLength > 0 then
		render.DrawBeam(start, tr.StartPos + (tr.HitPos - tr.StartPos):GetNormalized() * math.min(64, trBeamLength), 1, 0, 0.9, red)
	end

	render.SetMaterial(matLight)
	local overflash = math.max(0, (16 - tr.HitPos:Distance(EyePos()))/16)
	if overflash > 0 then
		render.DrawSprite(tr.HitPos, 8, 8, red)
	end
	render.DrawSprite(tr.HitPos, 8 * (1+overflash*16), 8 * (1+overflash*16), red)
end

