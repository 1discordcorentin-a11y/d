-- oink.industries
-- lua source: gamemodes/darkrp/entities/weapons/weaponchecker/shared.lua
AddCSLuaFile()

if CLIENT then
	SWEP.PrintName = DarkRP.getPhrase("weaponchecker")
	SWEP.Slot = 1
	SWEP.SlotPos = 9
	SWEP.DrawAmmo = false
	SWEP.DrawCrosshair = false
end

SWEP.Author = "DarkRP Developers"
SWEP.Instructions = "Left click to weapon check\nRight click to confiscate weapons\nReload to give back the weapons"
SWEP.Contact = ""
SWEP.Purpose = ""

SWEP.ViewModelFOV = 62
SWEP.ViewModelFlip = false
SWEP.AnimPrefix	 = "rpg"

SWEP.Spawnable = true
SWEP.AdminOnly = true
SWEP.Category = "Blue (Utility)"
SWEP.Primary.ClipSize = -1
SWEP.Primary.DefaultClip = 0
SWEP.Primary.Automatic = false
SWEP.Primary.Ammo = ""

SWEP.Secondary.ClipSize = -1
SWEP.Secondary.DefaultClip = 0
SWEP.Secondary.Automatic = false
SWEP.Secondary.Ammo = ""

local function resolveItemName(class, wep)
	local name = DarkRP.getPhrase(class == "money_printer_package" and "money_printer" or class)
	local definition = DarkRPEntitiesKeys and DarkRPEntitiesKeys[class]
	name = name or definition and definition.name

	if not name then
		for _, shipment in ipairs(CustomShipments) do
			if shipment.entity == class then
				name = shipment.name
				break
			end
		end
	end

	if not name then
		local weapon = weapons.GetStored(class)
		local stored = scripted_ents.GetStored(class)
		name = weapon and weapon.PrintName or stored and stored.t.PrintName
	end

	name = name or wep and wep:GetPrintName() or class
	if name == "" then name = class end

	return CLIENT and language.GetPhrase(name) or name
end

local RecentlySearchedThreshold = 120
function darkrp.RecentlySearched(tar)
	tar:SetNWFloat("RecentlySearched", CurTime())
end
function darkrp.IsRecentlySearched(tar)
	return CurTime() - tar:GetNWFloat("RecentlySearched", -math.huge) <= RecentlySearchedThreshold
end

function SWEP:Initialize()
	self:SetHoldType("normal")
end

function SWEP:SetupDataTables()
	self:NetworkVar("Bool", 0, "IsWeaponChecking")
	self:NetworkVar("Float", 0, "StartCheckTime")
	self:NetworkVar("Float", 1, "EndCheckTime")
	self:NetworkVar("Float", 2, "NextSoundTime")
	self:NetworkVar("Int", 0, "TotalWeaponChecks")
	self:NetworkVar("Entity", 0, "CheckingTarget")
end

function SWEP:Deploy()
	return true
end

function SWEP:DrawWorldModel() end

function SWEP:PreDrawViewModel(vm)
	return true
end

function SWEP:FindTarget()
	return self:GetOwner():getEyeSightHitEntity()
end

