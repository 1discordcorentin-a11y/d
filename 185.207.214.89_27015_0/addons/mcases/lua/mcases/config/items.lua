-- oink.industries
-- lua source: addons/mcases/lua/mcases/config/items.lua
--[[
	Donate case
]]

do
	mCases.Items:Add("rub_49")
		:SetName("49 RUB")
		:SetSortIndex(1)
		:SetIcon("battlepass/rewards/coins1.png")
		:SetRarity(2)
		:SetGiver(function(pGiven)
			pGiven:AddIGSFunds(49, "mCases")
		end)

	mCases.Items:Add("rub_100")
		:SetName("100 RUB")
		:SetSortIndex(2)
		:SetIcon("battlepass/rewards/coins1.png")
		:SetRarity(2)
		:SetGiver(function(pGiven)
			pGiven:AddIGSFunds(100, "mCases")
		end)

	mCases.Items:Add("rub_340")
		:SetName("340 RUB")
		:SetSortIndex(3)
		:SetIcon("battlepass/rewards/coins2.png")
		:SetRarity(2)
		:SetGiver(function(pGiven)
			pGiven:AddIGSFunds(340, "mCases")
		end)

	mCases.Items:Add("rub_550")
		:SetName("550 RUB")
		:SetSortIndex(4)
		:SetIcon("battlepass/rewards/coins2.png")
		:SetRarity(3)
		:SetGiver(function(pGiven)
			pGiven:AddIGSFunds(550, "mCases")
		end)

	mCases.Items:Add("rub_869")
		:SetName("869 RUB")
		:SetSortIndex(5)
		:SetIcon("battlepass/rewards/coins3.png")
		:SetRarity(4)
		:SetGiver(function(pGiven)
			pGiven:AddIGSFunds(869, "mCases")
		end)

	mCases.Items:Add("rub_1999")
		:SetName("1999 RUB")
		:SetSortIndex(6)
		:SetIcon("battlepass/rewards/coins4.png")
		:SetRarity(5)
		:SetGiver(function(pGiven)
			pGiven:AddIGSFunds(1999, "mCases")
		end)

	mCases.Items:Add("rub_5000")
		:SetName("5000 RUB")
		:SetSortIndex(7)
		:SetIcon("battlepass/rewards/coins5.png")
		:SetRarity(5)
		:SetGiver(function(pGiven)
			pGiven:AddIGSFunds(5000, "mCases")
		end)
end

--[[
	Daily case
]]

do
	mCases.Items:Add("rub_150")
		:SetName("150 RUB")
		:SetSortIndex(1)
		:SetIcon("battlepass/rewards/coins2.png")
		:SetRarity(5)
		:SetGiver(function(pGiven)
			pGiven:AddIGSFunds(150, "mCases")
		end)

	mCases.Items:Add("rub_45")
		:SetName("45 RUB")
		:SetSortIndex(2)
		:SetIcon("battlepass/rewards/coins1.png")
		:SetRarity(4)
		:SetGiver(function(pGiven)
			pGiven:AddIGSFunds(45, "mCases")
		end)

	mCases.Items:Add("ingame_50k")
		:SetName("$50,000")
		:SetSortIndex(3)
		:SetIcon("battlepass/rewards/money.png")
		:SetRarity(3)
		:SetGiver(function(pGiven)
			pGiven:AddMoney(50000)
			IGS.Notify(pGiven, "Вам начислено $50,000")
		end)

	mCases.Items:Add("ingame_25k")
		:SetName("$25,000")
		:SetSortIndex(4)
		:SetIcon("battlepass/rewards/money.png")
		:SetRarity(2)
		:SetGiver(function(pGiven)
			pGiven:AddMoney(25000)
			IGS.Notify(pGiven, "Вам начислено $25,000")
		end)
end

--[[
	All-or-nothing case
]]

do
	mCases.Items:Add("rub_50")
		:SetName("50 RUB")
		:SetSortIndex(1)
		:SetIcon("battlepass/rewards/coins1.png")
		:SetRarity(2)
		:SetGiver(function(pGiven)
			pGiven:AddIGSFunds(50, "mCases")
		end)

	mCases.Items:Add("cowboy")
		:SetName("Ковбойка")
		:SetSortIndex(2)
		:SetIcon("mcases/items/kovboyka.png")
		:SetRarity(5)
		:SetGiver(function(pGiven)
			IGS.AddToInventory(pGiven, "weapon_cowboy", function()
				IGS.Notify(pGiven, "Предмет помещен в донат инвентарь")
			end)
		end)
end

--[[
	Jobs case
]]

