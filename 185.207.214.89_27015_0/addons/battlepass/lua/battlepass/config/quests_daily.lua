-- oink.industries
-- lua source: addons/battlepass/lua/battlepass/config/quests_daily.lua
BATTLEPASS.Quests:AddDaily("play")
	:SetDescription("Проведите без перерыва %s часов игры на сервере")
	:SetGoal({1, 6})
	:SetInit(function(self, goal)
		local name = self:GetName()

		BATTLEPASS.Quests.Data[name] = BATTLEPASS.Quests.Data[name] or {
			Progress = {},
			Completed = {}
		}

		timer.Create(string.format("BATTLEPASS[%s]", name), 60, 0, function()
			for _, pl in ipairs(player.GetHumans()) do
				local steamId = pl:SteamID()

				if BATTLEPASS.Quests.Data[name].Completed[steamId] then
					continue
				end

				BATTLEPASS.Quests.Data[name].Progress[steamId] = (BATTLEPASS.Quests.Data[name].Progress[steamId] or 0) + (60 / 3600)

				BATTLEPASS.CheckComplete(pl, name)
				BATTLEPASS.SyncProgress(pl)
			end
		end)
	end)
	:SetHooks(function(self, goal)
		local name = self:GetName()
		local tag = string.format("BATTLEPASS[%s]", name)

		hook.Add("PlayerDisconnected", tag, function(pl)
			local steamId = pl:SteamID()

			if BATTLEPASS.Quests.Data[name].Progress[steamId] then
				BATTLEPASS.Quests.Data[name].Progress[steamId] = nil
			end
		end)
	end)

BATTLEPASS.Quests:AddDaily("play_police")
	:SetDescription("Проведите без перерыва %s часов играя за госпрофессию")
	:SetGoal({1, 6})
	:SetInit(function(self, goal)
		local name = self:GetName()

		BATTLEPASS.Quests.Data[name] = BATTLEPASS.Quests.Data[name] or {
			Progress = {},
			Completed = {}
		}

		timer.Create(string.format("BATTLEPASS[%s]", name), 60, 0, function()
			for _, pl in ipairs(player.GetHumans()) do
				if not pl:IsCP() then
					continue
				end

				local steamId = pl:SteamID()
				if BATTLEPASS.Quests.Data[name].Completed[steamId] then
					continue
				end

				BATTLEPASS.Quests.Data[name].Progress[steamId] = (BATTLEPASS.Quests.Data[name].Progress[steamId] or 0) + (60 / 3600)

				BATTLEPASS.CheckComplete(pl, name)
				BATTLEPASS.SyncProgress(pl)
			end
		end)
	end)
	:SetHooks(function(self, goal)
		local name = self:GetName()
		local tag = string.format("BATTLEPASS[%s]", name)

		hook.Add("OnPlayerChangedTeam", tag, function(pl, old, new)
			local steamId = pl:SteamID()

			if BATTLEPASS.Quests.Data[name].Completed[steamId] then
				return
			end

			if pl:IsCP() then
				if not BATTLEPASS.Quests.Data[name].Progress[steamId] then
					BATTLEPASS.Quests.Data[name].Progress[steamId] = 0
					BATTLEPASS.SyncProgress(pl)
				end
			else
				if BATTLEPASS.Quests.Data[name].Progress[steamId] then
					BATTLEPASS.Quests.Data[name].Progress[steamId] = nil
					BATTLEPASS.SyncProgress(pl)
				end
			end
		end)

		hook.Add("PlayerDisconnected", tag, function(pl)
			local steamId = pl:SteamID()

			if BATTLEPASS.Quests.Data[name].Progress[steamId] then
				BATTLEPASS.Quests.Data[name].Progress[steamId] = nil
			end
		end)
	end)