function SWEP:PrimaryAttack()
	if self:GetIsWeaponChecking() then return end
	self:SetNextPrimaryFire(CurTime() + 0.3)

	local tar = self:FindTarget()
	if not tar then return end

	self:EmitSound("npc/combine_soldier/gear5.wav", 50, 100)
	self:SetNextSoundTime(CurTime() + 0.3)

	if CLIENT or not IsFirstTimePredicted() then return end

	if tar:Untouchable() then return end

	if self:GetOwner():isCP() then
		if not darkrp.IsRecentlySearched(tar) and not self:GetOwner():PoliceResSpend(GAMEMODE.Config.policeres_cost_weaponsearch) then
			DarkRP.notify(self:GetOwner(), 1, 4, DarkRP.getPhrase("need_policeres", GAMEMODE.Config.policeres_cost_weaponsearch))
			return
		end

		darkrp.RecentlySearched(tar)
		DarkRP.Hits.inspectParcel(self:GetOwner(), tar)
	end

	ray.Monitoring("CheckWeapons", "DarkRP", "monitoring", self:GetOwner(), " → ", tar)

	local inv_legal, inv_illegal, bag_legal, bag_illegal = {}, {}, {}, {}

	for _, wep in ipairs(tar:GetWeapons()) do
		if not wep.isinloadout then
			local class = wep:GetClass()
			if nxcity.badweps[class] then
				table.insert(inv_illegal, class)
			elseif nxcity.badweps[class] ~= nil or tar:HasGunlicense() then
				table.insert(inv_legal, class)
			else
				table.insert(inv_illegal, class)
			end
		end
	end

	do
		for _, v in pairs(tar:inv():getRecords()) do
			local class = v.DT and (v.ClassName == "spawned_shipment" and v.DT.contents and CustomShipments[v.DT.contents].entity or v.ClassName == "spawned_weapon" and v.DT.WeaponID and util.NetworkIDToString(v.DT.WeaponID))

			if v.ClassName == "money_printer_package" then
				table.insert(bag_illegal, "money_printer_package")
				continue
			end

			if not class then continue end

			if nxcity.badweps[class] then
				table.insert(bag_illegal, class)
			elseif nxcity.badweps[class] ~= nil or tar:HasGunlicense() then
				table.insert(bag_legal, class)
			else
				table.insert(bag_illegal, class)
			end
		end
	end

	net.Start("weaponchecker")
	ray.WriteList(inv_legal, net.WriteString)
	ray.WriteList(inv_illegal, net.WriteString)
	ray.WriteList(bag_legal, net.WriteString)
	ray.WriteList(bag_illegal, net.WriteString)
	net.WriteColor(tar:getJobTable().color)
	net.WriteString(tar:Name())
	net.Send(self.Owner)
end

if CLIENT then
	local function proc(tbl)
		for index, class in ipairs(tbl) do
			tbl[index] = resolveItemName(class)
		end
	end
	net.Receive("weaponchecker", function()
		local inv_legal = ray.ReadList(net.ReadString)
		local inv_illegal = ray.ReadList(net.ReadString)
		local bag_legal = ray.ReadList(net.ReadString)
		local bag_illegal = ray.ReadList(net.ReadString)
		local color = net.ReadColor()
		local name = net.ReadString()

		if #inv_legal > 0 or #inv_illegal > 0 or #bag_legal > 0 or #bag_illegal > 0 then
			chat.AddText(ray.colors.white, "\n" .. DarkRP.getPhrase("wepcheck_report") .. " ", color, name, ray.colors.white, ":")

			if #inv_legal > 0 then
				proc(inv_legal)
				chat.AddText(ray.colors.green, DarkRP.getPhrase("wepcheck_legal"), ray.colors.white, table.concat(inv_legal, ", "))
			end
			if #inv_illegal > 0 then
				proc(inv_illegal)
				chat.AddText(ray.colors.red, DarkRP.getPhrase("wepcheck_illegal"), ray.colors.white, table.concat(inv_illegal, ", "))
			end

			if #bag_legal > 0 or #bag_illegal > 0 then
				if #inv_legal > 0 or #inv_illegal > 0 then
					chat.AddText(ray.colors.white, "\n" .. DarkRP.getPhrase("wepcheck_inbag"))
				else
					chat.AddText(ray.colors.white, DarkRP.getPhrase("wepcheck_inbag"))
				end
				if #bag_legal > 0 then
					proc(bag_legal)
					chat.AddText(ray.colors.green, DarkRP.getPhrase("wepcheck_legal"), ray.colors.white, table.concat(bag_legal, ", "))
				end
				if #bag_illegal > 0 then
					proc(bag_illegal)
					chat.AddText(ray.colors.red, DarkRP.getPhrase("wepcheck_illegal"), ray.colors.white, table.concat(bag_illegal, ", "))
				end
			end
		else
			chat.AddText(color, name, ray.colors.white, DarkRP.getPhrase("wepcheck_noweps"))
		end
	end)
