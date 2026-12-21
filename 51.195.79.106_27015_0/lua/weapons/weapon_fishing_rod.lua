-- oink.industries
-- lua source: lua/weapons/weapon_fishing_rod.lua
SWEP.Author = "CapsAdmin"
SWEP.Category = "#fishingmod.category"
SWEP.Instructions = "#fishingmod.rod_instructions"
SWEP.Spawnable = true
SWEP.ViewModel = Model("models/weapons/v_hands.mdl")
SWEP.WorldModel = ""

SWEP.Primary.ClipSize = -1
SWEP.Primary.DefaultClip = -1
SWEP.Primary.Automatic = true
SWEP.Primary.Ammo = "none"

SWEP.Secondary.ClipSize	= -1
SWEP.Secondary.DefaultClip	= -1
SWEP.Secondary.Automatic = true
SWEP.Secondary.Ammo = "none"

function SWEP:PrimaryAttack()
	if SERVER then
		if not IsValid(self.fishing_rod) or not IsValid(self.Owner) or not self.Owner.fishingmod then return end

		local speed = 5
		if self.Owner:KeyDown(IN_SPEED) then
			speed = 10 + self.Owner.fishingmod.reel_speed
		end
		if self.Owner:KeyDown(IN_WALK) then
			speed = 1
		end
		-- Preserve the default 64 tick speed at any server tickrate.
		speed = speed * engine.TickInterval() / 0.015
		self.distance = math.Clamp(self.distance + speed, 0, 200 + (self.Owner.fishingmod.string_length * 368.54))
		self.fishing_rod:SetLength(self.distance)
		self:SetHoldType("melee2")
	end
end

function SWEP:SecondaryAttack()
	if SERVER then
		if not IsValid(self.fishing_rod) or not IsValid(self.Owner) or not self.Owner.fishingmod then return end

		local speed = 5
		if self.Owner:KeyDown(IN_SPEED) then
			speed = 10 + self.Owner.fishingmod.reel_speed
		end
		if self.Owner:KeyDown(IN_WALK) then
			speed = 1
		end
		speed = speed * engine.TickInterval() / 0.015
		self.distance = math.Clamp(self.distance - speed, 0, 200 + (self.Owner.fishingmod.string_length * 368.54))
		self.fishing_rod:SetLength(self.distance)
		self:SetHoldType("melee2")
	end
end

if CLIENT then

	SWEP.PrintName = "#fishingmod.rod_name"
	SWEP.Slot = 3
	SWEP.SlotPos = 1
	SWEP.DrawAmmo = false
	SWEP.DrawCrosshair	= false
	SWEP.HUDControls = {{key = "b"}}
	local buyLastControl = {key = "g"}

	function SWEP:BuyLastFishingBait()
		local name = LocalPlayer():GetNWString("Fishingmod:LastBait")
		if name == "" or gui.IsGameUIVisible() or IsValid(vgui.GetKeyboardFocus()) or vgui.CursorVisible() then return end
		fishingmod.RequestBuyBait(name)
	end

	function SWEP:Initialize()
		self.PrintName = fishingmod.getPhrase("rod_name")
	end

	function SWEP:DrawHUD()
		self.HUDControls[1].text = fishingmod.getPhrase("menu_hint")
		buyLastControl.text = fishingmod.getPhrase("buy_last_bait")
		self.HUDControls[2] = LocalPlayer():GetNWString("Fishingmod:LastBait") ~= "" and buyLastControl or nil
		if fishingmod.adapter.drawWeaponControls(self) then return end
		local y = ScrH() * .8
		for _, control in ipairs(self.HUDControls) do
			local _, height = draw.SimpleTextOutlined("[" .. control.key:upper() .. "] " .. control.text, "DermaDefaultBold", ScrW() - 16, y, color_white, TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP, 1, color_black)
			y = y + height + 4
		end
	end

	local wasDown = false
	hook.Add("Think", "Fishingmod:BuyLastBait", function()
		if fishingmod.adapter.handlesBuyLastBind() then return end
		local down = input.IsKeyDown(KEY_G)
		local pressed = down and not wasDown
		wasDown = down
		if not pressed or gui.IsConsoleVisible() then return end
		local pl = LocalPlayer()
		local weapon = IsValid(pl) and pl:GetActiveWeapon()
		if IsValid(weapon) and weapon:GetClass() == "weapon_fishing_rod" then weapon:BuyLastFishingBait() end
	end)

else

	AddCSLuaFile()
	SWEP.Weight = 5
	SWEP.AutoSwitchTo = false
	SWEP.AutoSwitchFrom	= false

	function SWEP:Initialize()
		self.distance = 0
		self.lastowner = IsValid(self:GetOwner()) and self:GetOwner() or IsValid(self.Owner) and self.Owner or self.lastowner
		self:SetHoldType("pistol")
	end

	function SWEP:Deploy()
		self.lastowner = IsValid(self:GetOwner()) and self:GetOwner() or IsValid(self.Owner) and self.Owner or self.lastowner
		if not IsValid(self.fishing_rod) then
			self.fishing_rod = ents.Create("entity_fishing_rod")
			if not self.fishing_rod or not self.fishing_rod:IsValid() then
				self:Remove()
				return
			end
			self.fishing_rod.dt.rod_length = self.Owner.fishingmod.length / 10 + 1
			self.fishing_rod:Spawn()
			self.fishing_rod:AssignPlayer(self.Owner)
			self.Owner:SetNWEntity("fishing rod", self.fishing_rod)
			return true
		end
	end

	function SWEP:KillRod()
		if IsValid(self.Owner) and IsValid(self.fishing_rod) then
			self.Owner:SetNWEntity("fishing rod", NULL)
			return true
		end
		if IsValid(self.fishing_rod) then
			self.fishing_rod:Remove()
			self.fishing_rod = nil
		end
	end
	function SWEP:Think()
		if not IsValid(self.fishing_rod) or not IsValid(self.Owner) or not self.Owner.fishingmod then
			self:Remove()
		elseif not self.Owner:KeyDown(IN_ATTACK) or not self.Owner:KeyDown(IN_ATTACK2) then
			self:SetHoldType("pistol")
		end
	end

	function SWEP:OnRemove()
		self:KillRod()
	end
	function SWEP:Holster()
		self:KillRod()
		return true
	end

	function SWEP:OwnerChanged()
		self.lastowner = IsValid(self:GetOwner()) and self:GetOwner() or IsValid(self.Owner) and self.Owner or self.lastowner
	end

	function SWEP:OnDrop()
		self.lastowner = IsValid(self:GetOwner()) and self:GetOwner() or IsValid(self.Owner) and self.Owner or self.lastowner
		self.Owner = self.lastowner
		if IsValid(self.Owner) then
			self:KillRod()
		end

		-- Events keep the original weapon in escrow until the player returns.
		if self.eventEquipmentOwner then return end

		self:Remove()
	end

end

