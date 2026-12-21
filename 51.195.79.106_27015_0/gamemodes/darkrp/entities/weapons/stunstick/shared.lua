-- oink.industries
-- lua source: gamemodes/darkrp/entities/weapons/stunstick/shared.lua
AddCSLuaFile()

if CLIENT then
	SWEP.PrintName = DarkRP.getPhrase("stunstick")
	SWEP.Slot = 0
	SWEP.SlotPos = 6
	SWEP.RenderGroup = RENDERGROUP_BOTH

	killicon.AddAlias("stunstick", "weapon_stunstick")

	CreateMaterial("darkrp/stunstick_beam", "UnlitGeneric", {
		["$basetexture"] = "sprites/lgtning",
		["$additive"] = 1
	})

	local MatBeam = Material("!darkrp/stunstick_beam")
	local MatGlow = Material("sprites/light_glow02_add")

	function SWEP:PostDrawViewModel(vm)
		if self:GetSeqIdleTime() ~= 0 or self:GetLastReload() >= CurTime() - 0.1 then
			local attachment = vm:GetAttachment(1)
			local pos = attachment.Pos
			cam.Start3D(EyePos(), EyeAngles())
				render.SetMaterial(MatGlow)
				if math.sin(RealTime() * 256) > 0 then
					render.DrawSprite(pos, 12, 12, Color(200, 200, 255))
					render.DrawSprite(pos, 12, 12, Color(200, 200, 255))
				end


				local light = DynamicLight(self:EntIndex())
				light.Pos = pos
				light.Size = 100
				light.DieTime = CurTime() + 0.01
				light.Decay = 256 * 5
				light.r = 200
				light.g = 200
				light.b = 255
				light.Brightness = math.abs(math.sin(RealTime() * 256)) * 10
				light.Style = 0

				for i = 1, 3 do
					local randVec = VectorRand() * 3
					local offset = (attachment.Ang:Forward() * randVec.x) + (attachment.Ang:Right() * randVec.y) + (attachment.Ang:Up() * randVec.z)
					render.SetMaterial(MatBeam)
					render.DrawBeam(pos, pos + offset, 3.25 - i, 1, 1.25, Color(180, 180, 180))
					pos = pos + offset
				end
			cam.End3D()
		end
	end

	function SWEP:DrawWorldModelTranslucent()
		if CurTime() <= self:GetLastReload() + 0.1 or CurTime() - self:GetNextPrimaryFire() < 0 or CurTime() - self:GetNextSecondaryFire() < 0 then
			local pl = self:GetOwner()
			if not IsValid(pl) then self:DrawModel() return end

			local bone = pl:LookupBone("ValveBiped.Bip01_R_Hand")
			if not bone then self:DrawModel() return end

			local boneMatrix = pl:GetBoneMatrix(bone)
			if boneMatrix then
				local bonePos, boneAng = boneMatrix:GetTranslation(), boneMatrix:GetAngles()
				local pos = bonePos + (boneAng:Up() * -16) + (boneAng:Right() * 3) + (boneAng:Forward() * 6.5)
				render.SetMaterial(MatGlow)
				if math.sin(RealTime() * 256) > 0 then
					render.DrawSprite(pos, 32, 32, Color(200, 200, 255))
					render.DrawSprite(pos, 32, 32, Color(200, 200, 255))

					local light = DynamicLight(self:EntIndex())
					light.Pos = pos
					light.Size = 100
					light.DieTime = CurTime() + 0.01
					light.Decay = 256 * 5
					light.r = 200
					light.g = 200
					light.b = 255
					light.Brightness = 12
					light.Style = 0
				end
			end
		end
		self:DrawModel()
	end
end

SWEP.Base = "stick_base"

SWEP.Instructions = "Left click to discipline\nRight click to kill\nHold reload to threaten"

SWEP.Spawnable = true
SWEP.Category = "Blue (Utility)"

function SWEP:Initialize()
	self.BaseClass.Initialize(self)

	self.Hit = {
		Sound("weapons/stunstick/stunstick_impact1.wav"),
		Sound("weapons/stunstick/stunstick_impact2.wav")
	}

	self.FleshHit = {
		Sound("weapons/stunstick/stunstick_fleshhit1.wav"),
		Sound("weapons/stunstick/stunstick_fleshhit2.wav")
	}
end

function SWEP:SetupDataTables()
	self.BaseClass.SetupDataTables(self)
	-- Float 0 = LastPrimaryAttack
	-- Float 1 = ReloadEndTime
	-- Float 2 = BurstTime
	-- Float 3 = LastNonBurst
	-- Float 4 = SeqIdleTime
	-- Float 5 = HoldTypeChangeTime
	self:NetworkVar("Float", 6, "LastReload")
