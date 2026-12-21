-- oink.industries
-- lua source: lua/weapons/weapon_q3_railgun/shared.lua
if SERVER then

	AddCSLuaFile("shared.lua")
	
else

	SWEP.PrintName			= "Railgun"			
	SWEP.Author				= "Upset"
	SWEP.Slot				= 3
	SWEP.SlotPos			= 1
	SWEP.Q3Slot				= 7
	SWEP.Q3Icon				= "vgui/q3icons/iconw_railgun"
	SWEP.WepSelectIcon		= surface.GetTextureID(SWEP.Q3Icon)
	killicon.Add("weapon_q3_railgun", SWEP.Q3Icon, Color(255, 255, 255, 255))
	
end

function SWEP:SpecialDT()
	self:NetworkVar("Int", 0, "RailColor")
end

function SWEP:OwnerChanged()
	if CLIENT then return end
	local col = 1
	if self.Owner:IsPlayer() then
		col = self.Owner:GetInfoNum("q3_railcolor", 1)
	end
	self:SetRailColor(col)
end
	
local colors = {
	[1] = {255, 0, 0},
	[2] = {255, 255, 0},
	[3] = {0, 255, 0},
	[4] = {0, 255, 255},
	[5] = {0, 0, 255},
	[6] = {255, 0, 255},
}

local function RailRGB(num)	
	local col = colors[num]
	local r, g, b = 255, 255, 255
	if col then
		r, g, b = col[1], col[2], col[3]
	end
	
	return r, g, b
end

if CLIENT then
	local cvar_railcolor = CreateClientConVar("q3_railcolor", 1, true, true)
	local function MatProxy(ent)
		if !IsValid(ent) then return end
		local owner = ent:GetOwner()
		if !IsValid(owner) then
			return Vector(0, 150, 0)
		end
		
		if !ent:IsWeapon() then
			ent = owner:GetActiveWeapon()
			if !IsValid(ent) then return end
		end
		
		local colorInt = 1
		if owner == LocalPlayer() then
			colorInt = cvar_railcolor:GetInt()
		elseif ent.GetRailColor then
			colorInt = ent:GetRailColor()
		end
		
		local r, g, b = RailRGB(colorInt)
		local col = Vector(r, g, b)
		if !isvector(col) then return end
		
		local maxval = .25
		if owner == LocalPlayer() and !ent:HasAmmo() then
			maxval = 0.005
		end
		local ch = math.Clamp((CurTime() - ent:GetNextPrimaryFire() + 1.45) * .15, 0, maxval)
		
		return col * ch
	end

	matproxy.Add(
	{
		name =	"Q3RailColor",
		
		init =	function(self, mat, values)
			self.ResultTo = values.resultvar
		end,
		
		bind =	function(self, mat, ent)
			local col = MatProxy(ent)
			if !col then return end
			mat:SetVector(self.ResultTo, col)
		end
	})

	matproxy.Add(
	{
		name =	"Q3RailColor_Add",
		
		init =	function(self, mat, values)
			self.ResultTo = values.resultvar
		end,
		
		bind =	function(self, mat, ent)
			local col = MatProxy(ent)
			if !col then return end
			mat:SetVector(self.ResultTo, col * .035)
		end
	})
end

function SWEP:DoDamage(tr)
	if SERVER then
		if tr.HitNonWorld and IsValid(tr.Entity) then
			local dmginfo = DamageInfo()
			dmginfo:SetDamage(cvars.Number("q3_damage_rg", self.Primary.Damage))
			dmginfo:SetDamageType(DMG_ENERGYBEAM)
			dmginfo:SetAttacker(self.Owner)
			dmginfo:SetInflictor(self)
			dmginfo:SetDamageForce(self.Owner:GetUp() * 3500 + self.Owner:GetForward() * 20000)
			tr.Entity:TakeDamageInfo(dmginfo)
		end
	end
end

function SWEP:GetRailColorNumber()
	if CLIENT and self.Owner == LocalPlayer() then
		return GetConVar("q3_railcolor"):GetInt()
	else
		return self:GetRailColor()
	end
end

function SWEP:UpdateRailColor()
	if SERVER and self.Owner:IsPlayer() then
		local railColor = self.Owner:GetInfoNum("q3_railcolor", 1)
		if self:GetRailColor() != railColor then
			self:SetRailColor(railColor)
		end
	end
end

