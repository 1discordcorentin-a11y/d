-- oink.industries
-- lua source: addons/battlepass/lua/battlepass/config/quests_seasonal.lua
BATTLEPASS.Quests:AddSeasonal("play_season")
	:SetDescription("Заходите в игру %s дней подряд")
	:SetGoal(7)
	:SetInit(function(self, goal)
		local name = self:GetName()

		BATTLEPASS.Quests.Data[name] = BATTLEPASS.Quests.Data[name] or {
			Seasonal = true,
			Progress = {},
			Completed = {}
		}

		hook.Add("PlayerEntityCreated", string.format("BATTLEPASS[%s]", name), function(pl)
			local steamId = pl:SteamID()
			if BATTLEPASS.Quests.Data[name].Completed[steamId] then
				return
			end

			do
				local date = os.date("%d %m %y", os.time())

				if not BATTLEPASS.Quests.Data[name].Progress[steamId] then
					BATTLEPASS.Quests.Data[name].Progress[steamId] = {}
				end

				if not BATTLEPASS.Quests.Data[name].Progress[steamId][date] then
					BATTLEPASS.Quests.Data[name].Progress[steamId][date] = true
				end
			end

			BATTLEPASS.CheckComplete(pl, name)
			BATTLEPASS.SyncProgress(pl)
		end)
	end)

