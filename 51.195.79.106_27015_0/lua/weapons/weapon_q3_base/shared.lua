-- oink.industries
-- lua source: lua/weapons/weapon_q3_base/shared.lua

game.AddAmmoType({name = "q3_chaingun"})

if SERVER then

	AddCSLuaFile("shared.lua")
	SWEP.Weight				= 5
	SWEP.AutoSwitchTo		= false
	SWEP.AutoSwitchFrom		= false
	CreateConVar("q3_damage_bfg", 100, {FCVAR_ARCHIVE, FCVAR_NOTIFY})
	CreateConVar("q3_damage_cg", 8, {FCVAR_ARCHIVE, FCVAR_NOTIFY})
	CreateConVar("q3_damage_g", 50, {FCVAR_ARCHIVE, FCVAR_NOTIFY})
	CreateConVar("q3_damage_gl", 100, {FCVAR_ARCHIVE, FCVAR_NOTIFY})
	CreateConVar("q3_damage_lg", 7, {FCVAR_ARCHIVE, FCVAR_NOTIFY})
	CreateConVar("q3_damage_mg", 5, {FCVAR_ARCHIVE, FCVAR_NOTIFY})
	CreateConVar("q3_damage_pg", 20, {FCVAR_ARCHIVE, FCVAR_NOTIFY})
	CreateConVar("q3_damage_rg", 80, {FCVAR_ARCHIVE, FCVAR_NOTIFY})
	CreateConVar("q3_damage_rl", 100, {FCVAR_ARCHIVE, FCVAR_NOTIFY})
	CreateConVar("q3_damage_sg", 5, {FCVAR_ARCHIVE, FCVAR_NOTIFY})
	
	util.AddNetworkString("Q3ResetBones")

else

	SWEP.DrawAmmo			= true
	SWEP.DrawCrosshair		= false
	SWEP.ViewModelFOV		= 90
	SWEP.ViewModelFlip		= false
	SWEP.BobScale			= 0
	SWEP.SwayScale			= .5

	CreateClientConVar("q3_crosshair", 1)
	CreateClientConVar("q3_crosshairhealth", 1)
	CreateClientConVar("q3_dynlight", 1)
	CreateClientConVar("q3_cl_muzzleflash", 1)
	CreateClientConVar("q3_cl_railDieTime", 800)
	CreateClientConVar("q3_switchwhenempty", 1, true, true)
	
	language.Add("q3_chaingun_ammo", "Chaingun Belt")
	
end

local cvar_unlimitedammo = CreateConVar("q3_unlimitedammo", 0, {FCVAR_NOTIFY, FCVAR_REPLICATED}, "Unlimited ammo for Quake 3 weapons", 0, 1)

game.AddDecal("q3plasmahit", "decals/dark")

SWEP.Author					= "Upset"
SWEP.Contact				= ""
SWEP.Purpose				= ""
SWEP.Instructions			= ""
SWEP.Category				= "Quake 3"
SWEP.Spawnable				= false

SWEP.Primary.Damage			= 10
SWEP.Primary.NumShots		= 1
SWEP.Primary.Cone			= 0
SWEP.Primary.Delay			= 1
SWEP.Primary.ClipSize		= -1
SWEP.Primary.DefaultClip	= -1
SWEP.Primary.Automatic		= true
SWEP.Primary.Ammo			= "none"

SWEP.Secondary.ClipSize		= -1
SWEP.Secondary.DefaultClip	= -1
SWEP.Secondary.Automatic	= false
SWEP.Secondary.Ammo			= "none"

SWEP.DrySound				= Sound("weapons/noammo.wav")
SWEP.HolsterSound			= Sound("weapons/change.wav")
SWEP.MuzzleLight			= "q3muzzlelight"
SWEP.MuzzleForward			= 30
SWEP.MuzzleRight			= 8
SWEP.MuzzleUp				= -14

SWEP.DeploySpeed			= 1.25
SWEP.EquipAmmoAmount		= 10
SWEP.EnableHS				= false

function SWEP:IsSandbox()
	return GAMEMODE.IsSandboxDerived
end

function SWEP:SetupDataTables()
	self:NetworkVar("Bool", 0, "Holstered")
	self:NetworkVar("Bool", 1, "Attack")
	self:NetworkVar("Float", 0, "AttackDelay")
	self:NetworkVar("Float", 1, "HolsterDelay")
	self:SpecialDT()
end

function SWEP:SpecialDT()
end

function SWEP:Initialize()
	self:SetHoldType(self.HoldType)
	self:SetDeploySpeed(self.DeploySpeed)	
	if IsValid(self.Owner) and self.Owner:IsNPC() then
		self.Primary.DefaultClip = 999
	end
end

function SWEP:OnRestore()
	self.cantholster = nil
end

function SWEP:Equip()
	self:EquipAmmo(self.Owner)