BATTLEPASS.Quests:AddDaily("play_criminal")
	:SetDescription("Проведите без перерыва %s часов играя за криминальную профессию")
	:SetGoal({1, 6})
	:SetInit(function(self, goal)
		local name = self:GetName()

		BATTLEPASS.Quests.Data[name] = BATTLEPASS.Quests.Data[name] or {
			Progress = {},
			Completed = {}
		}

		timer.Create(string.format("BATTLEPASS[%s]", name), 60, 0, function()
			for _, pl in ipairs(player.GetHumans()) do
				if rp.teams[pl:Team()].category ~= "Криминальные профессии" then
					continue
				end

				local steamId = pl:SteamID()
				if BATTLEPASS.Quests.Data[name].Completed[steamId] then
					continue
				end

				BATTLEPASS.Quests.Data[name].Progress[steamId] = (BATTLEPASS.Quests.Data[name].Progress[steamId] or 0) + (60 / 3600)

				BATTLEPASS.CheckComplete(pl, name)
				BATTLEPASS.SyncProgress(pl)
			end
		end)
	end)
	:SetHooks(function(self, goal)
		local name = self:GetName()
		local tag = string.format("BATTLEPASS[%s]", name)

		hook.Add("OnPlayerChangedTeam", tag, function(pl, old, new)
			local steamId = pl:SteamID()

			if BATTLEPASS.Quests.Data[name].Completed[steamId] then
				return
			end

			if rp.teams[pl:Team()].category == "Криминальные профессии" then
				if not BATTLEPASS.Quests.Data[name].Progress[steamId] then
					BATTLEPASS.Quests.Data[name].Progress[steamId] = 0
					BATTLEPASS.SyncProgress(pl)
				end
			else
				if BATTLEPASS.Quests.Data[name].Progress[steamId] then
					BATTLEPASS.Quests.Data[name].Progress[steamId] = nil
					BATTLEPASS.SyncProgress(pl)
				end
			end
		end)

		hook.Add("PlayerDisconnected", tag, function(pl)
			local steamId = pl:SteamID()
			if BATTLEPASS.Quests.Data[name].Progress[steamId] then
				BATTLEPASS.Quests.Data[name].Progress[steamId] = nil
			end
		end)
	end)

BATTLEPASS.Quests:AddDaily("start_lottery")
	:SetDescription("Запустите лотерею %s раз играя на профессии Мэра")
	:SetGoal({10, 20})
	:SetInit(function(self, goal)
		local name = self:GetName()

		BATTLEPASS.Quests.Data[name] = BATTLEPASS.Quests.Data[name] or {
			Progress = {},
			Completed = {}
		}
	end)
	:SetHooks(function(self, goal)
		local name = self:GetName()

		hook.Add("lotteryStarted", string.format("BATTLEPASS[%s]", name), function(pl)
			local steamId = pl:SteamID()
			if BATTLEPASS.Quests.Data[name].Completed[steamId] then
				return
			end

			BATTLEPASS.Quests.Data[name].Progress[steamId] = (BATTLEPASS.Quests.Data[name].Progress[steamId] or 0) + 1

			BATTLEPASS.CheckComplete(pl, name)
			BATTLEPASS.SyncProgress(pl)
		end)
	end)

BATTLEPASS.Quests:AddDaily("start_lockdown")
	:SetDescription("Запустите комендантский час %s раз играя на профессии Мэра")
	:SetGoal({1, 3})
	:SetInit(function(self, goal)
		local name = self:GetName()

		BATTLEPASS.Quests.Data[name] = BATTLEPASS.Quests.Data[name] or {
			Progress = {},
			Completed = {}
		}
	end)
	:SetHooks(function(self, goal)
		local name = self:GetName()

		hook.Add("LockdownStarted", string.format("BATTLEPASS[%s]", name), function(pl)
			local steamId = pl:SteamID()
			if BATTLEPASS.Quests.Data[name].Completed[steamId] then
				return
			end

			BATTLEPASS.Quests.Data[name].Progress[steamId] = (BATTLEPASS.Quests.Data[name].Progress[steamId] or 0) + 1

			BATTLEPASS.CheckComplete(pl, name)
			BATTLEPASS.SyncProgress(pl)
		end)
	end)

-- gamemode should be modified with hook
-- gamemodes/darkrp/gamemode/core/player/government/mayor/commands_sv.lua
BATTLEPASS.Quests:AddDaily("give_license")
	:SetDescription("Выдайте игрокам лицензию %s раз играя на профессии Мэра")
	:SetGoal({10, 20})
	:SetInit(function(self, goal)
		local name = self:GetName()

		BATTLEPASS.Quests.Data[name] = BATTLEPASS.Quests.Data[name] or {
			Progress = {},
			Completed = {}
		}
	end)
	:SetHooks(function(self, goal)
		local name = self:GetName()

		hook.Add("PlayerGaveLicense", string.format("BATTLEPASS[%s]", name), function(pl)
			local steamId = pl:SteamID()
			if BATTLEPASS.Quests.Data[name].Completed[steamId] then
				return
			end

			BATTLEPASS.Quests.Data[name].Progress[steamId] = (BATTLEPASS.Quests.Data[name].Progress[steamId] or 0) + 1

			BATTLEPASS.CheckComplete(pl, name)
			BATTLEPASS.SyncProgress(pl)
		end)
	end)

