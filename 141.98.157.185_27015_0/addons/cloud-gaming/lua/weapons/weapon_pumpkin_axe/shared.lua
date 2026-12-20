-- oink.industries
-- lua source: addons/cloud-gaming/lua/weapons/weapon_pumpkin_axe/shared.lua
SWEP.Base = "weapon_lightsaber"
SWEP.Gun = "weapon_pumpkin_axe"

SWEP.PrintName = "Horsemann's Headtaker"
SWEP.Category = "Roast's SWEPs"
SWEP.Instructions = ("Left click to swing".."\n".."Right click to leap. Reload to heal.")

SWEP.HoldType = "melee2"
SWEP.SprintFire = true
SWEP.ViewModelFOV = 70
SWEP.DrawAmmo = false
SWEP.ShowWorldModel = true

SWEP.Spawnable = true
SWEP.AdminSpawnable = true

SWEP.ViewModel = "models/raidhwn/v_weapon_headtaker.mdl"
SWEP.WorldModel = "models/raidhwn/weapon_headtaker.mdl"

SWEP.Primary.ClipSize = -1
SWEP.Primary.DefaultClip = -1
SWEP.Primary.Damage = 78
SWEP.Primary.Automatic = false

SWEP.Primary.Attacks = {
	{
		seq = "hitcenter1",
		act_hit = ACT_VM_HITCENTER,
		act_miss = ACT_VM_MISSCENTER,
		len = 75,
		dmg = 78,
		dmgtype = DMG_SLASH,
		delay = 0,
		spr = true,
		snd = "weapons/hwnaxe/swing.wav",
		snd_delay = 0,
		viewpunch = Angle(0, 0, 0),
		["end"] = 0.9,
		hull = 16,
	},
	{
		seq = "hitcenter2",
		act_hit = ACT_VM_HITCENTER,
		act_miss = ACT_VM_MISSCENTER,
		len = 75,
		dmg = 78,
		dmgtype = DMG_SLASH,
		delay = 0,
		spr = true,
		snd = "weapons/hwnaxe/swing.wav",
		snd_delay = 0,
		viewpunch = Angle(0, 0, 0),
		["end"] = 0.9,
		hull = 16,
	},
}

SWEP.GlowMaterial = "models/raidhwn/weapon_headtaker_haunted"
SWEP.GlowColor = Color(150, 40, 255)

function SWEP:OnInit()
	self:SetMaterial(self.GlowMaterial)

	if self.BaseClass && self.BaseClass.OnInit then
		self.BaseClass.OnInit(self)
	end
end

if CLIENT then
	function SWEP:DrawWorldModel()
		self:DrawModel()

		local dl = DynamicLight(self:EntIndex())
		if !dl then return end

		dl.pos = self:GetPos() + self:GetUp() * 15
		dl.r = self.GlowColor.r
		dl.g = self.GlowColor.g
		dl.b = self.GlowColor.b
		dl.brightness = 2
		dl.Decay = 1000
		dl.Size = 180
		dl.DieTime = CurTime() + 0.1
	end
end