do
	mCases.Items:Add("job_minato")
		:SetName("Минато")
		:SetSortIndex(5)
		:SetIcon("mcases/items/job_minato.png")
		:SetRarity(5)
		:SetJob(TEAM_MINATO)
		:SetGiver(function(pGiven)
			mCases.AddClaimedItem(pGiven, "job_minato")
		end)

	mCases.Items:Add("job_rebecca")
		:SetName("Ребекка")
		:SetSortIndex(4)
		:SetIcon("mcases/items/job_rebecca.png")
		:SetRarity(5)
		:SetJob(TEAM_REBECCA)
		:SetGiver(function(pGiven)
			mCases.AddClaimedItem(pGiven, "job_rebecca")
		end)

	mCases.Items:Add("job_chromium")
		:SetName("Хромиум")
		:SetSortIndex(3)
		:SetIcon("mcases/items/job_chromium.png")
		:SetRarity(5)
		:SetJob(TEAM_CHROMIUM)
		:SetGiver(function(pGiven)
			mCases.AddClaimedItem(pGiven, "job_chromium")
		end)

	mCases.Items:Add("ingame_500k")
		:SetName("$500,000")
		:SetSortIndex(1)
		:SetIcon("battlepass/rewards/money.png")
		:SetRarity(2)
		:SetGiver(function(pGiven)
			pGiven:AddMoney(500000)
			IGS.Notify(pGiven, "Вам начислено $500,000")
		end)

	mCases.Items:Add("rub_199")
		:SetName("199 RUB")
		:SetSortIndex(2)
		:SetIcon("battlepass/rewards/coins2.png")
		:SetRarity(3)
		:SetGiver(function(pGiven)
			pGiven:AddIGSFunds(199, "mCases")
		end)
end

--[[
	Weapon case
]]

do
	mCases.Items:Add("weapon_blundergut")
		:SetName("Blundergut")
		:SetSortIndex(3)
		:SetIcon("mcases/items/weapon_blundergut.png")
		:SetRarity(5)
		:SetWeapon("deika_blundergat")
		:SetGiver(function(pGiven)
			mCases.AddClaimedItem(pGiven, "weapon_blundergut")
		end)

	mCases.Items:Add("weapon_shockrifle")
		:SetName("Shock Rifle")
		:SetSortIndex(4)
		:SetIcon("mcases/items/weapon_shockrifle.png")
		:SetRarity(5)
		:SetWeapon("weapon_asmd")
		:SetGiver(function(pGiven)
			mCases.AddClaimedItem(pGiven, "weapon_shockrifle")
		end)

	mCases.Items:Add("weapon_catgun")
		:SetName("Cat Gun")
		:SetSortIndex(5)
		:SetIcon("mcases/items/weapon_catgun.png")
		:SetRarity(5)
		:SetWeapon("weapon_catgun")
		:SetGiver(function(pGiven)
			mCases.AddClaimedItem(pGiven, "weapon_catgun")
		end)

	mCases.Items:Add("ingame_250k")
		:SetName("$250,000")
		:SetSortIndex(1)
		:SetIcon("battlepass/rewards/money.png")
		:SetRarity(2)
		:SetGiver(function(pGiven)
			pGiven:AddMoney(250000)
			IGS.Notify(pGiven, "Вам начислено $250,000")
		end)

	mCases.Items:Add("rub_145")
		:SetName("145 RUB")
		:SetSortIndex(2)
		:SetIcon("battlepass/rewards/coins2.png")
		:SetRarity(3)
		:SetGiver(function(pGiven)
			pGiven:AddIGSFunds(145, "mCases")
		end)
end

--[[
	Rank case
]]

