-- oink.industries
-- lua source: gamemodes/darkrp/entities/weapons/weaponchecker/shared.lua
AddCSLuaFile()

if CLIENT then
    SWEP.PrintName = "Player Searcher"
    SWEP.Slot = 1
    SWEP.SlotPos = 9
    SWEP.DrawAmmo = false
    SWEP.DrawCrosshair = false
end

SWEP.Author = "wilton"
SWEP.Instructions = "Left click player to search"
SWEP.Contact = ""
SWEP.Purpose = ""
SWEP.IsDarkRPWeaponChecker = true

SWEP.ViewModelFOV = 62
SWEP.ViewModelFlip = false
SWEP.AnimPrefix  = "rpg"

SWEP.Spawnable = true
SWEP.AdminOnly = true
SWEP.Category = "DarkRP (Utility)"
SWEP.Primary.ClipSize = -1
SWEP.Primary.DefaultClip = 0
SWEP.Primary.Automatic = false
SWEP.Primary.Ammo = ""

SWEP.Secondary.ClipSize = -1
SWEP.Secondary.DefaultClip = 0
SWEP.Secondary.Automatic = false
SWEP.Secondary.Ammo = ""

function SWEP:Initialize()
    self:SetHoldType("normal")
end

function SWEP:Deploy()
    return true
end

function SWEP:DrawWorldModel() end

function SWEP:PreDrawViewModel(vm)
    return true
end

local nostrip = {
	["inventory"] = true
}

local function GetStrippableWeapons(ent)
	local weps = {}
	for k,v in pairs(ent:GetWeapons()) do
		if not v:IsValid() then continue end
		local class = v:GetClass()

		if table.HasValue(GAMEMODE.Config.DefaultWeapons, class) or table.HasValue(GAMEMODE.Config.AdminWeapons, class) then
			continue
		end

		if GAMEMODE.Config.noStripWeapons[class] || nostrip[string.lower(class)] then 
			continue 
		end

		table.insert(weps, v)
	end
	return weps
end

function SWEP:PrimaryAttack()
    self:SetNextPrimaryFire(CurTime() + 1)

    self:GetOwner():LagCompensation(true)
    local trace = self:GetOwner():GetEyeTrace()
    self:GetOwner():LagCompensation(false)

    if not IsValid(trace.Entity) or not trace.Entity:IsPlayer() or trace.Entity:GetPos():DistToSqr(self:GetOwner():GetPos()) > 10000 then
        return
    end

    if not IsFirstTimePredicted() then return end

    self:EmitSound("npc/combine_soldier/gear5.wav", 50, 100)
	timer.Simple(0.3, function()
    	self:EmitSound("npc/combine_soldier/gear5.wav", 50, 100)
	end)

    local result = {}
    local weps = GetStrippableWeapons(trace.Entity)

	if SERVER then

		local drugs, count = Inventory.GetItemsWithTag(trace.Entity, "drug")
		if count > 0 then
			local format = {}
			local count = 0
			for k, v in pairs(drugs) do
				if !format[v.Name] then
					format[v.Name] = v:GetAmount()
					count = count + 1
				else
					format[v.Name] = format[v.Name] + v:GetAmount() 
				end
			end
			local str = "Found: "
			local count2 = 0
			for k, v in pairs(format) do
				str = str .. v .. "x " .. k
				count2 = count2 + 1
				if count2 < count then
					str = str .. ", "
				end
			end
			DarkRP.NotifyWithID(self.Owner, str, "CP")
		end
    	hook.Call("playerWeaponsChecked", nil, self:GetOwner(), trace.Entity, weps)
	end

	if CLIENT then
		for _, wep in pairs(weps) do
			table.insert(result, wep:GetPrintName() and language.GetPhrase(wep:GetPrintName()) or wep:GetClass())
		end

		result = table.concat(result, ", ")

		if result == "" then
			DarkRP.NotifyWithName("Found no illegal weapons.", "CP")
			return
		end

		DarkRP.NotifyWithName(DarkRP.getPhrase("persons_weapons", trace.Entity:Nick()), "CP")
		if string.len(result) >= 126 then
			local amount = math.ceil(string.len(result) / 126)
			for i = 1, amount, 1 do
				DarkRP.NotifyWithName(string.sub(result, (i-1) * 126, i * 126 - 1), "CP")
			end
		else
			DarkRP.NotifyWithName(result, "CP")
		end
	end
end

function SWEP:Holster()
    return true
end

function SWEP:Fail()
    self:SetHoldType("normal")
end