-- gamemode should be modified with hook
-- gamemodes/darkrp/gamemode/core/player/government/mayor/commands_sv.lua
BATTLEPASS.Quests:AddDaily("get_license")
	:SetDescription("Получите лицензию у Мэра %s раз")
	:SetGoal({10, 15})
	:SetInit(function(self, goal)
		local name = self:GetName()

		BATTLEPASS.Quests.Data[name] = BATTLEPASS.Quests.Data[name] or {
			Progress = {},
			Completed = {}
		}
	end)
	:SetHooks(function(self, goal)
		local name = self:GetName()

		hook.Add("PlayerGaveLicense", string.format("BATTLEPASS[%s]", name), function(pl, target)
			local steamId = target:SteamID()
			if BATTLEPASS.Quests.Data[name].Completed[steamId] then
				return
			end

			BATTLEPASS.Quests.Data[name].Progress[steamId] = (BATTLEPASS.Quests.Data[name].Progress[steamId] or 0) + 1

			BATTLEPASS.CheckComplete(target, name)
			BATTLEPASS.SyncProgress(target)
		end)
	end)

BATTLEPASS.Quests:AddDaily("buy_shipments")
	:SetDescription("Продайте %s коробок с любым оружием играя за торговца оружием")
	:SetGoal({10, 30})
	:SetInit(function(self, goal)
		local name = self:GetName()

		BATTLEPASS.Quests.Data[name] = BATTLEPASS.Quests.Data[name] or {
			Progress = {},
			Completed = {}
		}
	end)
	:SetHooks(function(self, goal)
		local name = self:GetName()

		hook.Add("playerBoughtShipment", string.format("BATTLEPASS[%s]", name), function(pl, shipment)
			if pl:Team() ~= TEAM_GUN or not shipment.allowed[TEAM_GUN] then
				return
			end

			local steamId = pl:SteamID()
			if BATTLEPASS.Quests.Data[name].Completed[steamId] then
				return
			end

			BATTLEPASS.Quests.Data[name].Progress[steamId] = (BATTLEPASS.Quests.Data[name].Progress[steamId] or 0) + 1

			BATTLEPASS.CheckComplete(pl, name)
			BATTLEPASS.SyncProgress(pl)
		end)
	end)

BATTLEPASS.Quests:AddDaily("arrest")
	:SetDescription("Арестуйте %s игроков играя за любую госпрофесию")
	:SetGoal({10, 15})
	:SetInit(function(self, goal)
		local name = self:GetName()

		BATTLEPASS.Quests.Data[name] = BATTLEPASS.Quests.Data[name] or {
			Progress = {},
			Completed = {}
		}
	end)
	:SetHooks(function(self, goal)
		local name = self:GetName()

		hook.Add("PlayerArrested", string.format("BATTLEPASS[%s]", name), function(target, pl)
			if not IsValid(pl) then
				return
			end

			local steamId = pl:SteamID()
			if BATTLEPASS.Quests.Data[name].Completed[steamId] then
				return
			end

			BATTLEPASS.Quests.Data[name].Progress[steamId] = (BATTLEPASS.Quests.Data[name].Progress[steamId] or 0) + 1

			BATTLEPASS.CheckComplete(pl, name)
			BATTLEPASS.SyncProgress(pl)
		end)
	end)

