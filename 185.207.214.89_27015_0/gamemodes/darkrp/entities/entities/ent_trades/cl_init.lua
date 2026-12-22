-- oink.industries
-- lua source: gamemodes/darkrp/entities/entities/ent_trades/cl_init.lua
plib.IncludeSH 'shared.lua'

local color_yellow = Color(200,200,0)
local color_red    = Color(255,0,0)
local color_gray   = Color(170,170,170)
local color_green  = Color(80,220,120)

surface.CreateFont('GmodRP.Trades.Info', {
	font = 'GmodRP HUD Medium',
	size = 80,
	weight = 500,
	antialias = true,
	extended = true
})

local STATE = {
	ent = nil,
	isOwner = false,
	craft = {},
	donate = {},
	lastRefresh = 0
}
local DON_OWNER_CTX = {
	frame = nil,
	left = nil,
	right = nil,
	open = false,
}
local QUOTE_WAIT = {}

local function moneyOK(sum)
	return LocalPlayer():IGSFunds() >= (sum or 0)
end

local function Confirm(title, text, yes)
	if ui and ui.BoolRequest then
		ui.BoolRequest(title, text, function(ok) if ok and isfunction(yes) then yes() end end)
	else
		Derma_Query(text, title, "Да", function() if isfunction(yes) then yes() end end, "Нет")
	end
end

local function RequestQuote(ent, kind, id, cb)
	if not IsValid(ent) then return end
	local key = ent:EntIndex() .. ":" .. kind .. ":" .. id
	QUOTE_WAIT[key] = cb

	net.Start('ent.trades.quote')
		net.WriteEntity(ent)
		net.WriteUInt(kind, 2)  -- 1=craft, 2=donate
		net.WriteString(tostring(id))
	net.SendToServer()
end

local function notifyErr(txt)
	if notification and notification.AddLegacy then
		notification.AddLegacy(txt, NOTIFY_ERROR, 3)
	else
		chat.AddText(Color(255,100,100), txt)
	end
end

local function LiveConfirmPurchase(ent, kind, id, displayName, cached, onConfirm)
	local function step(expected)
		RequestQuote(ent, kind, id, function(serverPrice)
			if not serverPrice or serverPrice < 0 then
				notifyErr("Лот больше недоступен")
				return
			end

			if expected ~= nil and serverPrice ~= expected then
				Confirm("Цена изменилась",
					"Цена на "..displayName.." изменилась: "..expected.."₽ → "..serverPrice.."₽. Купить по новой цене?",
					function()
						step(serverPrice)
					end
				)
				return
			end

			Confirm("Подтверждение",
				"Купить "..displayName.." за "..serverPrice.."₽?",
				function()
					RequestQuote(ent, kind, id, function(recheck)
						if not recheck or recheck < 0 then
							notifyErr("Лот больше недоступен")
							return
						end
						if recheck ~= serverPrice then
							Confirm("Цена изменилась",
								"Цена на "..displayName.." изменилась: "..serverPrice.."₽ → "..recheck.."₽. Купить по новой цене?",
								function()
									step(recheck)
								end
							)
							return
						end

						if isfunction(onConfirm) then onConfirm(recheck) end
					end)
				end
			)
		end)
	end

	step(cached)
end

local function makeFrame(w,h,title)
	local f = vgui.Create("ui_frame")
	f:SetSize(w,h)
	f:SetTitle(title or "")
	f:Center()
	f:SetDraggable(false)
	f:MakePopup()
	return f
end

function ENT:Draw()
	self:DrawModel()
end

local tradeAngle = Angle(0, 90, 90)
local signs = setmetatable({}, {__mode = 'k'})
local trades

function ENT:Initialize()
	trades = nil
end

function ENT:OnRemove()
	trades = nil
end

local function invalidateSign(ent)
	local sign = signs[ent]
	if sign then sign.dirty = true end
end

