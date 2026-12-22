-- oink.industries
-- lua source: addons/battlepass/lua/battlepass/config/types.lua
local RANDOM_CRAFTS_POOL = {
	"Рюко Матой",
	"Уолтер Вайт",
	"Гантелька",
	"Рио",
	"Набор анимаций",
	"BigBabyTape",
	"Spacesuit",
	"Девочка зайка",
	"Адам",
	"Сочная блондинка",
	"Snoop Dogg",
	"Набор организации Тень",
	"Джейсон"
}

local RANDOM_SKINS_POOL = {
	"Дьяволица",
	"Девочка-космос",
	"Демон",
	"Killua",
	"JoJo",
	"Соник",
	"Танос",
	"Tatsumaki",
	"Вайфу",
	"Фурри",
	"Мистер икс",
	"Рошан",
	"Power",
	"Человек-бензопила"
}

function BATTLEPASS.RewardNeedsIGS(pl, source, count)
	if source == "igs_currency" or source == "igs_tool" then return true end
	local pool = source == "mcrafts_random_craft" and RANDOM_CRAFTS_POOL
		or source == "mcrafts_random_skin" and RANDOM_SKINS_POOL
	if not pool then return false end
	local remaining = count or 1
	local seen = {}

	for _, name in ipairs(pool) do
		local id = BATTLEPASS.GetMCraftsItem(name)
		if id ~= nil and not seen[id] and not pl:HasMCraftsItem(id) then
			seen[id] = true
			remaining = remaining - 1
			if remaining <= 0 then return false end
		end
	end
	return true
end

function BATTLEPASS.RewardsNeedIGS(pl, firstLevel, lastLevel, premiumOnly)
	local counts = {}
	for level = firstLevel, lastLevel do
		local rewards = BATTLEPASS.Generated.rewards[level] or {}
		for track = premiumOnly and 2 or 1, (premiumOnly or pl:GetBPPremium()) and 2 or 1 do
			local reward = rewards[track]
			if reward then
				counts[reward.source] = (counts[reward.source] or 0) + 1
				if BATTLEPASS.RewardNeedsIGS(pl, reward.source, counts[reward.source]) then return true end
			end
		end
	end
	return false
end

BATTLEPASS.Types:AddType("sup_currency")
	:SetFormat("%s долларов")
	:SetThousands(true)
	:SetCurrency(true)
	:SetComma(true)
	:SetIcon("battlepass/rewards/money.png")
	:SetRetriever(function(amount)
		return true, amount
	end)
	:SetGiver(function(pl, amount)
		pl:AddMoney(amount)
	end)

BATTLEPASS.Types:AddType("mcrafts_anim")
	:SetIcon("battlepass/rewards/anim.png")
	:SetRetriever(BATTLEPASS.GetMCraftsItem)
	:SetGiver(function(pl, item)
		local id = BATTLEPASS.GetMCraftsItem(item)
		pl:GiveMCraftsItem(id)
	end)

BATTLEPASS.Types:AddType("mcrafts_job")
	:SetFormat("Профессия %q")
	:SetIcon("battlepass/rewards/job.png")
	:SetRetriever(BATTLEPASS.GetMCraftsItem)
	:SetGiver(function(pl, item)
		local id = BATTLEPASS.GetMCraftsItem(item)
		pl:GiveMCraftsItem(id)
	end)

BATTLEPASS.Types:AddType("mcrafts_skin")
	:SetFormat("Скин %q")
	:SetIcon("battlepass/rewards/skin.png")
	:SetRetriever(BATTLEPASS.GetMCraftsItem)
	:SetGiver(function(pl, item)
		local id = BATTLEPASS.GetMCraftsItem(item)
		pl:GiveMCraftsItem(id)
	end)