BATTLEPASS.Quests:AddDaily("be_arrested")
	:SetDescription("Попадите в тюрьму %s раз")
	:SetGoal({10, 15})
	:SetInit(function(self, goal)
		local name = self:GetName()

		BATTLEPASS.Quests.Data[name] = BATTLEPASS.Quests.Data[name] or {
			Progress = {},
			Completed = {}
		}
	end)
	:SetHooks(function(self, goal)
		local name = self:GetName()

		hook.Add("PlayerArrested", string.format("BATTLEPASS[%s]", name), function(pl, police)
			if not IsValid(police) then
				return
			end

			local steamId = pl:SteamID()
			if BATTLEPASS.Quests.Data[name].Completed[steamId] then
				return
			end

			BATTLEPASS.Quests.Data[name].Progress[steamId] = (BATTLEPASS.Quests.Data[name].Progress[steamId] or 0) + 1

			BATTLEPASS.CheckComplete(pl, name)
			BATTLEPASS.SyncProgress(pl)
		end)
	end)

-- system should be modified with hook
-- addons/rp_methsystem/lua/entities/eml_buyer/init.lua
BATTLEPASS.Quests:AddDaily("sell_meth")
	:SetDescription("Продайте метамфетамин %s раз")
	:SetGoal({2, 3})
	:SetInit(function(self, goal)
		local name = self:GetName()

		BATTLEPASS.Quests.Data[name] = BATTLEPASS.Quests.Data[name] or {
			Progress = {},
			Completed = {}
		}
	end)
	:SetHooks(function(self, goal)
		local name = self:GetName()

		hook.Add("PlayerSoldMeth", string.format("BATTLEPASS[%s]", name), function(pl)
			local steamId = pl:SteamID()
			if BATTLEPASS.Quests.Data[name].Completed[steamId] then
				return
			end

			BATTLEPASS.Quests.Data[name].Progress[steamId] = (BATTLEPASS.Quests.Data[name].Progress[steamId] or 0) + 1

			BATTLEPASS.CheckComplete(pl, name)
			BATTLEPASS.SyncProgress(pl)
		end)
	end)

BATTLEPASS.Quests:AddDaily("sell_vape")
	:SetDescription("Продайте %s любых вейпов за торговца вейпами")
	:SetGoal({5, 15})
	:SetInit(function(self, goal)
		local name = self:GetName()

		BATTLEPASS.Quests.Data[name] = BATTLEPASS.Quests.Data[name] or {
			Progress = {},
			Completed = {}
		}
	end)
	:SetHooks(function(self, goal)
		local name = self:GetName()

		hook.Add("playerBoughtShipment", string.format("BATTLEPASS[%s]", name), function(pl, tbl)
			if not string.find(tbl.entity, "vape") then
				return
			end

			local steamId = pl:SteamID()
			if BATTLEPASS.Quests.Data[name].Completed[steamId] then
				return
			end

			BATTLEPASS.Quests.Data[name].Progress[steamId] = (BATTLEPASS.Quests.Data[name].Progress[steamId] or 0) + 1

			BATTLEPASS.CheckComplete(pl, name)
			BATTLEPASS.SyncProgress(pl)
		end)
	end)

--[[ BATTLEPASS.Quests:AddDaily("unarrest")
	:SetDescription("Освободите %s игроков из тюрьмы")
	:SetGoal({10, 15})
	:SetInit(function(self, goal)
		local name = self:GetName()

		BATTLEPASS.Quests.Data[name] = BATTLEPASS.Quests.Data[name] or {
			Progress = {},
			Completed = {}
		}
	end)
	:SetHooks(function(self, goal)
		local name = self:GetName()

		hook.Add("PlayerUnArrested", string.format("BATTLEPASS[%s]", name), function(pl, actor)
			if not IsValid(actor) then
				return
			end

			local steamId = pl:SteamID()
			if BATTLEPASS.Quests.Data[name].Completed[steamId] then
				return
			end

			BATTLEPASS.Quests.Data[name].Progress[steamId] = (BATTLEPASS.Quests.Data[name].Progress[steamId] or 0) + 1

			BATTLEPASS.CheckComplete(pl, name)
			BATTLEPASS.SyncProgress(pl)
		end)
	end) ]]