local function drawInfo(ent)
	local sign = signs[ent]
	if not sign then
		sign = {dirty = true}
		signs[ent] = sign
		ent:SetNWVarProxy("cost", invalidateSign)
		ent:SetNWVarProxy("active", invalidateSign)
		ent:SetNWVarProxy("craftCount", invalidateSign)
		ent:SetNWVarProxy("donateCount", invalidateSign)
	end

	if sign.dirty then
		sign.rentText = "Арендовать за "..ent:GetNWInt("cost").."$"
		local craft = ent:GetNWInt("craftCount", -1)
		local donate = ent:GetNWInt("donateCount", -1)
		local hasCounts = ent:GetNWBool("active", false) and craft >= 0 and donate >= 0
		sign.status = hasCounts and ("Крафт: "..craft.." | Донат: "..donate) or "Крафт/Донат: неизвестно"
		sign.color = hasCounts and color_yellow or color_gray
		sign.dirty = false
	end

	local owner = ent:GetOwner()
	local title = sign.rentText
	if IsValid(owner) and owner ~= ent then
		if owner == LocalPlayer() then
			title = "Нажмите E для настройки"
		else
			local name = (owner.GetName and owner:GetName()) or "Неизвестно"
			if name ~= sign.ownerName then
				sign.ownerName, sign.ownerText = name, "Владелец: "..name
			end
			title = sign.ownerText
		end
	end

	surface.SetFont('GmodRP.Trades.Info')
	if title ~= sign.title or sign.status ~= sign.measuredStatus then
		local titleWidth, titleHeight = surface.GetTextSize(title)
		local statusWidth, statusHeight = surface.GetTextSize(sign.status)
		sign.title, sign.measuredStatus = title, sign.status
		sign.titleHeight = titleHeight
		sign.width = math.max(titleWidth, statusWidth) + 48
		sign.height = titleHeight + statusHeight + 44
	end

	local pos, ang, scale = ent:GetPos(), ent:GetAngles(), ent:GetModelScale()
	if pos ~= sign.pos or ang ~= sign.ang or scale ~= sign.scale then
		sign.pos, sign.ang, sign.scale = pos, ang, scale
		sign.drawPos = pos + ent:GetUp() * (65 * scale)
		sign.drawAng = ang + tradeAngle
	end

	local width = sign.width
	cam.Start3D2D(sign.drawPos, sign.drawAng, .05)
		surface.SetDrawColor(color_white)
		surface.DrawOutlinedRect(-width / 2, 0, width, sign.height, 4)

		surface.SetTextColor(color_white)
		surface.SetTextPos(-width / 2 + 24, 16)
		surface.DrawText(title)

		surface.SetTextColor(sign.color)
		surface.SetTextPos(-width / 2 + 24, sign.titleHeight + 28)
		surface.DrawText(sign.status)
	cam.End3D2D()
end

hook.Add('PostDrawTranslucentRenderables', 'ent.trades.info', function(depth, sky, sky3d)
	if depth or sky or sky3d then return end

	trades = trades or ents.FindByClass('ent_trades')
	for _, ent in ipairs(trades) do
		if IsValid(ent) and not ent:IsDormant() and not ent:GetNoDraw() then
			drawInfo(ent)
		end
	end
end)