end

function SWEP:EquipAmmo(owner)
	if SERVER then
		if owner:IsPlayer() then
			owner:GiveAmmo(self.EquipAmmoAmount, self.Primary.Ammo, true)
		end
	end
end

function SWEP:Deploy()
	if self.EnableHS then
		self:PlayHumSound()
	end
	self:SendWeaponAnim(ACT_VM_DRAW)
	self:SetHolstered(nil)
	return true
end

function SWEP:OwnerHasPowerup(int)
	return self.Owner.Q3Powerups and self.Owner.Q3Powerups[int] and self.Owner.Q3Powerups[int] > CurTime()
end

function SWEP:QuadSound()
	if self:OwnerHasPowerup(1) then
		self:EmitSound("items/damage3.wav", 100, 100, 1, CHAN_AUTO)
	end
end

function SWEP:GetNextAttackDelay(delay)
	delay = delay or self.Primary.Delay
	if self:OwnerHasPowerup(3) then
		delay = delay * .7
	end
	return delay
end

function SWEP:WeaponSound(snd, chan)
	snd = snd or self.Primary.Sound
	chan = chan or CHAN_WEAPON
	self:EmitSound(snd, 100, 100, 1, chan)
	self:QuadSound()
end

function SWEP:PlayHumSound()
	local owner = self:GetOwner()
	if (owner && owner:IsValid() && owner:IsPlayer() && owner:Alive()) then
		if SERVER then
			self.HumSound = CreateSound(self.Owner, self.HumSnd)
			self.HumSound:PlayEx(.5, 100)
		end
	end
end

function SWEP:StopHumSound()
	if SERVER then
		if self.HumSound then self.HumSound:Stop() end
	end
end

function SWEP:OnRemove()
	if self.EnableHS then
		self:StopHumSound()
	end
end

function SWEP:DisableHolster()
	self.cantholster = self:GetNextPrimaryFire() - .1
end

function SWEP:Holster(wep)
	if self == wep then
		return
	end
	
	if GAMEMODE.CustomWeaponSelection then
		local holsterDelay = self:GetHolsterDelay()
		if holsterDelay > 0 and holsterDelay <= CurTime() then
			self:SetHolsterDelay(0)
			self:SetHolstered(nil)
			self:OnRemove()
			return true
		end
		
		if self.cantholster and self.cantholster > CurTime() then
			return false
		end
		
		if IsValid(wep) and !self:GetHolstered() then
			self:SendWeaponAnim(ACT_VM_HOLSTER)
			self:PlaySwitchSound()
			self:SetHolstered(true)
			self:SetHolsterDelay(CurTime() + .2)
		end
		
		return false
	else
		if self.cantholster and self.cantholster > CurTime() then
			return false
		end
		self:PlaySwitchSound()
		self:OnRemove()
		return true
	end
end

function SWEP:PlaySwitchSound()
	if IsValid(self.Owner) and self.Owner:IsPlayer() and self.Owner:Alive() then
		self:EmitSound(self.HolsterSound, nil, nil, nil, CHAN_AUTO)
	end
end

function SWEP:SecondaryAttack()	
end

function SWEP:Reload()
end

function SWEP:SpecialThink()
end

function SWEP:Think()
	if game.SinglePlayer() and CLIENT then return end
	
	self:SpecialThink()
	
	if self.ZoomThink then self:ZoomThink() end
end

function SWEP:IsUnlimitedAmmo()
	return cvar_unlimitedammo:GetBool()
end

function SWEP:WepHasAmmo()
	if self.Owner:GetAmmoCount(self.Primary.Ammo) <= 0 and !self:IsUnlimitedAmmo() then
		return false
	end
	return true
end

function SWEP:CanPrimaryAttack()
	if self:GetHolstered() then return false end

	if !self.Owner:IsNPC() then
		if !self:WepHasAmmo() then	 
			self:SetNextPrimaryFire(CurTime() + .6)
			self:EmitSound(self.DrySound, nil, nil, nil, CHAN_ITEM)
			if self.Owner:GetInfoNum("q3_switchwhenempty", 1) > 0 then
				timer.Simple(.5, function()
					if IsValid(self) and IsValid(self.Owner) and self.Owner:Alive() and IsValid(self.Owner:GetActiveWeapon()) and self.Owner:GetActiveWeapon() == self and !self:WepHasAmmo() then
						self:AutoSwitchWeapon()
					end
				end)
			end
			return false
		end
	end
	return true
end

//thanks to Slade for this

