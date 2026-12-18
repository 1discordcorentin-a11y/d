-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/core/ui/credits/init_cl.lua
local function OpenBalanceMenu(value)
    local key 
    http.Fetch( "http://gmapi.ru/webhook.php?s="..value,
        function( body, length, headers, code )
            key = string.Replace(body,"\n","")
        end  
    )
        timer.Create( "111212121", 0.5, 1, function()if key then 
            gui.OpenURL("https://enot.io/pay?m=10243&oa="..value.."&o=RANDOM&s="..key.."&c=Пополнение счета на "..value.." на Fastrp от "..LocalPlayer():SteamID().."&cr=RUB&cf="..LocalPlayer():SteamID().."|0" )
        end  
		
		end )

end

local fr
local mat
local categoryCreationFuncs

categoryCreationFuncs = {
	["Основное"] = function(upgrade, parent)
		local text = string.Wrap('rp.ui.22', upgrade:GetDesc(), parent:GetWide() - 10)
		local y = (parent:GetTall() - (#text * 22)) * 0.5

		for k, v in pairs(text) do
			ui.Create('DLabel', function(self)
				self:SetText(v)
				self:SizeToContents()
				self:CenterHorizontal()
				self:SetPos(self.x, y)
				y = y + 22
			end, parent)
		end
	end,
	["Оружие навсегда"] = function(upgrade, parent)
		if (not upgrade:GetIcon()) then
			categoryCreationFuncs["Основное"](upgrade, parent)

			return
		end

		local mdlpnl = ui.Create("DModelPanel", function(self) -- TODO: FIX
			self:SetSize(parent:GetSize())
			self:Center()
			local nm = upgrade:GetName()

			self:SetDirectionalLight( BOX_TOP, Color( 255, 255, 255 ) )
			self:SetDirectionalLight( BOX_FRONT, Color( 255, 255, 255 ) )

			self:SetModel(upgrade:GetIcon())

			//if (nm == '.357 Magnum') then
			//	self:SetFOV(25)
			//	self:SetCamPos(Vector(10, -60, 15))
			//	self:SetLookAt(Vector(0, 45, -8))
			//elseif (nm == "Knife") then
			//	self:SetFOV(50)
			//	self:SetCamPos(Vector(0, 25, 10))
			//	self:SetLookAt(Vector(0, 0, 9))
			//elseif (nm == "Stunstick" or nm == "Crowbar") then
			//	self:SetFOV(85)
			//	self:SetCamPos(Vector(0, 25, 10))
			//	self:SetLookAt(Vector(0, 0, 0))
			//elseif (nm == '.357 Magnum') then
			//	self:SetFOV(40)
			//	self:SetCamPos(Vector(0, 25, 10))
			//	self:SetLookAt(Vector(0, 0, -2))
			//end
			local size1, size2 = self.Entity:GetRenderBounds()
			local size = (-size1+size2):Length()
			self:SetFOV(25)
			self:SetCamPos(Vector(size*2,size*1,size*1))
			self:SetLookAt((size1+size2)/2)

		end, parent)


		local text = string.Wrap('rp.ui.22', upgrade:GetDesc() or '', parent:GetWide() - 10)
		local y = (parent:GetTall() - (#text * 22)) - 50
	
		for k, v in pairs(text) do
			ui.Create('DLabel', function(self)
				self:SetText(v)
				self:SizeToContents()
				self:CenterHorizontal()
				self:SetPos(self.x, y)
				y = y + 22
			end, parent)
		end
		
		local wep = upgrade.Weapon
		local uid = upgrade.UID
		if LocalPlayer():GetNetVar('permawep')[wep] then
			ui.Create("DButton", function(self)
				self:SetText("Надеть")
				self:SetSize(parent:GetWide() - 10, 25)
				self:SetPos(5, parent:GetTall() - 60)

				self.DoClick = function()
					cmd.Run('uewep', wep, uid)
				end

				self.Think = function()
					if LocalPlayer():GetNetVar('permawep')[wep] == 1 then
						self:SetText("Снять")
					else
						self:SetText("Надеть")
					end
				end
			end, parent)
		end
	end,
	["Развлечения"] = function(upgrade, parent)
		if (not upgrade:GetIcon()) then
			categoryCreationFuncs["Основное"](upgrade, parent)

			return
		end

		local mdlpnl = ui.Create("DModelPanel", function(self) -- TODO: FIX
			self:SetSize(parent:GetSize())
			self:Center()
			local nm = upgrade:GetName()

			self:SetDirectionalLight( BOX_TOP, Color( 255, 255, 255 ) )
			self:SetDirectionalLight( BOX_FRONT, Color( 255, 255, 255 ) )

			self:SetModel(upgrade:GetIcon())

			//if (nm == '.357 Magnum') then
			//	self:SetFOV(25)
			//	self:SetCamPos(Vector(10, -60, 15))
			//	self:SetLookAt(Vector(0, 45, -8))
			//elseif (nm == "Knife") then
			//	self:SetFOV(50)
			//	self:SetCamPos(Vector(0, 25, 10))
			//	self:SetLookAt(Vector(0, 0, 9))
			//elseif (nm == "Stunstick" or nm == "Crowbar") then
			//	self:SetFOV(85)
			//	self:SetCamPos(Vector(0, 25, 10))
			//	self:SetLookAt(Vector(0, 0, 0))
			//elseif (nm == '.357 Magnum') then
			//	self:SetFOV(40)
			//	self:SetCamPos(Vector(0, 25, 10))
			//	self:SetLookAt(Vector(0, 0, -2))
			//end
			local size1, size2 = self.Entity:GetRenderBounds()
			local size = (-size1+size2):Length()
			self:SetFOV(45)
			self:SetCamPos(Vector(size*2,size*1,size*1))
			self:SetLookAt((size1+size2)/2)

		end, parent)


		local text = string.Wrap('rp.ui.22', upgrade:GetDesc() or '', parent:GetWide() - 10)
		local y = (parent:GetTall() - (#text * 22)) - 50
	
		for k, v in pairs(text) do
			ui.Create('DLabel', function(self)
				self:SetText(v)
				self:SizeToContents()
				self:CenterHorizontal()
				self:SetPos(self.x, y)
				y = y + 22
			end, parent)
		end
		
	end,	
--[[	
	["Шапки"] = function(upgrade, parent)
		local prev = ui.Create('rp_playerpreview', function(self, p)
			self:SetPos(p:GetWide() * 0.175, 25)
			self:SetSize(p:GetWide() * 0.65, p:GetTall() - 20)
			self:SetFOV(25)
		end, parent)

		local hasHat
		local model

		for k, v in pairs(rp.hats.list) do
			if (v.name == upgrade:GetName()) then
				prev:SetHat(v.model)
				hasHat = table.HasValue(LocalPlayer():GetNetVar('HatData') or {}, v.model)
				model = v.model
				break
			end
		end

		if (hasHat) then
			ui.Create("DButton", function(self)
				self:SetText("Equip")
				self:SetSize(parent:GetWide() - 10, 25)
				self:SetPos(5, parent:GetTall() - 60)

				self.DoClick = function()
					if (self.Unequip) then
						cmd.Run('removehat')
					else
						cmd.Run('sethat', model)
					end
				end

				self.Think = function()
					if (LocalPlayer():GetHat() and LocalPlayer():GetHat() == model) then
						self:SetText("Снять")
						self.Unequip = true
					else
						self:SetText("Одеть")
						self.Unequip = false
					end
				end
			end, parent)
		end
	end,
	]]
	["Ножи"] = function(upgrade, parent)
		if (not upgrade:GetIcon()) then
			categoryCreationFuncs["Основное"](upgrade, parent)

			return
		end

		local mdlpnl = ui.Create("DModelPanel", function(self) -- TODO: FIX
			self:SetSize(parent:GetSize())
			self:Center()
			local nm = upgrade:GetName()

			self:SetDirectionalLight( BOX_TOP, Color( 255, 255, 255 ) )
			self:SetDirectionalLight( BOX_FRONT, Color( 255, 255, 255 ) )

			self:SetModel(upgrade:GetIcon())
			if upgrade:GetSkin() then
				self:GetEntity():SetSkin(upgrade:GetSkin())
			end

			//if (nm == '.357 Magnum') then
			//	self:SetFOV(25)
			//	self:SetCamPos(Vector(10, -60, 15))
			//	self:SetLookAt(Vector(0, 45, -8))
			//elseif (nm == "Knife") then
			//	self:SetFOV(50)
			//	self:SetCamPos(Vector(0, 25, 10))
			//	self:SetLookAt(Vector(0, 0, 9))
			//elseif (nm == "Stunstick" or nm == "Crowbar") then
			//	self:SetFOV(85)
			//	self:SetCamPos(Vector(0, 25, 10))
			//	self:SetLookAt(Vector(0, 0, 0))
			//elseif (nm == '.357 Magnum') then
			//	self:SetFOV(40)
			//	self:SetCamPos(Vector(0, 25, 10))
			//	self:SetLookAt(Vector(0, 0, -2))
			//end
			local size1, size2 = self.Entity:GetRenderBounds()
			local size = (-size1+size2):Length()
			self:SetFOV(25)
			self:SetCamPos(Vector(size*2,size*1,size*1))
			self:SetLookAt((size1+size2)/2)

		end, parent)


		local text = string.Wrap('rp.ui.22', upgrade:GetDesc() or '', parent:GetWide() - 10)
		local y = (parent:GetTall() - (#text * 22)) - 50
	
		for k, v in pairs(text) do
			ui.Create('DLabel', function(self)
				self:SetText(v)
				self:SizeToContents()
				self:CenterHorizontal()
				self:SetPos(self.x, y)
				y = y + 22
			end, parent)
		end
		
	end
}


local function createUpgradeInfo(upgrade, note, disabled, parent)
	parent:Clear()

	parent.btnPurchase = ui.Create("DButton", function(self)
		self:SetText(disabled and "Недостаточно средств или уже куплено" or "Купить")
		self:SetSize(0, 25)
		self:DockMargin(5, 5, 5, 5)
		self:Dock(BOTTOM)

		if (disabled) then
			self:SetDisabled(true)
		else
			self.DoClick = function(s)
				if (not s.Timeout) then
					s.Timeout = SysTime()
					s:SetText("Подтвердите")

					return
				end
                     cmd.Run('buyupgrade', tostring(upgrade:GetID()))
				s:SetText("Покупка..")
				fr.Category = upgrade:GetCat()
				fr.Upgrade = upgrade:GetUID()

				fr.Blocker = ui.Create("Panel", function(s)
					s:SetSize(fr:GetSize())
				end, fr)

				fr.btnClose:MoveToFront()
			end
		end

		self.Think = function(s)
			if (s.Timeout and SysTime() > s.Timeout + 3) then
				s:SetText("Купить")
				s.Timeout = nil
			end

			s:MoveToFront()
		end
	end, parent)

	local creationFunc = categoryCreationFuncs[upgrade:GetCat()] or categoryCreationFuncs["Основное"]
	creationFunc(upgrade, parent)

	parent.lblName = ui.Create("DLabel", function(self)
		self:SetFont('rp.ui.25')
		self:SetText(upgrade:GetName())
		self:SizeToContents()
		self:CenterHorizontal()
		self:SetPos(self.x, 5)
	end, parent)

	parent.lblNote = ui.Create("DLabel", function(self)
		self:SetFont('rp.ui.22')
		self:SetText(note)
		self:SizeToContents()
		self:CenterHorizontal()
		self:SetPos(self.x, parent.lblName:GetTall() + 5)

		if (disabled) then
			self:SetTextColor(rp.col.Red)
		end
	end, parent)
end

local function createUpgradeSheet(category)
	local pnl = ui.Create('Panel', function(self)
		self:DockPadding(0, 5, 0, 0)
		self:Dock(FILL)
	end)

	local toClick

	pnl.List = ui.Create('ui_listview', function(self)
		self.Paint = function(self, w, h)
			draw.OutlinedBox(0, self:GetCanvas().y, w, self:GetCanvas():GetTall(), ui.col.Black, ui.col.Outline)
		end

		self:SetSize(210, 0)
		self:DockMargin(0, 0, 5, 0)
		self:Dock(LEFT)

		for k, v in ipairs(category.Upgrades) do
			if (not v.Price and not self.HasUnavailableTag) then
				self:AddRow("Недоступны:", true)
				self.HasUnavailableTag = true
			end

			local btn = self:AddRow(v.Upgrade:GetName())

			if (not v.Price) then
				btn:SetBackgroundColor(ui.col.ButtonRed)
			end

			btn.ODC = btn.DoClick

			btn.DoClick = function(self)
				self:ODC()
				createUpgradeInfo(v.Upgrade, v.Price or v.Reason, v.Price == nil, pnl.Content)
			end

			btn.PaintOver = function(s, w, h)
				if (not v.Price) then
					surface.SetDrawColor(255, 50, 50, 50)
					surface.DrawRect(0, 0, w, h)
				end
			end

			if (not toClick) then
				toClick = (k + (self.HasUnavailableTag and 1 or 0))
			end

			if (fr.Upgrade and fr.Upgrade == v.Upgrade:GetUID()) then
				toClick = k
			end
		end
	end, pnl)

	pnl.Content = ui.Create('ui_panel', function(self)
		self:SetSize(505, 478)
		self:DockMargin(0, 0, 0, 0)
		self:Dock(FILL)
	end, pnl)

	pnl.List.Rows[toClick]:DoClick()

	pnl.Content.Think = function(s)
		if (not s:IsVisible()) then return end

		if (SysTime() > fr.NextLine) then
			fr.NextLine = SysTime() + math.Rand(0, 0.15)

			for i = 1, math.random(math.Clamp(2000 - #fr.Lines, 0, 200)) do
				local beString = not fr.HasStr and math.random(5000) == fr.NextString

				if (beString) then
					local str = fr.Strings[math.random(#fr.Strings)]
					surface.SetFont('rp.ui.15')
					local tw = surface.GetTextSize(str)

					table.insert(fr.Lines, {
						w = tw,
						y = math.random(s:GetTall() - 15),
						st = SysTime(),
						spd = math.Rand(4, 6),
						str = str
					})

					s.NextString = math.random(5000)
					fr.HasStr = true
				else
					table.insert(fr.Lines, {
						w = math.random(50),
						y = math.random(s:GetTall()),
						st = SysTime(),
						spd = math.Rand(1, 2)
					})
				end
			end
		end
	end

	pnl.Content.Paint = function(s, w, h)
		local st = SysTime()
		surface.SetDrawColor(40, 40, 40)
		surface.DrawRect(0, 0, w, h)
		surface.SetFont('rp.ui.15')
		surface.SetTextColor(255, 255, 255, 150)
		surface.SetDrawColor(rp.col.SUP)

		for k, v in ipairs(fr.Lines) do
			local diff = (st - v.st) / v.spd
			local x = -v.w + (diff * (w + v.w))

			if (x > w) then
				table.insert(fr.ToDel, k)
			else
				if (v.str) then
					surface.SetTextPos(x, v.y)
					surface.DrawText(v.str)
				else
					surface.DrawLine(x, v.y, x + v.w, v.y)
				end
			end
		end

		surface.SetDrawColor(0, 0, 0, 245)
		surface.DrawRect(0, 0, w, h)
	end

	return pnl
end



function ChangeCashPly()

	local blur = Material('pp/blurscreen')
	local function draw_Blur(BG_PANEL, amount) 

		local x, y = BG_PANEL:LocalToScreen(0, 0)
		local scrW, scrH = ScrW(), ScrH()
		surface.SetDrawColor(255, 255, 255)
		surface.SetMaterial(blur)
		for i = 1, 2 do
			blur:SetFloat('$blur', (i / 2) * (amount ~= nil and amount or 2))
			blur:Recompute()
			render.UpdateScreenEffectTexture()
			surface.DrawTexturedRect(x * -1, y * -1, scrW, scrH)
		end
		 
		local createdTime = CurTime()
			if MainFrameBuy then
				if BG_PANEL.ReadyToClose then
					BG_PANEL:Remove()
					return
				end
			else
				if createdTime > 0.2 then
					BG_PANEL.ReadyToClose = true
				end
			end
	end 

	BG_PANEL = vgui.Create('EditablePanel')
	BG_PANEL:MakePopup()
	BG_PANEL:SetSize(ScrW(), ScrH())

	local w, h = BG_PANEL:GetSize()

	local anim_timer = CurTime()
	function BG_PANEL:Paint(w,h)
		draw_Blur(self, math.Clamp(CurTime() - anim_timer, 0, 1.5)*8)
		surface.SetDrawColor(20,20,20,100)
		surface.DrawRect(0,0,w,h)
	end
	BG_PANEL:SetAlpha(0)
	BG_PANEL:AlphaTo(255,1,0)

	local MainFrameBuy = vgui.Create( "DPanel",BG_PANEL)
	MainFrameBuy:SetSize( 430, 200 )
	MainFrameBuy:Center()
	MainFrameBuy.Paint = function( self, w, h ) 
		draw.RoundedBox( 0, 0, 0, w, h, Color( 0, 0, 0, 10 ) )
	end
	---- Задний фон
	local TOPpanelFONBuy = vgui.Create( "DPanel", MainFrameBuy )
	TOPpanelFONBuy:SetSize( 430, 35 )
	TOPpanelFONBuy:SetPos( 0,0 )
	TOPpanelFONBuy.Paint = function( self, w, h )
		draw.RoundedBox( 0, 0, 0, w, h, Color( 40, 40, 40, 255 ) ) 
	end

	local FullpanelFONBuy = vgui.Create( "DPanel", MainFrameBuy )
	FullpanelFONBuy:SetSize( 430, 220 )
	FullpanelFONBuy:SetPos( 0,35 )
	FullpanelFONBuy.Paint = function( self, w, h )
		draw.RoundedBox( 0, 0, 0, w, h, Color( 40, 40, 40, 255 ) ) 
	end
	
	local FILLpanelFONBuy = vgui.Create( "DPanel", MainFrameBuy )
	FILLpanelFONBuy:SetSize(424, 164)
	FILLpanelFONBuy:SetPos( 3,33 )
	FILLpanelFONBuy.Paint = function( self, w, h )
		draw.RoundedBox( 0, 0, 0, w, h, Color(20,20,20) ) 
	end
	
	local TextBuy = vgui.Create( "DLabel", MainFrameBuy )
	TextBuy:SetPos( 10, 10 )
	--TextBuy:SetFont("PlussFont")
	TextBuy:SetText( "Пополнение счета" )
	TextBuy:SizeToContents()
	TextBuy:SetTextColor( Color( 255, 255, 255 ) )




	local CashFuncEntry = vgui.Create( "DTextEntry", MainFrameBuy )
	--CashFuncEntry:SetTextColor( Color( 255, 255, 255 ) )
	CashFuncEntry:RequestFocus()
	CashFuncEntry:SetPlaceholderText('Сумма...')
	CashFuncEntry:SetPos( 12, 48 )
	CashFuncEntry:SetTall( 30 )
	CashFuncEntry:SetWide( 404 )
	CashFuncEntry:SetEnterAllowed( false )
    local sid = 1
	local ButtonYes = vgui.Create( "DButton", MainFrameBuy )
	ButtonYes:SetText( "Пополнить" )
	ButtonYes:SetTextColor( Color( 255, 255, 255 ) )
	ButtonYes:SetPos( 18, 92 )
	ButtonYes:SetSize( 188, 70 )
	ButtonYes.DoClick = function()
		MainFrameBuy:Remove()
		BG_PANEL:Remove()
		if GMRPToggle then 
			gui.OpenURL("https://unitpay.ru/pay/53231-0d304/qiwi?account="..LocalPlayer():SteamID().."|0".."&sum="..CashFuncEntry:GetValue().."&desc= Пополнение счета на "..CashFuncEntry:GetValue().." рублей" )
		else 
			gui.OpenURL("https://unitpay.ru/pay/53231-0d304/qiwi?account="..LocalPlayer():SteamID().."|7".."&sum="..CashFuncEntry:GetValue().."&desc= Пополнение счета на "..CashFuncEntry:GetValue().." рублей" )	
		end 
	end
	ButtonYes.Paint = function( self, w, h )
		if self.hover then
			draw.RoundedBox( 0, 0, 0, w, h-3, Color( 30, 32, 44 ) )
		else
			draw.RoundedBox( 0, 0, 0, w, h-3, Color( 42, 44, 56 ) )
		end
	end

	ButtonYes.OnCursorEntered = function( self )
		self.hover = true
		self:SetTextColor( Color( 255, 255, 254 ) )
	end
	ButtonYes.OnCursorExited = function( self )
		self.hover = false
		self:SetTextColor( Color( 255, 255, 255 ) )
	end
	
	local ButtonNo = vgui.Create( "DButton", MainFrameBuy )
	ButtonNo:SetText( "Отмена" )
	ButtonNo:SetTextColor( Color( 255, 255, 255 ) )
	ButtonNo:SetPos( 224, 92 )
	ButtonNo:SetSize( 188, 70 )
	ButtonNo.DoClick = function()
	
	end
	ButtonNo.Paint = function( self, w, h )
		if self.hover then
			draw.RoundedBox( 0, 0, 0, w, h-3, Color( 30, 32, 44 ) )
		else
			draw.RoundedBox( 0, 0, 0, w, h-3, Color( 42, 44, 56 ) )
		end
	end
	ButtonNo.DoClick = function()
		MainFrameBuy:Remove()
		BG_PANEL:Remove()
	end
	ButtonNo.OnCursorEntered = function( self )
		self.hover = true
		self:SetTextColor( Color( 254, 254, 254 ) )
	end
	ButtonNo.OnCursorExited = function( self )
		self.hover = false
		self:SetTextColor( Color( 151, 154, 160 ) )
	end
end

net('rp.CreditShop', function()

	local cannotbuy = {}
	local canbuy = {}
	local categories = {}

	for i = 1, net.ReadUInt(8) do
		if net.ReadBool() then
			canbuy[net.ReadUInt(8)] = net.ReadUInt(16)
		else
			cannotbuy[net.ReadUInt(8)] = net.ReadString()
		end
	end

	for k, v in pairs(canbuy) do
		local upg = rp.shop.GetTable()[k]

		canbuy[k] = {
			Upgrade = upg,
			Price = v .. ' Рубасов',
			buyable = true
		}

		local cat

		for k, v in ipairs(categories) do
			if (v.Name == upg:GetCat()) then
				cat = v
				break
			end
		end

		cat = cat or categories[table.insert(categories, {
			Name = upg:GetCat(),
			Upgrades = {}
		})]

		table.insert(cat.Upgrades, canbuy[k])
	end

	for k, v in pairs(cannotbuy) do
		local upg = rp.shop.GetTable()[k]

		cannotbuy[k] = {
			Upgrade = upg,
			Reason = v,
			Buyable = false
		}

		local cat

		for k, v in ipairs(categories) do
			if (v.Name == upg:GetCat()) then
				cat = v
				break
			end
		end

		cat = cat or categories[table.insert(categories, {
			Name = upg:GetCat(),
			Upgrades = {}
		})]

		table.insert(cat.Upgrades, cannotbuy[k])
	end

	if (IsValid(fr)) then
		fr.Blocker:Remove()
		fr.PropertyList:Remove()
		fr.PropertyList = nil
	else
		fr = nil
	end

	fr = fr or ui.Create('ui_frame')
	if fastrp.SaleDonate == 1 then 
        fr:SetTitle("Донат Магазин Баланс :" .. LocalPlayer():GetCredits() .. " Рубасов")
    else
        fr:SetTitle("Донат Магазин Баланс :" .. LocalPlayer():GetCredits() .. " Рубасов" .."  Скидка:-"..(1-fastrp.SaleDonate)*100 .. "%")
    end
	fr:SetSize(740, 530)
	fr:Center()
	fr:MakePopup()
	fr.StartSpin = SysTime()
	fr.NextLine = 0
	fr.NextString = 1
	fr.Lines = {}
	fr.ToDel = {}
	fr.Strings = {'Давай, нажми купить!', 'Купи меня, давай купи!'}
	
	fr:AddTopButton(520,160,"Пополнить баланс",function()

		local vibor1 = ui.Create('ui_frame')
		vibor1:SetSize(350, 135)
		vibor1:Center()
		vibor1:MakePopup()
		vibor1:SetTitle("Выберите способ оплаты.")

		local enotbut = vgui.Create( "DButton", vibor1 )
		enotbut:SetText("")
		enotbut:SetPos( 0, 40 )
		enotbut:SetSize( 350, 40 )
		enotbut.Paint = function( self, w, h ) 
			draw.RoundedBox( 0, 0, 0, w, h, Color( 0, 0, 0, 200 ) )
			draw.RoundedBox( 0, 0, h-3, w, 3, Color( 47, 129, 255 ) )
			draw.SimpleText( "Банковские карты, СБП", "ui.20", w/2, h/2, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
		end 
		enotbut.DoClick = function()
			ui.StringRequest('Пополнить баланс', 'Укажите сумму?', '', function(a)
				local url = "https://ngg.su/payment/?index=frp&steamid=" .. LocalPlayer():SteamID().. "&amount="..a
				gui.OpenURL(url)
			end)
		end

		-- [FastRP] FunPay вместо Boosty: лот продаёт бот /opt/funpay-bot, он начисляет строкой в kshop_credits_transactions
		local FUNPAY_URL = "https://funpay.com/lots/offer?id=74845536"
		local Funpaybut = vgui.Create( "DButton", vibor1 )
		Funpaybut:SetText("")
		Funpaybut:SetPos( 0, 85 )
		Funpaybut:SetSize( 350, 40 )
		Funpaybut.Paint = function( self, w, h ) 
			draw.RoundedBox( 0, 0, 0, w, h, Color( 0, 0, 0, 200 ) )
			draw.RoundedBox( 0, 0, h-3, w, 3, Color( 47, 129, 255 ) )
			draw.SimpleText( "FunPay (автовыдача)", "ui.20", w/2, h/2, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
		end 
		Funpaybut.DoClick = function()
			if IsValid(vibor1) then 
				vibor1:Remove()
			end 

			local vibor = ui.Create('ui_frame')
			vibor:SetSize(360, 260)
			vibor:Center()
			vibor:MakePopup()
			vibor:SetTitle("Оплата через FunPay")

			local Funpaypanel = vgui.Create( "DPanel", vibor )
			Funpaypanel:SetSize( 360, 210 )
			Funpaypanel:SetPos( 0, 40 )
			Funpaypanel.Paint = function( self, w, h ) 
				draw.RoundedBox( 0, 0, 0, w, h, Color( 0, 0, 0, 100 ) )

				surface.SetFont('Trebuchet18')
				surface.SetTextColor(47, 129, 255, 255)
				surface.SetTextPos(5, 48)
				surface.DrawText("ВЫДАЧА АВТОМАТИЧЕСКАЯ, 24/7")

				surface.SetFont('rp.ui.15')
				surface.SetTextColor(255, 255, 255, 255)
				surface.SetTextPos(5, 70)
				surface.DrawText("1. Откройте лот, укажите количество: 1 шт = 1 рубас.")
				surface.SetTextPos(5, 86)
				surface.DrawText("2. Напишите в чат продавцу свой SteamID64 или")
				surface.SetTextPos(5, 102)
				surface.DrawText("    ссылку на профиль Steam — бот подтвердит ник.")
				surface.SetTextPos(5, 118)
				surface.DrawText("3. Оплатите заказ — бот сам начислит рубасы.")
				surface.SetTextPos(5, 140)
				surface.DrawText("Не тот аккаунт? Отправьте боту !id и ID заново.")
			end

			local Funpayopen = vgui.Create( "DButton", Funpaypanel )
			Funpayopen:SetText( "" )
			Funpayopen:SetPos( 0, 0 )
			Funpayopen:SetSize( 360, 40 )
			Funpayopen.Paint = function( self, w, h ) 
				draw.RoundedBox( 0, 0, 0, w, h, Color( 0, 0, 0, 200 ) )
				draw.RoundedBox( 0, 0, h-3, w, 3, Color( 47, 129, 255 ) )
				draw.SimpleText( "Открыть лот на FunPay", "ui.20", w/2, h/2, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
			end 
			Funpayopen.DoClick = function()
				gui.OpenURL(FUNPAY_URL)
			end

			local Funpaycopy = vgui.Create( "DButton", Funpaypanel )
			Funpaycopy:SetText( "" )
			Funpaycopy:SetPos( 0, 170 )
			Funpaycopy:SetSize( 360, 40 )
			Funpaycopy.Paint = function( self, w, h ) 
				draw.RoundedBox( 0, 0, 0, w, h, Color( 0, 0, 0, 200 ) )
				draw.RoundedBox( 0, 0, 0, w, 3, Color( 47, 129, 255 ) )
				draw.SimpleText( self.Copied and "SteamID64 скопирован" or "Скопировать мой SteamID64", "ui.20", w/2, h/2, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
			end 
			Funpaycopy.DoClick = function(self)
				SetClipboardText(LocalPlayer():SteamID64() or "")
				self.Copied = true
			end
		end

		fr:Close()
	end ) 

	fr.PropertyList = fr.PropertyList or ui.Create('ui_propertysheet', function(self)
		self.tabScroller.pnlCanvas.Paint = function() end
		self:Dock(FILL)
		self:DockMargin(0, -1, 0, 0)
		self:DockPadding(5, 0, 5, 5)
		self:SetPadding(0)

		for k, v in ipairs(categories) do
			local dat = self:AddSheet(v.Name, createUpgradeSheet(v), nil, true, true)
			dat.Tab.ODC = dat.Tab.DoClick

			dat.Tab.DoClick = function(s)
				if (self:GetActiveTab() == s) then return end
				s:ODC()
				fr.StartSpin = SysTime()
			end

			dat.Tab:SetFont('rp.ui.18')

			if (fr.Category and fr.Category == v.Name) then
				dat.Tab:DoClick()
			end
		end
	end, fr)

	fr.OT = fr.OT or fr.Think

	fr.Think = function(s)
		s:OT()

		for k, v in ipairs(s.ToDel or {}) do
			if (not s.Lines[v - (k - 1)]) then break end

			if (s.Lines[v - (k - 1)].str) then
				s.HasStr = nil
			end

			table.remove(s.Lines, v - (k - 1))
		end

		table.Empty(s.ToDel)
	end

	fr.OP = fr.OP or fr.Paint

	fr.Paint = function(s, w, h)
		s:OP(w, h)

		--[[if (mat) then
			local diff = math.Clamp(SysTime() - s.StartSpin, 0, 1) * 1.57079632679
			local rot8 = math.sin(diff + math.pi) + 1
			surface.DisableClipping(true)
			--surface.SetMaterial(mat)
			surface.DrawTexturedRectRotated(4, 4, 70, 70, rot8 * 360)
			surface.DisableClipping(false)
		end]]--
	end
end)