end

function SWEP:SecondaryAttack()
	if self:GetIsWeaponChecking() then return end
	self:SetNextSecondaryFire(CurTime() + 0.3)

	local tar = self:FindTarget()
	if not tar then return end

	if SERVER and tar:Untouchable() then return end

	self:SetIsWeaponChecking(true)
	self:SetCheckingTarget(tar)
	self:SetStartCheckTime(CurTime())
	self:SetEndCheckTime(CurTime() + util.SharedRandom("DarkRP_WeaponChecker"..self:EntIndex().."_"..self:GetTotalWeaponChecks(), 5, 10))
	self:SetTotalWeaponChecks(self:GetTotalWeaponChecks() + 1)

	self:SetNextSoundTime(CurTime() + 0.5)

	if CLIENT then
		self.Dots = ""
		self.NextDotsTime = CurTime() + 0.5
	end
end

function SWEP:Reload()
	if CLIENT or CurTime() < (self.NextReloadTime or 0) then return end
	self.NextReloadTime = CurTime() + 1

	local tar = self:FindTarget()
	if not tar then return end

	if tar:Untouchable() then return end

	if not tar.ConfiscatedWeapons then
		DarkRP.notify(self:GetOwner(), 1, 4, DarkRP.getPhrase("no_weapons_confiscated", tar:Nick()))
		return
	else
		local result = {}
		local copy = tar.ConfiscatedWeapons
		tar.ConfiscatedWeapons = nil

		for k, v in pairs(copy) do
			local wep = tar:Give(v[1])

			if not wep:IsValid() then
				wep = tar:GetWeapon(v[1])
			end

			if not wep:IsValid() then
				continue
			end

			tar:RemoveAllAmmo()
			tar:SetAmmo(v[2], v[3], false)
			tar:SetAmmo(v[4], v[5], false)

			wep:SetClip1(v[6])
			wep:SetClip2(v[7])

			table.insert(result, v[1])
		end


		DarkRP.notify(self:GetOwner(), 2, 4, DarkRP.getPhrase("returned_persons_weapons", tar:Nick()))

		table.sort(result)
		ray.Monitoring("ReturnWeapons", "DarkRP", "monitoring", self:GetOwner(), " → ", tar, ": " .. table.concat(result, ", "))
	end
end

function SWEP:Holster()
	self:SetIsWeaponChecking(false)
	self:SetNextSoundTime(0)
	self:SetCheckingTarget(NULL)
	return true
end

