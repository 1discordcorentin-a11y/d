-- oink.industries
-- lua source: addons/roasts-tokens/lua/roasts-tokens/core/vgui/player_preview.lua
local PANEL = {}

local function GetHoldType(wep)
    local hold = wep.HoldType or wep.NormalHoldType or "ar2"
    return hold == "smg" and "smg1" or hold
end

function PANEL:SetFOV(fov)
	self.Player:SetFOV(fov)
end

function PANEL:Init()
	self:SetSkin("dank_ui")
	self:SetBackgroundColor(DankUI.LightGrey)
	self:SetOutlineColor(DankUI.Outline)
	self.StopFireworks = true
	self.Player = vgui.Create("DModelPanel", self)
	self.Player:SetModel(LocalPlayer():GetModel())
	self.Player.Entity:SetSkin(LocalPlayer():GetSkin())
	for k, v in pairs(LocalPlayer():GetBodyGroups()) do
		self.Player.Entity:SetBodygroup(v.id, LocalPlayer():GetBodygroup(v.id))
	end
	self.Player:SetFOV(24)
	self.Player:SetCamPos(Vector(150, 0, 35))
	self.Player:SetLookAt(Vector(0, 0, 55))
	self.WeaponCached = nil

	self.ReRender = false

	self.Player.DrawModel = function(mdl)
		render.ClearDepth(false)
		if !mdl.Entity.IsCloaked then
			mdl.Entity.IsCloaked = function() return false end
		end
		mdl.Entity:DrawModel()
		if self.ReRender then
			self.ReRender = false
			Tokens.Accessories.ClearCache(mdl.Entity)
		end
		if self.Mask then
			Tokens.Accessories.Render(mdl.Entity, "mask", self.Mask, self.Mod && self.Mod["mask"])
		end
		if self.Hat then
			Tokens.Accessories.Render(mdl.Entity, "hat", self.Hat, self.Mod && self.Mod["hat"])
		end
		if self.Weapon then
			self:DrawWeapon(mdl.Entity)
		end
	end

	self.Player.OnMousePressed = function() 
		shouldRotate = !shouldRotate 
	end
	self.Player.LayoutEntity = function(self, ent) 
		if shouldRotate then
			local current = ent:GetAngles()
			ent:SetAngles(current + Angle(0, 0.75, 0))
		end
	end
	self.Player.Entity.GetPlayerColor = function() 
		return LocalPlayer():GetPlayerColor()
	end
end

function PANEL:Fireworks()
	self.StopFireworks = false
end

local function Offset(self, wep, ply)
	local handBone = ply:LookupBone("ValveBiped.Bip01_R_Hand")

	if handBone then
		--local pos, ang = ply:GetBonePosition(handBone)
		local pos, ang
		local mat = ply:GetBoneMatrix(handBone)

		if mat then
			pos, ang = mat:GetTranslation(), mat:GetAngles()
		else
			pos, ang = ply:GetBonePosition(handBone)
		end

		local opos, oang, oscale = wep.Offset.Pos, wep.Offset.Ang, wep.Offset.Scale

		pos = pos + ang:Forward() * opos.Forward + ang:Right() * opos.Right + ang:Up() * opos.Up
		ang:RotateAroundAxis(ang:Up(), oang.Up)
		ang:RotateAroundAxis(ang:Right(), oang.Right)
		ang:RotateAroundAxis(ang:Forward(), oang.Forward)
		self:SetRenderOrigin(pos)
		self:SetRenderAngles(ang)
		--if WorldModelOffset.Scale and ( !self2.MyModelScale or ( WorldModelOffset and self2.MyModelScale!=WorldModelOffset.Scale ) ) then
		self:SetModelScale(oscale or 1, 0)
		--end
	end
end