do
	mCases.Items:Add("rank_vip_90d")
		:SetName("VIP 30 Д")
		:SetSortIndex(1)
		:SetDescription([[
			Привилегия для нормисов:
			⠀⠀* Не смешное чувство юмора
			⠀⠀* Повышенная агрессия
			⠀⠀* Запоры
		]])
		:SetIcon("mrp_donate/items/vip.png")
		:SetRarity(1)
		:SetGiver(function(pGiven)
			IGS.AddToInventory(pGiven, "vip_tri_mesyaca", function()
				IGS.Notify(pGiven, "Предмет помещен в донат инвентарь")
			end)
		end)

	mCases.Items:Add("rank_vip")
		:SetName("VIP")
		:SetSortIndex(2)
		:SetIcon("mrp_donate/items/vip.png")
		:SetRarity(1)
		:SetGiver(function(pGiven)
			IGS.AddToInventory(pGiven, "vip_perma", function()
				IGS.Notify(pGiven, "Предмет помещен в донат инвентарь")
			end)
		end)

	mCases.Items:Add("rank_dmoderator_90d")
		:SetName("Moderator 30 Д")
		:SetSortIndex(3)
		:SetIcon("mrp_donate/items/moder.png")
		:SetRarity(1)
		:SetGiver(function(pGiven)
			IGS.AddToInventory(pGiven, "DModerator_tri_mesyaca", function()
				IGS.Notify(pGiven, "Предмет помещен в донат инвентарь")
			end)
		end)

	mCases.Items:Add("rank_dmoderator")
		:SetName("Moderator")
		:SetSortIndex(4)
		:SetIcon("mrp_donate/items/moder.png")
		:SetRarity(1)
		:SetGiver(function(pGiven)
			IGS.AddToInventory(pGiven, "DModerator_perma", function()
				IGS.Notify(pGiven, "Предмет помещен в донат инвентарь")
			end)
		end)

	mCases.Items:Add("rank_dadmin_90d")
		:SetName("DAdmin 30 Д")
		:SetSortIndex(5)
		:SetIcon("mrp_donate/items/admin.png")
		:SetRarity(2)
		:SetGiver(function(pGiven)
			IGS.AddToInventory(pGiven, "DAdmin_tri_mesyaca", function()
				IGS.Notify(pGiven, "Предмет помещен в донат инвентарь")
			end)
		end)

	mCases.Items:Add("rank_dadmin")
		:SetName("DAdmin")
		:SetSortIndex(6)
		:SetIcon("mrp_donate/items/admin.png")
		:SetRarity(2)
		:SetGiver(function(pGiven)
			IGS.AddToInventory(pGiven, "DAdmin_perma", function()
				IGS.Notify(pGiven, "Предмет помещен в донат инвентарь")
			end)
		end)

	mCases.Items:Add("rank_dsadmin_90d")
		:SetName("DSAdmin 30 Д")
		:SetSortIndex(7)
		:SetIcon("mrp_donate/items/sadmin.png")
		:SetRarity(3)
		:SetGiver(function(pGiven)
			IGS.AddToInventory(pGiven, "DSAdmin_tri_mesyaca", function()
				IGS.Notify(pGiven, "Предмет помещен в донат инвентарь")
			end)
		end)

	mCases.Items:Add("rank_dsadmin")
		:SetName("DSAdmin")
		:SetSortIndex(8)
		:SetIcon("mrp_donate/items/sadmin.png")
		:SetRarity(3)
		:SetGiver(function(pGiven)
			IGS.AddToInventory(pGiven, "DSAdmin_perma", function()
				IGS.Notify(pGiven, "Предмет помещен в донат инвентарь")
			end)
		end)

	mCases.Items:Add("rank_curator_90d")
		:SetName("Curator 30 Д")
		:SetSortIndex(9)
		:SetIcon("mrp_donate/items/curator.png")
		:SetRarity(3)
		:SetGiver(function(pGiven)
			IGS.AddToInventory(pGiven, "Curator_tri_mesyaca", function()
				IGS.Notify(pGiven, "Предмет помещен в донат инвентарь")
			end)
		end)

	mCases.Items:Add("rank_curator")
		:SetName("Curator")
		:SetSortIndex(10)
		:SetIcon("mrp_donate/items/curator.png")
		:SetRarity(3)
		:SetGiver(function(pGiven)
			IGS.AddToInventory(pGiven, "Curator_perma", function()
				IGS.Notify(pGiven, "Предмет помещен в донат инвентарь")
			end)
		end)

	mCases.Items:Add("rank_sponsor_90d")
		:SetName("Sponsor 30 Д")
		:SetSortIndex(11)
		:SetIcon("mrp_donate/items/sponsor.png")
		:SetRarity(4)
		:SetGiver(function(pGiven)
			IGS.AddToInventory(pGiven, "Sponsor_tri_mesyaca", function()
				IGS.Notify(pGiven, "Предмет помещен в донат инвентарь")
			end)
		end)

	mCases.Items:Add("rank_sponsor")
		:SetName("Sponsor")
		:SetSortIndex(12)
		:SetIcon("mrp_donate/items/sponsor.png")
		:SetRarity(4)
		:SetGiver(function(pGiven)
			IGS.AddToInventory(pGiven, "Sponsor_perma", function()
				IGS.Notify(pGiven, "Предмет помещен в донат инвентарь")
			end)
		end)

	mCases.Items:Add("rank_superadmin")
		:SetName("SuperAdmin")
		:SetSortIndex(13)
		:SetIcon("mrp_donate/items/superadmin.png")
		:SetRarity(5)
		:SetGiver(function(pGiven)
			IGS.AddToInventory(pGiven, "console_server", function()
				IGS.Notify(pGiven, "Предмет помещен в донат инвентарь")
			end)
		end)
end