function SWEP:Succeed()
	if not self:GetOwner():IsValid() then return end

	self:SetIsWeaponChecking(false)
	self:SetCheckingTarget(NULL)

	if CLIENT then return end

	local tar = self:FindTarget()
	if not tar then return end

	local result = {}
	local stripped = {}
	local weaponNames = {}

	for _, wep in ipairs(tar:GetWeapons()) do
		if not wep.isinloadout then
			local class = wep:GetClass()
			table.insert(weaponNames, resolveItemName(class, wep))
			table.insert(result, wep:GetClass())
			table.insert(stripped, {wep:GetClass(), tar:GetAmmoCount(wep:GetPrimaryAmmoType()), wep:GetPrimaryAmmoType(), tar:GetAmmoCount(wep:GetSecondaryAmmoType()), wep:GetSecondaryAmmoType(), wep:Clip1(), wep:Clip2()})
			tar:StripWeapon(wep:GetClass())
		end
	end
	table.sort(result)
	result = table.concat(result, ", ")
	ray.Monitoring("StripWeapons", "DarkRP", "monitoring", self:GetOwner(), " → ", tar, ": " .. result)

	if not tar.ConfiscatedWeapons then
		if next(stripped) ~= nil then tar.ConfiscatedWeapons = stripped end
	else
		for k, v in pairs(stripped) do
			local found = false
			for a, b in pairs(tar.ConfiscatedWeapons) do
				if b[1] == v[1] then
					found = true
					break
				end
			end

			if not found then
				table.insert(tar.ConfiscatedWeapons, v)
			end
		end
	end

	if #stripped == 0 then
		self:GetOwner():ChatPrint(DarkRP.getPhrase("no_illegal_weapons", tar:Nick()))
		self:EmitSound("npc/combine_soldier/gear5.wav", 50, 100)
		self:SetNextSoundTime(CurTime() + 0.3)
	else
		self:EmitSound("ambient/energy/zap1.wav", 50, 100)
		self:GetOwner():ChatPrint(DarkRP.getPhrase("confiscated_these_weapons"))
		table.sort(weaponNames)

		for _, name in ipairs(weaponNames) do
			self:GetOwner():ChatPrint(name)
		end

		self:SetNextSoundTime(0)
	end
end

function SWEP:Fail()
	self:SetIsWeaponChecking(false)
	self:SetHoldType("normal")
	self:SetNextSoundTime(0)
	self:SetCheckingTarget(NULL)
end

local dots = {[0] = ".", [1] = "..", [2] = "...", [3] = ""}
function SWEP:Think()
	if SERVER and self:GetIsWeaponChecking() and self:GetEndCheckTime() ~= 0 then
		local tar = self:FindTarget()
		local real_tar = self:GetCheckingTarget()
		if not tar or tar ~= real_tar then
			self:Fail()
		elseif self:GetEndCheckTime() <= CurTime() then
			self:Succeed()
		end
	end
	if self:GetNextSoundTime() ~= 0 and CurTime() >= self:GetNextSoundTime() then
		if self:GetIsWeaponChecking() then
			self:SetNextSoundTime(CurTime() + 0.5)
			self:EmitSound("npc/combine_soldier/gear5.wav", 100, 100)
		else
			self:SetNextSoundTime(0)
			self:EmitSound("npc/combine_soldier/gear5.wav", 50, 100)
		end
	end
	if CLIENT and self.NextDotsTime and CurTime() >= self.NextDotsTime then
		self.NextDotsTime = CurTime() + 0.5
		self.Dots = dots[#(self.Dots or "")]
	end
end

local col = Color(10, 10, 10, 120)
function SWEP:DrawHUD()
	if self:GetIsWeaponChecking() and self:GetEndCheckTime() ~= 0 then
		self.Dots = self.Dots or ""

		local w = ScrW()
		local h = ScrH()
		local x, y, width, height = w/2-w/10, h/2, w/5, h/15
		draw.RoundedBox(8, x, y, width, height, col)

		local time = self:GetEndCheckTime() - self:GetStartCheckTime()
		local curtime = CurTime() - self:GetStartCheckTime()
		local status = math.Clamp(curtime/time, 0, 1)
		local BarWidth = status * (width - 16)
		local cornerRadius = math.Min(8, BarWidth/3*2 - BarWidth/3*2%2)
		draw.RoundedBox(cornerRadius, x+8, y+8, BarWidth, height-16, Color(0, 0+(status*255), 255-(status*255), 255))

		draw.DrawNonParsedSimpleText(DarkRP.getPhrase("checking_weapons") .. self.Dots, "Trebuchet24", w/2, y + height/2, color_white, 1, 1)
	elseif self:GetOwner():isCP() then
		local tar = self:FindTarget()
		if tar and not darkrp.IsRecentlySearched(tar) then
			darkrp.DrawTokenCost("2", GAMEMODE.Config.policeres_cost_weaponsearch, ScrW()*0.5, ScrH()*0.6)
		end
	end
end