end

function SWEP:Think()
	self.BaseClass.Think(self)
	if self.WaitingForAttackEffect and self:GetSeqIdleTime() ~= 0 and CurTime() >= self:GetSeqIdleTime() - 0.35 then
		self.WaitingForAttackEffect = false

		local effectData = EffectData()
		effectData:SetOrigin(self:GetOwner():GetShootPos() + (self:GetOwner():EyeAngles():Forward() * 45))
		effectData:SetNormal(self:GetOwner():EyeAngles():Forward())
		util.Effect("StunstickImpact", effectData)
	end
end

function SWEP:DoFlash(ply, pain)
	if not IsValid(ply) or not ply:IsPlayer() then return end

	ply:ScreenFade(SCREENFADE.IN, pain and Color(150, 0, 0, 150) or Color(200, 220, 255, 150), 1.2, 0)
	ply:ViewPunch(AngleRand() * 0.1)
end

local entMeta = FindMetaTable("Entity")
function SWEP:DoAttack(dmg)
	if CLIENT then return end

	self:GetOwner():ViewPunch(Angle(2, -1, 0))


	self:GetOwner():LagCompensation(true)
	local trace = util.QuickTrace(self:GetOwner():EyePos(), self:GetOwner():GetAimVector() * 90, {self:GetOwner()})
	self:GetOwner():LagCompensation(false)
	if IsValid(trace.Entity) and trace.Entity.onStunStickUsed then
		trace.Entity:onStunStickUsed(self:GetOwner())
		return
	elseif IsValid(trace.Entity) and trace.Entity:GetClass() == "func_breakable_surf" then
		trace.Entity:Fire("Shatter")
		self:GetOwner():EmitSound(self.Hit[math.random(1,#self.Hit)])
		return
	end

	self.WaitingForAttackEffect = true

	local ent = self:GetOwner():getEyeSightHitEntity(nil, nil, function(ent)
		return ent:GetPhysicsObject():IsValid() and ent:IsSolid() and (not ent:IsPlayer() or darkrp.getEyeSightHitEntityPlayerFilter(ent))
	end)

	if not ent then return end

	if ent:IsPlayer() and ent:GetMoveType() == MOVETYPE_WALK then
		local force = (ent:GetPos() - self:GetOwner():GetPos()) * 7

		force.x = math.Clamp(force.x, -1000, 1000)
		force.y = math.Clamp(force.y, -1000, 1000)
		force.z = math.Clamp(force.z, -250, 250)

		--print(ent, force)

		ent:SetVelocity(force)
	end

	if dmg > 0 then
		local info = DamageInfo()
		info:SetAttacker(self:GetOwner())
		info:SetDamage(dmg)
		info:SetInflictor(self)
		info:SetDamageType(DMG_CLUB)
		ent:TakeDamageInfo(info)
	end

	if ent:IsPlayer() or ent:IsNPC() or ent:IsVehicle() then
		self:DoFlash(ent, dmg > 0)
		self:GetOwner():EmitSound(self.FleshHit[math.random(1,#self.FleshHit)])
	else
		self:GetOwner():EmitSound(self.Hit[math.random(1,#self.Hit)])
		if self.Owner:isCP() and IsBadStuff(ent) then
			if ent.IsMoneyPrinter then
				DarkRP.notify(self.Owner, NOTIFY_GENERIC, 8, DarkRP.getPhrase("printer_disabled"))
				ent:SetActive(false)
				ent:SetPolice(true)
				ent:EmitSound("buttons/button19.wav")
			else
				DarkRP.notify(self.Owner, NOTIFY_GENERIC, 8, DarkRP.getPhrase("destroyer_bringthis"))
			end
		end
	end
end

function SWEP:PrimaryAttack()
	self.BaseClass.PrimaryAttack(self)
	self:SetNextSecondaryFire(self:GetNextPrimaryFire())
	self:DoAttack(0)
end

function SWEP:SecondaryAttack()
	self.BaseClass.PrimaryAttack(self)
	self:SetNextSecondaryFire(self:GetNextPrimaryFire())
	self:DoAttack(10)
end

function SWEP:Reload()
	self:SetHoldType("melee")
	self:SetHoldTypeChangeTime(CurTime() + 0.1)

	if self:GetLastReload() + 0.1 > CurTime() or CurTime() - self:GetNextPrimaryFire() < 0 or CurTime() - self:GetNextSecondaryFire() < 0  then return end
	self:SetLastReload(CurTime())
	self:EmitSound("weapons/stunstick/spark"..math.random(1,3)..".wav", 100, 90)
end

