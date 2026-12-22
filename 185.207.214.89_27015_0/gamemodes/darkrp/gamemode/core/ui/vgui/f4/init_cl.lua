-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/core/ui/vgui/f4/init_cl.lua
if vg and vg.addons.f4 then return end

local id = 1
local fr

local color_canafford = ui.col.DarkGreen:Copy()
color_canafford.a = 100
local color_cannotafford = ui.col.Red:Copy()
color_cannotafford.a = 100
local color_maxed = ui.col.SUP:Copy()
color_maxed.a = 100
local color_disabled = ui.col.FlatBlack:Copy()
color_disabled.a = 100

function rp.ToggleF4Menu(OpenCs)
	if IsValid(fr) then fr:Close() return end
	if IsValid(f4) then fr:Close() return end
	local w, h = math.Clamp(ScrW() * 0.75, 1100, ScrW()), math.Clamp(ScrH() * 0.7, 575, ScrH())
--	local w, h = math.Clamp(ScrW() * 0.75, 1100, ScrW()), math.Clamp(ScrH() * 0.7, 575, ScrH())



         fr = ui.Create('ui_frame', function(self)
		self:SetTitle("Меню сервера")
		self:SetSize(w, h)
		self:MakePopup()
		self:Center()

		local keydown = false
		function self:Think()
			if input.IsKeyDown(KEY_F4) and keydown then
			self:Close()
			elseif (not input.IsKeyDown(KEY_F4)) then
				keydown = true
			end
		end
		function self:OnClose()
			id = self.tabs:GetActiveTabID()
		end
	end)

         	local function tabthink(self)
		if (not IsValid(self.HTML)) then
			self.HTML = ui.Create('HTML', function(self, p)
				self:SetPos(1, 1)
				self:SetSize(p:GetWide() - 1, p:GetTall() - 1)
				self:OpenURL(p.URL)
			end, self)
		end
	end

fr.tabs = ui.Create('ui_tablist', fr)
fr.tabs:DockToFrame()

fr.tabs.tabList:DockMargin(5, 5, 5, ui.SpacerHeight - 30)

fr.tabs:AddTab('Действия', function(self)
fr.IsLoaded = true
	return ui.Create 'rp_commandlist'
end):SetIcon 'sup/gui/f4/destvia.png'

fr.tabs:AddTab('Профессии', function(self)
	return ui.Create "rp_jobslist"
end):SetIcon 'sup/gui/hud/suitcase.png'

fr.tabs:AddTab('Магазин', function(self)
	return ui.Create 'rp_shoplist'
end):SetIcon 'sup/gui/hud/wallet.png'

fr.tabs:AddTab('Одежда', function(self)
	return ui.Create 'rp_hatspanel'
end):SetIcon 'sup/gui/f4/kepka.png'

--fr.tabs:AddTab('Навыки', function(self)
--		return ui.Create 'rp_skillslist'
--	end):SetIcon 'sup/gui/generic/karma.png'
--	fr.tabs:AddTab('Скины', function(self)
--	   cat = 'models/weapons/w_Physics.mdl'
--  	  skinTab = ui.Create 'rp_skinspanel'
-- 	  return skinTab
--	end):SetIcon 'sup/gui/f4/skins.png'



	local gangs = fr.tabs:AddButton('Банды', function()
		fr:Close()
		RunConsoleCommand('gangs')
	end)
	gangs:SetIcon 'sup/gui/hud/teamwork.png'

	hook.Call('PopulateF4Tabs', GAMEMODE, fr.tabs, fr) -- todo, remove


	local skinTab
	local gimmiemoney = fr.tabs:AddButton('Донат', function()
		fr:Close()
		RunConsoleCommand("say","/donate")
	end)
		gimmiemoney:SetIcon 'sup/gui/generic/credits.png'

	gimmiemoney:SetTextColor(ui.col.Gold)

	local achievements = fr.tabs:AddTab('Ачивки', function(self)
		return ui.Create 'rp_achievements'
	end)
	achievements:SetIcon 'sup/gui/tab/premadmin.png'

	local case = fr.tabs:AddButton('Кейсы', function()
		fr:Close()
		RunConsoleCommand("say","/case")
	end)
		case:SetIcon 'case/case.png'

--[[
	local extraCont = ui.Create('Panel', fr)
	extraCont:SetSize(150, ui.SpacerHeight * 3 + 30)
	extraCont:SetPos(5, fr:GetTall() - extraCont:GetTall())
]]
	

	local discord = fr.tabs:AddButton('Discord', function()
		gui.OpenURL('https://discord.gg/mnwuTC45p3')
	end)

	discord:SetIcon 'sup/gui/generic/discord.png'


	local rules = fr.tabs:AddButton('Правила', function()
		gui.OpenURL('https://docs.google.com/document/d/1g0s7M92wKzdItOEwfLC8S2wzlpGX4yvmdcKyIOg0ZZE/edit?clckid=cfbeddcf&tab=t.0')
	end)
	rules:SetIcon 'sup/gui/generic/rules.png'