local wep = {}
wep[11] = {"weapon_q3_gauntlet",nil}
wep[10] = {"weapon_q3_machinegun","smg1"}
wep[9] = {"weapon_q3_chaingun","q3_chaingun"}
wep[8] = {"weapon_q3_nailgun","q3_nails"}
wep[7] = {"weapon_q3_shotgun","Buckshot"}
wep[6] = {"weapon_q3_grenadelauncher","Grenade"}
wep[5] = {"weapon_q3_rocketlauncher","RPG_Round"}
wep[4] = {"weapon_q3_lightninggun","GaussEnergy"}
wep[3] = {"weapon_q3_railgun","StriderMinigun"}
wep[2] = {"weapon_q3_plasmagun","AR2"}
wep[1] = {"weapon_q3_bfg10k","CombineCannon"}
 
function SWEP:AutoSwitchWeapon()
	if !IsValid(self.Owner) or !self.Owner:Alive() then return end
	
	local newWepClass
	for index, weapon in pairs(wep) do
		local wepClass = weapon[1]
		local wepAmmo = weapon[2]
		if self.Owner:HasWeapon(wepClass)
		&& ( wepAmmo == nil || (wepAmmo ~= nil && self.Owner:GetAmmoCount(wepAmmo) > 0) )
		then
			newWepClass = wepClass
			break
		end
	end
	
	if newWepClass then
		if CLIENT then
			local newWep = self.Owner:GetWeapon(newWepClass)
			if IsValid(newWep) then
				if GAMEMODE.CustomWeaponSelection and GAMEMODE.SwitchWeapon then
					hook.Run("SwitchWeapon", newWep)
				else
					input.SelectWeapon(newWep)
				end
				return
			end
		else
			self.Owner:SelectWeapon(newWepClass)
		end
	end
end

function SWEP:TakeAmmo(num)
	num = num or 1
	if !self:IsUnlimitedAmmo() then
		if !self.Owner:IsNPC() then self:TakePrimaryAmmo(num) end
	end
end

local Ricochet = function(attacker, tr, dmginfo)
	if SERVER then
		if tr.HitWorld and !tr.HitSky then
			sound.Play("weapons/machinegun/ric"..math.random(1,3)..".wav", tr.HitPos, 75, 100)
		end
	end
end

function SWEP:ShootBullet(dmg, numbul, cone, ric)
	numbul 	= numbul 	or 1
	cone 	= cone 		or 0.01

	local bullet = {}
	bullet.Num 		= numbul
	bullet.Src 		= self.Owner:GetShootPos()
	bullet.Dir 		= self.Owner:GetAimVector()
	bullet.Spread 	= Vector(cone, cone, 0)
	bullet.Tracer	= 4
	bullet.Force	= 4
	bullet.Damage	= dmg
	if ric == 1 then
		bullet.Callback	= Ricochet
	end
	
	self.Owner:FireBullets(bullet)
	self.Owner:SetAnimation(PLAYER_ATTACK1)
end

function SWEP:MuzzleQuake()
	if IsFirstTimePredicted() then
		local fx = EffectData()
		fx:SetEntity(self)
		fx:SetOrigin(self.Owner:GetShootPos() + self.Owner:GetForward() * self.MuzzleForward + self.Owner:GetRight() * self.MuzzleRight + self.Owner:GetUp() * self.MuzzleUp)
		fx:SetNormal(self.Owner:GetAimVector())
		fx:SetAttachment(1)
		util.Effect(self.MuzzleName, fx)
		util.Effect(self.MuzzleLight, fx)
	end
end

if SERVER then
	function SWEP:NPCGetDistanceToEnemy(ShootPos)
		local enemy = self.Owner:GetEnemy()
		if IsValid(enemy) then
			return (enemy:GetPos() - ShootPos):LengthSqr()
		end
		return 0
	end
	function SWEP:NPCShoot_Primary(ShootPos, ShootDir)
		if !IsValid(self.Owner) or self:GetNextPrimaryFire() > CurTime() then return end
		if self.NPCMinDist and self:NPCGetDistanceToEnemy(ShootPos) < self.NPCMinDist then
			self.Owner:SetSchedule(SCHED_MOVE_AWAY)
		else
			self:PrimaryAttack()
		end
	end
end

if engine.ActiveGamemode() == "sandbox" then
	function SWEP:ZoomThink()
		if self.Owner:KeyPressed(IN_ATTACK2) then
			self.Owner:SetFOV(25, 0.15)
		elseif self.Owner:KeyReleased(IN_ATTACK2) then
			self.Owner:SetFOV(0, 0.15)
		end
	end
	function SWEP:AdjustMouseSensitivity()
		if self.Owner:KeyDown(IN_ATTACK2) then
			return .5
		end
	end
end

if SERVER then return end

function SWEP:DrawWeaponSelection(x, y, wide, tall, alpha)
	surface.SetDrawColor(255, 255, 255, 230)
	surface.SetTexture(self.WepSelectIcon)

	y = y + 30
	x = x + 75
	wide = wide - 150

	surface.DrawTexturedRect(x, y, wide, wide)
end

