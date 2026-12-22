-- oink.industries
-- lua source: addons/battlepass/lua/battlepass/utilities/sh_premium.lua
local price = 199

if SERVER then
	util.AddNetworkString("BATTLEPASS_BuyPremium")

	net.Receive("BATTLEPASS_BuyPremium", function(_, pl)
		if pl:GetBPPremium() then
			pl:ChatPrint("У вас уже есть GMod Pass!")
			return
		end

		if (pl.BattlepassPaymentDelay or 0) > CurTime() then return end
		pl.BattlepassPaymentDelay = CurTime() + 5

		local email = net.ReadString()
		Tinkoff.API.Custom(os.time(), "battlepass_premium", pl, price, email, function(response)
			if not IsValid(pl) then return end
			local url = response.PaymentURL
			if url == nil then
				pl:ChatPrint("Сервер Т-Банка не отвечает, попробуйте позже")
				return
			end

			net.Start("BATTLEPASS_BuyPremium")
			net.WriteString(url)
			net.Send(pl)
			pl:ChatPrint(string.format("Если страница оплаты не открылась, откройте её сами: %s", url))
		end)
	end)

	timer.Create("BATTLEPASS_BuyPremiumHandle", 20, 0, function()
		for _, pl in ipairs(player.GetAll()) do
			if pl:GetBPPremium() then
				continue
			end

			local steamId = pl:SteamID()
			local cheque = cookie.GetNumber(string.format("tinkoff_custom_%s_%s", steamId, "battlepass_premium"), 0)
			if cheque == 0 then
				continue
			end
			if not IGS.IsConfigured() and BATTLEPASS.RewardsNeedIGS(pl, 1, pl:GetBPLevel(), true) then
				continue
			end

			pl:SetBPPremium(true)
			pl:ChatPrint("Спасибо за покупку GMod Pass! Вы помогаете нам стать лучше!")
			pl:ChatPrint("Вы получили все награды входящие в GMod Pass вплоть до вашего уровня включительно!")

			for i = 1, pl:GetBPLevel() do
				local entry = BATTLEPASS.Generated["rewards"][i]
				local reward = entry and entry[2]
				if not reward then continue end

				local storedType = BATTLEPASS.Types.Stored[reward.source]
				if storedType then
					storedType:Give(pl, reward.value)
				end
			end

			BATTLEPASS.Data.SetData(pl, "premium", 1)
			cookie.Delete(string.format("tinkoff_custom_%s_%s", steamId, "battlepass_premium"))
		end
	end )
else
	net.Receive("BATTLEPASS_BuyPremium", function()
		gui.OpenURL(net.ReadString())
	end)

	function BATTLEPASS.BuyPremium()
		ui.BoolRequest("GMod Pass", string.format("Вы действительно хотите купить GMod Pass за %i рублей?", price), function(bool)
			if not bool then
				return
			end

			net.Start("BATTLEPASS_BuyPremium")
				net.WriteString(cookie.GetString("tinkoff_email", "example@gmail.com"))
			net.SendToServer()

			if IsValid(BATTLEPASS.Frame) then
				BATTLEPASS.Frame:Close()
			end
		end)
	end
end

