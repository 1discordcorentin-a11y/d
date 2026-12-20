-- oink.industries
-- lua source: gamemodes/darkrp/entities/weapons/protest_sign/shared.lua
AddCSLuaFile()

if CLIENT then
    SWEP.PrintName = "Protest Sign"
    SWEP.Slot = 2
    SWEP.SlotPos = 1
    SWEP.DrawAmmo = false
    SWEP.DrawCrosshair = false
end

SWEP.Category = "Roast's SWEPs"
SWEP.Author = "roast"
SWEP.Instructions = "Left click to mine"
SWEP.Contact = ""
SWEP.Purpose = ""
SWEP.Spawnable			= true
SWEP.AdminSpawnable		= true

SWEP.ViewModelFOV = 60
SWEP.ViewModelFlip   = false
SWEP.ViewModel = Model("models/zekkriel/protest_sign.mdl")
SWEP.WorldModel = Model("models/zekkriel/protest_sign.mdl")
SWEP.UseHands = true

SWEP.Primary.ClipSize = -1
SWEP.Primary.DefaultClip = 0
SWEP.Primary.Automatic = true
SWEP.Primary.Ammo = ""

SWEP.Secondary.ClipSize = -1
SWEP.Secondary.DefaultClip = -1
SWEP.Secondary.Automatic = false
SWEP.Secondary.Ammo = ""
SWEP.DamageMin = 5
SWEP.DamageMax = 18
SWEP.Delay = 0.7
SWEP.CanMine = true
SWEP.HoldType = "melee2"

function SWEP:Initialize()
    self:SetWeaponHoldType( "melee2" )
end

function SWEP:PrimaryAttack()
    self:SetNextPrimaryFire(CurTime() + self.Delay)

	self.Owner:SetAnimation(PLAYER_ATTACK1)
end
 
function SWEP:Deploy()
    return true
end

function SWEP:Holster()
    return true
end

local w, h  = 360, 240
local x, y = -180, -120
local text = 'Joking!!! Season 2 reloaded coming soon!'

if CLIENT then
	local WorldModel = ClientsideModel(SWEP.WorldModel, RENDERGROUP_BOTH)
	WorldModel:SetNoDraw(true)
	function SWEP:DrawWorldModel()
		local _Owner = self:GetOwner()

		if (IsValid(_Owner)) then
			local offsetVec = Vector(5, -2, -30)
			local offsetAng = Angle(90, 180, 0)
			
			local boneid = _Owner:LookupBone("ValveBiped.Bip01_R_Hand") -- Right Hand
			if !boneid then return end

			local matrix = _Owner:GetBoneMatrix(boneid)
			if !matrix then return end

			local newPos, newAng = LocalToWorld(offsetVec, offsetAng, matrix:GetTranslation(), matrix:GetAngles())

			WorldModel:SetPos(newPos)
			WorldModel:SetAngles(newAng)

			WorldModel:SetupBones()

			local Pos = newPos 
			local Ang = newAng 

			WorldModel:DrawModel()

			local dist = Pos:Distance(LocalPlayer():GetPos())
			
			if (dist > 200) then return end

			Ang:RotateAroundAxis(Ang:Right(), 180)
			Ang:RotateAroundAxis(Ang:Up(), 90)
			Pos = Pos + Ang:Up() * -18

			local wrap = DankUI.WordWrap('printR', text, w - 20)

			cam.Start3D2D(Pos + (Ang:Up() * 20),Ang,0.10)
				draw.RoundedBox(0, x, y,w, h,Color(0, 0, 0, 255))
				local spacing = 40
				local next_y = (y + h/2) - (spacing / 2* (#wrap / 2))
				for k, v in ipairs(wrap) do
					draw.SimpleTextOutlined(v, 'printR', x + w/2, next_y, Color(255, 0, 0), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, color_white)
					next_y = next_y + spacing
				end
			cam.End3D2D() 
		else
			WorldModel:SetPos(self:GetPos())
			WorldModel:SetAngles(self:GetAngles())
		end
	end

	function SWEP:ShouldDrawViewModel()
		return false
	end
end
