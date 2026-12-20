-- oink.industries
-- lua source: addons/m9k/lua/weapons/sw_lightsaber/shared.lua
-- Actual Star Wars Lightsaber swep.
-- Magic sword logic in weapon_lightsaber; Primary.Attacks drives anim and delayed server strike.

SWEP.Base = "weapon_lightsaber"

SWEP.Gun = "sw_lightsaber"
SWEP.PrintName = "Lightsaber"
SWEP.Category = "GoDofWaR"
SWEP.Instructions = ("Left click to saber".."\n".."Right click to use selected force.".."\n".."Flashlight to cycle forces".."\n".."Reload to toggle saber.")

-- SWEP.ViewModel = "models/weapons/v_crowbar.mdl"
SWEP.ViewModel = "models/sgg/starwars/weapons/w_anakin_ep2_saber_hilt.mdl"
SWEP.WorldModel = "models/sgg/starwars/weapons/w_anakin_ep2_saber_hilt.mdl"

SWEP.Spawnable = true
SWEP.AdminSpawnable = true

-- SWEP.Secondary.Automatic		= false
-- SWEP.Secondary.ClipSize			= -1
-- SWEP.Secondary.DefaultClip		= -1
-- SWEP.Secondary.Ammo			= "none"

SWEP.ForceLeapSound = Sound("lightsaber/force_leap.wav")
SWEP.ForcePushSound = Sound("lightsaber/force_repulse.wav")
SWEP.SaberOnSound = Sound("lightsaber/saber_on1.wav")
SWEP.SaberOffSound = Sound("lightsaber/saber_off1.wav")
SWEP.SaberToggleCooldown = 0.75

function SWEP:SetIncorrectPlayerModel()
end

function SWEP:GetIncorrectPlayerModel()
	return 0
end

function SWEP:GetBladeLength()
	return self:IsSaberEnabled() and 42 or 0
end

function SWEP:GetMaxLength()
	return 42
end

function SWEP:GetBladeWidth()
	return 2
end

function SWEP:GetDarkInner()
	return false
end

function SWEP:GetSaberPosAng(num, side)
	num = num or 1

	if SERVER then self:SetIncorrectPlayerModel(0) end

	local owner = self:GetOwner()
	if IsValid(owner) then
		local bone = owner:LookupBone("ValveBiped.Bip01_R_Hand")
		local attachment = self:LookupAttachment("blade" .. num)
		if side then
			attachment = self:LookupAttachment("quillon" .. num)
		end

		if not bone and SERVER then
			self:SetIncorrectPlayerModel(1)
		end

		if attachment and attachment > 0 then
			local posAng = self:GetAttachment(attachment)
			if posAng then
				if not bone and SERVER then
					posAng.Pos = posAng.Pos + Vector(0, 0, 36)
					if SERVER and IsValid(owner) and owner:IsPlayer() and owner:Crouching() then posAng.Pos = posAng.Pos - Vector(0, 0, 18) end
					posAng.Ang.p = 0
				end

				return posAng.Pos, posAng.Ang:Forward()
			end
		end

		if bone then
			local pos, ang = owner:GetBonePosition(bone)
			if pos == owner:GetPos() then
				local matrix = owner:GetBoneMatrix(bone)
				if matrix then
					pos = matrix:GetTranslation()
					ang = matrix:GetAngles()
				else
					self:SetIncorrectPlayerModel(1)
				end
			end

			ang:RotateAroundAxis(ang:Forward(), 180)
			ang:RotateAroundAxis(ang:Up(), 30)
			ang:RotateAroundAxis(ang:Forward(), -5.7)
			ang:RotateAroundAxis(ang:Right(), 92)

			pos = pos + ang:Up() * -3.3 + ang:Right() * 0.8 + ang:Forward() * 5.6

			return pos, ang:Forward()
		end

		self:SetIncorrectPlayerModel(1)
	else
		self:SetIncorrectPlayerModel(2)
	end

	if self:GetIncorrectPlayerModel() == 0 then self:SetIncorrectPlayerModel(1) end

	local defAng = self:GetAngles()
	defAng.p = 0

	local defPos = self:GetPos() + defAng:Right() * 0.6 - defAng:Up() * 0.2 + defAng:Forward() * 0.8
	if SERVER then defPos = defPos + Vector(0, 0, 36) end
	if SERVER and IsValid(owner) and owner:Crouching() then defPos = defPos - Vector(0, 0, 18) end

	return defPos, -defAng:Forward()