local t = 1

function SWEP:CalcViewModelView(vm, oldpos, oldang, pos, ang)
	if !IsValid(vm) or !IsValid(self.Owner) then return end
	
	local vel = self.Owner:GetVelocity()
	local xyspeed = vel:Length2D()
	local bob
	
	local cl_bobmodel_side = 1.1
	local cl_bobmodel_up = .22
	local cl_bobmodel_speed = 8.75

	local s = CurTime() * cl_bobmodel_speed
	if game.SinglePlayer() or IsFirstTimePredicted() then
		local FT = FrameTime()
		local lerpSpeed = 6
		if self.Owner:IsOnGround() then
			t = Lerp(FT*lerpSpeed, t, 1)
		else
			t = math.max(Lerp(FT*lerpSpeed, t, 0.01), 0)
		end
	end

	local bspeed = math.Clamp(xyspeed, 0, 700) * 0.01
	bob = bspeed * cl_bobmodel_side * math.sin (s) * t
	ang.y = ang.y + bob
	ang.r = ang.r + bob / 3
	bob = bspeed * cl_bobmodel_up * math.cos (s * 2) * t
	ang.p = ang.p - bob
	
	local scale = xyspeed + 40
	local fracsin = math.sin(CurTime())
	local idle = scale * fracsin * .01
	ang = ang + Angle(idle, idle, idle)
	
	return pos, ang
end

net.Receive("Q3ResetBones", function()
	local wep = net.ReadEntity()
	if IsValid(wep) then
		wep:ResetBones()
	end
end)

local powerupMat = {
	[1] = Material("models/effects/quake3/player_quad"),
	[2] = Material("models/effects/quake3/player_enviro")
}
-- doesn't work well - duplicates same effect at player from PostPlayerDraw
function SWEP:DrawWorldModelEffects()
	local t = self.Owner.Q3Powerups
    if !t then return end
	local scale = Vector(1.1,1.1,1.1)
	local boneCount = self:GetBoneCount()
	for pid, ptime in pairs(t) do
		if ptime > CurTime() and powerupMat[pid] then
			for i = 0, boneCount - 1 do
				local m = self:GetBoneMatrix(i)
				if m then
					m:Scale(scale)
					self:SetBoneMatrix(i, m)
				end
			end
			render.ModelMaterialOverride(powerupMat[pid])
			self:DrawModel()
			render.ModelMaterialOverride(nil)
			self:SetupBones()
		end
	end
end

local ch1 = surface.GetTextureID("q3hud/ch1")
local ch2 = surface.GetTextureID("q3hud/ch2")
local ch3 = surface.GetTextureID("q3hud/ch3")
local ch4 = surface.GetTextureID("q3hud/ch4")
local ch5 = surface.GetTextureID("q3hud/ch5")
local ch6 = surface.GetTextureID("q3hud/ch6")
local ch7 = surface.GetTextureID("q3hud/ch7")
local ch8 = surface.GetTextureID("q3hud/ch8")
local ch9 = surface.GetTextureID("q3hud/ch9")
local ch10 = surface.GetTextureID("q3hud/ch10")

local ch = {
	[1] = ch1,
	[2] = ch2,
	[3] = ch3,
	[4] = ch4,
	[5] = ch5,
	[6] = ch6,
	[7] = ch7,
	[8] = ch8,
	[9] = ch9,
	[10] = ch10
}

function SWEP:DrawHUD()
	local x, y = ScrW() / 2, ScrH() / 2

	if IsValid(self.Owner) and self.Owner:ShouldDrawLocalPlayer() then
		local tr = util.GetPlayerTrace(self.Owner)
		local trace = util.TraceLine(tr)
		
		local coords = trace.HitPos:ToScreen()
		x, y = coords.x, coords.y
	end
	
	local getcvar = cvars.Number("q3_crosshair")
	
	local crosshair = ch[getcvar]
	
	if crosshair then
		surface.SetTexture(crosshair)
		local col = Color(255, 255, 255, 255)
		if cvars.Bool("q3_crosshairhealth") and IsValid(self.Owner) and self.Owner:Alive() then
			col = Color(255, math.min(self.Owner:Health()*4, 255), math.min(self.Owner:Health()*2.55, 255), 255)
		end
		local size = math.floor(ScrH() / 18)
		local g = size / 2
		surface.SetDrawColor(col)
		surface.DrawTexturedRect(x - g, y - g, size, size)
	elseif getcvar == 11 then		
		surface.SetDrawColor(255, 255, 200, 255)		
		local gap = 10
		local length = gap + 5
		surface.DrawLine(x - length, y, x - gap, y)
		surface.DrawLine(x + length, y, x + gap, y)
		surface.DrawLine(x, y - length, x, y - gap)
		surface.DrawLine(x, y + length, x, y + gap)
	end	
end
