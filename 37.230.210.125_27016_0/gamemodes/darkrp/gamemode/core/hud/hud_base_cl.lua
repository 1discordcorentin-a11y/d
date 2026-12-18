-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/core/hud/hud_base_cl.lua
cvar.Register'enable.lawshud':SetDefault(true):AddMetadata('State', 'RPMenu'):AddMetadata('Menu', 'Отображать законы города')
	 
	local NoDraw = {
		["CHudHealth"] = true,
		["CHudBattery"] = true,
		["CHudSuitPower"] = true,
		["CHudAmmo"] = true,
		["CHudSecondaryAmmo"] = true
		--["CHudWeaponSelection"] = true
	}
	local nw_GetGlobal          = nw.GetGlobal
	local table_Filter          = table.Filter
	local player_GetAll         = player.GetAll
	local hook_Call           = hook.Call
	local Talkers = {}
	local rp_FormatMoney        = rp.FormatMoney  
	local color_white = rp.col.White
	local color_black = rp.col.Black
	local color_red = rp.col.Red
	local color_orange = rp.col.Orange
	local color_ooc = rp.col.OOC
	local color_blue = rp.col.SUP
	local color_green = rp.col.Green
	local color_purple = rp.col.Purple
	local color_bg = rp.col.Background
	local scale = 1
	local sw, sh
	local color_outline = rp.col.Outline

	local surface_SetDrawColor 			= surface.SetDrawColor
	local surface_DrawLine				= surface.DrawLine
	local surface_DrawTexturedRect 		= surface.DrawTexturedRect
	local surface_GetTextSize 			= surface.GetTextSize
	local surface_SetFont 				= surface.SetFont
	local surface_SetMaterial 			= surface.SetMaterial
	local surface_DrawOutlinedRect 		= surface.DrawOutlinedRect
	local surface_SetTextPos			= surface.SetTextPos
	local surface_SetTextColor 			= surface.SetTextColor
	local surface_DrawText 				= surface.DrawText
	local surface_DrawRect 				= surface.DrawRect

	local cam_Start3D2D 				= cam.Start3D2D
	local cam_End3D2D 					= cam.End3D2D

	local color_white					= rp.col.White
	local color_black 					= rp.col.Black
	local color_red 					= ui.col.Red
	local color_blue 					= rp.col.SUP
	local color_darkred					= Color(100, 0, 0)
	local color_15k 					= Color(240,191,0)

	local color_unity 					= Color(230,0,250)
	local color_unity_bg 				= Color(230,0,250)

	local color_gradient 				= Color(50, 50, 50)
	local color_bg 						= ui.col.Header
	local color_outline	 				= ui.col.Outline

	local color_armor = Color(18, 76, 94, 150)
	local color_money = Color(135, 135, 31, 150)
	local color_time = Color(31, 59, 137, 150)
	local color_karma = Color(81, 31, 104, 150)
	local color_food = Color(107, 73, 31, 150)
	local color_health = Color(59, 109, 45, 150)
	local color_job = Color(35, 31, 32, 150)
	local color_grace = Color(76, 24, 84, 150)
	local color_sup = Color(27, 82, 102, 150)

	local color_agenda = Color(33, 92, 132, 150)
	local color_laws = Color(0, 60, 212, 150)
	local color_arrest_warrants = Color(211, 36, 36, 150)
	local color_hits = Color(40, 40, 40, 150)
	
	
	local create = false
	local unbanTime
	local banP

	
	surface.CreateFont( "GModNotify", {
		font	= "Tahoma",
		size	= 20,
		weight	= 1000
	} )

	surface.CreateFont('HudFont', {
		font = 'Tahoma',
		size = 21,
		weight = 450
	})

	surface.CreateFont('HudFontLaws', {
		font = 'Tahoma',
		size = 19,
		weight = 350
	})
	
	surface.CreateFont('steam', {
		font = 'Tahoma',
		size = 11,
		weight = 150
	})

	surface.CreateFont('HudFontSmall', {
		font = 'Tahoma',
		size = 18,
		weight = 650,
		antialias = true
	})

	surface.CreateFont('HudFont2', {
		font = 'Tahoma',
		size = 24,
		weight = 700
	})

	surface.CreateFont('HudFont3', {
		font = 'Tahoma',
		size = 30,
		weight = 700
	})

	surface.CreateFont('BannedInfo', { -- Coolvetica does not mean you're cool
		font = 'Tahoma',
		size = 42,
		weight = 700
	})

	surface.CreateFont('PlayerInfo', {
		font = 'Tahoma',
		extended = true,
		outline = true,
		shadow = true,
		size = 134,
		weight = 750
	})



	local talkingplayers = {}
	hook('PlayerStartVoice', 'rp.hud.PlayerStartVoice', function(pl)
		talkingplayers[pl] = true
	end)

	hook('PlayerEndVoice', 'rp.hud.PlayerEndVoice', function(pl)
		talkingplayers[pl] = nil
	end)

	--[[-------------------------------------------------------------------------
	GM func
	---------------------------------------------------------------------------]]
	-- Laws
	local ColValues = {}
	local function varcol(name, val)
		if ColValues[name] == nil then
			ColValues[name] = {}
			ColValues[name].Old = val
			ColValues[name].Flash = SysTime()
			return color_white
		end

		if ColValues[name].Old != val then
			ColValues[name].Flash = SysTime() + 0.2
			ColValues[name].Old = val
			return color_blue
		end

		if ColValues[name].Flash > SysTime() then
			return color_blue
		end
		return color_white
	end

	local lawsCache = {}
	function DrawLaws()
		local height 	= 30
	local draw_OutlinedBox 				= draw.OutlinedBox
	
	local w 	= (ScrW() * .175)
	local laws 	= nw_GetGlobal('TheLaws') or rp.cfg.DefaultLaws
	if laws ~= lawsCache.src or w ~= lawsCache.w then -- [fastrp] кэш вместо string.Wrap каждый кадр
		lawsCache.src, lawsCache.w, lawsCache.text = laws, w, string.Wrap('HudFontLaws', laws, w - 6)
	end
	local text 	= lawsCache.text
	local h 	= (#text * 15) + 33
	rp.ContestLawsBottom = 5 + h


	local x, y	= ((ScrW() - w) - 5), height - 25
	surface.SetDrawColor(color_bg)
	surface.DrawRect(x, y, w, h)


	surface.SetFont('HudFontLaws')
	surface.SetTextColor(255, 255, 255)

	surface.SetTextPos(x + 5, y + 4)
	surface.DrawText('Законы')

	y = y + 29
	surface.SetFont('HudFontLaws')
	local textX, textY = (x + 5), y
	for k, v in ipairs(text) do
		surface.SetTextPos(textX, textY + ((k - 1) * 15))
		surface.DrawText(v)
	end
	end

	function GM:HUDShouldDraw(name)
		if NoDraw[name] or ((name == 'CHudDamageIndicator') and (not LocalPlayer():Alive())) then return false end

		return true
	end

	function GM:HUDDrawTargetID()
		return false
	end

	function GM:DrawDeathNotice(x, y)
		return false
	end

	local blur = Material("pp/blurscreen")



	--[[-------------------------------------------------------------------------
	Шрифты
	---------------------------------------------------------------------------]]

	surface.CreateFont("gmrp_ammo", {
		size = 35 * scale,
		weight = 350 * scale,
		antialias = true,
		extended = true,
		font = "Blogger Sans"})

	surface.CreateFont("gmrp_ammo2", {
		size = 60 * scale,
		weight = 350 * scale,
		antialias = true,
		extended = true,
		font = "Blogger Sans"})

	surface.CreateFont("InfoProp", {
		size = 20 * scale,
		weight = 350 * scale,
		antialias = true,
		extended = true,
		font = "Blogger Sans"})

	surface.CreateFont("gmrp_hud", {
		size = 25 * scale,
		weight = 200 * scale,
		antialias = true,
		extended = true,
		font = "Blogger Sans"})
	surface.CreateFont("gmrp_hud2", {
		size = 30 * scale,
		weight = 200 * scale,
		antialias = true,
		extended = true,
		font = "Blogger Sans"})

	surface.CreateFont("fontnlr", {
		size = 40 * scale,
		weight = 1000 * scale,
		antialias = true,
		extended = true,
		font = "Blogger Sans"})
		
		surface.CreateFont("banfont2", {
		size = 30 * scale,
		weight = 1000 * scale,
		antialias = true,
		extended = true,
		font = "Blogger Sans"})

	surface.CreateFont("banfont", {
		size = 60 * scale,
		weight = 1000 * scale,
		antialias = true,
		extended = true,
		font = "Blogger Sans"})

	--[[-------------------------------------------------------------------------
	Иконки
	---------------------------------------------------------------------------]]
	local function mat(texture)
		return Material(texture, 'smooth')
	end

	local material_mic 		= mat 'sup/hud/istalking.png'
	local material_typing 	= mat 'sup/hud/istyping.png'
	local material_grad			= mat 'gui/gradient_down'
	local material_licence_hud 	= mat 'icon16/page_white_text.png'
	local material_licence 	= mat 'icon16/page_white_text.png'
	local material_hp = mat'gmrp/gui/hp.png'
	local material_armor = mat'gmrp/gui/armor.png'
	local material_food = mat'gmrp/gui/food.png'
	local material_water = mat'gmrp/gui/water.png'
	local material_alarm = mat'gmrp/gui/alarm.png'
	local FDLock = mat'icon16/lock.png'

	--[[-------------------------------------------------------------------------
	основа
	---------------------------------------------------------------------------]]



	-- [fastrp] Панель бана раньше заново регистрировалась внутри HUDPaint каждый кадр
	function Banhud()
		if create then return end
		unbanTime = LocalPlayer():GetNWInt('UnbanTime')

		banP = vgui.Create('BanPanel')
		create = true
	end

	local centerPColor = Color(55, 64, 99, 255)
	local buttonColor = Color(85, 102, 162, 255)
	local buttonColorHover = Color(78, 92, 142)
	local buttonColorText = Color(185, 199, 251)
	local editPanelColor = Color(6, 24, 57, 100)
	local PANEL = {}

	function PANEL:Init()
	  self.banTextMSK = 'Бан до: '.. os.date('!%H:%M:%S - %d/%m/%Y', unbanTime + 10800) .. ' (MSK)'
	  self.banTextMyTime = os.date('%H:%M:%S - %d/%m/%Y', unbanTime) .. ' (OS TIME)'

	  self:MakePopup()
	  self:SetSize(415, 190)
	  self:Center()

	  self.space = 20
	  self.optional = false

	  self.infoBanMSK = self:Add('DLabel')
	  self.infoBanMSK:SetText(self.banTextMSK)
	  self.infoBanMSK:SetFont('ui.23')
	  self.infoBanMSK:SizeToContents()
	  self.infoBanMSK:SetPos(self:GetWide() / 2 - self.infoBanMSK:GetWide() / 2 - 25, 3)
	  self.infoBanMSK:SetTextColor(buttonColorText)

	  self.infoBanMyTime = self:Add('DLabel')
	  self.infoBanMyTime:SetText(self.banTextMyTime)
	  self.infoBanMyTime:SetFont('ui.23')
	  self.infoBanMyTime:SizeToContents()
	  self.infoBanMyTime:SetPos(self:GetWide() / 2 - self.infoBanMyTime:GetWide() / 2 + 26, 25)
	  self.infoBanMyTime:SetTextColor(buttonColorText)

	  self.showProfile = self:CreateButton(self, self:GetWide() / 2, 40, self:GetWide() - 10, 30, 'Скопировать Ник и STEAMID', true, function() 
		SetClipboardText(LocalPlayer():Nick() .. ' (' .. LocalPlayer():SteamID() .. ')')
		notification.AddLegacy('Ник и STEAMID скопированы!', NOTIFY_SUCCESS, 5)
	  end)

	  self.showMyBanlist = self:CreateButton(self, self:GetWide() / 2, 40, self:GetWide() - 10, 30, 'Открыть свой банлист', true, function() ba.ui.OpenURL('https://fastrp.ru/bans?q=' .. LocalPlayer():SteamID()) end)
	  self.disconnect = self:CreateButton(self, self:GetWide() / 2, 40, self:GetWide() - 10, 30, 'Отключиться', true, function() RunConsoleCommand('disconnect') end)
	  self.showAppeal = self:CreateButton(self, self:GetWide() / 2, 40, self:GetWide() - 10, 30, 'Разбан', true, function()
		self.showAppeal:SizeTo(self:GetWide() - 10, self.optional and 68 or 30, .2, 0, -1, nil)
		self.showAppeal:DockMargin(0, 2, 0, 0)

		self:SizeTo(self:GetWide(), self.optional and 229 or 190, .2, 0, -1, nil)
		self.optional = not self.optional
	  end)

	  self.editPanel = self.showAppeal:Add('EditablePanel')
	  self.editPanel:Dock(FILL)
	  self.editPanel:DockMargin(0, 30, 0, 0)
	  self.editPanel.Paint = function(p, w, h)
		draw.RoundedBox(2, 0, 0, w, h, editPanelColor)
	  end

	  self.openAppealDS = self:CreateButton(self.editPanel, self:GetWide() / 2 - 5, 5, self:GetWide() - 20, 30, 'Апелляция Discord (СКОПИРОВАТЬ)', nil, function() 
		SetClipboardText('https://discord.gg/sNYa8vt')
		notification.AddLegacy('Ссылка на DS скопирована!', NOTIFY_SUCCESS, 5)
	  end)
	end

	function PANEL:CreateButton(p, x, y, w, h, txt, sp, cback)
	  local button = p:Add('DButton')
	  button:SetSize(w, h)
	  button:SetPos(x - button:GetWide() / 2, y + (sp and self.space or 0))
	  button:SetText('')

	  button.DoClick = function()
		cback()
	  end

	  button.Paint = function(p, w, h)
		local hover = p:IsHovered()

		draw.RoundedBox(4, 0, 0, w, h, not hover and buttonColor or buttonColorHover)
		draw.SimpleText(txt, 'ui.26', p:GetWide() / 2, 13, buttonColorText, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	  end

	  self.space = self.space + 32

	  return button
	end

	function PANEL:Paint(w, h)
	  draw.RoundedBox(8, 0, 0, w, h, centerPColor)
	end

	vgui.Register('BanPanel', PANEL, 'DPanel')

	hook.Add("HUDPaint", "RpHud", function()

		if not LocalPlayer():Alive() then return end
		if LocalPlayer():IsBanned() then Banhud() return else create = false if banP then banP:Remove() end end
			local Health = LocalPlayer():Health()
			local Armor = LocalPlayer():Armor()
			--local water = LocalPlayer():HFMGetVar("HFM_Thirsty")
			local food = LocalPlayer():GetHunger()
			local Job = LocalPlayer():GetJobName() or "NUL"
			local Money = LocalPlayer():GetMoney() or "NUL"
			local Salary = LocalPlayer():GetSalary() or "NUL"
			local Weapon = LocalPlayer():GetActiveWeapon()
			local Clip = -1
			local Ammo = -1
			local eblan = (math.sin(CurTime()) + 1) / 2
		
			 if cvar.GetValue('enable.lawshud') then
				DrawLaws()
			end
				--DrawWepSwitch()
			
		if IsValid(Weapon) then
			Clip = Weapon:Clip1()
			Ammo = LocalPlayer():GetAmmoCount(Weapon:GetPrimaryAmmoType())
		end


	
	
---------------ADMINMODE---------------
     if (LocalPlayer():GetNWBool("moda")) then
			draw.SimpleTextOutlined('ADMMODE',"gmrp_hud", ScrW() * 0.95, ScrH() * 0.83 ,Color(eblan * 255, 0, 255 - (eblan * 255)),TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 0.5, Color( 0, 0, 0, 255 ))
	end
	
	 if (LocalPlayer():GetNWBool("god")) then
			draw.SimpleTextOutlined('GODMODE',"gmrp_hud", ScrW() * 0.95, ScrH() * 0.80 ,Color(eblan * 255, 0, 255 - (eblan * 255)),TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 0.5, Color( 0, 0, 0, 255 ))
	end
	
	 if (LocalPlayer():IsFlagSet(FL_FROZEN)) then
			draw.SimpleTextOutlined('FROZEN',"gmrp_hud", ScrW() * 0.95, ScrH() * 0.77 ,Color(eblan * 255, 0, 255 - (eblan * 255)),TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 0.5, Color( 0, 0, 0, 255 ))
	end
---------------PIZDA---------------

---------------PIZDA---------------
     if (LocalPlayer():GetDisguiseTime() >= 1) then
			draw.SimpleTextOutlined('Маскировка: ' .. LocalPlayer():GetDisguiseTime(),"gmrp_hud", ScrW() * 0.94, ScrH() * 0.70 ,Color(eblan * 255, 0, 255 - (eblan * 255)),TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 0.5, Color( 0, 0, 0, 255 ))
	end
---------------PIZDA---------------

	--[[-------------------------------------------------------------------------
	NLR:GetNWBool("isHandcuffed") == true
	---------------------------------------------------------------------------]]

       if (LocalPlayer():GetNWBool("isHandcuffed") == true) then
			draw.SimpleText('Вы в наручниках!', 'fontnlr', ScrW() * .5, ScrH() * .29, Color(eblan * 255, 0, 255 - (eblan * 255)) , TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		end
--[[
		if (LocalPlayer():GetNLRTime()) then
			draw.SimpleTextOutlined('NLR: ' .. LocalPlayer():GetNLRTime(),"gmrp_hud", ScrW() * 0.97, ScrH() * 0.61 ,Color(eblan * 255, 0, 255 - (eblan * 255)),TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 0.5, Color( 0, 0, 0, 255 ))
		end
		
]]
            local steamid = LocalPlayer():SteamID64()
			draw.SimpleTextOutlined('' .. string.Right(LocalPlayer():SteamID64(), 11),"steam", ScrW() * 0.03, ScrH() * 0.01 ,Color(0, 0, 0, 55),TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 0.5, Color( 0, 0, 0, 55 ))
		

		-- [fastrp] Затемнение экрана в зоне NLR убрано 10.12.2026 по просьбе.

	--[[-------------------------------------------------------------------------
	Прогресс бары / Иконки
	---------------------------------------------------------------------------]]

	
	

	--[[-------------------------------------------------------------------------
	Основной худ
	---------------------------------------------------------------------------]]

		local color = team.GetColor(LocalPlayer():Team())
		
		--print(pl:GetNWString('Muted'))


		
			
	

	--[[-------------------------------------------------------------------------
	Коменданский час
	---------------------------------------------------------------------------]]

	

	--[[-------------------------------------------------------------------------
	Бан, админская-тюрьма, рп-тюрьма
	---------------------------------------------------------------------------]]

		
	
		
	if LocalPlayer():IsJailed() then
	    local jailed = 'Вы в тюрьме по причине: ' .. LocalPlayer():GetNetVar('JailReason') 
		local admjail = 'Вас посадил: ' .. LocalPlayer():GetNetVar('AdminReason')
	    local  normTime = math.ceil(LocalPlayer():GetNetVar('JailTime') - CurTime())
        local jailtime = 'Осталось: ' .. math.Clamp(normTime ,0 ,normTime )..' секунд'
        
        draw.RoundedBox( 0, 0, 0, ScrW(), ScrH(), Color( 0, 0, 0, 230 ) )
        draw.SimpleText(jailed, 'banfont', ScrW() * .5, ScrH() * .25, Color(255,0,0) , TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		draw.SimpleText(admjail, 'banfont', ScrW() * .5, ScrH() * .40, Color(255,0,0) , TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        draw.SimpleText(jailtime, 'banfont', ScrW() * .5, ScrH() * .33, Color(255,0,0) , TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end
	if LocalPlayer():IsArrested() then
		local arrested = "Вам осталось сидеть: "..os.date('%M:%S',math.abs( math.ceil(CurTime() - LocalPlayer():GetNetVar('ArrestedInfo').Release)))
		draw.SimpleText(arrested, 'banfont', ScrW() * .5, ScrH() * .40, Color(255,255,255) , TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end



	--[[-------------------------------------------------------------------------
	Вывод пропа и fadingdoor
	---------------------------------------------------------------------------]]


	

	--[[-------------------------------------------------------------------------
	Наёмный убийца
	---------------------------------------------------------------------------]]

		if LocalPlayer():IsHitman() then
			local w = (ScrW() * .175)
			local x = 2.5
			local hits = table.Filter(player.GetAll(), function(pl) return pl:HasHit() and (pl ~= LocalPlayer()) end)

			if (#hits >= 1) then
				draw.OutlinedBox(0, 25, w, (#hits * 18) + 5, color_bg, color_outline)
				local c = 1

				for k, v in ipairs(hits) do
					if IsValid(v) then
						draw.SimpleText(v:Name(), 'HudFont', x, 17 + (c * 18), v:GetTeamColor(), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
						local cost = rp.FormatMoney(v:GetHitPrice())
						draw.SimpleText(cost, 'HudFont', (w - 5 - surface.GetTextSize(cost)), 17 + (c * 18), color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
						c = c + 1
					end
				end
			else
				draw.OutlinedBox(0, 25, w, (#hits * 18) + 23, color_bg, color_outline)
				draw.SimpleText('Нет заказов.', 'HudFont', x, 35, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			end
		end

	end)

	timer.Create('rp.hud.DrawCache', 0.5, 0, function()
		local LP = LocalPlayer()
		players = table.Filter(player.GetAll(), function(pl)
			if IsValid(pl) and not pl:IsDormant() then
				local insight = pl:Alive() and (pl == LP) or (pl:InSight() and pl:InTrace())
				pl.IsCurrentlyVisible = insight
				return (pl ~= LP) and insight and (hook_Call('HUDShouldDraw', nil, 'PlayerDisplay', pl) ~= false --[[and pl:GetNWInt("cloaked") ~= 1]])
			end
		end)
	end)

	local infoy = 0
	local function drawinfo(text, color)
		local w, h = surface_GetTextSize(text)

 
		surface_SetTextColor(color.r, color.g, color.b, color.a)
		local x = -(w * 0.5)
		local y = infoy
		surface_SetTextPos(x, infoy)
		surface_DrawText(text)

		infoy = infoy - (h - 20)

		return x, y, w, h, infoy
	end

	local simpleMathVecOffset = Vector(0, 0, -0)
	local pang = Angle(0,90,90)
	function GM:DrawPlayerInfo(pl, simpleMath)
		if (not pl:Alive()) then return end
		if (pl:GetTeamTable().HidePlayerInfo) then return end

		local pos
		if (simpleMath) then
			pos = pl:EyePos() + simpleMathVecOffset
		else
			local bone = pl:LookupBone('ValveBiped.Bip01_Head1')
			if (not bone) then return end

			pos, _ = pl:GetBonePosition(bone)
		end

		if (not pos) then return end

		infoy = 0
		if pl.InfoOffset then
			pos.z = pos.z + pl.InfoOffset + 7.5
		else
			pos.z = pos.z + 16.5
		end

		pang.y = (LocalPlayer():EyeAngles().y - 90)

		cam_Start3D2D(pos, pang, 0.03)
			if pl:GetNWInt('cloaked') == 0 then 
				local x, y, w, h, y2


				x, y, w, h, y2 = drawinfo(pl:Name(), color_white)
				

				if pl:HasLicense() then
					surface_SetMaterial(material_licence)
					surface_SetDrawColor(color_white.r, color_white.g, color_white.b)
					surface_DrawTexturedRect(x + w + 10, y2 + 118, 128, 128)
				end

				if pl:IsWanted() then
					x, y, w, h, y2 = drawinfo('Разыскивается', color_red)
				elseif pl:GetNWBool('isHandcuffed') then
					x, y, w, h, y2 = drawinfo('В наручниках', color_red)
				end

				
				
						
					x, y, w, h, y2 = drawinfo(pl:GetJobName(), pl:GetJobColor())
				
				 
				 local org = pl:GetOrg()
				if (org ~= nil) then
					x, y, w, h, y2 = drawinfo(pl:GetOrgLabel(), pl:GetOrgColor())
				end
				
				
				
				

				local isadmin = LocalPlayer():Team() == TEAM_ADMIN or LocalPlayer():Team() == TEAM_MOD
				if (LocalPlayer():IsHitman() or isadmin) and pl:HasHit() and (pl ~= LocalPlayer()) then
					x, y, w, h, y2 = drawinfo('Заказ ' .. rp_FormatMoney(pl:GetHitPrice()), color_red)
				end


                local teamtbl = LocalPlayer():GetTeamTable()
				if pl:IsDisguised() and isadmin or (LocalPlayer():IsCP() == true and pl:IsCP() == true) and pl:IsDisguised() then
					x, y, w, h, y2 = drawinfo('Замаскирован: ' .. pl:GetTeamName(), color_red)
				end
				

				
				if teamtbl.medic or isadmin then
					x, y, w, h, y2 = drawinfo(pl:Health() .. ' HP', color_red)
				end

				if (teamtbl.bmidealer or isadmin) and (pl:Armor() > 0) then
					x, y, w, h, y2 = drawinfo(pl:Armor() .. ' Armor', color_blue)
				end
				
				if pl:GetNWString('Muted') == true and (isadmin or LocalPlayer():GetNWBool("moda")) then
					x, y, w, h, y2 = drawinfo('MUTED!', color_red)
				end
				
				if pl:GetNWString('jailon') == true and (isadmin or LocalPlayer():GetNWBool("moda")) then
					x, y, w, h, y2 = drawinfo('JAILED!', color_red)
				end


				if talkingplayers[pl] then
					surface_SetMaterial(material_mic)
					surface_SetDrawColor(color_white.r, color_white.g, color_white.b)
					surface_DrawTexturedRect(-128, y2 - 138, 256, 256)
				elseif pl:IsTyping() then
					surface_SetMaterial(material_typing)
					surface_SetDrawColor(color_white.r, color_white.g, color_white.b)
					surface_DrawTexturedRect(-128, y2 - 64, 256, 256)
				elseif (org ~= nil) then
					local banner = rp.orgs.GetBanner(org)
					if banner then
						surface_SetMaterial(banner)
						surface_SetDrawColor(color_white.r, color_white.g, color_white.b)
						surface_DrawTexturedRect(-64, y2 - 32, 128, 128)
					end
				end
			end 
		cam_End3D2D()
	end

	function GM:PostDrawTranslucentRenderables()
		if (not IsValid(LocalPlayer())) then return end

		surface_SetFont('PlayerInfo')
		for k, v in ipairs(players) do
			if IsValid(v) and not v:IsDormant() then
				self:DrawPlayerInfo(v)
			end
		end
	end

