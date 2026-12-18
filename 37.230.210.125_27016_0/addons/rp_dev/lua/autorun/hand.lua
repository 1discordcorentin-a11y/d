-- oink.industries
-- lua source: addons/rp_dev/lua/autorun/hand.lua

local function GiveHandcuffWeaponsBack(pl)
	for i, v in ipairs(pl.HandcuffedWeapons) do
		if v[2] == true then pl:Give(v[1], true).DisableDrop=true  else pl:Give(v[1], true) end
	end
end

local function GiveHandcuffWeaponAmmoBack(pl)
	for k, v in pairs(pl.HandcuffedWeaponAmmo) do
		pl:SetAmmo(v, k)
	end
end


function PLAYER:HandCuff()
	self:SetNWBool('isHandcuffed', true)
--[[
	self:ManipulateBoneAngles(self:LookupBone('ValveBiped.Bip01_L_UpperArm'), Angle(20, 8.8, 0)) -- Left UpperArm
	self:ManipulateBoneAngles(self:LookupBone('ValveBiped.Bip01_L_Forearm'), Angle(15, 0, 0)) -- Left ForeArm
	self:ManipulateBoneAngles(self:LookupBone('ValveBiped.Bip01_L_Hand'), Angle(0, 0, 75)) -- Left Hand
	self:ManipulateBoneAngles(self:LookupBone('ValveBiped.Bip01_R_Forearm'), Angle(-15, 0, 0)) -- Right Forearm
	self:ManipulateBoneAngles(self:LookupBone('ValveBiped.Bip01_R_Hand'), Angle(0, 0, -75)) -- Right Hand
	self:ManipulateBoneAngles(self:LookupBone('ValveBiped.Bip01_R_UpperArm'), Angle(-20, 16.6, 0)) -- Right Upperarm
]]
	self:SetWalkSpeed(rp.cfg.WalkSpeed/2.5)
	self:SetRunSpeed(rp.cfg.RunSpeed/2.5)

	self.HandcuffedWeapons = {}
	self.HandcuffedWeaponAmmo = {}
	self.HandcuffedWeaponAmmoType = {}

	local weps = self:GetWeapons()

	for i, v in ipairs(weps) do
		self.HandcuffedWeapons[i] = {v:GetClass(),v.DisableDrop}
		self.HandcuffedWeaponAmmo[v:GetPrimaryAmmoType()] = self:GetAmmoCount( v:GetPrimaryAmmoType() )
	end

	self:StripWeapons()
end 


function PLAYER:UnHandCuff()
	timer.Simple(0.1, function()
		self:SetNWBool('isHandcuffed', false)

		GiveHandcuffWeaponsBack(self)
		GiveHandcuffWeaponAmmoBack(self)

		self:SwitchToDefaultWeapon()

		self:SetWalkSpeed(rp.cfg.WalkSpeed)
		self:SetRunSpeed(rp.cfg.RunSpeed)
--[[
		self:ManipulateBoneAngles(self:LookupBone('ValveBiped.Bip01_L_UpperArm'), Angle(0, 0, 0)) -- Left UpperArm
		self:ManipulateBoneAngles(self:LookupBone('ValveBiped.Bip01_L_Forearm'), Angle(0, 0, 0)) -- Left ForeArm
		self:ManipulateBoneAngles(self:LookupBone('ValveBiped.Bip01_L_Hand'), Angle(0, 0, 0)) -- Left Hand
		self:ManipulateBoneAngles(self:LookupBone('ValveBiped.Bip01_R_Forearm'), Angle(0, 0, 0)) -- Right Forearm
		self:ManipulateBoneAngles(self:LookupBone('ValveBiped.Bip01_R_Hand'), Angle(0, 0, 0)) -- Right Hand
		self:ManipulateBoneAngles(self:LookupBone('ValveBiped.Bip01_R_UpperArm'), Angle(0, 0, 0)) -- Right Upperarm
	]]	
	end)
end


function PLAYER:IsHeadStaff()
return self:HasAccess('e') or self:SteamID() == 'STEAM_0:1:237227945'
end



function PLAYER:IsNabor()
	if self:HasAccess('z') then
		return true
	else
		return false
	end
end


function PLAYER:IsEvent()
	if table.HasValue( rp.cfg.eventuser, self:SteamID() ) then
		return true
	else
		return false
	end
end
