-- oink.industries
-- lua source: addons/fishing_mod_2673488164/lua/weapons/weapon_fishing_rod.lua
SWEP.Author = "CapsAdmin"
SWEP.Category = "Рыбалка Мод"
SWEP.Instructions = "ЛКМ: отпустить леску | ПКМ: вытягивать улов\nShift: быстро | Alt: медленно | E: сбросить наживку\nR: отцепить улов (или продать его на берегу!)\nB / !рыбалка: меню прокачки, наживок и каталога"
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
			speed = 10 + (self.Owner.fishingmod.reel_speed or 0)
		end
		if self.Owner:KeyDown(IN_WALK) then
			speed = 1
		end
		self.distance = math.Clamp(self.distance + speed, 0, 200 + ((self.Owner.fishingmod.string_length or 0) * 368.54))
		self.fishing_rod:SetLength(self.distance)
		self:SetHoldType("melee2")
	end
end

function SWEP:SecondaryAttack()
	if SERVER then
		if not IsValid(self.fishing_rod) or not IsValid(self.Owner) or not self.Owner.fishingmod then return end
		
		local speed = 5
		if self.Owner:KeyDown(IN_SPEED) then
			speed = 10 + (self.Owner.fishingmod.reel_speed or 0)
		end
		if self.Owner:KeyDown(IN_WALK) then
			speed = 1
		end
		self.distance = math.Clamp(self.distance - speed, 0, 200 + ((self.Owner.fishingmod.string_length or 0) * 368.54))
		self.fishing_rod:SetLength(self.distance)
		self:SetHoldType("melee2")
	end
end

if CLIENT then
	SWEP.PrintName = "Удочка"			
	SWEP.Slot = 3
	SWEP.SlotPos = 1
	SWEP.DrawAmmo = false
	SWEP.DrawCrosshair	= false
	
else
	
	AddCSLuaFile()
	SWEP.Weight = 5
	SWEP.AutoSwitchTo = false
	SWEP.AutoSwitchFrom	= false
	
	function SWEP:Initialize()
		self.distance = 0
		self.lastowner = IsValid(self:GetOwner()) and self:GetOwner() or (IsValid(self.Owner) and self.Owner) or self.lastowner
		self:SetHoldType("pistol")
	end

	function SWEP:Deploy()
		self.lastowner = IsValid(self:GetOwner()) and self:GetOwner() or (IsValid(self.Owner) and self.Owner) or self.lastowner
		
		-- ИСПРАВЛЕНИЕ ОШИБКИ: Проверка существования fishingmod перед доступом, чтобы избежать 'nil value'
		if not IsValid(self.Owner) or not self.Owner.fishingmod then
			self:Remove()
			return false
		end

		if not IsValid(self.fishing_rod) then
			self.fishing_rod = ents.Create("entity_fishing_rod")
			if not IsValid(self.fishing_rod) then
				self:Remove()
				return false
			end
			
			self.fishing_rod.dt.rod_length = (self.Owner.fishingmod.length or 10) / 10 + 1
			self.fishing_rod:Spawn()
			self.fishing_rod:AssignPlayer(self.Owner)
			self.Owner:SetNWEntity("fishing rod", self.fishing_rod)
			
			if self.fishing_rod.CPPISetOwner then 
				self.fishing_rod:CPPISetOwner(self.Owner) 
			end
			return true
		end
		return true
	end

	function SWEP:KillRod()
		-- ИСПРАВЛЕНИЕ УЯЗВИМОСТИ: Убран 'return true' перед удалением удочки, 
		-- из-за которого происходила утечка энтити (Entity Leak), засоряющая сервер.
		if IsValid(self) and IsValid(self.Owner) then
			self.Owner:SetNWEntity("fishing rod", NULL)
		end
		
		if IsValid(self.fishing_rod) then
			self.fishing_rod:Remove()
			self.fishing_rod = nil
		end
	end
	
	function SWEP:Think()
		if not IsValid(self.fishing_rod) or not IsValid(self.Owner) or not self.Owner.fishingmod then
			self:Remove()
		-- ИСПРАВЛЕНИЕ БАГА: 'and' вместо 'or', чтобы правильно работала анимация удержания.
		elseif not self.Owner:KeyDown(IN_ATTACK) and not self.Owner:KeyDown(IN_ATTACK2) then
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
		self.lastowner = IsValid(self:GetOwner()) and self:GetOwner() or (IsValid(self.Owner) and self.Owner) or self.lastowner
	end
	
	function SWEP:OnDrop() 
		self.lastowner = IsValid(self:GetOwner()) and self:GetOwner() or (IsValid(self.Owner) and self.Owner) or self.lastowner
		self.Owner = self.lastowner 
		self:KillRod() 
		self:Remove() 
	end

end
