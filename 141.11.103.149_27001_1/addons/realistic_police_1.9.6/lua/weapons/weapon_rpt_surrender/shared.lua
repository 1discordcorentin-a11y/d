-- oink.industries
-- lua source: addons/realistic_police_1.9.6/lua/weapons/weapon_rpt_surrender/shared.lua
/*
    Addon id: e7709ac2-cc0b-41b1-845d-7528015000ee
    Version: 1.9.6 (stable)
*/

AddCSLuaFile()
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561199062276765

SWEP.PrintName = "Surrender"
SWEP.Author = "Kobralost"
SWEP.Purpose = ""
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561199062276740

SWEP.Slot = 2
SWEP.SlotPos = 1
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 0ac1303276eb2ecb75b2cc404b27ca3e7a42ac865721061dd7a7545c2af2ab46

SWEP.Spawnable = false

SWEP.Category = "Realistic Police"

SWEP.ViewModel = Model( "models/weapons/sycreations/Kobralost/handsup.mdl" )
SWEP.WorldModel = Model("")
SWEP.ViewModelFOV = 55
SWEP.UseHands = true

SWEP.Primary.ClipSize = -1
SWEP.Primary.DefaultClip = -1
SWEP.Primary.Automatic = true
SWEP.Primary.Ammo = "none"
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 0a0c4b63763c6e2371636b05178eeeea74bd9af5300d20527dfb3b5fb1057670

SWEP.Secondary.ClipSize = -1
SWEP.Secondary.DefaultClip = -1
SWEP.Secondary.Automatic = true
SWEP.Secondary.Ammo = "none"
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 5157d923f067c31c8a8bade97c4eb89b2a760d4d68dd053ca862a8a92a1e5e38

SWEP.DrawAmmo = false

SWEP.HitDistance = 125

function SWEP:Deploy()
	local Owner = self:GetOwner()
	-- Manipulate the Bone of the Player 
	timer.Simple(0.2, function()
		if not IsValid(self) or not IsValid(Owner) then return end

		for k,v in pairs(Realistic_Police.ManipulateBoneSurrender) do
			local bone = Owner:LookupBone(k)
			if bone then
				Owner:ManipulateBoneAngles(bone, v)
			end
		end
		self:SetHoldType("passive")
		Owner.RPTSurrender = true 
	end ) 
end 

if CLIENT then
	function SWEP:DrawHUD()
		draw.SimpleTextOutlined(Realistic_Police.GetSentence("youSurrender").." ( Press "..Realistic_Police.SurrenderInfoKey.." )","rpt_font_9", ScrW()/2, ScrH()/15, Realistic_Police.Colors["white"], TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM,2, Realistic_Police.Colors["black"])
	end
end

function SWEP:CanPrimaryAttack() end
function SWEP:CanSecondaryAttack() end