-- system should be modified with hook
-- gamemodes/darkrp/entities/entities/oil_recycler/init.lua
BATTLEPASS.Quests:AddDaily("oil")
	:SetDescription("Получите %s единиц топлива играя за профессию Нефтянника")
	:SetGoal({3, 5})
	:SetInit(function(self, goal)
		local name = self:GetName()

		BATTLEPASS.Quests.Data[name] = BATTLEPASS.Quests.Data[name] or {
			Progress = {},
			Completed = {}
		}
	end)
	:SetHooks(function(self, goal)
		local name = self:GetName()

		hook.Add("PlayerGotOil", string.format("BATTLEPASS[%s]", name), function(pl)
			local steamId = pl:SteamID()
			if BATTLEPASS.Quests.Data[name].Completed[steamId] then
				return
			end

			BATTLEPASS.Quests.Data[name].Progress[steamId] = (BATTLEPASS.Quests.Data[name].Progress[steamId] or 0) + 1

			BATTLEPASS.CheckComplete(pl, name)
			BATTLEPASS.SyncProgress(pl)
		end)
	end)

-- system should be modified with hook
-- gamemodes/darkrp/entities/entities/oil_buyer/init.lua
BATTLEPASS.Quests:AddDaily("oil_lucky")
	:SetDescription("Получите %s единиц топлива удачи играя за профессию Нефтянника")
	:SetGoal({2, 3})
	:SetInit(function(self, goal)
		local name = self:GetName()

		BATTLEPASS.Quests.Data[name] = BATTLEPASS.Quests.Data[name] or {
			Progress = {},
			Completed = {}
		}
	end)
	:SetHooks(function(self, goal)
		local name = self:GetName()

		hook.Add("PlayerGotLuckyOil", string.format("BATTLEPASS[%s]", name), function(pl)
			local steamId = pl:SteamID()
			if BATTLEPASS.Quests.Data[name].Completed[steamId] then
				return
			end

			BATTLEPASS.Quests.Data[name].Progress[steamId] = (BATTLEPASS.Quests.Data[name].Progress[steamId] or 0) + 1

			BATTLEPASS.CheckComplete(pl, name)
			BATTLEPASS.SyncProgress(pl)
		end)
	end)

-- system should be modified with hook
-- addons/rp_methsystem/lua/entities/eml_buyer/init.lua
BATTLEPASS.Quests:AddDaily("earn_on_meth")
	:SetDescription("Заработайте %s долларов на продаже метамфетамина")
	:SetGoal({30000, 50000})
	:SetInit(function(self, goal)
		local name = self:GetName()

		BATTLEPASS.Quests.Data[name] = BATTLEPASS.Quests.Data[name] or {
			Progress = {},
			Completed = {}
		}
	end)
	:SetHooks(function(self, goal)
		local name = self:GetName()

		hook.Add("PlayerSoldMeth", string.format("BATTLEPASS[%s]", name), function(pl, earn)
			local steamId = pl:SteamID()
			if BATTLEPASS.Quests.Data[name].Completed[steamId] then
				return
			end

			BATTLEPASS.Quests.Data[name].Progress[steamId] = (BATTLEPASS.Quests.Data[name].Progress[steamId] or 0) + earn

			BATTLEPASS.CheckComplete(pl, name)
			BATTLEPASS.SyncProgress(pl)
		end)
	end)

-- system should be modified with hook
-- addons/rp_printer/lua/entities/derma_printer/init.lua
BATTLEPASS.Quests:AddDaily("earn_on_printer")
	:SetDescription("Заработайте %s долларов на денежных принтерах")
	:SetGoal({150000, 300000})
	:SetInit(function(self, goal)
		local name = self:GetName()

		BATTLEPASS.Quests.Data[name] = BATTLEPASS.Quests.Data[name] or {
			Progress = {},
			Completed = {}
		}
	end)
	:SetHooks(function(self, goal)
		local name = self:GetName()

		hook.Add("PlayerWithdrawPrinter", string.format("BATTLEPASS[%s]", name), function(pl, earn)
			local steamId = pl:SteamID()
			if BATTLEPASS.Quests.Data[name].Completed[steamId] then
				return
			end

			BATTLEPASS.Quests.Data[name].Progress[steamId] = (BATTLEPASS.Quests.Data[name].Progress[steamId] or 0) + earn

			BATTLEPASS.CheckComplete(pl, name)
			BATTLEPASS.SyncProgress(pl)
		end)
	end)

