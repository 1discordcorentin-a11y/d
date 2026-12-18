-- oink.industries
-- lua source: gamemodes/darkrp/entities/weapons/weapon_shield.lua
if (SERVER) then
	AddCSLuaFile()
	resource.AddSingleFile('models/custom/ballisticshield.dx80.vtx')
	resource.AddSingleFile('models/custom/ballisticshield.dx90.vtx')
	resource.AddSingleFile('models/custom/ballisticshield.mdl')
	resource.AddSingleFile('models/custom/ballisticshield.phy')
	resource.AddSingleFile('models/custom/ballisticshield.sw.vtx')
	resource.AddSingleFile('models/custom/ballisticshield.vvd')
	resource.AddSingleFile('materials/models/custom/ballisticshield.vmt')
	resource.AddSingleFile('materials/models/custom/ballisticshield.vtf')
	resource.AddSingleFile('materials/models/custom/ballisticshield_glass.vmt')
	resource.AddSingleFile('materials/models/custom/ballisticshield_nm.vtf')
	SWEP.Weight = 0
	SWEP.AutoSwitchFrom = false
	SWEP.AutoSwitchTo = false
end

SWEP.PrintName = 'Щит'
SWEP.Author = ''
SWEP.Instructions = ''
SWEP.Category = 'RP'
SWEP.Slot = 4
SWEP.SlotPos = 3
SWEP.Spawnable = true
SWEP.AdminOnly = false
SWEP.ViewModel = ''
SWEP.AnimPrefix = 'rpg'
SWEP.Base = 'weapon_rp_base'
SWEP.Primary.ClipSize = -1
SWEP.Primary.DefaultClip = -1
SWEP.Primary.Automatic = false
SWEP.Primary.Ammo = 'none'
SWEP.Secondary.ClipSize = -1
SWEP.Secondary.DefaultClip = -1
SWEP.WorldModel = 'models/custom/ballisticshield.mdl'
SWEP.Secondary.Automatic = false
SWEP.Secondary.Ammo = 'none'
SWEP.HoldType = 'normal'
local sounds = {
	Sound('physics/body/body_medium_impact_hard1.wav'), 
	Sound('physics/body/body_medium_impact_hard2.wav'), 
	Sound('physics/body/body_medium_impact_hard3.wav'), 
	Sound('physics/body/body_medium_impact_hard4.wav'), 
	Sound('physics/body/body_medium_impact_hard5.wav'), 
	Sound('physics/body/body_medium_impact_hard6.wav')
}

function SWEP:Initialize()
	self:SetHoldType(self.HoldType)
end

if CLIENT then
	local WorldModel = ClientsideModel(SWEP.WorldModel)

	WorldModel:SetSkin(1)
	WorldModel:SetNoDraw(true)

	function SWEP:DrawWorldModel()
		WorldModel:DrawModel()
	end
end

function SWEP:Deploy()
	if (SERVER) then
		if IsValid(self.ent) or not IsValid(self.Owner) then return end

		self.ent = ents.Create('ent_shild')
		self.ent:SetPos(self.Owner:GetPos())
		self.ent:SetParent(self.Owner, self.Owner:LookupAttachment('forward'))
		self.ent:SetLocalAngles(Angle( 0, 6, 0))
		self.ent:SetLocalPos(Vector(18, 0, - 26))
		self:SetCollisionGroup(COLLISION_GROUP_WEAPON)
		self.ent:Spawn()
	end

	return true
end 

function SWEP:PrimaryAttack()
	if (SERVER) then
		if not IsValid(self.Owner) then return end
        if self.Owner:InSpawn() then return end
		local trdata = {}
		trdata.start = self.Owner:GetShootPos()
		trdata.endpos = self.Owner:GetShootPos() + (self.Owner:GetAimVector() * 100)
		trdata.filter = self.Owner
		trdata.mins = self.Owner:OBBMins() * .4
		trdata.maxs = self.Owner:OBBMins() * .4
		trdata.mask = MASK_SHOT_HULL

		local tr = util.TraceHull(trdata)
		if not IsValid(tr.Entity) then return false end

		if tr.Entity:IsPlayer() and tr.Entity:OnGround() then
			tr.Entity:SetVelocity((tr.Entity:GetPos() - self.Owner:GetPos()) * 4)
			self.Owner:EmitSound(sounds[math.random(1, #sounds)])
		end

		local nextuse = CurTime() + 0.5
		self:SetNextPrimaryFire(nextuse)
		self:SetNextSecondaryFire(nextuse)
	end

	return true
end

function SWEP:SecondaryAttack()
	self:PrimaryAttack()
end

function SWEP:Holster()
	if (SERVER and IsValid(self.ent)) then
		self.ent:Remove()
	end

	return true
end

function SWEP:OnDrop()
	if (SERVER) then
		if not IsValid(self.ent) then return end

		self.ent:Remove()
	end
end

function SWEP:OnRemove()
	if (SERVER) then
		if not IsValid(self.ent) then return end

		self.ent:Remove()
	end
end

function SWEP:Think()
	if (SERVER) then
 		if self.Owner:InSpawn() then
			if IsValid(self.ent) then
				rp.Notify(self.Owner, NOTIFY_ERROR, 'Недоступно на спавне!')
				self.ent:Remove()
			else
				self.Owner:SelectWeapon('weapon_physgun') 
			end

			return
		end 

		if not self.Owner:Alive() then
			self.ent:Remove()
		end
	end
end

if SERVER then
	hook.Add('PlayerSwitchWeapon', 'SetJMP', function(pl, o, n)
		if n:GetClass() == 'weapon_shield' then
			pl.JumpPower = pl:GetJumpPower()

			pl:SetJumpPower(150)
		else
			local buff = pl.BPMedicalBuffs.speedJumpBoost.isActive
			if not buff then pl:SetJumpPower(200) return end

			pl:SetJumpPower(pl.JumpPower)
		end
	end) 
	
	
 

 
end