function PANEL:DrawWeapon(parent)
	if self.WeaponCached and IsValid(self.WeaponCached) and self.WeaponCached:GetModel() == self.Weapon.WorldModel then
		if self.Weapon.Offset then
			Offset(self.WeaponCached, self.Weapon, parent)
		end
		return self.WeaponCached:DrawModel()
	else
		if self.WeaponCached and IsValid(self.WeaponCached) then 
			self.WeaponCached:Remove() 
		end
		local attachedWep = ClientsideModel(self.Weapon.WorldModel, RENDERGROUP_BOTH)
		if !attachedWep then return end
		local att_id = parent:LookupAttachment("anim_attachment_RH")
		attachedWep:SetParent(parent, att_id)
		attachedWep:AddEffects(EF_BONEMERGE)
		attachedWep:DrawModel()
		self.WeaponCached = attachedWep
	end
end

function PANEL:RemoveWeapon()
	self.Weapon = false
	if IsValid(self.WeaponCached) then
		self.WeaponCached:Remove()
	end
end

function PANEL:OnRemove()
	self:RemoveWeapon()
end

function PANEL:UpdateItems(item, mdl, items)
	if item.IsAccessory then
		if item:GetSlot() == "hat" then
			self:SetHat(item:GetID())
		elseif item:GetSlot() == "mask" then
			self:SetMask(item:GetID())
		end
		if self.Weapon then self:RemoveWeapon() end
		self:NewIdlePose()
	elseif item.IsPermaWep then
		self:SetWeapon(item:GetSwep())
	elseif item.IsWeaponSkin then
		self:SetWeapon(item:GetSwep())
		if IsValid(self.WeaponCached) then
			local class, data = Tokens.Skins.GetData(item:GetID())
			self.WeaponCached._DrawModel = self.WeaponCached.DrawModel
			self.WeaponCached.DrawModel = function(s)
				s:_DrawModel()
				SH_EASYSKINS.ApplySkinToModel(self.WeaponCached.Entity, data.material, self.WeaponCached.Entity, false, class, data.whitelist)
			end
		end
	end
	self:OnNewItem(item, mdl, items)
end

function PANEL:RemoveItem(item)
	if item.IsAccessory then
		if item:GetSlot() == "hat" then
			self:SetHat(false)
		elseif item:GetSlot() == "mask" then
			self:SetMask(false)
		end
	elseif item.IsPermaWep || item.IsWeaponSkin then
		self:RemoveWeapon()
	end
end

function PANEL:OnNewItem(item)
	-- overwrite
end

local poses = {
	"pose_standing_04",
	"pose_standing_03",
	"pose_standing_02",
	"pose_standing_01"
}

local taunts = {
	["happy"] = {
		"taunt_dance",
		"taunt_robot"
	}
}

function PANEL:NewIdlePose()
	local anim = poses[math.random(#poses)]
	self.Player.Entity:SetSequence(anim)
end

function PANEL:StartAnimation(type)
	local anim = taunts[type][math.random(#taunts[type])]
	local old_layout = self.Player.LayoutEntity
	self.Player.Entity:SetCycle( 0.1 )
	self.Player.LayoutEntity = function(s, ent) 
		local dance = LocalPlayer():LookupSequence(anim)
		ent:SetSequence(dance)
		if ( ent:GetCycle() >= 0.9 ) then
			self.Player.LayoutEntity = old_layout
			self:NewIdlePose()
			return
		end
		self.Player:RunAnimation()
	end
end

function PANEL:SetWeapon(wep_class)
    local weapon = weapons.GetStored(wep_class)
	if weapon and weapon.WorldModel then
		self.Weapon = weapon
    	self.Player.Entity:ResetSequence(self.Player.Entity:LookupSequence("idle_"..GetHoldType(weapon)))
	end
end

function PANEL:SetHat(hat)
	self.Hat = hat
	self.ReRender = true
end

function PANEL:SetMask(mask)
	self.Mask = mask
	self.ReRender = true
end

function PANEL:SetZ(z)
	self.Player:SetLookAt(Vector(0, 0, z))
end

function PANEL:PerformLayout()
	self.Player:Dock(FILL)
end
vgui.Register("tokens_playerpreview", PANEL, "moat_fireworks")