BATTLEPASS.Quests:AddDaily("bitminer")
	:SetDescription("Заработайте %s долларов на битмайнинге")
	:SetGoal({150000, 200000})
	:SetInit(function(self, goal)
		local name = self:GetName()

		BATTLEPASS.Quests.Data[name] = BATTLEPASS.Quests.Data[name] or {
			Progress = {},
			Completed = {}
		}
	end)
	:SetHooks(function(self, goal)
		local name = self:GetName()

		hook.Add("Bitminers_withdraw", string.format("BATTLEPASS[%s]", name), function(pl, earn)
			local steamId = pl:SteamID()
			if BATTLEPASS.Quests.Data[name].Completed[steamId] then
				return
			end

			BATTLEPASS.Quests.Data[name].Progress[steamId] = (BATTLEPASS.Quests.Data[name].Progress[steamId] or 0) + earn

			BATTLEPASS.CheckComplete(pl, name)
			BATTLEPASS.SyncProgress(pl)
		end)
	end)

BATTLEPASS.Quests:AddDaily("hitman")
	:SetDescription("Выполните %s заказов на убийство")
	:SetGoal({5, 10})
	:SetInit(function(self, goal)
		local name = self:GetName()

		BATTLEPASS.Quests.Data[name] = BATTLEPASS.Quests.Data[name] or {
			Progress = {},
			Completed = {}
		}
	end)
	:SetHooks(function(self, goal)
		local name = self:GetName()

		hook.Add("playerCompletedHit", string.format("BATTLEPASS[%s]", name), function(pl)
			local steamId = pl:SteamID()
			if BATTLEPASS.Quests.Data[name].Completed[steamId] then
				return
			end

			BATTLEPASS.Quests.Data[name].Progress[steamId] = (BATTLEPASS.Quests.Data[name].Progress[steamId] or 0) + 1

			BATTLEPASS.CheckComplete(pl, name)
			BATTLEPASS.SyncProgress(pl)
		end)
	end)

BATTLEPASS.Quests:AddDaily("maniac")
	:SetDescription("Убейте %s игроков играя на профессии Маньяк")
	:SetGoal({7, 15})
	:SetInit(function(self, goal)
		local name = self:GetName()

		BATTLEPASS.Quests.Data[name] = BATTLEPASS.Quests.Data[name] or {
			Progress = {},
			Completed = {}
		}
	end)
	:SetHooks(function(self, goal)
		local name = self:GetName()

		hook.Add("PlayerDeath", string.format("BATTLEPASS[%s]", name), function(victim, inflictor, attacker)
			if (not IsValid(attacker)) or (not attacker:IsPlayer()) or (attacker:Team() ~= TEAM_MANIAK and attacker:Team() ~= TEAM_JASON) then
				return
			end

			local steamId = attacker:SteamID()
			if BATTLEPASS.Quests.Data[name].Completed[steamId] then
				return
			end

			BATTLEPASS.Quests.Data[name].Progress[steamId] = (BATTLEPASS.Quests.Data[name].Progress[steamId] or 0) + 1

			BATTLEPASS.CheckComplete(attacker, name)
			BATTLEPASS.SyncProgress(attacker)
		end)
	end)

BATTLEPASS.Quests:AddDaily("give_money")
	:SetDescription("Передайте игрокам %s долларов")
	:SetGoal({100000, 500000})
	:SetInit(function(self, goal)
		local name = self:GetName()

		BATTLEPASS.Quests.Data[name] = BATTLEPASS.Quests.Data[name] or {
			Progress = {},
			Completed = {}
		}
	end)
	:SetHooks(function(self, goal)
		local name = self:GetName()

		hook.Add("PlayerGaveMoney", string.format("BATTLEPASS[%s]", name), function(pl, target, amount)
			local steamId = pl:SteamID()
			if BATTLEPASS.Quests.Data[name].Completed[steamId] then
				return
			end

			BATTLEPASS.Quests.Data[name].Progress[steamId] = (BATTLEPASS.Quests.Data[name].Progress[steamId] or 0) + amount

			BATTLEPASS.CheckComplete(pl, name)
			BATTLEPASS.SyncProgress(pl)
		end)
	end)

