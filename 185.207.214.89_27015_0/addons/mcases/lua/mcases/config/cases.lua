-- oink.industries
-- lua source: addons/mcases/lua/mcases/config/cases.lua
--[[
	Jobs case
]]

mCases.Cases:Add("jobs")
	:SetName("ПРОФЕССИИ")
	:SetIcon("mcases/cases/jobs.png")
	:SetPremium(true)
	:SetPrice(1590)

	:AddItem("job_minato", 0.05)
	:AddItem("job_rebecca", 0.05)
	:AddItem("job_chromium", 0.05)
	:AddItem("ingame_500k", 0.9)
	:AddItem("rub_199", 0.7)

--[[
	Weapon case
]]

mCases.Cases:Add("weapons")
	:SetName("ОРУЖИЕ")
	:SetIcon("mcases/cases/weapons.png")
	:SetPremium(true)
	:SetPrice(945)

	:AddItem("weapon_blundergut", 0.05)
	:AddItem("weapon_shockrifle", 0.05)
	:AddItem("weapon_catgun", 0.05)
	:AddItem("ingame_250k", 0.9)
	:AddItem("rub_145", 0.7)

--[[
	Daily case
]]

mCases.Cases:Add("daily")
	:SetName("Ежедневный")
	:SetIcon("mcases/cases/donate.png")
	:SetDonate(false)
	:SetPrice(100000)

	:SetOnInit(function()
		mCases.Daily = mCases.Daily or {}

		if SERVER then
			util.AddNetworkString("mCases_SyncDaily")
		else
			net.Receive("mCases_SyncDaily", function()
				local iBytes = net.ReadUInt(32)
				local sCompressed = net.ReadData(iBytes)
				local sDecompressed = util.Decompress(sCompressed)

				mCases.Daily = util.JSONToTable(sDecompressed)
			end)
		end
	end)

	:SetOnOpen(function(pActivator)
		//print(mCases.Daily[pActivator:SteamID()])
		mCases.Daily[pActivator:SteamID()] = mCases.Daily[pActivator:SteamID()]~=nil and mCases.Daily[pActivator:SteamID()] + 1 or 1
		pActivator:SendLua( [[ mCases.StopDailyShuffle = true ]] )
		//mCases.Daily[pActivator:SteamID()] = true
		//print(mCases.Daily[pActivator:SteamID()])
		local sDailyJson = util.TableToJSON(mCases.Daily)
		local sDailyCompressed = util.Compress(sDailyJson)
		local sDailyBytes = #sDailyCompressed

		net.Start("mCases_SyncDaily")
			net.WriteUInt(sDailyBytes, 32)
			net.WriteData(sDailyCompressed, sDailyBytes)
		net.Send(pActivator)
	end)

	:SetCustomUpdater(function(pReceiver)
		if not IsValid(pReceiver) then
			return
		end

		local sDailyJson = util.TableToJSON(mCases.Daily)
		local sDailyCompressed = util.Compress(sDailyJson)
		local sDailyBytes = #sDailyCompressed

		net.Start("mCases_SyncDaily")
			net.WriteUInt(sDailyBytes, 32)
			net.WriteData(sDailyCompressed, sDailyBytes)
		net.Send(pReceiver)
	end)

	:SetCustomCheck(function(pActivator)
		local bRestricted = mCases.Daily[pActivator:SteamID()]
		//print(bRestricted)
		if bRestricted == nil then
			return true
		end
		if bRestricted >= 1 and not pActivator:GetNetVar('GmodRPPlus') then
			return false, "Сегодня вы уже открывали кейс. Возвращайтесь завтра!"
		elseif pActivator:GetNetVar('GmodRPPlus') and bRestricted < 2 then
			return true
		end

		return false, "Сегодня вы уже открывали кейсы. Возвращайтесь завтра!"
	end)

	:AddItem("rub_150", 0.3)
	:AddItem("rub_45", 0.7)
	:AddItem("ingame_50k", 0.2)
	:AddItem("ingame_25k", 0.1)
	--[[ :AddItem("ingame_50k", 0.7)
	:AddItem("rub_75", 0.3)
	:AddItem("lockpick", 0.9)
	:AddItem("parkour", 0.5)
	:AddItem("ak74", 0.8)
	:AddItem("glock_fade", 0.6) ]]

--[[
	Rank case
]]

mCases.Cases:Add("ranks")
	:SetName("Привилегии")
	:SetIcon("mcases/cases/ranks.png")
	:SetFilledIcons(true)
	:SetPrice(399)

	:AddItem("rank_vip_90d", 0.9)
	:AddItem("rank_vip", 0.8)
	:AddItem("rank_dmoderator_90d", 0.7)
	:AddItem("rank_dmoderator", 0.65)
	:AddItem("rank_dadmin_90d", 0.6)
	:AddItem("rank_dadmin", 0.55)
	:AddItem("rank_dsadmin_90d", 0.5)
	:AddItem("rank_dsadmin", 0.45)
	:AddItem("rank_curator_90d", 0.4)
	:AddItem("rank_curator", 0.35)
	:AddItem("rank_sponsor_90d", 0.3)
	:AddItem("rank_sponsor", 0.25)
	:AddItem("rank_superadmin", 0.2)

--[[
	Donate case
]]

mCases.Cases:Add("donate")
	:SetName("ДОНАТ Рубли")
	:SetIcon("mcases/cases/donate.png")
	:SetPrice(490)

	:AddItem("rub_49", 0.9)
	:AddItem("rub_100", 0.8)
	:AddItem("rub_340", 0.6)
	:AddItem("rub_550", 0.35)
	:AddItem("rub_869", 0.2)
	:AddItem("rub_1999", 0.1)
	:AddItem("rub_5000", 0.01)

--[[
	All-or-nothing case
]]

mCases.Cases:Add("allornothing")
	:SetName("ВСЁ или НИЧЕГО")
	:SetIcon("mcases/cases/allornothing.png")
	:SetPrice(1950)

	:AddItem("rub_50", 0.8)
	:AddItem("cowboy", 0.2)

