-- oink.industries
-- lua source: addons/script_f4/lua/autorun/gmodrp_f4.lua
if(SERVER)then
	resource.AddSingleFile("resource/fonts/VKSansDisplay-Bold.ttf")
	resource.AddSingleFile("resource/fonts/VKSansDisplay-DemiBold.ttf")
	resource.AddSingleFile("resource/fonts/VKSansDisplay-Medium.ttf")
	resource.AddSingleFile("resource/fonts/VKSansDisplay-Regular.ttf")

	return
end

if file.Exists('vg/addons/f4/vg_addon.lua', 'LUA') then return end

// FUNCS

local _b = ScrW()
local function ss(a)
	return a / 1920 * _b
end

hook.Add("OnScreenSizeChanged", "MRPDM", function()
	_b = ScrW()
end)

local function getMat(path, params)
	return WebMaterial("materials/mrp_f4/" .. path .. ".png", "mips smooth " .. (params || ""))
end

local blur = Material("pp/blurscreen")
function drawBlur(panel, amount)
	local x, y = panel:LocalToScreen(0, 0)
	local scrW, scrH = ScrW(), ScrH()
	surface.SetDrawColor(255, 255, 255)
	surface.SetMaterial(blur)

	for i = 1, 3 do
		blur:SetFloat("$blur", (i / 3) * (amount || 6))
		blur:Recompute()
		render.UpdateScreenEffectTexture()
		surface.DrawTexturedRect(x * -1, y * -1, scrW, scrH)
	end
end

local function createScrollPanel(parent, clr)
	local scrollpanel = vgui.Create("DScrollPanel", parent)

	local sbar = scrollpanel:GetVBar()
	sbar:SetWide(ss(4))

	local grip = sbar.btnGrip
	grip:SetCursor("hand")

	function sbar:Paint(w, h)
		surface.SetDrawColor(0, 0, 0, 150)
		surface.DrawRect(0, 0, w, h)
	end

	function sbar.btnUp:Paint(w, h) end
	function sbar.btnDown:Paint(w, h) end

	function grip:Paint(w, h)
		surface.SetDrawColor(clr)
		surface.DrawRect(0, 0, w, h)
	end

	return scrollpanel
end

// FONTS

surface.CreateFont("MRPF4::Path", {
	font = "VK Sans Display DemiBold",
	size = ss(18),
	extended = true
})

surface.CreateFont("MRPF4::Menu", {
	font = "VK Sans Display Medium",
	size = ss(23),
	extended = true
})

surface.CreateFont("MRPF4::MenuSpecial", {
	font = "VK Sans Display Bold",
	size = ss(23),
	extended = true
})

surface.CreateFont("MRPF4::MenuSpecial2", {
	font = "VK Sans Display Bold",
	size = ss(23),
	extended = true,
	underline = true
})

surface.CreateFont("MRPF4::JobTitle", {
	font = "VK Sans Display DemiBold",
	size = ss(23),
	extended = true
})

surface.CreateFont("MRPF4::JobSubtitle", {
	font = "VK Sans Display Regular",
	size = ss(18),
	extended = true
})

surface.CreateFont("MRPF4::IsVip", {
	font = "VK Sans Display Bold",
	size = ss(19),
	extended = true
})

surface.CreateFont("MRPF4::AchievementProgress", {
	font = "VK Sans Display Regular",
	size = ss(19),
	extended = true
})

// VARS

local clr_path, clr_whitea = Color(255, 255, 255, 90), Color(255, 255, 255, 150)
local mat_gradient, mat_donate, mat_crafting = getMat("gradient"), getMat("menu/donate"), getMat("menu/crafting")

local f4_actions = {
	{
		actions = {
			{
				title = "Передать деньги",
				func = function()
					local mm = LocalPlayer():GetMoney()
					ui.NumberRequest('Передать деньги', 'Введите сумму\n У вас $' .. mm, 2, 1, LocalPlayer():GetMoney(), function(a)
						cmd.Run('give', tostring(a))
					end)
				end,
			},
			{
				title = "Выбросить деньги",
				func = function()
					local mm = LocalPlayer():GetMoney()
					ui.NumberRequest('Выбросить пачку денег', 'Введите сумму\n У вас $' .. mm, 2, 1, LocalPlayer():GetMoney(), function(a)
						cmd.Run('dropmoney', tostring(a))
					end)
				end,
			},
		}
	},
	{
		actions = {
			{
				title = "Продать все двери",
				func = function()
					cmd.Run('sellall')
				end,
			},
			{
				title = "Выбросить текущее оружие",
				func = function()
					cmd.Run('drop')
				end,
			},
			{
				title = "Уволить человека",
				func = function()
					ui.PlayerRequest(function(v)
						ui.StringRequest('Уволить игрока', 'Введите причину', '', function(a)
							if IsValid(v) then
								cmd.Run('demote', v:SteamID(), a)
							end
						end)
					end)
				end,
			},
		}
	},
	{
		actions = {
			{
				title = "Установить название профессии",
				func = function()
					ui.StringRequest('Установить название профессии', 'Введите новое название профессии', '', function(a)
						cmd.Run('job', a)
					end)
				end,
			},
			{
				title = "Сменить ролевое имя",
				func = function()
					ui.StringRequest('Сменить ролевое имя', 'Введите новое ролевое имя (на английском)', '', function(a)
						cmd.Run('name', a)
					end)
				end,
			},
			{
				title = "Случайное число",
				func = function()
					cmd.Run('roll')
				end,
			},
			{
				title = "Бросить кубик",
				func = function()
					cmd.Run('dice')
				end,
			},
			{
				title = "Вытащить карту",
				func = function()
					cmd.Run('cards')
				end,
			},
			{
				title = "Подбросить монетку",
				func = function()
					cmd.Run('coins')
				end,
			},
			{
				title = "Заказать Убийство",
				func = function()
					ui.PlayerRequest(function(v)
						ui.StringRequest('Заказать убийство', 'Укажите цену за убийство (' .. rp.FormatMoney(rp.cfg.HitMinCost) .. ' - ' .. rp.FormatMoney(rp.cfg.HitMaxCost) .. ')?', '', function(a)
							if IsValid(v) then
								cmd.Run('hit', v:SteamID(), a)
							end
						end)
					end)
				end,
			},
		}
	},
	{
		check = function(ply) return ply:IsCP() end,
		actions = {
			{
				title = "Объявить в розыск",
				func = function()
					ui.PlayerRequest(function(v)
						ui.StringRequest('Объявить в розыск', 'Введите причину', '', function(a)
							if IsValid(v) then
								cmd.Run('want', v:SteamID(), a)
							end
						end)
					end)
				end,
			},
			{
				title = "Снять розыск",
				func = function()
					local wantedplayers = table.Filter(player.GetAll(), function(v)
						return v:IsWanted()
					end)
					ui.PlayerRequest(wantedplayers, function(v)
						cmd.Run('unwant', v:SteamID())
					end)
				end,
			},
			{
				title = "Запросить ордер на обыск",
				func = function()
					ui.PlayerRequest(function(v)
						ui.StringRequest('Запросить ордер на обыск', 'Введите причину', '', function(a)
							if IsValid(v) then
								cmd.Run('warrant', v:SteamID(), a)
							end
						end)
					end)
				end,
			},
		}
	},
}

