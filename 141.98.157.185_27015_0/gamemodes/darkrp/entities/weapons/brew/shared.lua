-- oink.industries
-- lua source: gamemodes/darkrp/entities/weapons/brew/shared.lua
AddCSLuaFile()

if CLIENT then
    SWEP.PrintName = "Brew"
    SWEP.Slot = 2
    SWEP.SlotPos = 1
    SWEP.DrawAmmo = false
    SWEP.DrawCrosshair = false
end

SWEP.Category = "Roast's SWEPs"
SWEP.Author = "roast"
SWEP.Instructions = "Left click to drink"
SWEP.Contact = ""
SWEP.Purpose = ""
SWEP.Spawnable			= true
SWEP.AdminSpawnable		= true

SWEP.ViewModelFOV = 60
SWEP.ViewModelFlip   = false
SWEP.ViewModel = Model("models/weapons/v_grenade.mdl")
SWEP.WorldModel = Model("models/props_junk/popcan01a.mdl")
SWEP.UseHands = false

SWEP.Primary.ClipSize = -1
SWEP.Primary.DefaultClip = 0
SWEP.Primary.Automatic = true
SWEP.Primary.Ammo = ""

SWEP.Secondary.ClipSize = -1
SWEP.Secondary.DefaultClip = -1
SWEP.Secondary.Automatic = false
SWEP.Secondary.Ammo = ""
SWEP.Delay = 0.7

nw.Register("CurrentBrew")
	:Write(net.WriteUInt, 4)
	:Read(net.ReadUInt, 4)
	:SetLocalPlayer()

function SWEP:Initialize()
	if CLIENT then
 	   self:SetWeaponHoldType( "grenade" )
	else
 	   self:SetWeaponHoldType( "melee" )
	end
end

function SWEP:PrimaryAttack()
	if CLIENT && !IsFirstTimePredicted() then return end

    self:SetNextPrimaryFire(CurTime() + self.Delay)
	local id = self.Owner:GetNetVar('CurrentBrew')
	local brew = id && Brews.GetById(id)
	if !brew || (brew.can && !brew.can(self.Owner)) then return end
	local id = self.Owner:SteamID64() .. ".Brew"

	if timer.Exists(id) || self.InProgress then return end

	self.InProgress = true
	self.StartTime = CurTime()
	self.EndTime = CurTime() + brew.time
	timer.Create(id, brew.time || 3, 1, function()
		if IsValid(self) then
			if SERVER && self.Owner:Alive() then
				brew.func(self.Owner)
				self.Owner:StripWeapon(self:GetClass())
				self.Owner:SetNetVar('CurrentBrew', nil)
			end
		end
	end)
end

function SWEP:Holster()
	local id = self.Owner:SteamID64() .. ".Brew"
	if timer.Exists(id) then
		timer.Remove(id)
		if SERVER then
			self.Owner:StripWeapon(self:GetClass())
		end
	end
	return true
end

local blue = Color( 158, 60, 150, 250)
local grey = Color( 20, 20, 20, 150 )
function SWEP:DrawHUD()
	if self.InProgress then
		local w, h = 300, 30
		local time_elapsed = CurTime() - self.StartTime
		local total_time = self.EndTime - self.StartTime
		local segments = w / total_time
		local powerW = segments * time_elapsed
		local x, y = math.floor( ScrW() / 2 - w / 2 ), ScrH() - h - 30
		draw.RoundedBox( 0, x, y, w, h, grey )
		draw.RoundedBox( 0, x + 1, y + 1, powerW - 2, h - 2, blue )
	end
end
 
function SWEP:Deploy()
    if CLIENT then
        self.Weapon:SendWeaponAnim(ACT_VM_DRAW)
    end
    self:SetNextPrimaryFire(CurTime() + self.Delay)
    return true
end

if CLIENT then
	local WorldModel = ClientsideModel(SWEP.WorldModel)

	-- Settings...
	WorldModel:SetSkin(1)
	WorldModel:SetNoDraw(true)

	function SWEP:DrawWorldModel()
		local _Owner = self:GetOwner()

		if (IsValid(_Owner)) then
            -- Specify a good position
			local offsetVec = Vector(2.4, -2, 0)
			local offsetAng = Angle(180, 90, 0)
			
			local boneid = _Owner:LookupBone("ValveBiped.Bip01_R_Hand") -- Right Hand
			if !boneid then return end

			local matrix = _Owner:GetBoneMatrix(boneid)
			if !matrix then return end

			local newPos, newAng = LocalToWorld(offsetVec, offsetAng, matrix:GetTranslation(), matrix:GetAngles())

			WorldModel:SetPos(newPos)
			WorldModel:SetAngles(newAng)

            WorldModel:SetupBones()
		else
			WorldModel:SetPos(self:GetPos())
			WorldModel:SetAngles(self:GetAngles())
		end

		WorldModel:DrawModel()
	end

	CreateMaterial('transparentt', "VertexLitGeneric", {
		['$alpha'] = 0,
		['$no_draw'] = 1,
		["$model"] = 1
	})

	function SWEP:PreDrawViewModel(vm, wep, ply)
		vm:SetSubMaterial(1, 'phoenix_storms/metalfloor_2-3')
		vm:SetSubMaterial(2, 'models/props_combine/tprings_globe')
		vm:SetSubMaterial(3, '!transparentt')
		vm:SetSubMaterial(4, 'phoenix_storms/metalfloor_2-3')
		vm:SetSubMaterial(5, 'models/props_combine/tprings_globe')
	end

	function SWEP:ViewModelDrawn(vm)
		if not IsValid(vm) then return end
		vm:SetSubMaterial() -- clear sub-materials
	end

	function SWEP:OnRemove(wep)
		if not IsValid(self.Owner) then return true end
		
		self:SetMaterial('')
	end

	function SWEP:Holster(wep)
		self:OnRemove(wep)
		return true
	end
end
