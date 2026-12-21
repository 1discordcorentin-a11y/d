-- oink.industries
-- lua source: gamemodes/darkrp/entities/weapons/nxw_base/sh_effects.lua
game.AddParticles("particles/fas_explosions.pcf")

game.AddParticles("particles/muzzleflashes_test.pcf")
game.AddParticles("particles/muzzleflashes_test_b.pcf")
game.AddParticles("particles/impact_fx_fas.pcf")

PrecacheParticleSystem("muzzleflash_g3")
PrecacheParticleSystem("muzzleflash_m14")
PrecacheParticleSystem("muzzleflash_ak47")
PrecacheParticleSystem("muzzleflash_ak74")
PrecacheParticleSystem("muzzleflash_6")
PrecacheParticleSystem("muzzleflash_pistol_rbull")
PrecacheParticleSystem("muzzleflash_pistol")
PrecacheParticleSystem("muzzleflash_suppressed")
PrecacheParticleSystem("muzzleflash_pistol_deagle")
PrecacheParticleSystem("muzzleflash_OTS")
PrecacheParticleSystem("muzzleflash_M3")
PrecacheParticleSystem("muzzleflash_smg")
PrecacheParticleSystem("muzzleflash_SR25")
PrecacheParticleSystem("muzzleflash_shotgun")
PrecacheParticleSystem("muzzle_center_M82")
PrecacheParticleSystem("muzzleflash_m79")


PrecacheParticleSystem("grenade_final")
PrecacheParticleSystem("explosion_m79")
PrecacheParticleSystem("water_explosion")


SWEP.MuzzleFlashEffect = "muzzleflash_6"

function SWEP:FireAnimationEvent( pos, ang, event, options )
	-- CS Muzzle flashes

	--print(event, options)
	if (event == 5004) then
		--print("options")
	end

	if ( event == 5001 or event == 5011 or event == 5021 or event == 5031 ) then
		--print("MUZZLE", event, options)

		self:VMMuzzle(event)

		return true
	end



	-- Shell Ejection
	if event == 20 then
		--print ("SHELLEJECT", event, options)
		return true
	end

	if event == 3018 then
		local ammoCount = self:GetOwner():GetAmmoCount(self.Primary.Ammo)

		if self:GetClass() == "nxw_ragingbull" or self:GetClass() == "nxw_m3s90" then
			local ammoadd = math.min(1, ammoCount)
			self:GetOwner():RemoveAmmo(ammoadd, self.Primary.Ammo)
			self:SetClip1(self:Clip1() + ammoadd)
		elseif self:GetClass() == "nxw_m24" then
			local ammoadd = math.max(0, math.min(1, ammoCount, self:GetMaxClip1() - self:Clip1()))
			self:GetOwner():RemoveAmmo(ammoadd, self.Primary.Ammo)
			self:SetClip1(self:Clip1() + ammoadd)
		elseif self:GetClass() == "nxw_sks" then
			local ammoadd = math.min((self.ReloadAmount or self.Primary.ClipSize) - self:Clip1(), ammoCount)
			self:GetOwner():RemoveAmmo(ammoadd, self.Primary.Ammo)
			self:SetClip1(self:Clip1() + ammoadd)
		else
			local ammoadd = math.min(self:GetMaxClip1() - self:Clip1(), ammoCount)
			self:GetOwner():RemoveAmmo(ammoadd, self.Primary.Ammo)
			self:SetClip1(self:Clip1() + ammoadd)

			self:SetIsReloading(false)
		end
	end

	--print("opts", event, options)
end

function SWEP:VMMuzzle(event)
	if SERVER or GetViewEntity() ~= self:GetOwner() then
		return
	end

	local suppressed = self:GetSuppressed()


	local vm = self:GetOwner():GetViewModel()
	local muz = suppressed and vm:LookupAttachment("muzzle_suppressor") or self:LookupAttachment(self.MuzzleName or "muzzle")
	local muz2 = vm:GetAttachment(muz)
	if not muz2 then return end

	ParticleEffectAttach(suppressed and "muzzleflash_suppressed" or self.MuzzleFlashEffect, PATTACH_POINT_FOLLOW, vm, muz)

	if not suppressed then
		local light = DynamicLight(self:EntIndex())
		light.Pos = muz2.Pos + self:GetOwner():GetAimVector() * 3
		light.Size = 400
		light.DieTime = CurTime() + 0.01
		light.Decay = 256 * 5
		light.r = 255
		light.g = 170
		light.b = 100
		light.Brightness = 5
		light.Style = 0
	end