local f4_achievements = {
	["Тук-тук"] = Color(255, 63, 63, 10),
	["Доктор"] = Color(255, 63, 63, 10),
	["DIY"] = Color(51, 186, 121, 10),
	["Детектив"] = Color(51, 89, 186, 10),
	["Мусорщик"] = Color(186, 124, 51, 10),
	["Лудоман"] = Color(255, 178, 63, 10),
}

local f4_crosshairs = {
	{
		name = "Круглый",
		id = "circle"
	},
	{
		name = "Круглый пустой",
		id = "circle_empty"
	},
	{
		name = "Круглый с перекрестием",
		id = "circle_empty_cross"
	},
	{
		name = "Квадратный",
		id = "rect"
	},
	{
		name = "Квадратный пустой",
		id = "rect_empty"
	},
	{
		name = "Перекрёстный",
		id = "cross"
	}
}

CreateClientConVar("gmodrp_crosshair", "circle", true)
CreateClientConVar("gmodrp_crosshair_size", "6", true, false, "", 5, 100)

CreateClientConVar("gmodrp_crosshair_r", "255", true, false, "", 0, 255)
CreateClientConVar("gmodrp_crosshair_g", "255", true, false, "", 0, 255)
CreateClientConVar("gmodrp_crosshair_b", "255", true, false, "", 0, 255)

// MENU

local f4VGUI

local function closeF4()
	f4VGUI:Stop()
	f4VGUI:AlphaTo(0, .2, 0, function() f4VGUI:Remove() end)
end