local karma = fr.tabs:AddTab('Навыки', function(self)
		local dp = ui.Create 'DPanel'
			dp:Dock(FILL)

			net.Start 'skill_channel'
				net.WriteTable({
					['method'] = 'receive',
				})
			net.SendToServer()

			local wide    = (self:GetWide() - 180)
			local locwide = math.floor(wide / ( (wide - 5) / 3))
			local color_disabled = ui.col.FlatBlack:Copy()
			color_disabled.a = 255
			local color_but = ui.col.DarkGreen:Copy()
			color_but.a = 240
			-- draw.RoundedBox(5, 0, 0, w, h, ui.col.Black)
			net.Receive('skill_channel', function()
				local skills = net.ReadTable()
				local i = 0
				for k, v in next, skills do 
					i = i + 1 
					local title = v.other.Name
					local data  = {
						required    = v.nextlevel_price
					}

					local x = (i - 1) % locwide
					local y = math.floor((i - 1) / locwide) % locwide 

					local pn = ui.Create('ui_button', dp)
					pn:SetPos(5 + x * ( (wide - 5) / 3 ), 5 + y * (((self:GetWide() - 180 - 5) / 3) / 1.7))
					pn:SetSize((self:GetWide() - 180 - 5) / 3, ((self:GetWide() - 190 - 5) / 3) / 1.7)
					pn.DoClick = function() 
						net.Start 'skill_channel'
							net.WriteTable({
								['method'] = 'buy',
								['key']    = k
							})
						net.SendToServer()
					end
					pn:SetText''
					pn.Paint = function(self, w, h) 
						local nextPrice = v.nextlevel_price
						local barColor = nextPrice and (IGS.CanAfford(LocalPlayer(), nextPrice) and color_canafford or color_cannotafford) or color_maxed

						local mul = 1
						local color_test            = HSVToColor(CurTime() % 8 * 60, 1, 1)
						local color_sup = color_disabled
						surface.SetDrawColor(color_disabled)

						surface.SetDrawColor(255, 255, 255)
						surface.SetMaterial(WebMaterial(v.other.Icon))
						local tTH = 0
						local s = h - 120 - tTH 		
						surface.DrawTexturedRect((w - s) * 0.5, (h - s) * 0.5 + 10, s, s)

			  --          	draw.Box(0, 10, 1, h- 20, color_disabled)

              				draw.RoundedBox(5, mul, mul, w - mul * 2, 55, barColor) --это хрени с верху
							draw.SimpleText(title, 'ui.20', w/2, mul + 30/2, color_white, 1, 1)
							draw.SimpleText("Уровень " .. v.level .. "/3", 'ui.20', w/2, mul + 70/2, color_white, 1, 1)

							-- draw.Box(w - 1, 10, 1, h-  20, color_test)
							--	draw.RoundedBoxEx(5, 0, (h - tTH) - 10, w, tTH + 15, color_disabled, false, false, true, true)
					--	draw.RoundedBox(5, mul, h - mul - 50, w - mul * 2, 46, color_disabled) --это хрени с низу
						draw.RoundedBox(5, mul, h - mul - 30, w - mul * 2, 30, barColor) -- подвал
						draw.SimpleText( tonumber(v.level) > 2 && 'Скилл вкачан' || (data.required .. ' Рублей'), 'ui.20', w/2, h - mul - 30/2, color_white, 1, 1)
						if (self:IsHovered()) then 
							draw.RoundedBox(0, mul, mul, w - mul * 2, h - mul * 2, Color(255, 255, 255, 5))
						end
					end
				end
			end)

		return dp 
	end):SetIcon 'sup/gui/f4/skills.png'

	local settings = fr.tabs:AddTab('Настройки', function(self)
		return ui.Create 'rp_settings'
	end)
	settings:SetIcon 'sup/gui/f4/nastroi.png'
	if (not openCs) then -- hack
		fr.tabs:SetActiveTab(id)
	else
		fr.tabs:SetActiveTab(9)
	end

	function fr.tabs:TabChanged(tab)
		if IsValid(fr) then
			if IsValid(skinTab) then
				if (tab ~= skinTab) then
					skinTab:HideControls()
				else
					skinTab:AddControls(fr)
				end
			end

			hook.Call('F4TabChanged', nil, tab)
		end
	end
end

function GM:ShowSpare2()
		if LocalPlayer():IsBanned() or LocalPlayer():IsJailed() then return end
	rp.ToggleF4Menu()

end

