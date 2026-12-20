-- oink.industries
-- lua source: gamemodes/darkrp/entities/weapons/adrenaline.lua
AddCSLuaFile()

SWEP.Author                     = "Roast"
SWEP.Contact                    = ""
SWEP.DrawAmmo				    = false
SWEP.Spawnable                  = true
SWEP.ViewModel = "models/weapons/darky_m/c_syringe_v2.mdl"
SWEP.WorldModel = "models/weapons/darky_m/w_syringe_v2.mdl"
SWEP.ViewModelFOV = 60
SWEP.ViewModelFlip			= false
SWEP.PrintName 		            = "Adrenaline Shot"
SWEP.Instructions = "Left click inject player\nRight click to inject self"

SWEP.Slot				= 4
SWEP.SlotPos			= 1
SWEP.DrawAmmo			= false
SWEP.DrawCrosshair		= false
SWEP.UseHands = true


SWEP.HoldType = "slam"
SWEP.AdminSpawnable             = false

SWEP.Primary.ClipSize           = -1
SWEP.Primary.DefaultClip        = -1
SWEP.Primary.Automatic          = false
SWEP.Primary.Ammo               = "none"
SWEP.Category                   = "Roast's SWEPs"
SWEP.Secondary.ClipSize         = -1
SWEP.Secondary.DefaultClip      = -1
SWEP.Secondary.Automatic        = true
SWEP.Secondary.Ammo             = "none"
SWEP.HealthBonus = 30
SWEP.Cooldown = 180

function SWEP:Initialize()
	self:SetNextPrimaryFire(CurTime() + 1) 
    self:SetHoldType(self.HoldType)
end

function SWEP:Deploy()
    self:SendWeaponAnim(ACT_VM_DRAW)
    return true
end

local col = Color( 50, 50, 70, 100)

local function CreateRemoveHealthTimer(ply, sid, health_bonus)
	timer.Create("Adrenaline."..sid, 0.3, health_bonus, function()
		if !IsValid(ply) || !ply:Alive() then
			timer.Remove("Adrenaline."..sid)
			return
		end
		if SERVER then
			ply:SetHealth(ply:Health() - 1)
			ply:SetRunSpeed(ply:GetRunSpeed() - 1)
			if ply:Health() < 1 && ply:Alive() then
				ply:Kill()
			end
		end
	end)
end

local function CreateHealPlayerTimer(ply, health_bonus)
	local health_to_acheive = math.Clamp(ply:Health() + health_bonus, 0, 150)
	local sid = ply:IsBot() && "poo" || ply:SteamID64()
	if SERVER then
		ply:SetRunSpeed(ply:GetRunSpeed() + health_bonus)
	end
	timer.Create("Adrenaline."..sid, 0.05, health_to_acheive, function()
		if !IsValid(ply) || !ply:Alive() then
			timer.Remove("Adrenaline."..sid)
			return
		end
		if ply:Health() >= health_to_acheive then
			timer.Remove("Adrenaline."..sid)
			CreateRemoveHealthTimer(ply, sid, health_bonus)
			return
		end
		if timer.RepsLeft("Adrenaline."..sid) < 1 then
			CreateRemoveHealthTimer(ply, sid, health_bonus)
		end

		if SERVER then
			ply:SetHealth(ply:Health() + 1)
		end
	end)
end

function SWEP:PrimaryAttack()
    self:GetOwner():LagCompensation(true)
	local tr = util.TraceLine( {
		start = self.Owner:EyePos(),
		endpos = self.Owner:EyePos() + self.Owner:EyeAngles():Forward() * 100,
		filter = function( ent ) return ent != self.Owner end
	} )
    self:GetOwner():LagCompensation(false)
	self:SetNextPrimaryFire(CurTime() + 1)
	if IsValid(tr.Entity) && tr.Entity:IsPlayer() then
		local sid = tr.Entity:IsBot() && "poo" || tr.Entity:SteamID64()
		if timer.Exists("Adrenaline."..sid) then
			return
		end
		self.BlockDrop = true
		timer.Simple(0.3, function()
			if SERVER then
				self.Owner:EmitSound("darky_rust.syringe-inject-friend")
			end
			CreateHealPlayerTimer(tr.Entity, self.HealthBonus)
			if SERVER && !self.Owner:isCP() then
				timer.Simple(1, function()
					if IsValid(self) then
						self.Owner:StripWeapon("adrenaline")
					end
				end)
			end
		end)
		self:SendWeaponAnim(ACT_VM_SECONDARYATTACK)
		self.Owner:DoAnimationEvent(ACT_GMOD_GESTURE_MELEE_SHOVE_1HAND)
		self:SetNextPrimaryFire(CurTime() + self.Cooldown)
		self:SetNextSecondaryFire(CurTime() + self.Cooldown)
	end
end

function SWEP:SecondaryAttack()
	if timer.Exists("Adrenaline."..self.Owner:SteamID64()) then
		return
	end
	self.BlockDrop = true
	timer.Simple(0.3, function()
		if IsValid(self.Owner) then
			if SERVER then
				self.Owner:EmitSound("darky_rust.syringe-inject-self")
			end
			CreateHealPlayerTimer(self.Owner, self.HealthBonus)
			if SERVER && !self.Owner:isCP() then
				timer.Simple(1, function()
					if IsValid(self) then
						self.Owner:StripWeapon("adrenaline")
					end
				end)
			end
		end
	end)
	self:SendWeaponAnim(ACT_VM_THROW)
	self.Owner:DoAnimationEvent(ACT_HL2MP_GESTURE_RELOAD_PISTOL)
	self:SetNextSecondaryFire(CurTime() + self.Cooldown)
	self:SetNextPrimaryFire(CurTime() + self.Cooldown)
end

local mp3s = file.Find("sound/weapons/rust_mp3/*.mp3", "GAME")
for i=1, #mp3s do
	local snd = string.sub(mp3s[i], 1, -5)
	sound.Add({
		name = "darky_rust." .. snd,
		channel = CHAN_STATIC,
		volume = 1.0,
		soundlevel = 180,
		sound = "weapons/rust_mp3/" .. snd .. ".mp3"
	})
end

Crafting.RegisterRecipe("adrenaline_tree", {
    ["silver_ore"] = 5,
    ["plastic"] = 5,
    ["platinum_ore"] = 1,
    ["marlin_fish"] = 1,
    ["carbon"] = 2,
}, "Adrenaline V12", "Boosts speed and health for a moment.", "adrenaline_tree", "adrenaline_tree", SWEP.WorldModel, "Tools")