end

function SWEP:WorldFlash()
	if not self:GetOwner():IsValid() then return end

	local e = EffectData()
	local att = self:GetOwner():GetAttachment(self:GetOwner():LookupAttachment("anim_attachment_RH"))
	e:SetOrigin(att and att.Pos or self:GetPos())
	e:SetEntity(self)

	util.Effect("gunflash", e)
end

function SWEP:GetTracerOrigin()
	local pl = self:GetOwner()
	if not IsValid(pl) then return self:GetPos() end

	local model = self

	if CLIENT and GetViewEntity() == pl and not pl:ShouldDrawLocalPlayer() then
		model = pl:GetViewModel()
	elseif CLIENT then
		if self:DoFixWorldModel() == false then return pl:GetShootPos() end

		self:SetupBones()
	end

	if not IsValid(model) then return pl:GetShootPos() end

	local attachmentId = self:GetSuppressed() and model:LookupAttachment("muzzle_suppressor") or 0
	if attachmentId <= 0 then
		local name = model == self and self.WorldMuzzleName or self.MuzzleName
		attachmentId = model:LookupAttachment(name or "muzzle")
	end
	local attachment = attachmentId > 0 and model:GetAttachment(attachmentId)

	return attachment and attachment.Pos or pl:GetShootPos()
end

function SWEP:ShootEffects()
	if not self:GetIronsights() or (self:GetClass() == "nxw_m3s90" and self.wasReloading) then
		-- no blowback while in sights, TODO: lua shells
		self:SendWeaponAnim(ACT_VM_PRIMARYATTACK)
		self:VMMuzzle(5001)
	elseif not self:HasSniperScope() then
		self:VMMuzzle(5001)
	end

	self:WorldFlash()
	self:GetOwner():MuzzleFlash()
	self:GetOwner():SetAnimation(PLAYER_ATTACK1)
end

if CLIENT then -- world muzzle
	local EFFECT = {}

	function EFFECT:Init(data)
		local wep = data:GetEntity()

		if not wep:IsValid() or wep:IsDormant() or GetViewEntity() == wep:GetOwner() then
			return
		end

		local att

		if wep:GetClass() == "nx_turret" then
			att = {
				Pos = data:GetOrigin(),
				Ang = data:GetAngles(),
			}
		else
			att = wep:GetAttachment(wep:LookupAttachment(self.MuzzleName or "muzzle"))

			if not att then
				att = wep:GetAttachment(1)
			end

			if not att then
				return
			end
		end

		local suppressed = wep.GetSuppressed and wep:GetSuppressed()

		local ang = att.Ang

		if wep.Offset then
			--ang:RotateAroundAxis(ang:Up(), wep.Offset.Ang.Up)
			--ang:RotateAroundAxis(ang:Right(), wep.Offset.Ang.Right)
			--ang:RotateAroundAxis(ang:Forward(), wep.Offset.Ang.Forward)
		end

		if not suppressed then
			ParticleEffect(wep.MuzzleFlashEffect or "muzzleflash_pistol_deagle", att.Pos, ang, NULL)

			local light = DynamicLight(wep:EntIndex())
			light.Pos = att.Pos
			light.Size = 400
			light.DieTime = CurTime() + 0.01
			light.Decay = 256 * 5
			light.r = 255
			light.g = 170
			light.b = 100
			light.Brightness = 5
			light.Style = 0
		else
			ParticleEffect("muzzleflash_suppressed", att.Pos, att.Ang, NULL)
		end
	end

	function EFFECT:Think()
		return false
	end

	function EFFECT:Render()
	end

	effects.Register(EFFECT, "gunflash")
end

