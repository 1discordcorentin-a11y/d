-- oink.industries
-- lua source: gamemodes/darkrp/entities/weapons/molotov.lua
AddCSLuaFile()

game.AddParticles("particles/nmrih_gas.pcf")
PrecacheParticleSystem("nmrih_lighter_fire")
PrecacheParticleSystem("nmrih_molotov_rag_fire")

sound.Add({
	name = "Weapon_Zippo.Open",
	channel = CHAN_AUTO,
	volume = 1,
	level = 80,
	sound = {
		")weapons/tools/zippo/zippo_open_01.wav",
		")weapons/tools/zippo/zippo_open_02.wav"
	}
})

sound.Add({
	name = "Weapon_Strike_Success",
	channel = CHAN_AUTO,
	volume = 1,
	level = 80,
	sound = ")weapons/tools/zippo/zippo_strike_success_01.wav"
})

sound.Add({
	name = "Weapon_Molotov.Ignite_Rag",
	channel = CHAN_WEAPON,
	volume = 1,
	level = 80,
	sound = ")weapons/firearms/exp_molotov/molotov_rag_ignite_01.wav"
})

sound.Add({
	name = "Weapon_Zippo.Close",
	channel = CHAN_AUTO,
	volume = 1,
	level = 80,
	sound = {
		")weapons/tools/zippo/zippo_close_01.wav",
		")weapons/tools/zippo/zippo_close_02.wav"
	}
})

SWEP.Base = "nx_throwable_base"
SWEP.PrintName = CLIENT and DarkRP.getPhrase("molotov") or "Molotov Cocktail"
SWEP.Category = "Blue (Weapons)"
SWEP.Spawnable = true
SWEP.ViewModel = Model("models/weapons/tfa_nmrih/v_exp_molotov.mdl")
SWEP.WorldModel = Model("models/weapons/tfa_nmrih/w_exp_molotov_fixed.mdl")
SWEP.Primary.Ammo = "molotov"
SWEP.HoldType = "normal"
SWEP.PullHoldType = "slam"
SWEP.ThrowHoldType = "grenade"
SWEP.PullActivity = ACT_VM_PULLPIN
SWEP.FinishLastThrowAnim = true
SWEP.ThrowEntity = "throw_molotov"
SWEP.ThrowDelay = 1.5

--[[
function SWEP:Holster()
	if CLIENT then self:RemoveViewModelBottle() end

	return baseclass.Get("nx_throwable_base").Holster(self)
end

function SWEP:OnDrop()
	if CLIENT then self:RemoveViewModelBottle() end

	baseclass.Get("nx_throwable_base").OnDrop(self)
end

function SWEP:OwnerChanged()
	if CLIENT then self:RemoveViewModelBottle() end
end

if not CLIENT then return end

function SWEP:RemoveViewModelBottle()
	if IsValid(self.viewModelBottle) then self.viewModelBottle:Remove() end

	self.viewModelBottle = nil
end

function SWEP:OnRemove()
	self:RemoveViewModelBottle()
end

function SWEP:PreDrawViewModel(vm, wep, pl)
	local hands = pl:GetHands()
	if IsValid(hands) then hands:DrawModel() end
	if self:GetThrown() then return true end

	if not IsValid(self.viewModelBottle) then
		self.viewModelBottle = ClientsideModel(self.WorldModel)

		if not IsValid(self.viewModelBottle) then return true end

		self.viewModelBottle:SetNoDraw(true)
	end

	vm:SetupBones()
	local bone = vm:LookupBone("ValveBiped.Grenade_body")
	if not bone then return true end

	local boneMatrix = vm:GetBoneMatrix(bone)
	if not boneMatrix then return true end

	local pos, ang = boneMatrix:GetTranslation(), boneMatrix:GetAngles()

	ang:RotateAroundAxis(ang:Forward(), 180)
	self.viewModelBottle:SetPos(pos)
	self.viewModelBottle:SetAngles(ang)
	self.viewModelBottle:DrawModel()
	return true
end

function SWEP:DrawWorldModel()
	if self.GetThrown and self:GetThrown() then return end

	local pl = self:GetOwner()

	if not IsValid(pl) then
		self:SetModelScale(1, 0)
		self:DrawModel()
		return
	end

	local bone = pl:LookupBone("ValveBiped.Bip01_R_Hand")
	if not bone then return end

	pl:SetupBones()
	local boneMatrix = pl:GetBoneMatrix(bone)
	if not boneMatrix then return end

	local pos, ang = boneMatrix:GetTranslation(), boneMatrix:GetAngles()

	ang:RotateAroundAxis(ang:Forward(), 180)
	self:SetRenderOrigin(pos + ang:Right() * -2 + ang:Forward() * 3.4)
	self:SetRenderAngles(ang)
	self:SetModelScale(.7, 0)
	self:DrawModel()
	self:SetRenderOrigin(nil)
	self:SetRenderAngles(nil)
end
]]

