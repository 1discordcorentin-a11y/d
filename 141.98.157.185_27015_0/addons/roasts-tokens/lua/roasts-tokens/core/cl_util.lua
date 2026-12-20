-- oink.industries
-- lua source: addons/roasts-tokens/lua/roasts-tokens/core/cl_util.lua
local white = Color(240, 240, 240)
local red = Color(255, 0, 0)
local black = Color(45,45,45,255)
local orange = Color(235, 140, 0)
function Tokens.DrawTokenPrice(pnl, price_, cross)
	local bg = vgui.Create("DPanel", pnl)
	bg:SetSize(100, 100)
	bg.Paint = function() 

	end
	local price = vgui.Create("DLabel", bg)
	price:SetFont("dank_ui.medium")
	price:SetText(price_)
	price:SetColor(white)
	price:SizeToContents()
	if cross then
		price:SetText("")
		price.Paint = function(s, w, h)
			draw.SimpleText(price_, "dank_ui.medium", 0, 0, white, 0, 0)
			draw.NoTexture()
			surface.SetDrawColor(red)
			surface.DrawTexturedRectRotated(0, 5, 2, 300, 65)
			//surface.DrawTexturedRectRotated(40, 5, 2, 300, -65)
		end
	end
	local tkn = vgui.Create("DLabel", bg)
	tkn:SetFont("tokens_button3")
	tkn:SetText(Tokens.CFG.Symbol)
	tkn:SizeToContents()
	tkn:SetPos(price.x + price:GetWide() + 3, 0)
	tkn:SetText("")
	tkn.Paint = function(self, w, h)
		draw.RoundedBox(0, 0, 0, w, h, orange)
		draw.SimpleText(Tokens.CFG.Symbol, "tokens_button3", 0, 0, black, 0, 0)
	end
	bg:SetSize(tkn.x + tkn:GetWide(), tkn:GetTall())
	price:SetPos(price.x, tkn.y - 2)
	return bg
end

local function Confirm(v, rp_cash)
	if Tokens.BuyPending then return end
	local confirm = vgui.Create("dank_ui.confirm")
	if rp_cash then
		confirm:SetQuestion("Are you sure you want to buy "..v:GetName().."\nfor " .. DarkRP.formatMoney(v:GetRPCashPrice()))
	else
		confirm:SetQuestion("Are you sure you want to buy "..v:GetName().."\nfor " .. v:GetPrice().. "TKN?")
	end
	confirm.OnYes = function()
		Tokens.BuyPending = true
		timer.Simple(1, function() Tokens.BuyPending = nil end)
		RunConsoleCommand("tokens_buy_item", v:GetID(), rp_cash && 1 || nil)
		if v:ShouldSave() then
			LocalPlayer():AddItem(v:GetID())
		end
		confirm:Remove()
	end
end

function Tokens.ConfirmToBuy(item)
	if item:OnlyTokens() then
		Confirm(item, false)
	else
		local fr = vgui.Create("dank_ui.frame")
		fr:SetSize(500, 75)
		fr:SetTitle("Payment")
		fr:Center()
		local btn1 = vgui.Create("DButton", fr)
		btn1:SetSize(fr:GetWide() / 2, 45)
		btn1:SetPos(0, 30)
		btn1:SetText(DarkRP.formatMoney(item:GetRPCashPrice()))
		btn1.DoClick = function()
			Confirm(item, true)
			fr:Close()
		end
		local btn2= vgui.Create("DButton", fr)
		btn2:SetSize(fr:GetWide() / 2, 45)
		btn2:SetPos(btn1:GetWide(), btn1.y)
		btn2:SetText(item:GetPrice() .. " TKN")
		btn2.DoClick = function()
			Confirm(item, false)
			fr:Close()
		end
	end
end