local function buildF4()
	if(IsValid(f4VGUI))then f4VGUI:Remove() end

	local ply = LocalPlayer()

	f4VGUI = vgui.Create("EditablePanel")
	f4VGUI:SetSize(ss(1188), ss(850))
	f4VGUI:Center()

	function f4VGUI:Paint(w, h)
		drawBlur(self, 2)

		surface.SetDrawColor(0, 0, 0, 150)
		surface.DrawRect(0, 0, w, h)
	end

	function f4VGUI:OnKeyCodePressed(key)
		if(key == KEY_F4)then closeF4() end
	end

	local header, o = vgui.Create("EditablePanel", f4VGUI), ss(20)
	header:SetPos(o, o)
	header:SetSize(ss(1148), ss(51))

	local close, __o = vgui.Create("MRPF4::Button", header), ss(14)
	close:Dock(RIGHT)
	close:DockMargin(0, __o, __o, __o)
	close:SetWide(ss(23))
	close.bg, close.DoClick = getMat("close"), closeF4

	local menuX, menuY, menuW, menuH = ss(20), ss(91), ss(212), ss(63)

	local pageX, pageY, pageW, pageH, tabs, activeTab = ss(252), ss(91), ss(916), ss(740), {}

	function f4VGUI:SwitchTab(new)
		if(activeTab.title == new)then return end

		local _new = tabs[new]
		local canOpen = _new.canOpen
		if(canOpen && !canOpen())then return end

		local oldPage = activeTab.panel

		oldPage:Stop()
		oldPage:AlphaTo(0, .1, 0, function()
			oldPage:Hide()

			local newPage = _new.panel

			newPage:Reload()
			newPage:Stop()
			newPage:Show()
			newPage:AlphaTo(255, .1)

			tabs[activeTab.title].menu.selected, _new.menu.selected = false, true

			local clr = _new.color
			activeTab = { title = new, color = clr, aclr = ColorAlpha(clr, 50), panel = newPage }
		end)
	end

	function f4VGUI:ReloadCurrent()
		activeTab.panel:Reload()
	end

	function f4VGUI:AddTab(title, icon, color, pnl, isntpage, canOpen)
		local menubtn = vgui.Create("MRPF4::MenuButton", f4VGUI)
		menubtn:SetPos(menuX, menuY)
		menubtn:SetSize(menuW, menuH)
		menubtn.title, menubtn.color, menubtn.icon, menuY = title, color, icon, menuY + menuH

		local page
		if(isntpage)then
			menubtn.DoClick = function() pnl() end
		else
			page = vgui.Create("EditablePanel", f4VGUI)
			page:Hide()
			page:SetPos(pageX, pageY)
			page:SetSize(pageW, pageH)
			page.clr, page.Reload = color, function() end

			pnl(page)
			menubtn.DoClick = function() self:SwitchTab(title) end
		end

		tabs[title] = {
			color = color,
			panel = page,
			menu = menubtn,
			canOpen = canOpen,
		}

		if(activeTab)then return end

		activeTab, menubtn.selected = { title = title, color = color, aclr = ColorAlpha(color, 50), panel = page }, true
		page:Show()
	end

	function header:Paint(w, h)
		surface.SetDrawColor(0, 0, 0, 150)
		surface.DrawRect(0, 0, w, h)

		local h2 = h/2

		draw.SimpleText("Меню сервера  >", "MRPF4::Path", ss(19), h2, clr_path, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		draw.SimpleText(activeTab.title, "MRPF4::Path", ss(148), h2, activeTab.aclr, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	end

	f4VGUI:AddTab("Действия", getMat("menu/actions"), Color(255, 63, 63), function(page)
		local scrollpanel = createScrollPanel(page, page.clr)
		scrollpanel:Dock(FILL)

		function page:Reload()
			scrollpanel:Clear()

			local lastY, o, o2, w, w2, h = 0, ss(8), ss(22), ss(442), ss(892), ss(63)

			for k, v in ipairs(f4_actions) do
				local check = v.check
				if(check && !check(ply))then continue end

				local actions = v.actions
				local _actions = #actions
				local lastX, islastbig, last = 0, _actions % 2 == 1, true

				for i = 1, _actions do
					last = !last

					local btn, big, v = vgui.Create("MRPF4::Button", scrollpanel), i == _actions && islastbig, actions[i]
					btn:SetPos(lastX, lastY)
					btn:SetSize(big && w2 || w, h)
					btn.DoClick, btn.text = v.func, v.title

					if(last || big)then
						lastX, lastY = 0, lastY + h + o
					else
						lastX = w + o
					end
				end

				lastY = lastY + o2
			end
		end
	end)

	--f4VGUI:AddTab("Бонусы", mat_donate, Color(255, 63, 63), function(page)
	--	local scrollpanel = createScrollPanel(page, page.clr)
	--	scrollpanel:Dock(FILL)
--
	--	function page:Reload()
	--		scrollpanel:Clear()
--
	--		for _, v in pairs(bonuses) do
	--			local main = vgui.Create("EditablePanel", scrollpanel)
	--			main:Dock(TOP)
	--			main:SetSize(scrollpanel:GetWide(), 50)
	--			main:DockMargin(5, 5, 5, 0)
	--			main.Paint = function(self, w, h)
	--				surface.SetDrawColor(0, 0, 0, 100)
	--				surface.DrawRect(0, 0, w, h)
--
	--				surface.SetFont("MRPF4::Menu")
	--				surface.SetTextPos(20, 15)
	--				surface.SetTextColor(color_white)
	--				surface.DrawText(v.name)
	--			end
--
	--			local bt = vgui.Create("DButton", main)
	--			bt:Dock(RIGHT)
	--			bt:DockMargin(0, 5, 15, 5)
	--			bt:SetSize(150, 20)
	--			bt:SetFontInternal("MRPF4::Menu")
	--			bt:SetTextColor(color_white)
	--			bt:SetText(LocalPlayer():GetPData('VKRewardUmb'..v.id) and "Активировано" or  "Активировать")
	--			bt.Paint = function(self, w, h)
	--				surface.SetDrawColor(0, 0, 0, self:IsHovered() and 150 or 100)
	--				surface.DrawRect(0, 0, w, h)
	--			end
--
	--			bt.DoClick = function()
	--				if LocalPlayer():GetPData('VKRewardUmb'..v.id) then return end
	--				ui.StringRequest('Ссылка на ваш профиль', 'Прежде чем идти дальше, напишите в сообщения группы что-нибудь! В противном случае код для подтверждения страницы не придет.\nВведите ссылку на страницу:', '', function(a)
	--					net.Start("CodeSendToUser")
	--						net.WriteString(a)
	--						net.WriteString(v.id)
	--					net.SendToServer()
	--				end)
	--			end
--
	--			local lk = vgui.Create("DButton", main)
	--			lk:Dock(RIGHT)
	--			lk:DockMargin(0, 5, 15, 5)
	--			lk:SetSize(100, 20)
	--			lk:SetFontInternal("MRPF4::Menu")
	--			lk:SetTextColor(color_white)
	--			lk:SetText("Группа")
	--			lk.Paint = function(self, w, h)
	--				surface.SetDrawColor(0, 0, 0, self:IsHovered() and 150 or 100)
	--				surface.DrawRect(0, 0, w, h)
--
	--			end
--
	--			lk.DoClick = function()
	--				gui.OpenURL(v.link)
	--			end
	--		end
	--	end
	--end)

	f4VGUI:AddTab("Профессии", getMat("menu/jobs"), Color(63, 255, 105), function(page)
		local mainclr = page.clr

		local scrollpanel = createScrollPanel(page, mainclr)
		scrollpanel:Dock(FILL)
		scrollpanel:DockMargin(0, 0, ss(305), 0)

		local selected = {}

		local info, _o = vgui.Create("EditablePanel", page), ss(10)
		info:SetSize(ss(285), pageH)
		info:SetPos(pageW - info:GetWide(), 0)

		function info:Paint(w, h)
			local team, y = selected.team, h - ss(109)

			surface.SetDrawColor(0, 0, 0, 150)
			surface.DrawRect(0, 0, w, h)

			draw.SimpleText(team.name, "MRPF4::JobTitle", w/2, ss(24), team.color, TEXT_ALIGN_CENTER)
			draw.SimpleText(selected.count, "MRPF4::JobSubtitle", ss(18), y, clr_whitea)
			draw.SimpleText("+$" .. team.salary, "MRPF4::JobSubtitle", w - ss(19), y, clr_whitea, TEXT_ALIGN_RIGHT)

		end

		local become = vgui.Create("MRPF4::Button", info)
		become:Dock(BOTTOM)
		become:DockMargin(_o, 0, _o, _o)
		become:SetTall(ss(63))
		become.clr, become.text, become.ar, _o = mainclr, "Выбрать", 140, ss(15)

		function become:DoClick()
			if tobool(selected.team.vote) then
				cmd.Run('vote'..selected.team.command)
			else
				cmd.Run(selected.team.command)
			end
			closeF4()
		end

		local lastmdl, mdls

		local left = vgui.Create("MRPF4::Button", become)
		left:Dock(LEFT)
		left:DockMargin(_o, _o, 0, _o)
		left:SetWide(ss(33))
		left.bg = getMat("arrow_left")

		local right = vgui.Create("MRPF4::Button", become)
		right:Dock(RIGHT)
		right:DockMargin(0, _o, _o, _o)
		right:SetWide(left:GetWide())
		right.bg = getMat("arrow_right")

		local model = vgui.Create("DModelPanel", info)
		model:SetPos(ss(10), ss(75))
		model:SetSize(info:GetWide(), ss(461))

		function model:UpdateModel(mdl)
			self:SetModel(mdl)

			local mn, mx = self.Entity:GetRenderBounds()
			local size = math.abs(mn.x) + math.abs(mx.x)
			size = math.max(size, math.abs(mn.y) + math.abs(mx.y))
			size = math.max(size, math.abs(mn.z) + math.abs(mx.z)) * 2.5

			self:SetFOV(10)
			self:SetCamPos(Vector(size, size, size * .5))
			self:SetLookAt((mn + mx) * 0.5)
		end

		function left:DoClick()
			lastmdl = lastmdl + 1
			if(lastmdl > #mdls)then lastmdl = 1 end

			model:UpdateModel(mdls[lastmdl])
			rp.SetJobModel(selected.team.team, lastmdl + 1)
		end

		function right:DoClick()
			lastmdl = lastmdl - 1
			if(lastmdl < 1)then lastmdl = #mdls end

			model:UpdateModel(mdls[lastmdl])
			rp.SetJobModel(selected.team.team, lastmdl + 1)
		end

		local function selectJob(self)
			if(selected == self)then return end

			selected.selected, self.selected, selected = false, true, self

			local team = self.team
			local mdl = team.model
			local ismdls = istable(mdl)
			local _mdl = rp.GetJobModel(team.team) || (ismdls && mdl[1] || mdl)

			model:UpdateModel(_mdl)

			left:SetVisible(ismdls)
			right:SetVisible(ismdls)

			if(ismdls)then
				mdls = mdl

				for k, v in ipairs(mdl) do
					if(v == _mdl)then lastmdl = k break end
				end
			end
		end

		function page:Reload()
			local h, ___o = ss(87), ss(10)
			local o2 = ___o * 2

			scrollpanel:Clear()
			if(!istable(selected))then selected.selected, selected = false, {} end

			local jobs_case, jobs_other = {}, {}
			for _, v in ipairs(rp.teams) do
				if v.customCheckInfo == "Кейсы" then
					jobs_case[#jobs_case + 1] = v
				else
					jobs_other[#jobs_other + 1] = v
				end
			end

			for _, d in ipairs({jobs_case, jobs_other}) do
				for k, v in ipairs(d) do
					if v.admin == true && !ply:IsAdmin() then continue end
					if v.nof then continue end

					local job = vgui.Create("MRPF4::Job", scrollpanel)
					job:Dock(TOP)
					job:DockMargin(0, 0, o2, ___o)
					job:SetTall(h)
					job:SetTeam(v)
					job.DoClick = selectJob

					if (istable(selected)) then selectJob(job) end
				end
			end
		end
	end)

	f4VGUI:AddTab("Магазин", getMat("menu/shop"), Color(63, 151, 255), function(page)
		local buyAmmoBtn = vgui.Create("MRPF4::Button", page)
		buyAmmoBtn:Dock(TOP)
		buyAmmoBtn:DockMargin(0, 0, ss(20), ss(10))
		buyAmmoBtn:SetTall(ss(63))
		buyAmmoBtn.text = "Купить патроны на текущее оружие"
		buyAmmoBtn.clr = page.clr
		buyAmmoBtn.ar = 140

		function buyAmmoBtn:DoClick()
			local wep = LocalPlayer():GetActiveWeapon()
			if not IsValid(wep) or not wep.Primary or not wep.Primary.Ammo then
				chat.AddText(Color(255,0,0), "[Ошибка] Нельзя купить патроны для этого оружия!")
				return
			end
			RunConsoleCommand("rp", "buyammo", wep.Primary.Ammo)
		end

		local scrollpanel = createScrollPanel(page, page.clr)
		scrollpanel:Dock(FILL)

		function page:Reload()
			local h, ___o, team = ss(87), ss(10), ply:Team()
			local o2 = ___o * 2

			scrollpanel:Clear()

			local tabl = {}

			table.Add(tabl, rp.shipments)
			table.Add(tabl, rp.entities)

			for k, v in pairs(tabl) do
				local allowed = v.allowed
				if allowed && (allowed[team] != true) then PrintTable(v) print(team) continue end

				local shipment = vgui.Create("MRPF4::Shipment", scrollpanel)
				shipment:Dock(TOP)
				shipment:DockMargin(0, 0, o2, ___o)
				shipment:SetTall(h)
				shipment:SetShipment(v)
			end
		end
	end)

	f4VGUI:AddTab("Аксессуары", getMat("menu/accessories"), Color(251, 62, 255), function(page)
		local mainclr, mX, mW, mH, mS, catbtns, first, selected, selectedhat = page.clr, 0, ss(139), ss(63), ss(10), {}

		local scrollpanel = createScrollPanel(page, mainclr)
		scrollpanel:Dock(FILL)
		scrollpanel:DockMargin(0, 0, ss(305), 0)

		local grid, w, s = vgui.Create("DGrid", scrollpanel), ss(128), ss(25)
		grid:SetPos(0, ss(83))
		grid:SetCols(4)
		grid:SetColWide(w + s)
		grid:SetRowHeight(w + s)

		local info = vgui.Create("EditablePanel", page)
		info:SetSize(ss(285), page:GetTall())
		info:SetX(page:GetWide() - info:GetWide())

		function info:Paint(w, h)
			surface.SetDrawColor(0, 0, 0, 150)
			surface.DrawRect(0, 0, w, h)

			if selectedhat then
				draw.SimpleText(selectedhat.tab.name, "MRPF4::JobTitle", w/2, ss(24), color_white, TEXT_ALIGN_CENTER)
			end
		end

		local model = vgui.Create("DModelPanel", info)
		model:SetMouseInputEnabled(false)
		model:SetFOV(20)
		model:SetPos(ss(60), ss(70))
		model:SetSize(ss(165), ss(470))

		function model:DrawModel()
			local ent = self.Entity
			ent:DrawModel()

			if selectedhat then
				rp.hats.Render(ent, rp.hats.List[selectedhat.uid])
			end
		end

		local btn1 = vgui.Create("MRPF4::Button", info)
		btn1:Dock(BOTTOM)
		btn1:DockMargin(mS, 0, mS, mS)
		btn1:SetTall(ss(63))
		btn1.text, btn1.clr, btn1.textclr = "{rp}", Color(242, 179, 75), color_black

		function btn1:DoClick()
			if(self.equipped)then
				cmd.Run(self.status && "removeapparel" || "setapparel", selectedhat.uid)
				return
			end

			local tab = selectedhat.tab

			ui.BoolRequest(
				"Подтверждение",
				"Вы уверены, что хотите приобрести '" .. tab.name .. "' за " .. rp.FormatMoney(tab.price) .. "?",
				function(ans)
					if(!ans)then return end
					cmd.Run("buyapparel", selectedhat.uid)
				end
			)
		end

		//local btn2 = vgui.Create("MRPF4::Button", info)
		//btn2:Dock(BOTTOM)
		//btn2:DockMargin(mS, 0, mS, mS)
		//btn2:SetTall(btn1:GetTall())
		//btn2.text, btn2.clr, btn2.ar = "{rp}", Color(63, 255, 105), 150
//
		//function btn2:DoClick()
		//	cmd.Run("buyapparel", selectedhat.uid)
		//end

		local slots, curX, curY, curS, curO = {}, ss(10), ss(135), ss(48), ss(10)

		for i = 1, 4 do
			local slot = vgui.Create("EditablePanel", info)
			slot:SetPos(curX, curY)
			slot:SetSize(curS, curS)

			curY = curY + curS + curO

			function slot:Paint(w, h)
				surface.SetDrawColor(255, 255, 255, 10)
				surface.DrawRect(0, 0, w, h)
			end

			slots[i] = slot

			local preview = vgui.Create("DModelPanel", slot)
			preview:Dock(FILL)

			function preview:UpdateModel(mdl)
				self:SetModel(mdl)

				local mn, mx = self.Entity:GetRenderBounds()
				local size = math.abs(mn.x) + math.abs(mx.x)
				size = math.max(size, math.abs(mn.y) + math.abs(mx.y))
				size = math.max(size, math.abs(mn.z) + math.abs(mx.z)) * 2.5

				self:SetFOV(20)
				self:SetCamPos(Vector(size, size, size * .5))
				self:SetLookAt((mn + mx) * 0.5)
			end

			function slot:Show(mdl)
				preview:Show()
				preview:UpdateModel(mdl)
			end

			function slot:Hide() preview:Hide() end
		end

		local function updateModel(mdl)
			local ent = model.Entity
			model:SetModel(mdl)

			local hz = 60
			if(IsValid(ent))then
				local headBone = ent:LookupBone("ValveBiped.Bip01_Head1")
				if(headBone)then hz = ent:GetBonePosition(headBone).z end
			end

			if(hz < 5)then hz = 40 end
			hz = hz * 0.6

			model:SetCamPos(Vector(100, 0, hz))
			model:SetLookAt(Vector(0, 0, hz))
		end

		local hats, purchased = {}

		for k, v in pairs(rp.hats.Categories) do
			if(v == 1)then purchased = k break end
		end

		for k, v in pairs(rp.hats.List) do
			local cat = v.category
			local _cat = hats[cat]
			if(!_cat)then _cat = {} hats[cat] = _cat end

			_cat[#_cat + 1] = v
		end

		local function getHats(cat)
			if(cat != purchased)then return hats[cat] || {} end

			local list = {}
			for k, v in pairs(rp.hats.List) do
				if(ply:HasApparel(v.UID))then list[#list + 1] = v end
			end

			table.sort(list, function(a, b) return a.name < b.name end)

			return list
		end

		local function hatThink(self)
			local st = ply:GetApparel()[selectedhat.tab.type] == selectedhat.uid
			self.text, self.status = st && "СНЯТЬ" || "НАДЕТЬ", st
		end

		local function selectHat(btn)
			selectedhat = btn
			updateModel(ply:GetModel())

			local uid = btn.uid
			if(ply:HasApparel(uid))then
				btn1:Show()
				//btn2:Hide()
				btn1.Think, btn1.equipped = hatThink, true
			else
				local tab = btn.tab

				local price = tab.price
				btn1.Think, btn1.equipped = nil, nil

				if(price)then
					btn1:Show()
					btn1.text = rp.FormatMoney(price)
				else btn1:Hide() end

				//if(price)then
				//	btn2:Hide() // Very интересная хуйня, почему-то работает нормально только так :(
				//	btn2:Show()
				//	btn2.text = "$" .. string.Comma(price)
				//else btn2:Hide() end
			end

			local list = rp.hats.List
			for i = 1, 4 do
				local v = list[uid]
				if(v.slots[i])then slots[i]:Show(v.model) continue end
				slots[i]:Hide()
			end
		end

		local function hatUpdate(self)
			if(selectedhat != self)then return end
			selectHat(self)
		end

		local function selectCategory(cat)
			local btn = catbtns[cat]
			if(!btn)then return end

			if(selected)then selected.selected = false end

			selected = btn

			selected.selected, grid.Items, selectedhat = true, {}
			grid:Clear()


			for k, v in ipairs(getHats(cat)) do
				local but = vgui.Create("MRPF4::Hat")
				but:SetHat(v.UID, v)
				but:SetSize(w, w)
				but.DoClick, but.OnUpdate = selectHat, hatUpdate
				grid:AddItem(but)

				if(selectedhat)then continue end
				selectHat(but)
			end

			if(!selectedhat)then btn1:Hide() end
		end

		dscrll = vgui.Create("DHorizontalScroller", scrollpanel)
		dscrll:Dock(TOP)
		dscrll:SetTall(mH)
		dscrll:SetOverlap( -4 )
		dscrll.btnLeft.Paint= function()end
		dscrll.btnRight.Paint= function()end

		for k, v in pairs(rp.hats.Categories) do
			first = first || k

			local btn = vgui.Create("MRPF4::HatsCategory", dscrll)
			//btn:SetPos(mX, 0)
			btn:SetSize(mW, mH)
			btn.title, btn.color, btn.DoClick = k, mainclr, function() selectCategory(k) end
			dscrll:AddPanel(btn)

			mX, catbtns[k] = mX + mW + mS, btn
		end

		function page:Reload()
			selectCategory(first)
		end
	end)

	//f4VGUI:AddTab("Достижения", getMat("menu/achievements"), Color(255, 178, 63), function(page)
	//	local scrollpanel, o = createScrollPanel(page, page.clr), ss(10)
	//	scrollpanel:Dock(FILL)
//
	//	for k, v in ipairs(rp.achievements.SortedList) do
	//		local ach = vgui.Create("MRPF4::Achievement", scrollpanel)
	//		ach:Dock(TOP)
	//		ach:DockMargin(0, 0, 0, o)
	//		ach:SetAchievement(v)
	//	end
	//end)

	f4VGUI:AddTab("Правила", getMat("menu/rules"), Color(255, 178, 63), function(page)
		gui.OpenURL("https://docs.google.com/document/d/1g0s7M92wKzdItOEwfLC8S2wzlpGX4yvmdcKyIOg0ZZE/edit?clckid=cfbeddcf&tab=t.0")
	end, true)
	f4VGUI:AddTab("Банды", Material("icon16/group.png"), Color(110, 180, 255), function()
		closeF4()
		vg.addons.gangs.open()
	end, true)
	f4VGUI:AddTab("Крафтинг", mat_crafting, Color(255, 178, 63), function(page)
		cmd.Run('crafts')
	end, true)
	f4VGUI:AddTab("Уровни", mat_donate, Color(255, 178, 63), function(page)
		RunConsoleCommand("levels_menu")
	end, true)

	local ___o, _o = ss(10), ss(84)
	local donatebtn, btnH, btnO, btnY = vgui.Create("DButton", f4VGUI), ss(64), ss(20), f4VGUI:GetTall() - _o
	donatebtn:SetPos(btnO, btnY - _o)
	donatebtn:SetSize(ss(212), btnH)
	donatebtn:SetText("")
	donatebtn.a = 140

	function donatebtn:Paint(w, h)
		local a = Lerp(FrameTime() * 12, self.a, self:IsDown() && 90 || (self:IsHovered() && 255 || 140))
		self.a = a

		surface.SetDrawColor(255, 255, 255, a)
		surface.SetMaterial(mat_gradient)
		surface.DrawTexturedRect(0, 0, w, h)

		local s = ss(23)
		surface.SetDrawColor(0, 0, 0)
		surface.SetMaterial(mat_donate)
		surface.DrawTexturedRect(btnO, btnO, s, s)

		draw.SimpleText("Донат", "MRPF4::MenuSpecial", ss(61), h/2, color_black, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	end

	function donatebtn:DoClick()
		--gui.OpenURL("https://google.com/")
		RunConsoleCommand('say', '/donate')
		closeF4()
	end

	local discord, btnX = vgui.Create("MRPF4::Button", f4VGUI), btnO
	discord:SetPos(btnX, btnY)
	discord:SetSize(btnH, btnH)
	discord.bg, btnX = getMat("discord"), btnX + btnH + ___o
	local discordUrl = mb.GetSocialURL('discord')
	discord:SetEnabled(discordUrl ~= nil)
	discord:SetTooltip(discordUrl or 'Discord скоро')

	function discord:DoClick()
		if not discordUrl then return end
		gui.OpenURL(discordUrl)
		closeF4()
	end

	local vk = vgui.Create("MRPF4::Button", f4VGUI)
	vk:SetPos(btnX, btnY)
	vk:SetSize(btnH, btnH)
	vk.bg, btnX = getMat("vk"), btnX + btnH + ___o
	local vkUrl = mb.GetSocialURL('vkontakte')
	vk:SetEnabled(vkUrl ~= nil)
	vk:SetTooltip(vkUrl or 'ВКонтакте скоро')

	function vk:DoClick()
		if not vkUrl then return end
		gui.OpenURL(vkUrl)
		closeF4()
	end

	local settings = vgui.Create("MRPF4::Button", f4VGUI)
	settings:SetPos(btnX, btnY)
	settings:SetSize(btnH, btnH)
	settings.bg = getMat("settings")

	function settings:DoClick()
		closeF4()

		local fr = vgui.Create("ui_frame")
		fr:SetTitle("Настройка прицела")
		fr:SetSize(ss(300), ss(28))
		fr:Center()
		fr:MakePopup()

		do
			local tall, dock = ss(200), ss(2)

			local section_color = vgui.Create("ui_collapsible_section", fr)
			section_color:SetText("Цвет")
			section_color:Dock(TOP)
			section_color:DockMargin(dock, dock, dock, dock)
			section_color:Collapse(true)

			local colopts = vgui.Create("EditablePanel", section_color)
			colopts:Dock(FILL)
			colopts:DockMargin(dock, dock, dock, dock)

			local color_picker = vgui.Create("DRGBPicker", colopts)
			color_picker:Dock(RIGHT)
			color_picker:DockMargin(0, 0, ss(3), 0)
			color_picker:SetWide(ss(30))

			local color_cube = vgui.Create("DColorCube", colopts)
			color_cube:Dock(FILL)
			color_cube:SetColor(Color(GetConVar("gmodrp_crosshair_r"):GetInt(), GetConVar("gmodrp_crosshair_g"):GetInt(), GetConVar("gmodrp_crosshair_b"):GetInt()))

			color_picker.OnChange = function(s, col)
				local _h = ColorToHSV(col)
				local _, _s, _v = ColorToHSV(color_cube:GetRGB())

				col = HSVToColor(_h, _s, _v)
				color_cube:SetColor(col)

				RunConsoleCommand("gmodrp_crosshair_r", col.r)
				RunConsoleCommand("gmodrp_crosshair_g", col.g)
				RunConsoleCommand("gmodrp_crosshair_b", col.b)
			end

			color_cube.OnUserChanged = function(s, col)
				RunConsoleCommand("gmodrp_crosshair_r", col.r)
				RunConsoleCommand("gmodrp_crosshair_g", col.g)
				RunConsoleCommand("gmodrp_crosshair_b", col.b)
			end

			section_color:AddItem(colopts)
			section_color:SetTall(tall)

			fr:SetTall(fr:GetTall() + section_color:GetTall())
		end

		do
			local tall, dock = ss(24), ss(2)

			local section_size = vgui.Create("ui_collapsible_section", fr)
			section_size:SetText("Размер")
			section_size:Dock(TOP)
			section_size:DockMargin(dock, dock, dock, dock)
			section_size:Collapse(true)

			local slider = vgui.Create("ui_slider", section_size)
			slider:Dock(TOP)
			slider:DockMargin(dock, dock, dock, dock)
			slider:SetTall(tall)

			slider:SetValue(GetConVar("gmodrp_crosshair_size"):GetInt() / 100)

			slider.OnChange = function(s, val)
				local size = math.Round(val * 100)
				if size < 5 then
					size = 5
					s:SetValue(0.05)
				end

				RunConsoleCommand("gmodrp_crosshair_size", size)
			end

			section_size:AddItem(slider)
			section_size:SetTall(tall)

			fr:SetTall(fr:GetTall() + section_size:GetTall())
		end

		do
			local tall, dock = ss(40), ss(2)

			local section_types = vgui.Create("ui_collapsible_section", fr)
			section_types:SetText("Тип")
			section_types:Dock(TOP)
			section_types:DockMargin(dock, dock, dock, dock)
			section_types:Collapse(true)

			for _, data in ipairs(f4_crosshairs) do
				local btn = vgui.Create("ui_button", section_types)
				btn:SetText(data.name)
				btn:SetTall(tall)
				btn:Dock(TOP)
				btn:DockMargin(dock, dock, dock, dock)

				btn.DoClick = function()
					RunConsoleCommand("gmodrp_crosshair", data.id)
				end

				btn.Think = function()
					btn:SetEnabled(GetConVar("gmodrp_crosshair"):GetString() ~= data.id)
				end

				section_types:AddItem(btn)
			end

			section_types:SetTall(section_types:GetTall() + ((tall + dock) * #f4_crosshairs))
			fr:SetTall(fr:GetTall() + section_types:GetTall())
		end

		fr:Center()
		fr:SetX(fr:GetX() + ss(256))
	end
end

local function openF4()
	if(!IsValid(f4VGUI))then buildF4() end

	f4VGUI:Stop()
	f4VGUI:SetAlpha(0)
	f4VGUI:MakePopup()
	f4VGUI:SetKeyboardInputEnabled(true)
	f4VGUI:AlphaTo(255, .2)
	f4VGUI:ReloadCurrent()

	hook.Run("MRPF4::F4Opened")
end

// VGUI

// MenuButton

local PANEL = {}

function PANEL:Init()
	self:SetText("")
	self.a = 0
end

function PANEL:Paint(w, h)
	local a = Lerp(FrameTime() * 24, self.a, self:IsDown() && 20 || (self:IsHovered() && 40 || 0))
	self.a = a

	surface.SetDrawColor(0, 0, 0, 150)
	surface.DrawRect(0, 0, w, h)

	surface.SetDrawColor(255, 255, 255, a * .25)
	surface.DrawRect(0, 0, w, h)

	local o, s, _s, _h, h2 = ss(20), ss(23), ss(2), ss(29), h/2

	surface.SetDrawColor(self.color)
	surface.SetMaterial(self.icon)
	surface.DrawTexturedRect(o, o, s, s)

	if(self.selected)then surface.DrawRect(w - _s, h2 - _h/2, _s, _h ) end

	draw.SimpleText(self.title, "MRPF4::Menu", ss(61), h2, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
end

vgui.Register("MRPF4::MenuButton", PANEL, "DButton")

// Button

PANEL = {}

function PANEL:Init()
	self:SetText("")
	self.a = 210
end

function PANEL:Paint(w, h)
	local a = Lerp(FrameTime() * 24, self.a, self:IsDown() && 180 || (self:IsHovered() && 255 || 210))
	self.a = a

	local clr, bg = self.clr, self.bg
	if(bg)then
		surface.SetDrawColor(255, 255, 255, a)
		surface.SetMaterial(bg)
		surface.DrawTexturedRect(0, 0, w, h)
	else
		if(clr)then surface.SetDrawColor(clr.r, clr.g, clr.b, a - (self.ar || 50))
		else surface.SetDrawColor(0, 0, 0, a - (self.ar || 50)) end

		surface.DrawRect(0, 0, w, h)
	end

	draw.SimpleText(self.text || "", "MRPF4::Menu", w/2, h/2, self.textclr || color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

vgui.Register("MRPF4::Button", PANEL, "DButton")

// Job

PANEL = {}

function PANEL:Init()
	self:SetText("")

	local model, s, o = vgui.Create("DModelPanel", self), ss(67), ss(10)
	model:SetPos(o, o)
	model:SetSize(s, s)
	model:SetFOV(60)
	model:SetMouseInputEnabled(false)
	model.LayoutEntity = function() end

	self.a, self.model = 0, model
end

function PANEL:Paint(w, h)
	local a, team = Lerp(FrameTime() * 24, self.a, self:IsDown() && 20 || (self:IsHovered() && 40 || 0)), self.team
	self.a = a

	surface.SetDrawColor(0, 0, 0, 150)
	surface.DrawRect(0, 0, w, h)

	surface.SetDrawColor(255, 255, 255, a * .25)
	surface.DrawRect(0, 0, w, h)

	local h2, teamclr = h/2, team.color
	if(self.selected)then
		local _s, _h = ss(2), ss(29)

		surface.SetDrawColor(teamclr)
		surface.DrawRect(w - _s, h2 - _h/2, _s, _h )
	end

	if(team.vip)then
		local _w = ss(48)
		local x = w - _w - ss(119)

		surface.SetDrawColor(255, 255, 255)
		surface.SetMaterial(mat_gradient)
		surface.DrawTexturedRect(x, ss(27), _w, ss(33))

		draw.SimpleText("VIP", "MRPF4::IsVip", x + _w/2 - ss(1), h2, color_black, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end

	if (tobool(team.customCheck)) then
		if(tobool(team.customCheckInfo))then
			local _w = ss(55)
			local x = w - _w - ss(119)

			surface.SetDrawColor(255, 255, 255)
			surface.SetMaterial(mat_gradient)
			surface.DrawTexturedRect(x, ss(27), _w, ss(33))

			draw.SimpleText(team.customCheckInfo, "MRPF4::IsVip", x + _w/2 - ss(1), h2, color_black, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		end
	end

	draw.SimpleText(team.name, "MRPF4::JobTitle", ss(95), h2, teamclr, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

	local scy = h2
	if ((self.count or "") != "") then
		draw.SimpleText(self.count, "MRPF4::JobSubtitle", w - ss(19), h2 - ss(11), clr_whitea, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
		scy = h2 + ss(11)
	end

	draw.SimpleText("+$" .. (team.salary or 0), "MRPF4::JobSubtitle", w - ss(19), scy, clr_whitea, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)

end

function PANEL:SetTeam(team)
	local model, mdl = self.model, team.model
	model:SetModel(rp.GetJobModel(team.team) || (istable(mdl) && mdl[1] || mdl))

	local ent = model.Entity
	--local headpos = ent:GetBonePosition(ent:LookupBone("ValveBiped.Bip01_Head1"))

	--model:SetLookAt(headpos)
	--model:SetCamPos(headpos + Vector(15, -7.5, 2.5))
	ent:SetEyeTarget(model:GetCamPos())

	local count, max = "", team.max
	if(max > 0)then
		local _count, _team = 0, team.team
		for k, v in ipairs(player.GetAll()) do
			if(v:Team() == _team)then _count = _count + 1 end
		end

		count = _count .. " из " .. max
	end

	self.team, self.count = team, count
end

vgui.Register("MRPF4::Job", PANEL, "DButton")

// Shipment

PANEL = {}

function PANEL:Init()
	local model, s, o = vgui.Create("DModelPanel", self), ss(67), ss(10)
	model:Dock(LEFT)
	model:DockMargin(o, o, 0, o)
	model:SetWide(s)

	function model:UpdateModel(mdl, color)
		color = color or Color(255,255,255)
		self:SetModel(mdl)
		self:SetColor(color)

		local mn, mx = self.Entity:GetRenderBounds()
		local size = math.abs(mn.x) + math.abs(mx.x)
		size = math.max(size, math.abs(mn.y) + math.abs(mx.y))
		size = math.max(size, math.abs(mn.z) + math.abs(mx.z)) * 2.5

		self:SetFOV(20)
		self:SetCamPos(Vector(size, size, size * .5))
		self:SetLookAt((mn + mx) * 0.5)
	end

	local btn = vgui.Create("MRPF4::Button", self)
	btn:Dock(RIGHT)
	btn:DockMargin(0, o, o, o)
	btn:SetWide(s)
	btn.bg, btn.title = getMat("buy"), ""

	function btn:DoClick()
		local _cmd = self.cmd
		if(_cmd)then RunConsoleCommand("say", "/" .. _cmd) return end

		cmd.Run("buyshipment", self.name)
	end

	self.model, self.btn = model, btn
end

function PANEL:Paint(w, h)
	surface.SetDrawColor(0, 0, 0, 150)
	surface.DrawRect(0, 0, w, h)

	local o = ss(95)
	draw.SimpleText(self.title, "MRPF4::JobTitle", o, h/2, self.isDonate and self.textclr or color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	draw.SimpleText(self.price, "MRPF4::JobSubtitle", w - o, h/2, self.isDonate and self.textclr or color_white, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
end

function PANEL:SetShipment(tab)
	local title, btn = tab.name, self.btn
	self.model:UpdateModel(tab.model, tab.color)
	btn.name, btn.cmd, self.price, self.title, self.isDonate = title, tab.cmd, tab.isDonate and (tab.price.."₽") or ("$"..string.Comma(tab.price)), title, tab.isDonate
	if self.isDonate then
		self.textclr = Color(212, 175, 55)
	end
end

vgui.Register("MRPF4::Shipment", PANEL, "EditablePanel")

// HatsCategory

PANEL = {}

function PANEL:Init()
	self:SetText("")
	self.a = 0
end

function PANEL:Paint(w, h)
	local a = Lerp(FrameTime() * 24, self.a, self:IsDown() && 20 || (self:IsHovered() && 40 || 0))
	self.a = a

	surface.SetDrawColor(0, 0, 0, 150)
	surface.DrawRect(0, 0, w, h)

	surface.SetDrawColor(255, 255, 255, a * .25)
	surface.DrawRect(0, 0, w, h)

	local h2 = h/2

	if(self.selected)then
		local _s, _h = ss(2), ss(29)
		surface.SetDrawColor(self.color)
		surface.DrawRect(w - _s, h2 - _h/2, _s, _h)
	end

	draw.SimpleText(self.title, "MRPF4::Menu", w/2, h2, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

vgui.Register("MRPF4::HatsCategory", PANEL, "DButton")

// Hat

PANEL = {}

function PANEL:Init()
	self:SetText("")
	self.a = 0

	local model, o = vgui.Create("DModelPanel", self), ss(10)
	model:Dock(FILL)
	model:DockMargin(o, o, o, o)
	model:SetMouseInputEnabled(false)
	model:SetPaintedManually(true)

	function model:UpdateModel(mdl)
		self:SetModel(mdl)

		local mn, mx = self.Entity:GetRenderBounds()
		local size = math.abs(mn.x) + math.abs(mx.x)
		size = math.max(size, math.abs(mn.y) + math.abs(mx.y))
		size = math.max(size, math.abs(mn.z) + math.abs(mx.z)) * 2.5

		self:SetFOV(20)
		self:SetCamPos(Vector(size, size, size * .5))
		self:SetLookAt((mn + mx) * 0.5)
	end

	self.model = model
end

local mat_bought = getMat("bought")
function PANEL:Paint(w, h)
	local a = Lerp(FrameTime() * 24, self.a, self:IsDown() && 20 || (self:IsHovered() && 40 || 0))
	self.a = a

	surface.SetDrawColor(0, 0, 0, 150)
	surface.DrawRect(0, 0, w, h)

	surface.SetDrawColor(255, 255, 255, a * .25)
	surface.DrawRect(0, 0, w, h)

	self.model:PaintManual()

	local _status, status = self.status, LocalPlayer():HasApparel(self.uid)
	if(_status == nil)then self.status = status
	elseif(status != _status)then self:OnUpdate() self.status = status end

	if(status)then
		local s, o = ss(33), ss(10)
		surface.SetDrawColor(255, 255, 255, 100)
		surface.SetMaterial(mat_bought)
		surface.DrawTexturedRect(w - s - o, o, s, s)
	end
end

function PANEL:SetHat(uid, tab)
	self.model:UpdateModel(tab.model)
	self.uid, self.tab = uid, tab
end

vgui.Register("MRPF4::Hat", PANEL, "DButton")

// Achievement

PANEL = {}

function PANEL:Init()
	self:SetTall(ss(63))
end

local clr_orange = Color(255, 178, 63)
function PANEL:Paint(w, h)
	surface.SetDrawColor(0, 0, 0, 150)
	surface.DrawRect(0, 0, w, h)

	local progress, maxprogress, h2 = LocalPlayer():GetAchievementProgress(self.uid) || 100, self.maxprogress, h/2

	surface.SetDrawColor(Color(25, 25, 25, 190))
	surface.DrawRect(0, 0, progress / maxprogress * w, h)

	local o, s = ss(10), ss(43)
	surface.SetDrawColor(Color(255, 255, 255))
	surface.SetMaterial(self.icon)
	surface.DrawTexturedRect(o, o, s, s)

	draw.SimpleText(self.title, "MRPF4::Menu", ss(73), h2, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	draw.SimpleText(self.desc, "MRPF4::JobSubtitle", w - ss(182), h2, clr_orange, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)

	local v = progress / maxprogress >= 1

	surface.SetDrawColor(255, 178, 63, v && 255 || 10)
	surface.DrawRect(w - ss(162), ss(10), ss(152), ss(43))

	draw.SimpleText(v && "Выполнено" || (progress .. " из " .. maxprogress), "MRPF4::AchievementProgress", w - ss(86), h2, v && color_black || clr_orange, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

function PANEL:SetAchievement(ach)
	local name = ach.Name
	self.maxprogress, self.title, self.desc, self.clr, self.uid, self.icon = ach.Total, name, ach.Description, f4_achievements[name], ach.UID, ach.Material
end

vgui.Register("MRPF4::Achievement", PANEL, "EditablePanel")

// HOOKS

hook.Add("Think", "MRPF4::Replace", function()
	if(rp.ToggleF4Menu != openF4)then rp.ToggleF4Menu = openF4 end
end)