BATTLEPASS.Quests:AddDaily("get_money")
	:SetDescription("Получите от игроков %s долларов")
	:SetGoal({150000, 200000})
	:SetInit(function(self, goal)
		local name = self:GetName()

		BATTLEPASS.Quests.Data[name] = BATTLEPASS.Quests.Data[name] or {
			Progress = {},
			Completed = {}
		}
	end)
	:SetHooks(function(self, goal)
		local name = self:GetName()

		hook.Add("PlayerGaveMoney", string.format("BATTLEPASS[%s]", name), function(pl, target, amount)
			local steamId = target:SteamID()
			if BATTLEPASS.Quests.Data[name].Completed[steamId] then
				return
			end

			BATTLEPASS.Quests.Data[name].Progress[steamId] = (BATTLEPASS.Quests.Data[name].Progress[steamId] or 0) + amount

			BATTLEPASS.CheckComplete(target, name)
			BATTLEPASS.SyncProgress(target)
		end)
	end)

BATTLEPASS.Quests:AddDaily("get_money_hobo")
	:SetDescription("Получите от игроков %s долларов играя за профессию бездомного")
	:SetGoal({150000, 200000})
	:SetInit(function(self, goal)
		local name = self:GetName()

		BATTLEPASS.Quests.Data[name] = BATTLEPASS.Quests.Data[name] or {
			Progress = {},
			Completed = {}
		}
	end)
	:SetHooks(function(self, goal)
		local name = self:GetName()

		hook.Add("PlayerGaveMoney", string.format("BATTLEPASS[%s]", name), function(pl, target, amount)
			if not target:IsHobo() then
				return
			end

			local steamId = target:SteamID()
			if BATTLEPASS.Quests.Data[name].Completed[steamId] then
				return
			end

			BATTLEPASS.Quests.Data[name].Progress[steamId] = (BATTLEPASS.Quests.Data[name].Progress[steamId] or 0) + amount

			BATTLEPASS.CheckComplete(target, name)
			BATTLEPASS.SyncProgress(target)
		end)
	end)

BATTLEPASS.Quests:AddDaily("give_money_hobo")
	:SetDescription("Передайте %s долларов игрокам с профессией бездомного")
	:SetGoal({150000, 200000})
	:SetInit(function(self, goal)
		local name = self:GetName()

		BATTLEPASS.Quests.Data[name] = BATTLEPASS.Quests.Data[name] or {
			Progress = {},
			Completed = {}
		}
	end)
	:SetHooks(function(self, goal)
		local name = self:GetName()

		hook.Add("PlayerGaveMoney", string.format("BATTLEPASS[%s]", name), function(pl, target, amount)
			if not target:IsHobo() then
				return
			end

			local steamId = pl:SteamID()
			if BATTLEPASS.Quests.Data[name].Completed[steamId] then
				return
			end

			BATTLEPASS.Quests.Data[name].Progress[steamId] = (BATTLEPASS.Quests.Data[name].Progress[steamId] or 0) + amount

			BATTLEPASS.CheckComplete(pl, name)
			BATTLEPASS.SyncProgress(pl)
		end)
	end)

BATTLEPASS.Quests:AddDaily("keypad")
	:SetDescription("Взломайте %s дверей кейпад крякером")
	:SetGoal({10, 30})
	:SetInit(function(self, goal)
		local name = self:GetName()

		BATTLEPASS.Quests.Data[name] = BATTLEPASS.Quests.Data[name] or {
			Progress = {},
			Completed = {}
		}
	end)
	:SetHooks(function(self, goal)
		local name = self:GetName()

		hook.Add("PlayerFinishKeypadCrack", string.format("BATTLEPASS[%s]", name), function(pl, ent)
			if ent:CPPIGetOwner() == pl then
				return
			end

			local steamId = pl:SteamID()
			if BATTLEPASS.Quests.Data[name].Completed[steamId] then
				return
			end

			BATTLEPASS.Quests.Data[name].Progress[steamId] = (BATTLEPASS.Quests.Data[name].Progress[steamId] or 0) + 1

			BATTLEPASS.CheckComplete(pl, name)
			BATTLEPASS.SyncProgress(pl)
		end)
	end)