BATTLEPASS.Quests:AddSeasonal("play_police_season")
	:SetDescription("Проведите %s часов играя за госпрофессию")
	:SetGoal({30, 50})
	:SetInit(function(self, goal)
		local name = self:GetName()

		BATTLEPASS.Quests.Data[name] = BATTLEPASS.Quests.Data[name] or {
			Seasonal = true,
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

BATTLEPASS.Quests:AddSeasonal("play_criminal_season")
	:SetDescription("Проведите %s часов играя за криминальную профессию")
	:SetGoal({30, 50})
	:SetInit(function(self, goal)
		local name = self:GetName()

		BATTLEPASS.Quests.Data[name] = BATTLEPASS.Quests.Data[name] or {
			Seasonal = true,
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

BATTLEPASS.Quests:AddSeasonal("start_lottery_season")
	:SetDescription("Запустите лотерею %s раз играя на профессии Мэра")
	:SetGoal({30, 60})
	:SetInit(function(self, goal)
		local name = self:GetName()

		BATTLEPASS.Quests.Data[name] = BATTLEPASS.Quests.Data[name] or {
			Seasonal = true,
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

BATTLEPASS.Quests:AddSeasonal("start_lockdown_season")
	:SetDescription("Запустите комендантский час %s раз играя на профессии Мэра")
	:SetGoal({5, 10})
	:SetInit(function(self, goal)
		local name = self:GetName()

		BATTLEPASS.Quests.Data[name] = BATTLEPASS.Quests.Data[name] or {
			Seasonal = true,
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
BATTLEPASS.Quests:AddSeasonal("give_license_season")
	:SetDescription("Выдайте игрокам лицензию %s раз играя на профессии Мэра")
	:SetGoal({30, 60})
	:SetInit(function(self, goal)
		local name = self:GetName()

		BATTLEPASS.Quests.Data[name] = BATTLEPASS.Quests.Data[name] or {
			Seasonal = true,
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
BATTLEPASS.Quests:AddSeasonal("get_license_season")
	:SetDescription("Получите лицензию у мэра %s раз")
	:SetGoal({30, 50})
	:SetInit(function(self, goal)
		local name = self:GetName()

		BATTLEPASS.Quests.Data[name] = BATTLEPASS.Quests.Data[name] or {
			Seasonal = true,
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

BATTLEPASS.Quests:AddSeasonal("buy_shipments_season")
	:SetDescription("Продайте %s коробок с любым оружием")
	:SetGoal({100, 200})
	:SetInit(function(self, goal)
		local name = self:GetName()

		BATTLEPASS.Quests.Data[name] = BATTLEPASS.Quests.Data[name] or {
			Seasonal = true,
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

BATTLEPASS.Quests:AddSeasonal("arrest_season")
	:SetDescription("Арестуйте %s игроков играя за госпрофессию")
	:SetGoal({100, 150})
	:SetInit(function(self, goal)
		local name = self:GetName()

		BATTLEPASS.Quests.Data[name] = BATTLEPASS.Quests.Data[name] or {
			Seasonal = true,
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

BATTLEPASS.Quests:AddSeasonal("be_arrested_season")
	:SetDescription("Попадите за решётку %s раз")
	:SetGoal({30, 40})
	:SetInit(function(self, goal)
		local name = self:GetName()

		BATTLEPASS.Quests.Data[name] = BATTLEPASS.Quests.Data[name] or {
			Seasonal = true,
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
BATTLEPASS.Quests:AddSeasonal("sell_meth_season")
	:SetDescription("Продайте метамфетамин %s раз")
	:SetGoal({25, 30})
	:SetInit(function(self, goal)
		local name = self:GetName()

		BATTLEPASS.Quests.Data[name] = BATTLEPASS.Quests.Data[name] or {
			Seasonal = true,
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

BATTLEPASS.Quests:AddSeasonal("sell_vape_season")
	:SetDescription("Продайте %s любых вейпов")
	:SetGoal({50, 100})
	:SetInit(function(self, goal)
		local name = self:GetName()

		BATTLEPASS.Quests.Data[name] = BATTLEPASS.Quests.Data[name] or {
			Seasonal = true,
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

--[[ BATTLEPASS.Quests:AddSeasonal("unarrest_season")
	:SetDescription("Освободите %s игроков из тюрьмы")
	:SetGoal({50, 100})
	:SetInit(function(self, goal)
		local name = self:GetName()

		BATTLEPASS.Quests.Data[name] = BATTLEPASS.Quests.Data[name] or {
			Seasonal = true,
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
BATTLEPASS.Quests:AddSeasonal("oil_season")
	:SetDescription("Получите %s единиц топлива играя за профессию Нефтянника")
	:SetGoal({50, 100})
	:SetInit(function(self, goal)
		local name = self:GetName()

		BATTLEPASS.Quests.Data[name] = BATTLEPASS.Quests.Data[name] or {
			Seasonal = true,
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
BATTLEPASS.Quests:AddSeasonal("oil_lucky_season")
	:SetDescription("Получите %s единиц топлива удачи играя за профессию Нефтянника")
	:SetGoal({50, 100})
	:SetInit(function(self, goal)
		local name = self:GetName()

		BATTLEPASS.Quests.Data[name] = BATTLEPASS.Quests.Data[name] or {
			Seasonal = true,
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
BATTLEPASS.Quests:AddSeasonal("earn_on_meth_season")
	:SetDescription("Заработайте %s долларов на продаже метамфетамина")
	:SetGoal({500000, 600000})
	:SetInit(function(self, goal)
		local name = self:GetName()

		BATTLEPASS.Quests.Data[name] = BATTLEPASS.Quests.Data[name] or {
			Seasonal = true,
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
BATTLEPASS.Quests:AddSeasonal("earn_on_printer_season")
	:SetDescription("Заработайте %s долларов на денежных принтерах")
	:SetGoal({1500000, 3500000})
	:SetInit(function(self, goal)
		local name = self:GetName()

		BATTLEPASS.Quests.Data[name] = BATTLEPASS.Quests.Data[name] or {
			Seasonal = true,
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

BATTLEPASS.Quests:AddSeasonal("bitminer_season")
	:SetDescription("Заработайте %s долларов на битмайнинге")
	:SetGoal({1000000, 3000000})
	:SetInit(function(self, goal)
		local name = self:GetName()

		BATTLEPASS.Quests.Data[name] = BATTLEPASS.Quests.Data[name] or {
			Seasonal = true,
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

BATTLEPASS.Quests:AddSeasonal("hitman_season")
	:SetDescription("Выполните %s заказов на убийство")
	:SetGoal({100, 200})
	:SetInit(function(self, goal)
		local name = self:GetName()

		BATTLEPASS.Quests.Data[name] = BATTLEPASS.Quests.Data[name] or {
			Seasonal = true,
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

BATTLEPASS.Quests:AddSeasonal("maniac_season")
	:SetDescription("Убейте %s игроков играя на профессии Маньяк")
	:SetGoal({100, 200})
	:SetInit(function(self, goal)
		local name = self:GetName()

		BATTLEPASS.Quests.Data[name] = BATTLEPASS.Quests.Data[name] or {
			Seasonal = true,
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

BATTLEPASS.Quests:AddSeasonal("keypad_season")
	:SetDescription("Взломайте %s дверей кейпад крякером")
	:SetGoal({70, 100})
	:SetInit(function(self, goal)
		local name = self:GetName()

		BATTLEPASS.Quests.Data[name] = BATTLEPASS.Quests.Data[name] or {
			Seasonal = true,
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

BATTLEPASS.Quests:AddSeasonal("lockpick_season")
	:SetDescription("Взломайте %s дверей отмычкой")
	:SetGoal({70, 100})
	:SetInit(function(self, goal)
		local name = self:GetName()

		BATTLEPASS.Quests.Data[name] = BATTLEPASS.Quests.Data[name] or {
			Seasonal = true,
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
BATTLEPASS.Quests:AddSeasonal("heal_season")
	:SetDescription("Вылечите %s здоровья игрокам играя за Медика")
	:SetGoal({5000, 7000})
	:SetInit(function(self, goal)
		local name = self:GetName()

		BATTLEPASS.Quests.Data[name] = BATTLEPASS.Quests.Data[name] or {
			Seasonal = true,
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
BATTLEPASS.Quests:AddSeasonal("heal_police_season")
	:SetDescription("Вылечите %s здоровья игрокам полиции играя за Медика")
	:SetGoal({5000, 7000})
	:SetInit(function(self, goal)
		local name = self:GetName()

		BATTLEPASS.Quests.Data[name] = BATTLEPASS.Quests.Data[name] or {
			Seasonal = true,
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
BATTLEPASS.Quests:AddSeasonal("heal_criminal_season")
	:SetDescription("Вылечите %s здоровья игрокам криминала играя за Медика")
	:SetGoal({5000, 7000})
	:SetInit(function(self, goal)
		local name = self:GetName()

		BATTLEPASS.Quests.Data[name] = BATTLEPASS.Quests.Data[name] or {
			Seasonal = true,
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