end


if SERVER then
	util.AddNetworkString("Lightsaber.CycleAbility")

	net.Receive("Lightsaber.CycleAbility", function(_, ply)
		local wep = ply:GetActiveWeapon()
		if not IsValid(wep) or wep:GetClass() ~= "sw_lightsaber" then return end

		wep:CycleAbility(1)
	end)
end

local blue = Color( 60, 60, 158, 250 )
local red = Color(220, 65, 65, 220)
local grey = Color( 20, 20, 20, 150 )
function SWEP:DrawHUD()
	local powerW = self:GetPower() * 3
	local w, h = 300, 30
	local x, y = math.floor( ScrW() / 2 - w / 2 ), ScrH() - h - 30
	draw.RoundedBox( 0, x, y, w, h, grey )
	draw.RoundedBox( 0, x + 1, y + 1, powerW - 2, h - 2, blue )
	draw.SimpleText( powerW / 3, "Trebuchet24", ScrW() / 2, y + 3, powerW > 50 and color_white or red, TEXT_ALIGN_CENTER )

	local selectedAbility = self:GetSelectedAbilityName() or "Push"
	local selectedY = y + h + 6
	draw.RoundedBox( 0, x, selectedY, w, 20, Color( 20, 20, 20, 150 ) )
	draw.SimpleText( "Active Force: " .. selectedAbility, "Trebuchet18", ScrW() / 2, selectedY + 10, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
end

function SWEP:PlayAbilitySound(soundName, volume)
	if CLIENT then return end
	if not soundName or soundName == "" then return end

	local owner = self:GetOwner()
	volume = volume or 1

	if IsValid(owner) then
		owner:EmitSound(soundName, 75, 100, volume)
	else
		self:EmitSound(soundName, 75, 100, volume)
	end
end

function SWEP:SchedulePowerRestore(amount, delay, soundName)
	if CLIENT then return end

	timer.Simple(delay, function()
		if not IsValid(self) then return end
		self:SetPower(math.Clamp(self:GetPower() + amount, 0, 100))

		local owner = self:GetOwner()
		if IsValid(owner) and soundName and soundName ~= "" then
			owner:EmitSound(soundName)
		end
	end)
end

function SWEP:PushNearbyEntities()
	if CLIENT then return end

	local owner = self:GetOwner()
	if not IsValid(owner) or not owner:IsPlayer() then return end
	if self.FinishDeploy and self.FinishDeploy > CurTime() then return end

	local power = self:GetPower()
	local cost = 20
	if power < cost then return end

	local origin = owner:GetPos()
	local radius = 256
	local pushForce = 1024

	self:SetPower(power - cost)
	owner:SetAnimation(PLAYER_ATTACK1)
	owner:DoAttackEvent()
	self:PlayAbilitySound(self.ForcePushSound)

	local effectOrigin = origin + Vector(0, 0, 36)
	local effectData = EffectData()
	effectData:SetOrigin(effectOrigin)
	effectData:SetRadius(radius)
	util.Effect("force_repulse_in", effectData, true, true)

	for _, ent in ipairs(ents.FindInSphere(origin, radius)) do
		if ent == owner then continue end

		local offset = ent:GetPos() - origin
		local distance = math.max(offset:Length(), 1)
		local strength = math.Clamp(1 - distance / radius, 0, 1)
		local direction = offset:GetNormalized()
		local velocity = direction * (pushForce + pushForce * strength)
		velocity.z = velocity.z + 120 * strength

		if ent:IsPlayer() or ent:IsNPC() then
			if ent:IsPlayer() and ent:WaterLevel() >= 2 then
				velocity = velocity * 0.55
			end

			ent:SetVelocity(velocity)
		elseif IsValid(ent:GetPhysicsObject()) then
			ent:GetPhysicsObject():ApplyForceCenter(velocity * math.max(ent:GetPhysicsObject():GetMass(), 50))
		end
	end

	local outEffect = EffectData()
	outEffect:SetOrigin(effectOrigin)
	outEffect:SetRadius(radius)
	util.Effect("force_repulse_out", outEffect, true, true)

	self:SetNextPrimaryFire(CurTime() + 1)
	self:SchedulePowerRestore(cost, 18, "HL1/fvox/power_restored.wav")
end

function SWEP:LeapOwner()
	if CLIENT then return end
	if self.FinishDeploy and self.FinishDeploy > CurTime() then return end

	local owner = self:GetOwner()
	if not IsValid(owner) or not owner:IsPlayer() or not owner:IsOnGround() then return end

	local power = self:GetPower()
	if power < 100 then return end

	self:SetPower(0)
	local jumpPower = owner:GetJumpPower()
	owner:SetVelocity(owner:GetAimVector() * (jumpPower * 1.75) + Vector(0, 0, jumpPower * 2.5))
	self:CallOnClient("ForceJumpAnim", "")
	self:PlayAbilitySound(self.ForceLeapSound)
	self:SchedulePowerRestore(100, 42, "HL1/fvox/power_restored.wav")
end

function SWEP:GetAbilityCount()
	return 3
end

function SWEP:GetAbilityIndex()
	return self:GetNWInt("LightsaberAbility", 1)
end

function SWEP:SetAbilityIndex(index)
	self:SetNWInt("LightsaberAbility", math.Clamp(index, 1, self:GetAbilityCount()))
end

function SWEP:GetSelectedAbilityName()
	local abilities = {"Push", "Leap", "Heal"}
	return abilities[self:GetAbilityIndex()] or abilities[1]
end

function SWEP:IsSaberEnabled()
	return self:GetNWBool("LightsaberEnabled", true)
end

function SWEP:ClearBladeTrail()
	if CLIENT then
		self:SaberClean(self:EntIndex())
	end
end

function SWEP:SetSaberEnabled(enabled)
	self:SetNWBool("LightsaberEnabled", enabled and true or false)
	self:SetHoldType(enabled and self.HoldType or "normal")
end

function SWEP:ToggleSaber()
	if CLIENT then return end

	local owner = self:GetOwner()
	if not IsValid(owner) or not owner:IsPlayer() then return end

	local newState = not self:IsSaberEnabled()
	self:SetSaberEnabled(newState)
	if not newState then
		self:ClearBladeTrail()
	end
	self:PlayAbilitySound(newState and self.SaberOnSound or self.SaberOffSound, 0.8)
end

function SWEP:CycleAbility(direction)
	if CLIENT then return end

	direction = direction or 1
	local nextIndex = self:GetAbilityIndex() + direction
	if nextIndex > self:GetAbilityCount() then
		nextIndex = 1
	elseif nextIndex < 1 then
		nextIndex = self:GetAbilityCount()
	end

	self:SetAbilityIndex(nextIndex)

	local owner = self:GetOwner()
	if IsValid(owner) then
		owner:EmitSound("buttons/button14.wav", 60, 100, 0.6)
	end
end

function SWEP:UseSelectedAbility()
	if CLIENT then return end
	if not self:IsSaberEnabled() then return end

	local abilityIndex = self:GetAbilityIndex()
	if abilityIndex == 1 then
		self:PushNearbyEntities()
	elseif abilityIndex == 2 then
		self:LeapOwner()
	elseif abilityIndex == 3 then
		self:HealOwner()
	end
end

function SWEP:HealOwner()
	if CLIENT then return end
	if self.FinishDeploy and self.FinishDeploy > CurTime() then return end

	local owner = self:GetOwner()
	if not IsValid(owner) or not owner:IsPlayer() then return end

	local power = self:GetPower()
	local health = owner:Health()
	local maxHealth = owner:GetMaxHealth() or 100
	local cost = 20

	if power < cost or health >= maxHealth then return end

	self:SetPower(power - cost)
	owner:EmitSound("items/smallmedkit1.wav")
	owner:SetHealth(math.min(health + 20, maxHealth))

	local healEffect = EffectData()
	healEffect:SetOrigin(owner:GetPos())
	util.Effect("force_heal", healEffect, true, true)

	self:SchedulePowerRestore(cost, 64, "HL1/fvox/power_restored.wav")
end

function SWEP:PrimaryAttack()
	if not self:IsSaberEnabled() then return end
	return self:PrimaryAttackHandsStyle()
end

function SWEP:SecondaryAttack()
	self:UseSelectedAbility()
end

function SWEP:Reload()
	if CLIENT then return end
	if self.FinishDeploy and self.FinishDeploy > CurTime() then return end
	if self.NextSaberToggle and self.NextSaberToggle > CurTime() then return end
	self.NextSaberToggle = CurTime() + self.SaberToggleCooldown
	self:ToggleSaber()
end

if CLIENT then

	-- Override the default weapon_lightsaber DrawWorldModel
	function SWEP:DrawWorldModel()
		self:DrawWorldModelTranslucent()
	end
	
	local function IsPlayerUnderWater(ply)
		return IsValid(ply) and ply:WaterLevel() > 2
	end

	local HardLaser = Material("lightsaber/hard_light")
	local HardLaserInner = Material("lightsaber/hard_light_inner")
	local HardLaserTrail = Material("lightsaber/hard_light_trail")
	local HardLaserTrailInner = Material("lightsaber/hard_light_trail_inner")
	local HardLaserTrailEnd = Material("lightsaber/hard_light_trail_end")
	local HardLaserTrailEndInner = Material("lightsaber/hard_light_trail_end_inner")
	local gOldBladePositions = {}
	local gTrailLength = 1

	function SWEP:GetBladeColor()
		local owner = self:GetOwner()
		if not IsValid(owner) then return Color(0, 110, 255) end

		local weaponColor = owner:GetWeaponColor()
		return Color(weaponColor.x * 255, weaponColor.y * 255, weaponColor.z * 255)
	end

	function SWEP:RenderBlade(pos, dir, length, maxlen, width, color, black_inner, eid, underwater, quillon, bladeNum)
		quillon = quillon or false
		bladeNum = bladeNum or 1

		if quillon then
			length = self:CalculateQuillonLength(length, maxlen)
			maxlen = self:CalculateQuillonMaxLength(maxlen)
			width = self:CalculateQuillonWidth(width)
		end

		if length <= 0 then self:SaberClean(eid, bladeNum) return end

		if underwater then
			local ed = EffectData()
			ed:SetOrigin(pos)
			ed:SetNormal(dir)
			ed:SetRadius(length)
			util.Effect("saber_underwater", ed)
		end

		local inner_color = self:GetBladeColor()
		if black_inner then inner_color = Color(0, 0, 0) end

		local bladeS = 1
		if quillon then
			bladeS = 0.25
		end

		render.SetMaterial(HardLaser)
		render.DrawBeam(pos, pos + dir * (length * 1.01), width * 1.6, bladeS, 0.01, inner_color)

		render.SetMaterial(HardLaserInner)
		render.DrawBeam(pos, pos + dir * length, width * 1, bladeS, 0.01, inner_color)

		if not quillon then
			local SaberLight = DynamicLight(eid + 1000 * bladeNum)
			if SaberLight then
				SaberLight.Pos = pos + dir * (length / 2)
				SaberLight.r = color.r
				SaberLight.g = color.g
				SaberLight.b = color.b
				SaberLight.Brightness = 0.6
				SaberLight.Size = 176 * (length / maxlen)
				SaberLight.Decay = 0
				SaberLight.DieTime = CurTime() + 0.1
			end
		end

		if quillon then
			length = length * 0.93
		end

		local prevB = pos
		local prevT = pos + dir * length

		if not gOldBladePositions[eid] then gOldBladePositions[eid] = {} end
		if not gOldBladePositions[eid][bladeNum] then gOldBladePositions[eid][bladeNum] = {} end

		for id, prevpos in ipairs(gOldBladePositions[eid][bladeNum]) do
			local posB = prevpos.pos
			local posT = prevpos.pos + prevpos.dir * prevpos.len

			if id == gTrailLength then
				HardLaserTrailEnd:SetVector("$color", Vector(color.r / 255, color.g / 255, color.b / 255))
				render.SetMaterial(HardLaserTrailEnd)
			else
				HardLaserTrail:SetVector("$color", Vector(color.r / 255, color.g / 255, color.b / 255))
				render.SetMaterial(HardLaserTrail)
			end
			render.DrawQuad(posB, prevB, prevT, posT)

			if id == gTrailLength then
				HardLaserTrailEndInner:SetVector("$color", Vector(inner_color.r / 255, inner_color.g / 255, inner_color.b / 255))
				render.SetMaterial(HardLaserTrailEndInner)
			else
				HardLaserTrailInner:SetVector("$color", Vector(inner_color.r / 255, inner_color.g / 255, inner_color.b / 255))
				render.SetMaterial(HardLaserTrailInner)
			end
			render.DrawQuad(posB, prevB, prevT, posT)

			prevB = prevpos.pos
			prevT = prevpos.pos + prevpos.dir * prevpos.len
		end
	end

	function SWEP:SaberClean(eid, bladeNum)
		if not bladeNum then gOldBladePositions[eid] = nil return end
		if gOldBladePositions[eid] then
			gOldBladePositions[eid][bladeNum] = nil
		end
	end

	function SWEP:ProcessBlade(eid, pos, dir, len, bladeNum, quillon)
		if not gOldBladePositions[eid] then gOldBladePositions[eid] = {} end
		if not gOldBladePositions[eid][bladeNum] then gOldBladePositions[eid][bladeNum] = {} end

		if quillon then len = len * 0.93 end
		local hax = gOldBladePositions[eid][bladeNum]
		for i = 0, gTrailLength - 1 do
			hax[gTrailLength - i] = hax[gTrailLength - i - 1]
			if gTrailLength - i == 1 then
				hax[1] = { dir = dir, len = len, pos = pos }
			end
		end
	end

	function SWEP:CalculateQuillonMaxLength(maxLength)
		return maxLength / 6
	end

	function SWEP:CalculateQuillonWidth(width)
		return width * 0.8
	end

	function SWEP:CalculateQuillonLength(length, maxLength)
		local qlen = self:CalculateQuillonMaxLength(length)
		local maxLen = self:CalculateQuillonMaxLength(maxLength)
		return math.Clamp(maxLen - (maxLength - length), 0, qlen)
	end

	function SWEP:DrawWorldModelTranslucent()
		local worldModel = self.WorldModel
		if not self:GetModel() or self:GetModel() ~= worldModel then
			self:SetModel(worldModel)
		end
		self.WorldModel = worldModel

		self:DrawModel()
		if not IsValid(self:GetOwner()) or not self:IsSaberEnabled() then
			self:ClearBladeTrail()
			return
		end

		local clr = self:GetBladeColor()

		local bladesFound = false
		local blades = 0
		for _, t in ipairs(self:GetAttachments() or {}) do
			if not string.match(t.name, "blade(%d+)") and not string.match(t.name, "quillon(%d+)") then continue end

			local bladeNum = string.match(t.name, "blade(%d+)")
			local quillonNum = string.match(t.name, "quillon(%d+)")

			if bladeNum and self:LookupAttachment("blade" .. bladeNum) > 0 then
				blades = blades + 1
				local pos, dir = self:GetSaberPosAng(bladeNum)
				self:RenderBlade(pos, dir, self:GetBladeLength(), self:GetMaxLength(), self:GetBladeWidth(), clr, self:GetDarkInner(), self:EntIndex(), IsPlayerUnderWater(self:GetOwner()), false, blades)
				bladesFound = true
			end

			if quillonNum and self:LookupAttachment("quillon" .. quillonNum) > 0 then
				blades = blades + 1
				local pos, dir = self:GetSaberPosAng(quillonNum, true)
				self:RenderBlade(pos, dir, self:GetBladeLength(), self:GetMaxLength(), self:GetBladeWidth(), clr, self:GetDarkInner(), self:EntIndex(), IsPlayerUnderWater(self:GetOwner()), true, blades)
			end
		end

		if not bladesFound then
			local pos, dir = self:GetSaberPosAng()
			self:RenderBlade(pos, dir, self:GetBladeLength(), self:GetMaxLength(), self:GetBladeWidth(), clr, self:GetDarkInner(), self:EntIndex(), IsPlayerUnderWater(self:GetOwner()), false, 0)
		end
	end

	hook.Add("ShouldDrawLocalPlayer", "Lightsaber.ForceThirdPerson", function()
		local lp = LocalPlayer()
		local wep = IsValid(lp) and lp.GetActiveWeapon and lp:GetActiveWeapon() or nil
		if not IsValid(lp) or not lp:Alive() or lp:InVehicle() or lp:GetViewEntity() ~= lp then return end
		if not IsValid(wep) or wep:GetClass() ~= "sw_lightsaber" then return end

		return true
	end)

	hook.Add("CalcView", "Lightsaber.ForceThirdPersonView", function(ply, pos, ang, fov)
		if not IsValid(ply) or not ply:Alive() or ply:InVehicle() or ply:GetViewEntity() ~= ply then return end
		local wep = ply:GetActiveWeapon()
		if not IsValid(wep) or wep:GetClass() ~= "sw_lightsaber" then return end

		local trace = util.TraceHull({
			start = pos,
			endpos = pos - ang:Forward() * 100,
			filter = { ply, wep },
			mins = Vector(0, 0, 0),
			maxs = Vector(0, 0, 0),
		})

		if trace.Hit then
			pos = trace.HitPos
		else
			pos = pos - ang:Forward() * 86 + ang:Up() * 7
		end

		return { origin = pos, angles = ang, fov = fov }
	end)

	hook.Add("PlayerBindPress", "Lightsaber.CycleAbility", function(ply, bind, pressed)
		if ply ~= LocalPlayer() or not pressed then return end
		if bind ~= "impulse 100" then return end

		local wep = ply:GetActiveWeapon()
		if not IsValid(wep) or wep:GetClass() ~= "sw_lightsaber" then return end

		net.Start("Lightsaber.CycleAbility")
		net.SendToServer()
		return true
	end)

	hook.Add("Think", "Lightsaber.UpdateBladeTrail", function()
		local wep = LocalPlayer():GetActiveWeapon()
		if not IsValid(wep) or wep:GetClass() ~= "sw_lightsaber" then return end
		if not wep:IsSaberEnabled() then
				wep:ClearBladeTrail()
			return
		end

		local pos, dir = wep:GetSaberPosAng()
		wep:ProcessBlade(wep:EntIndex(), pos, dir, wep:GetBladeLength(), 1)
	end)

	function SWEP:ForceJumpAnim()
		local owner = self:GetOwner()
		if not IsValid(owner) then return end

		owner.m_bJumping = true
		owner.m_bFirstJumpFrame = true
		owner.m_flJumpStartTime = CurTime()
		owner:AnimRestartMainSequence()
	end
end