BATTLEPASS.Quests:AddDaily("lockpick")
	:SetDescription("Взломайте %s дверей отмычкой")
	:SetGoal({10, 30})
	:SetInit(function(self, goal)
		local name = self:GetName()

		BATTLEPASS.Quests.Data[name] = BATTLEPASS.Quests.Data[name] or {
			Progress = {},
			Completed = {}
		}
	end)
	:SetHooks(function(self, goal)
		local name = self:GetName()

		hook.Add("PlayerFinishLockpicking", string.format("BATTLEPASS[%s]", name), function(pl, ent)
			if (not IsValid(ent:DoorGetOwner())) or (ent:DoorGetOwner() == pl) then
				return
			end

			local steamId = pl:SteamID()
			if BATTLEPASS.Quests.Data[name].Completed[steamId] then
				return
			end

			BATTLEPASS.Quests.Data[name].Progress[steamId] = (BATTLEPASS.Quests.Data[name].Progress[steamId] or 0) + 1

			BATTLEPASS.CheckComplete(pl, name)
			BATTLEPASS.SyncProgress(pl)
		end)
	end)

-- swep should be modified with hook
-- gamemodes/darkrp/entities/weapons/med_kit.lua
BATTLEPASS.Quests:AddDaily("heal")
	:SetDescription("Вылечите %s здоровья игрокам играя за Медика")
	:SetGoal({500, 700})
	:SetInit(function(self, goal)
		local name = self:GetName()

		BATTLEPASS.Quests.Data[name] = BATTLEPASS.Quests.Data[name] or {
			Progress = {},
			Completed = {}
		}
	end)
	:SetHooks(function(self, goal)
		local name = self:GetName()

		hook.Add("OnPlayerHeal", string.format("BATTLEPASS[%s]", name), function(pl, target, amount)
			if not rp.teams[pl:Team()].medic then
				return
			end

			local steamId = pl:SteamID()
			if BATTLEPASS.Quests.Data[name].Completed[steamId] then
				return
			end

			BATTLEPASS.Quests.Data[name].Progress[steamId] = (BATTLEPASS.Quests.Data[name].Progress[steamId] or 0) + amount

			BATTLEPASS.CheckComplete(pl, name)
			BATTLEPASS.SyncProgress(pl)
		end)
	end)

-- swep should be modified with hook
-- gamemodes/darkrp/entities/weapons/med_kit.lua
BATTLEPASS.Quests:AddDaily("heal_police")
	:SetDescription("Вылечите %s здоровья игрокам полиции играя за Медика")
	:SetGoal({500, 700})
	:SetInit(function(self, goal)
		local name = self:GetName()

		BATTLEPASS.Quests.Data[name] = BATTLEPASS.Quests.Data[name] or {
			Progress = {},
			Completed = {}
		}
	end)
	:SetHooks(function(self, goal)
		local name = self:GetName()

		hook.Add("OnPlayerHeal", string.format("BATTLEPASS[%s]", name), function(pl, target, amount)
			if (not rp.teams[pl:Team()].medic) or (not target:IsCP()) then
				return
			end

			local steamId = pl:SteamID()
			if BATTLEPASS.Quests.Data[name].Completed[steamId] then
				return
			end

			BATTLEPASS.Quests.Data[name].Progress[steamId] = (BATTLEPASS.Quests.Data[name].Progress[steamId] or 0) + amount

			BATTLEPASS.CheckComplete(pl, name)
			BATTLEPASS.SyncProgress(pl)
		end)
	end)

-- swep should be modified with hook
-- gamemodes/darkrp/entities/weapons/med_kit.lua
BATTLEPASS.Quests:AddDaily("heal_criminal")
	:SetDescription("Вылечите %s здоровья игрокам криминала играя за Медика")
	:SetGoal({500, 700})
	:SetInit(function(self, goal)
		local name = self:GetName()

		BATTLEPASS.Quests.Data[name] = BATTLEPASS.Quests.Data[name] or {
			Progress = {},
			Completed = {}
		}
	end)
	:SetHooks(function(self, goal)
		local name = self:GetName()

		hook.Add("OnPlayerHeal", string.format("BATTLEPASS[%s]", name), function(pl, target, amount)
			if (not rp.teams[pl:Team()].medic) or (rp.teams[target:Team()].category ~= "Криминальные профессии") then
				return
			end

			local steamId = pl:SteamID()
			if BATTLEPASS.Quests.Data[name].Completed[steamId] then
				return
			end

			BATTLEPASS.Quests.Data[name].Progress[steamId] = (BATTLEPASS.Quests.Data[name].Progress[steamId] or 0) + amount

			BATTLEPASS.CheckComplete(pl, name)
			BATTLEPASS.SyncProgress(pl)
		end)
	end)