BATTLEPASS.Types:AddType("mcrafts_random_craft")
	:SetFormat("Случайный крафт")
	:SetIcon("battlepass/rewards/job.png")
	:SetRetriever(BATTLEPASS.GetMCraftsItem)
	:SetGiver(function(pl)
		local poolIds = {}
		for _, name in ipairs(RANDOM_CRAFTS_POOL) do
			local id = BATTLEPASS.GetMCraftsItem(name)
			if id ~= nil then
				poolIds[id] = true
			end
		end

		local inventory = pl:GetNetVar('PlayerCraftsInventory')
		if inventory then
			for id in inventory:GetUIDIterator( ) do
				if poolIds[id] ~= nil then
					poolIds[id] = nil
				end
			end
		end

		if next( poolIds ) == nil then
			pl:AddIGSFunds(300, "BATTLEPASS REFUND")
			pl:ChatPrint("У вас уже есть все скины, поэтому мы выдали вам компенсацию в размере 300 рублей")
		else
			local _, random = table.Random(poolIds)
			pl:GiveMCraftsItem(random)
			pl:ChatPrint(string.format("Вы получили %s, поздравляем!", MCrafts.GetById( random ).name))
		end
	end)

BATTLEPASS.Types:AddType("mcrafts_random_skin")
	:SetFormat("Случайный лимит. скин")
	:SetIcon("battlepass/rewards/skin.png")
	:SetRetriever(BATTLEPASS.GetMCraftsItem)
	:SetGiver(function(pl)
		local poolIds = {}
		for _, name in ipairs(RANDOM_SKINS_POOL) do
			local id = BATTLEPASS.GetMCraftsItem(name)
			if id ~= nil then
				poolIds[id] = true
			end
		end

		local inventory = pl:GetNetVar('PlayerCraftsInventory')
		if inventory then
			for id in inventory:GetUIDIterator( ) do
				if poolIds[id] ~= nil then
					poolIds[id] = nil
				end
			end
		end

		if next( poolIds ) == nil then
			pl:AddIGSFunds(300, "BATTLEPASS REFUND")
			pl:ChatPrint("У вас уже есть все скины, поэтому мы выдали вам компенсацию в размере 300 рублей")
		else
			local _, random = table.Random(poolIds)
			pl:GiveMCraftsItem(random)
			pl:ChatPrint(string.format("Вы получили %s, поздравляем!", MCrafts.GetById( random ).name))
		end
	end)

BATTLEPASS.Types:AddType("mcrafts_pet")
	:SetFormat("Питомец %q")
	:SetIcon("battlepass/rewards/pet.png")
	:SetRetriever(BATTLEPASS.GetMCraftsItem)
	:SetGiver(function(pl, item)
		local id = BATTLEPASS.GetMCraftsItem(item)
		pl:GiveMCraftsItem(id)
	end)

BATTLEPASS.Types:AddType("igs_currency")
	:SetFormat("%s донат рублей")
	:SetCurrency(true)
	:SetComma(true)
	:SetIcon("battlepass/rewards/coins.png")
	:SetRetriever(function(amount)
		return true, amount
	end)
	:SetGiver(function(pl, amount)
		pl:AddIGSFunds(amount, "BATTLEPASS REWARD")
	end)

BATTLEPASS.Types:AddType("igs_tool")
	:SetNameParam("name")
	:SetIcon("battlepass/rewards/tool.png")
	:SetRetriever(BATTLEPASS.GetIGSItem)
	:SetGiver(function(pl, item)
		IGS.AddToInventory(pl, item)
	end)

BATTLEPASS.Types:AddType("igs_passive")
	:SetNameParam("name")
	:SetIcon("battlepass/rewards/passive.png")
	:SetRetriever(BATTLEPASS.GetIGSItem)
	:SetGiver(function(pl, item)
		IGS.AddToInventory(pl, item)
	end)

BATTLEPASS.Types:AddType("igs_weapon")
	:SetNameParam("name")
	:SetIcon("battlepass/rewards/weapon.png")
	:SetRetriever(BATTLEPASS.GetIGSItem)
	:SetGiver(function(pl, item)
		IGS.AddToInventory(pl, item)
	end)

BATTLEPASS.Types:AddType("igs_knife")
	:SetNameParam("name")
	:SetIcon("battlepass/rewards/knife.png")
	:SetRetriever(BATTLEPASS.GetIGSItem)
	:SetGiver(function(pl, item)
		IGS.AddToInventory(pl, item)
	end)

