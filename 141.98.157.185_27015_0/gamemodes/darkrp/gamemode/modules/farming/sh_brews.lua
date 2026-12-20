-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/farming/sh_brews.lua
Brews = Brews || {}

local function GiveHealth(amt)	
	return function(ply) 
		local new_health = math.Clamp(ply:Health() + amt, 0, 120)
		ply:SetHealth(new_health) 
	end
end

local function GiveArmor(amt)	
	return function(ply) 
		local new_armor = math.Clamp(ply:Armor() + amt, 0, 120)
		ply:SetArmor(new_armor) 
	end
end

local function GiveSpeed(amt)
	return function(ply)
		if ply.SpeedBrewed then return end
		ply.SpeedBrewed = true
		ply:SetRunSpeed(ply:GetRunSpeed() + 10)
	end
end

if SERVER then
	util.AddNetworkString('Brew.ScreenEffect')
	hook.Add("DarkRP.SpeedsReset", "Brews.SpeedReset", function(ply)
		ply.SpeedBrewed = nil
	end)
end

local function GiveEffect(id)
	return function(ply)
		net.Start('Brew.ScreenEffect')
			net.WriteUInt(id, 4)
		net.Send(ply)
	end
end

local function HackphoneCooldown()
	return function(ply)
		local hackphone = ply:GetWeapon('weapon_hack_phone')
		if IsValid(hackphone) then
			hackphone.NextCrack = CurTime()
			net.Start('HackPhone')
				net.WriteUInt(1, 6)
			net.Send(ply)
		end
	end
end

local function CanHackphoneBrew()
	return function(ply)
		local hackphone = ply:GetWeapon('weapon_hack_phone')
		if IsValid(hackphone) && hackphone.NextCrack && CurTime() < hackphone.NextCrack then
			return true
		end
		if CLIENT then
			Cloud.Notify("You do not have a current cooldown.")
		else
			Cloud.Notify(ply, "You do not have a current cooldown.")
		end
		return false
	end
end

local mdl = 'models/props_junk/popcan01a.mdl'
Brews.All = {
	["10_health"] = {model=mdl, name="+20 Health", color=Color(255, 55, 55), price=500, rarity=Loot.RARE, time=5, func=GiveHealth(20)},
	["10_armor"] = {model=mdl, name="+20 Armor", color=Color(55, 102, 255), price=5000, rarity=Loot.RARE, time=5, func=GiveArmor(20)},
	["10_speed"] = {model=mdl, name="+10 Speed", color=Color(255, 145, 055), price=5000, rarity=Loot.RARE, time=5, func=GiveSpeed(20)},
	["guinness"] = {model=mdl, name="Guinness", color=Color(54, 52, 51), price=5000, rarity=Loot.RARE, time=2, func=GiveEffect(1)},
	["thc_lean"] = {model=mdl, name="THC Lean", color=Color(202, 35, 147), price=5000, rarity=Loot.RARE, time=2, func=GiveEffect(2)},
	["hackphone_cooldown"] = {model=mdl, name="Hackphone Cooldown", color=Color(35, 202, 118), price=5000, rarity=Loot.RARE, time=3, func=HackphoneCooldown(), can=CanHackphoneBrew()},
	// disguise brew			
}

Crafting.RegisterRecipe("10_health", {
	["acai_berries"] = 1,
	["rice_plant"] = 10,
	["wheat_plant"] = 5,
	["cranberries"] = 3,
	["skull"] = 1,
}, "+20 Health Brew", "Gives +20 health, with max health of 120.", "brew", "10_health", mdl, "Brews")

Crafting.RegisterRecipe("10_armor", {
	["mutant_brain"] = 1,
	["sugar_plant"] = 10,
	["raspberries"] = 5,
	["spine"] = 1,
}, "+20 Armor Brew", "Gives +20 armor, with max armor of 120.", "brew", "10_armor", mdl, "Brews")

Crafting.RegisterRecipe("10_speed", {
	["slug"] = 2,
	["sugar_plant"] = 10,
	["wheat_plant"] = 5,
	["goji_berries"] = 1
}, "+10 Speed Brew", "Gives +10 speed, does not stack.", "brew", "10_speed", mdl, "Brews")

Crafting.RegisterRecipe("guinness", {
	["potato_plant"] = 3,
	["bronze_ore"] = 1,
}, "Guinness", "Drink in moderation.", "brew", "guinness", mdl, "Brews")

Crafting.RegisterRecipe("thc_lean", {
	["sugar_plant"] = 1,
	["wheat_plant"] = 2,
	["plastic"] = 1,
}, "THC Lean", "What the rich kids in residential drink.", "brew", "thc_lean", mdl, "Brews")

Crafting.RegisterRecipe("hackphone_cooldown", {
	["mutated_plant"] = 1,
	["slug"] = 1,
	["acai_berries"] = 5,
	["potato_plant"] = 10,
	["plastic"] = 5,
}, "X Hackphone Cooldown", "Removes current hackphone cooldown.", "brew", "hackphone_cooldown", mdl, "Brews")

function Brews.GetById(id)
	for k, v in pairs(Brews.All) do
		if v.id == id then
			return v
		end
	end
end

local count = 0
for k, v in pairs(Brews.All) do
	v.id = count
	count = count + 1
end

local function UseFunc(self, ply)
	if Brews.All[self.Class] then
		local given_wep = ply:Give(self.Entity, true)
		ply:SetNetVar('CurrentBrew', Brews.All[self.Class].id)
	end
end

local item = { 
	Name = "Brew",
	Description = "Brew",
	Class = "brew",
	Model = mdl,
	Stackable = false,
	MaxStack = 1,
	Entity = "brew", 
	CanUse = false,
	Tag = "brew",
	Base = "base_commodity",
	Variations = Brews.All,
	CanUse = true,
	Use = UseFunc,
	ShouldSave = true 
}
Inventory.RegisterItem(item) 

if SERVER && Cloud.TestMode then
	QA.Command('give_brew', function(ply, args)
		Inventory.AddItem(ply, "brew", 1, args[1], mdl)
	end, "Adds the selected brew to your inventory.", {
		category = "Crafting",
		args = {
			{
				name = "brew_id",
				type = "list",
				description = "Brew variation to give",
				getOptions = function()
					local options = {}
					for brew_id in pairs(Brews.All || {}) do
						table.insert(options, {label = brew_id, value = brew_id})
					end
					table.sort(options, function(a, b)
						return string.lower(a.label) < string.lower(b.label)
					end)
					return options
				end,
			},
		},
	})
end