function SWEP:PrimaryAttack()
	local owner = self:GetOwner()
	if not IsValid(owner) or not self:CanPrimaryAttack() then return end
	
	self:UpdateRailColor()

	self:SetNextPrimaryFire(CurTime() + self:GetNextAttackDelay())
	self:MuzzleQuake()
	self:SendWeaponAnim(ACT_VM_PRIMARYATTACK)
	owner:SetAnimation(PLAYER_ATTACK1)
	self:WeaponSound(self.Primary.Sound)
	self:TakeAmmo()
	local start = owner:GetShootPos()
	local endpos = start + owner:GetAimVector() * self.HitDistance
	local lagCompensated = SERVER and owner:IsPlayer()

	if lagCompensated then owner:LagCompensation(true) end
	local tr = util.TraceHull({
		start = start,
		endpos = endpos,
		filter = owner
	})

	local interrupted
	for hit = 1, 4 do
		self:DoDamage(tr)

		-- Damage hooks can end a match and strip this weapon mid-shot.
		interrupted = not IsValid(owner) or not IsValid(self) or self:IsMarkedForDeletion() or self:GetOwner() ~= owner
		if interrupted then break end

		if SERVER and hit == 1 and (not tr.Entity or tr.HitWorld) then owner.RailHits = 0 end

		local target = tr.Entity
		if hit == 4 or not tr.HitNonWorld or not IsValid(target) or not (target:IsNPC() or target:IsPlayer()) then break end

		tr = util.TraceHull({
			start = tr.HitPos,
			endpos = endpos,
			filter = {owner, target}
		})
	end

	if lagCompensated and IsValid(owner) then owner:LagCompensation(false) end
	if interrupted then return end

	self:CreateBeam(tr)

	if SERVER then
		sound.Play("weapons/plasma/plasmx1a.wav", tr.HitPos, 85, 100)
	end
	self:DisableHolster(1.2)
end

function SWEP:CreateBeam(tr)
	if IsFirstTimePredicted() then
		local beameffect = EffectData()
		beameffect:SetEntity(self)
		beameffect:SetOrigin(tr.HitPos + tr.HitNormal)
		beameffect:SetNormal(self.Owner:GetAimVector())
		beameffect:SetAttachment(1)
		local r, g, b = RailRGB(self:GetRailColorNumber())
		beameffect:SetColor(r)
		beameffect:SetFlags(g)
		beameffect:SetHitBox(b)
		util.Effect("q3railgun_beam", beameffect)
		util.Effect("q3rail_impact", beameffect)
	end
end

function SWEP:MuzzleQuake()
	if IsFirstTimePredicted() then
		local fx = EffectData()
		fx:SetEntity(self)
		fx:SetOrigin(self.Owner:GetShootPos() +self.Owner:GetForward() *30 +self.Owner:GetRight() *self.MuzzleRight +self.Owner:GetUp() *self.MuzzleUp)
		fx:SetNormal(self.Owner:GetAimVector())
		fx:SetAttachment(1)
		local r, g, b = RailRGB(self:GetRailColorNumber())
		fx:SetColor(r)
		fx:SetFlags(g)
		fx:SetHitBox(b)
		util.Effect(self.MuzzleName, fx)
		util.Effect(self.MuzzleLight, fx)
	end
end

if SERVER then
	function SWEP:GetNPCBulletSpread()
		return 3
	end

	function SWEP:GetNPCBurstSettings()
		return 1, 1, self.Primary.Delay
	end

	function SWEP:GetNPCRestTimes()
		return self.Primary.Delay, self.Primary.Delay * 4
	end
end

SWEP.HoldType			= "ar2"
SWEP.Base				= "weapon_q3_base"
SWEP.Category			= "Quake 3"
SWEP.Spawnable			= true

SWEP.ViewModel			= "models/weapons/v_q3_railgun.mdl"
SWEP.WorldModel			= "models/weapons/w_q3_railgun.mdl"

SWEP.Primary.Sound			= Sound("weapons/railgun/railgf1a.wav")
SWEP.Primary.Damage			= 100
SWEP.Primary.Delay			= 1.6
SWEP.Primary.Ammo			= "StriderMinigun"

SWEP.HitDistance			= 10^14

SWEP.EnableHS				= true
SWEP.HumSnd					= Sound("weapons/railgun/rg_hum.wav")

SWEP.MuzzleName				= "q3mflash_railgun"
SWEP.MuzzleRight			= 8
SWEP.MuzzleUp				= -14

SWEP.EntityPickup			= "q3_pickup_railgun"