local function listCraftOwner()
	local f = makeFrame(900, 620, "Настройка: Крафт")
	local left  = vgui.Create("EditablePanel", f); left:Dock(LEFT); left:SetWide(520)
	local right = vgui.Create("EditablePanel", f); right:Dock(FILL)

	local search = vgui.Create("DTextEntry", left)
	search:Dock(TOP); search:SetTall(28); search:DockMargin(0,0,0,4); search:SetPlaceholderText("Поиск по названию")
	search:SetDrawLanguageID(false)
	local scroll = vgui.Create("DScrollPanel", left); scroll:Dock(FILL); scroll:GetVBar():SetWide(0)

	local function addRowCraft(k, it)
		if it.blocked then return end

		local btn = vgui.Create("DButton", scroll)
		btn:Dock(TOP); btn:SetTall(32); btn:DockMargin(0,0,0,4); btn:SetText("")
		btn.Paint = function(s,w,h)
			local lot = STATE.craft[k]
			local listed = lot ~= nil
			surface.SetDrawColor(listed and color_green or color_white)
			surface.DrawOutlinedRect(0,0,w,h,1)

			local rarity = MCrafts.RARITIES[MCrafts.GetRarity(it)]
			surface.SetFont(GetFontBold(10))
			surface.SetTextColor(rarity.clr)
			surface.SetTextPos(6,5)
			surface.DrawText(it.name)

			surface.SetTextColor(listed and color_green or color_gray)
			local status = listed and "В продаже" or "Не выставлен"
			local priceTxt = listed and ("  •  "..tostring(lot.price).."Р") or ""
			local txt = status .. priceTxt
			local tw, _ = surface.GetTextSize(txt)
			surface.SetTextPos(w - tw - 10, 5)
			surface.DrawText(txt)
		end
		btn.DoClick = function()
			right:Clear()
			local lbl = vgui.Create("DLabel", right); lbl:Dock(TOP); lbl:SetTall(24)
			lbl:DockMargin(5,0,0,0);
			lbl:SetText(it.name)

			local minp = it.minprice or TRADE_CFG.CRAFT_MIN
			local maxp = it.maxprice or TRADE_CFG.CRAFT_MAX
			local cur  = (STATE.craft[k] or {}).price or minp

			local sld = vgui.Create("DNumSlider", right) sld:DockMargin(5,0,0,0);
			sld:Dock(TOP); sld:SetText("Цена"); sld:SetMin(minp); sld:SetMax(maxp); sld:SetDecimals(0); sld:SetValue(cur)

			local row = vgui.Create("Panel", right); row:Dock(TOP); row:SetTall(36)
			local add = vgui.Create("DButton", row); add:Dock(LEFT); add:SetWide(200); add:SetText("Выставить/обновить")
			local del = vgui.Create("DButton", row); del:Dock(LEFT); del:DockMargin(6,0,0,0); del:SetWide(140); del:SetText("Снять с продажи")
			add.DoClick = function()
				net.Start('ent.trades.set')
					net.WriteEntity(STATE.ent)
					net.WriteString(k)
					net.WriteInt(math.floor(sld:GetValue()),32)
					net.WriteBool(true)
				net.SendToServer()
			end
			del.DoClick = function()
				net.Start('ent.trades.set')
					net.WriteEntity(STATE.ent)
					net.WriteString(k)
					net.WriteInt(0,32)
					net.WriteBool(false)
				net.SendToServer()
			end
		end
		btn._searchName = utf8.lower(it.name or "")
		return btn
	end

	local rows = {}
	local owned = {}
	for _, item in pairs(LocalPlayer():GetMCraftsInventory() or {}) do
		local it = MCrafts.GetById( item.uid )
		if it and item.item_ref then
			owned[#owned+1] = { ref = item.item_ref, config = it, name = it.name, limit = it.limit, recipe = it.recipe }
		end
	end
	MCrafts.SortByRarity(owned)

	for _, entry in ipairs(owned) do
		local btn = addRowCraft(entry.ref, entry.config)
		if btn then rows[#rows+1] = btn end
	end

	if #rows == 0 then
		local hint = vgui.Create("DLabel", scroll)
		hint:Dock(TOP); hint:SetTall(40); hint:SetWrap(true); hint:SetAutoStretchVertical(true)
		hint:SetContentAlignment(5)
		hint:SetTextColor(color_gray)
		hint:SetText("У вас нет крафтов, которые можно выставить на продажу")
	end

	search.OnChange = function(s)
		local q = utf8.lower(s:GetText() or "")
		for _, b in ipairs(rows) do
			b:SetVisible(q == "" or (b._searchName and b._searchName:find(q,1,true)))
		end
	end

	local sc2 = vgui.Create("DScrollPanel", right); sc2:Dock(FILL); sc2:GetVBar():SetWide(0)
	local listed = {}
	for ref, lot in pairs(STATE.craft or {}) do
		local it = istable(lot) and MCrafts.GetById( lot.item )
		if not it or it.blocked then continue end

		listed[#listed+1] = { ref = ref, config = it, name = it.name, limit = it.limit, recipe = it.recipe, price = lot.price }
	end
	MCrafts.SortByRarity(listed)

	for _, entry in ipairs(listed) do
		local k, it, price = entry.ref, entry.config, entry.price

		local row = vgui.Create("DButton", sc2); row:Dock(TOP); row:SetTall(28); row:SetText("") row:DockMargin(2,3,0,0);
		row.Paint = function(s,w,h)
			local rarity = MCrafts.RARITIES[MCrafts.GetRarity(it)]
			surface.SetDrawColor(color_green); surface.DrawOutlinedRect(0,0,w,h,1)
			surface.SetFont(GetFontBold(10))
			surface.SetTextColor(rarity.clr); surface.SetTextPos(6,4); surface.DrawText(it.name)
			surface.SetTextColor(color_white); surface.SetTextPos(w-90,4); surface.DrawText(price.."Р")
		end
		row.DoClick = function()
			net.Start('ent.trades.set')
				net.WriteEntity(STATE.ent)
				net.WriteString(k)
				net.WriteInt(0,32)
				net.WriteBool(false)
			net.SendToServer()
		end
	end
end

local function listDonateOwner()
	local f = makeFrame(800, 620, "Настройка: Донат")
	local left  = vgui.Create("EditablePanel", f); left:Dock(LEFT); left:SetWide(400)
	local right = vgui.Create("EditablePanel", f); right:Dock(FILL)

	local search = vgui.Create("DTextEntry", left)
	search:Dock(TOP); search:SetTall(28); search:SetPlaceholderText("Поиск по названию")
	search:SetDrawLanguageID(false)
	local scroll = vgui.Create("DScrollPanel", left); scroll:Dock(FILL); scroll:GetVBar():SetWide(0)

	local rows = {}

	local function addRow(pid, uid, item)
		local btn = vgui.Create("DButton", scroll)
		btn:Dock(TOP); btn:SetTall(28); btn:DockMargin(0,0,0,4); btn:SetText("")
		btn.Paint = function(s,w,h)
			local d = STATE.donate[pid]
			local listed = d ~= nil
			surface.SetDrawColor(listed and Color(80,220,120) or color_white)
			surface.DrawOutlinedRect(0,0,w,h,1)

			surface.SetFont(GetFontBold(10))
			surface.SetTextColor(color_white)
			surface.SetTextPos(6,6)
			surface.DrawText(item.name)

			if listed then
				surface.SetTextColor(Color(80,220,120))
				local txt = "•  "..(d.price or 0).."Р"
				local tw,_ = surface.GetTextSize(txt)
				surface.SetTextPos(w - tw - 10, 6)
				surface.DrawText(txt)
			else
				surface.SetTextColor(color_gray)
				local txt = "Не выставлен"
				local tw,_ = surface.GetTextSize(txt)
				surface.SetTextPos(w - tw - 10, 6)
				surface.DrawText(txt)
			end
		end
		btn.DoClick = function()
			right:Clear()
			local lbl = vgui.Create("DLabel", right); lbl:Dock(TOP); lbl:SetTall(24); lbl:SetText(item.name)

			local minp = math.floor(item.price * 0.8)
			local maxp = item.price
			local cur  = (STATE.donate[pid] and STATE.donate[pid].price) or minp

			local sld = vgui.Create("DNumSlider", right)
			sld:Dock(TOP); sld:SetText("Цена"); sld:SetMin(minp); sld:SetMax(maxp); sld:SetDecimals(0); sld:SetValue(cur)

			local row = vgui.Create("Panel", right); row:Dock(TOP); row:SetTall(36)
			local add = vgui.Create("DButton", row); add:Dock(LEFT); add:SetWide(180); add:SetText("Выставить/обновить")
			local del = vgui.Create("DButton", row); del:Dock(LEFT); del:DockMargin(6,0,0,0); del:SetWide(120); del:SetText("Снять")

			add.DoClick = function()
				net.Start('ent.trades.set_d')
					net.WriteEntity(STATE.ent)
					net.WriteUInt(pid,32)
					net.WriteInt(math.floor(sld:GetValue()),32)
					net.WriteString(uid)
					net.WriteBool(true) -- выставить/обновить
				net.SendToServer()
			end

			del.DoClick = function()
				net.Start('ent.trades.set_d')
					net.WriteEntity(STATE.ent)
					net.WriteUInt(pid,32)
					net.WriteInt(0,32)
					net.WriteString(uid)
					net.WriteBool(false) -- снять
				net.SendToServer()
			end
		end

		btn._searchName = utf8.lower(item.name or "")
		table.insert(rows, btn)
	end

	IGS.GetMyPurchases(function(r)
		for _, v in pairs(r or {}) do
			local item = IGS.GetItemByUID(v.item)
			if item and item.category == (TRADE_CFG.DONATE_ALLOWED_CATEGORY or "Оружие") then
				addRow(v.id, v.item, item)
			end
		end
	end)

	search.OnChange = function(s)
		local q = utf8.lower(s:GetText() or "")
		for _, b in ipairs(rows) do
			b:SetVisible(q == "" or (b._searchName and b._searchName:find(q,1,true)))
		end
	end

	local sc2 = vgui.Create("DScrollPanel", right); sc2:Dock(FILL); sc2:GetVBar():SetWide(0)
	for pid, d in pairs(STATE.donate or {}) do
		local item = IGS.GetItemByUID(d.item)
		if not item then continue end
		local row = vgui.Create("DButton", sc2); row:Dock(TOP); row:SetTall(26); row:SetText("")
		row.Paint = function(s,w,h)
			surface.SetDrawColor(color_white); surface.DrawOutlinedRect(0,0,w,h,1)
			surface.SetFont(GetFontBold(10))
			surface.SetTextColor(color_white); surface.SetTextPos(6,5); surface.DrawText(item.name)
			surface.SetTextPos(w-90,5); surface.DrawText((d.price or 0).."Р")
		end
		row.DoClick = function()
			net.Start('ent.trades.set_d')
				net.WriteEntity(STATE.ent)
				net.WriteUInt(pid,32)
				net.WriteInt(0,32)
				net.WriteString(d.item or "")
				net.WriteBool(false)
			net.SendToServer()
		end
	end
end


local function listBuyerCraft()
	local f = makeFrame(520, 620, "Покупка крафта")
	local scroll = vgui.Create("DScrollPanel", f); scroll:Dock(FILL); scroll:GetVBar():SetWide(0)

	local lots = {}
	for ref, lot in pairs(STATE.craft or {}) do
		local it = istable(lot) and MCrafts.GetById( lot.item )
		if not it or it.blocked then continue end

		lots[#lots+1] = { ref = ref, config = it, name = it.name, limit = it.limit, recipe = it.recipe, price = lot.price }
	end
	MCrafts.SortByRarity(lots)

	for _, entry in ipairs(lots) do
		local k, it, price = entry.ref, entry.config, entry.price

		local btn = vgui.Create("DButton", scroll)
		btn:Dock(TOP); btn:SetTall(32); btn:SetText(""); btn:DockMargin(0,0,0,4)
		btn.Paint = function(s,w,h)
			local canAfford = moneyOK(price)
			local outline = (canAfford and color_white) or Color(255,120,120)
			surface.SetDrawColor(outline)
			surface.DrawOutlinedRect(0,0,w,h,1)

			local rarity = MCrafts.RARITIES[MCrafts.GetRarity(it)]
			surface.SetFont(GetFontBold(10)); surface.SetTextColor(rarity.clr)
			surface.SetTextPos(6,8); surface.DrawText(it.name)

			local statusCol = canAfford and color_green or Color(255,120,120)
			local statusTxt = canAfford and "В продаже" or "Недостаточно средств"
			surface.SetTextColor(statusCol)
			local statw,_ = surface.GetTextSize(statusTxt)
			surface.SetTextPos(w - statw - 90, 8)
			surface.DrawText(statusTxt)

			surface.SetTextColor(color_white)
			surface.SetTextPos(w - 80, 8); surface.DrawText(price.."Р")
		end
		btn.DoClick = function()
			LiveConfirmPurchase(STATE.ent, 1, k, it.name, price, function(final)
				if not moneyOK(final) then
					notifyErr("Недостаточно средств ("..final.."₽)")
					return
				end
				net.Start('ent.trades.buy')
					net.WriteEntity(STATE.ent)
					net.WriteString(k)
				net.SendToServer()
				f:Close()
			end)
		end
	end
end

local function listBuyerDonate()
	local f = makeFrame(520, 620, "Покупка доната")
	local scroll = vgui.Create("DScrollPanel", f); scroll:Dock(FILL); scroll:GetVBar():SetWide(0)
	for pid, d in pairs(STATE.donate or {}) do
		local item = IGS.GetItemByUID(d.item)
		if not item then continue end
		local price = d.price or 0

		local btn = vgui.Create("DButton", scroll)
		btn:Dock(TOP); btn:SetTall(32); btn:SetText(""); btn:DockMargin(0,0,0,4)
		btn.Paint = function(s,w,h)
			local canAfford = moneyOK(price)
			surface.SetDrawColor(canAfford and color_white or Color(255,120,120))
			surface.DrawOutlinedRect(0,0,w,h,1)

			surface.SetFont(GetFontBold(10)); surface.SetTextColor(color_white)
			surface.SetTextPos(6,8); surface.DrawText(item.name)

			local statusTxt = canAfford and "В продаже" or "Недостаточно средств"
			local statusCol = canAfford and color_green or Color(255,120,120)
			surface.SetTextColor(statusCol)
			local statw,_ = surface.GetTextSize(statusTxt)
			surface.SetTextPos(w - statw - 90, 8)
			surface.DrawText(statusTxt)

			surface.SetTextColor(color_white)
			surface.SetTextPos(w - 80, 8); surface.DrawText(price.."Р")
		end
		btn.DoClick = function()
			LiveConfirmPurchase(STATE.ent, 2, pid, item.name, price, function(final)
				if not moneyOK(final) then
					notifyErr("Недостаточно средств ("..final.."₽)")
					return
				end
				net.Start('ent.trades.buy_d')
					net.WriteEntity(STATE.ent)
					net.WriteUInt(pid,32)
				net.SendToServer()
				f:Close()
			end)
		end
	end
end

local function selltrade()
	net.Start("ent.trades.sellent")
		net.WriteEntity(STATE.ent)
	net.SendToServer()
end

-- Главное окно
local function openMain()
	local f = makeFrame(420, 130, STATE.isOwner and "Настройка" or "Покупка")
	local scroll = vgui.Create("DScrollPanel", f); scroll:Dock(FILL); scroll:GetVBar():SetWide(0)

	local opts = STATE.isOwner and {
		{name = "Продажа крафта", cb = listCraftOwner},
		{name = "Продажа доната", cb = listDonateOwner},
		{name = "Продать лавку", cb = selltrade},
	} or {
		{name = "Покупка крафта", cb = listBuyerCraft},
		{name = "Покупка доната", cb = listBuyerDonate},
	}

	for _, o in ipairs(opts) do
		local b = vgui.Create("DButton", scroll)
		b:Dock(TOP); b:SetTall(30); b:SetText(""); b:DockMargin(0,4,0,0)
		b.Paint = function(s,w,h)
			surface.SetDrawColor(color_white); surface.DrawOutlinedRect(0,0,w,h,1)
			surface.SetFont(GetFontBold(10)); surface.SetTextColor(color_white)
			surface.SetTextPos(6,7); surface.DrawText(o.name)
		end
		b.DoClick = function() f:Close(); o.cb() end
	end
end

net.Receive('ent.trades.quote', function()
	local ent  = net.ReadEntity()
	local kind = net.ReadUInt(2)
	local id   = net.ReadString()
	local p    = net.ReadInt(32)
	local key  = ent:EntIndex() .. ":" .. kind .. ":" .. id
	local cb   = QUOTE_WAIT[key]
	QUOTE_WAIT[key] = nil
	if cb then cb(p) end
end)

net.Receive('ent.trades.open', function()
	STATE.ent = net.ReadEntity()
	STATE.isOwner = net.ReadBool()
	openMain()
end)

net.Receive('ent.trades.sync', function()
	local ent = net.ReadEntity()
	if not IsValid(ent) then return end
	if STATE.ent ~= ent then STATE.ent = ent end
	STATE.craft = net.ReadTable() or {}
	STATE.donate = net.ReadTable() or {}
	STATE.lastRefresh = CurTime()
end)

