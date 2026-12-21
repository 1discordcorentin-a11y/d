-- oink.industries
-- lua source: gamemodes/darkrp/entities/weapons/taser.lua
if SERVER then
	AddCSLuaFile()
end

if CLIENT then
	SWEP.PrintName = DarkRP.getPhrase("taser")
	SWEP.Slot = 1
	SWEP.SlotPos = 4
	SWEP.DrawAmmo = true
	SWEP.DrawCrosshair = true
end

SWEP.Author = "siri"
SWEP.Instructions = ""
SWEP.Contact = ""
SWEP.Purpose = ""

SWEP.ViewModelFOV = 62
SWEP.ViewModelFlip = false
SWEP.ViewModel = Model("models/weapons/c_csgo_taser.mdl")
SWEP.WorldModel = Model("models/weapons/csgo_world/w_eq_taser.mdl")

SWEP.UseHands = true

SWEP.Spawnable = true
SWEP.AdminOnly = true
SWEP.Category = "Blue (Utility)"

SWEP.Primary.ClipSize = -1
SWEP.Primary.DefaultClip = -1
SWEP.Primary.Automatic = false
SWEP.Primary.Ammo = ""

SWEP.Secondary.ClipSize = -1
SWEP.Secondary.DefaultClip = -1
SWEP.Secondary.Automatic = false
SWEP.Secondary.Ammo = ""

function SWEP:Initialize()
	self:SetHoldType("revolver")
	self:SetMaterial("models/weapons/csgo/taser")
end

local taserCallback = function(pl, tr, dmg)
	local ent = tr.Entity

	if ent:IsValid() and ent:IsPlayer() and not ent:Untouchable() then
		if dmg:GetDamage() * 2.5 >= ent:Health() then
			dmg:SetDamage(0)
		end

		local dist = tr.StartPos:Distance(tr.HitPos)

		if dist <= 400 and not (pl:isCP() and ent:isCP()) then
			ent:EmitSound("csgo/taser/taser_hit.wav")

			if --[[dist <= 50 or]] (ent.almosttased and ent.almosttased >= 3) then
				if ent:Tase(8) then ent.almosttased = nil end
			else
				ent.almosttased = (ent.almosttased or 0) + 1
				timer.Create("almosttased" .. ent:UserID(), 10, 1, function()
					if ent:IsValid() then
						ent.almosttased = nil
					end
				end)
			end
		end
	end
end
local bullet = {
	Num = 2,
	Spread = Vector(.05, .05, 0),
	Tracer = 1,
	Force = 20,
	Damage = 5,
	TracerName = "tooltracer",
	Distance = 400,
	Callback = SERVER and taserCallback or nil,
}
function SWEP:PrimaryAttack()
	self:SetNextPrimaryFire(CurTime() + 1.5)

	local e = EffectData()
	local att = self.Owner:GetAttachment(self.Owner:LookupAttachment("anim_attachment_RH"))
	e:SetOrigin(att and att.Pos or self:GetPos())
	e:SetEntity(self)
	util.Effect("taserflash", e)

	bullet.Src = self.Owner:GetShootPos()
	bullet.Dir = self.Owner:GetAimVector()
	self.Owner:FireBullets(bullet)

	self:EmitSound("csgo/taser/taser_shoot.wav")

	self:SendWeaponAnim(ACT_VM_PRIMARYATTACK)
	self.Owner:MuzzleFlash()
	self.Owner:SetAnimation(PLAYER_ATTACK1)
end

if CLIENT then
	local EFFECT = {}

	function EFFECT:Init(data)
		local ent = data:GetEntity()
		local light = DynamicLight(ent:IsValid() and ent:EntIndex() or 1)
		light.Pos = self:GetPos()
		light.Size = 256
		light.DieTime = CurTime() + 0.5
		light.Decay = 256 * 5
		light.r = 200
		light.g = 255
		light.b = 255
		light.Brightness = 8
		light.Style = 0
	end

	function EFFECT:Think()
		return false
	end

	function EFFECT:Render()
	end

	effects.Register(EFFECT, "taserflash")
end

function SWEP:Deploy()
	if SERVER then
		self.Owner:EmitSound("csgo/taser/taser_draw.wav")
	end
	return true
end

SWEP.FixWorldModelPos = Vector(-3, 0, 0)
SWEP.FixWorldModelAng = Angle(0, 0, 0)
SWEP.FixWorldModelScale = 1
function SWEP:DoFixWorldModel()
	if IsValid(self.Owner) then
		local att = self.Owner:GetAttachment(self.Owner:LookupAttachment("anim_attachment_RH"))
		if not att then return end
		local pos, ang = att.Pos, att.Ang
		ang:RotateAroundAxis(ang:Forward(), self.FixWorldModelAng.p)
		ang:RotateAroundAxis(ang:Right(), self.FixWorldModelAng.y)
		ang:RotateAroundAxis(ang:Up(), self.FixWorldModelAng.r)
		pos = pos + ang:Forward() * self.FixWorldModelPos.x + ang:Right() * self.FixWorldModelPos.y + ang:Up() * self.FixWorldModelPos.z
		self:SetModelScale(self.FixWorldModelScale, 0)
		self:SetRenderOrigin(pos)
		self:SetRenderAngles(ang)
	else
		self:SetRenderOrigin(self:GetNetworkOrigin())
		self:SetRenderAngles(self:GetNetworkAngles())
	end
end

function SWEP:DrawWorldModel()
	self:DoFixWorldModel()
	self:DrawModel()
end

