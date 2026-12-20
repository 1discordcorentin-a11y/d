-- oink.industries
-- lua source: addons/outfitter_choose_your_player_model_160/lua/outfitter/gui.lua
local Tag='outfitter'

-- lua_openscript_cl srv/outfitter/lua/outfitter/ui.lua;lua_openscript_cl srv/outfitter/lua/outfitter/gui.lua;outfitter_open

module(Tag,package.seeall)
local NOUI=OUTFITTER_NO_UI

local outfitter_gui_focusdim = CreateClientConVar("outfitter_gui_focusdim","0",true)
local vgui = GetVGUI()

-- GUIWantChangeModel
	local PANEL = {}
	
	local matUp = Material"icon16/arrow_up.png"
	
	function PANEL:Init()
		local txt = vgui.Create('DLabel',self,'msg')
		txt:Dock(TOP)
		txt:SetText"Если браузер не меняет URL, скопируйте и вставьте ссылку самостоятельно в адресную строку."
		txt:SetTextColor(Color(255,255,255,255))
		local b = vgui.Create('DButton',self.top,'choose button')
			
			self.chooseb = b
			b:Dock(RIGHT)
			b:SetIcon("icon16/accept.png")
			b:SetText"Выбрать"
			b:SizeToContents()
			
			b:SetWidth(math.min(b:GetSize(),256)+32)
			b:SetEnabled(false)
			b:SetZPos(100)
			b:SetCookieName("ofchoosewsbutn")
			b.hideusehint = b:GetCookie("hideusehint")
			b:NoClipping(false)
			b.PaintOver = function(b,w,h)

				if b:IsEnabled() then
					DisableClipping(true)
					
					-- Неоновое пульсирующее закругленное свечение
					local pulse = 255*.5 + 255*.3 * (math.sin(RealTime()*7)>0.3 and 1 or -1)
					draw.RoundedBox(6, 0, 0, w, h, Color(30, 255, 0, 30))
					
					surface.SetDrawColor(66, 255, 22, pulse)
					draw.RoundedBox(6, -1, -1, w+2, h+2, Color(66, 255, 22, pulse * 0.2))
					draw.RoundedBox(6, 0, 0, w, h, Color(0,0,0,0))
					
					surface.SetDrawColor(255,255,255,255)
					surface.SetMaterial(matUp)
					local sz = 32
					surface.DrawTexturedRect(w*.5-sz*.5,h-2+math.sin(RealTime()*7)*4,sz,sz)
					
					DisableClipping(false)
				end
			end
		
			b.DoClick=function(b,mc)
				b.hideusehint=true
				b:SetCookie("hideusehint",'1')
				self:WSChoose()
			end
			self:GetBrowser():AddFunction( "gmod", "wssubscribe", function() self:WSChoose() end )
			
	end

	function PANEL:WSChoose()
		self:Hide()
		if self.chosen_id then
			surface.PlaySound"npc/vort/claw_swing1.wav"
			UIChoseWorkshop(self.chosen_id,self.returntoui)
		end
	end
	function PANEL:LoadedURL(url,title)
		self.BaseClass.LoadedURL(self,url,title)
		if not url or url=="" then return end
		
		-- sharedfiles/filedetails/?id=422403917&searchtext=playermodel

		local id = UrlToWorkshopID(url)
		self.chooseb:SetEnabled(id and true or false)
		self.chosen_id = tonumber(id)
		--print(id)
	end
	
	function PANEL:InjectScripts(browser)
		--dbg("Injecting browser code",browser or "NOBROWSER")
		browser:QueueJavascript[[
		
			function SubscribeItem() {
				gmod.wssubscribe();
			};
			
			setTimeout(function() {
				function SubscribeItem() {
					gmod.wssubscribe();
				};
			
				var sub = document.getElementById("SubscribeItemOptionAdd");
				if (sub) {
					sub.innerText = "Select";
				};
			}, 0);
			
		]]
	end
	function PANEL:Show(str,returntoui)
		
		self.returntoui = returntoui
		
		local dourl = not self.already_loaded
		self.already_loaded = true
		
		local url = 'http://steamcommunity.com/workshop/browse/?appid=4000&searchtext=playermodel&childpublishedfileid=0&browsesort=trend&section=readytouseitems&requiredtags%5B%5D=Model'
		if str then
			str = str and tostring(str)
			str = str and #str>0 and str
			if str then
				str = string.urlencode and string.urlencode(str) or str
				url = 'http://steamcommunity.com/workshop/browse/?appid=4000&searchtext=playermodel+'..str..'&childpublishedfileid=0&browsesort=trend&section=readytouseitems&requiredtags%5B%5D=Model'
			end
		end
		
		if dourl then
			self:OpenURL(url)
		end
		self.BaseClass.Show(self)
	end
	function PANEL:CheckEntryURLChange()
		if self.chooseb:IsEnabled() then return end
		local txt = self.entry and self.entry:GetValue()
		if not txt then return end
		if txt~=self.lasttextobserved then
			self.lasttextobserved = txt
			local id = UrlToWorkshopID(txt)
			--print("checked entry, found",id,"from",txt)
			self.chooseb:SetEnabled(id and true or false)
			self.chosen_id = tonumber(id)

		end
		
	end
	
	function PANEL:Think()
		self.BaseClass.Think(self)
		self:CheckEntryURLChange()
	end
	vgui.Register(Tag,PANEL,'custombrowser')

	m_vModelDlg = NULL
	function GUIWantChangeModel(str,returntoui)
		
		if not ValidPanel(m_vModelDlg) then
			local d = vgui.Create(Tag,nil,Tag)
			m_vModelDlg = d
		end
		
		m_vModelDlg:Show(str,returntoui)
		
		return m_vModelDlg
	end

	
	
	

	
	
	
	
	
	
	
	
	
-- GUIOpen



local PANEL = {}
function PANEL:Init()
	
	local functions = self:Add('DPanel','settings')
	functions:Dock(LEFT)
	functions:SetWidth(300)
	functions:SetHeight(300)
	functions:DockMargin(4,1,24,0)
	functions:SetPaintBackground(false)
	
	--functions:EnableVerticalScrollbar()

	local function Add(itm,b)
		local c= vgui.Create(itm,functions,b)
		--settingslist:AddItem(c)
		c:Dock(BOTTOM)
		return c
	end
	
	do
		local b = functions:Add('DButton','choose button')
			self.btn_choose = b

			b:Dock(TOP)
			b:SetText("Открыть Workshop")
			b:SetTooltip[[Выберите аддон из мастерской, содержащий костюм]]

			b.DoClick= function()
				
				GUIWantChangeModel(nil,true)
				
				self:GetParent():Hide()
			end
			b:DockMargin(0,4,1,8)
			b:SetImage'icon16/folder_user.png'
			b.PaintOver = function(b,w,h)
				if not next(self.mdllist:GetLines()) then
					b:NoClipping(false)
					local alpha = 255*.5 + 255*.3 * math.sin(RealTime()*4)
					draw.RoundedBox(6, -1, -1, w+2, h+2, Color(0, 255, 255, alpha * 0.3))
					surface.SetDrawColor(0, 255, 255, alpha)
					surface.DrawOutlinedRect(0, 0, w, h)
					b:NoClipping(true)
				end
			end
	end
	do
		local b = functions:Add('DTextEntry','url input')
			self.input_mdlsource = b

			b:Dock(TOP)
			b:SetText("")
			b:SetPlaceholderText("https://steamcommunity.com/sharedfiles/filedetails/?id=1234")

			b.OnEnter= function()
				
				local url = b:GetValue():Trim()
				if url =="puze" then 
					url="https://g2cf.metastruct.net/delme/puze.gma"
				end
				local wsid = UrlToWorkshopID(url,true)
				dbg("GUI","UrlToWorkshopID",url,wsid)
				if wsid then

					surface.PlaySound"npc/vort/claw_swing1.wav"
					UIChoseWorkshop(wsid,true)
					self:GetParent():Hide()
				else
					if IsHTTPURL(url) then
						if AllowedHTTPURL(url) then
							self:GetParent():Hide()
							UIChoseHTTPGMA(url,true)
						else
							chat.AddText("Этот HTTP URL не в белом списке")					
							surface.PlaySound"common/warning.wav"
						end
					else
						dbg("Not HTTP URL",url)
						surface.PlaySound"common/warning.wav"
					end
				end
			end
			b:DockMargin(0,4,1,8)
	end

	local l = functions:Add( "DLabel",'chosen' )
		self.lbl_chosen = l
		l:Dock(TOP)
		l:DockMargin(1,1,1,1)
		l:SetWrap(true)
		l:SetTooltip[[Название выбранного аддона из мастерской]]
		l:SetText("1. Выберите аддон мастерской")
		l:SetTall(44)
		l:SetFont"BudgetLabel"
		l:SetTextColor(Color(255,255,255,255))
		
		
	
	local mdllist = functions:Add( "DListView",'modelname' )
		mdllist:SetMultiSelect( false )
		mdllist:AddColumn( "Игровая модель (Playermodel)" )
		self.mdllist = mdllist
		mdllist:SetTooltip[[Нажмите на одну из моделей в списке для применения в качестве костюма]]
		mdllist:DockMargin(0,5,0,0)
		mdllist:Dock(FILL)
		mdllist:SetTall(128)
		mdllist.OnRowSelected = function(mdllist,n,itm)
			local ret = GUIChooseMDL(n)
			if not ret then
				surface.PlaySound"common/warning.wav"
			end
			self.btn_bg:Refresh()
		end
		--TODO : OnRowRightClick
		function mdllist.PerformLayout(mdllist)
			DListView.PerformLayout(mdllist)
			self.btn_bg:InvalidateLayout()
		end
		mdllist.PaintOver = function(b,w,h)
			if next(mdllist:GetLines()) and not mdllist:GetSelectedLine() then
				mdllist:NoClipping(false)
				local alpha = 255*.5 + 255*.3 * math.sin(RealTime()*4)
				draw.RoundedBox(0, -1, -1, w+2, h+2, Color(0, 200, 255, alpha * 0.2))
				surface.SetDrawColor(0, 200, 255, alpha)
				surface.DrawOutlinedRect(0, 0, w, h)
				mdllist:NoClipping(true)
			end
		end
		
	local sheet = self:Add( "DPropertySheet" )
		self.sheet = sheet
		sheet:Dock( FILL )
		
	local mdlhistpanel = self:Add( "EditablePanel" )
		self.mdlhistpanel=mdlhistpanel
		sheet:AddSheet( "История", mdlhistpanel, "icon16/user.png" )
	local settingspnl = self:Add( "DScrollPanel" )
		self.settingspnl=settingspnl
		sheet:AddSheet( "Настройки", settingspnl, "icon16/cog.png" )
	local blocklistPanel = self:Add( "EditablePanel" )
		self.blocklistPanel=blocklistPanel
		sheet:AddSheet( "Черный список", blocklistPanel, "icon16/stop.png" )
	local infopanel = self:Add( "EditablePanel" )
		self.infopanel=infopanel
		infopanel.Think=function()
			infopanel.Think=function() end
			
			local p = vgui.CreateFromTable(about_factory,infopanel)
			self.aboutpnl = p
			--print"create about"
			infopanel.aboutpnl = p
			p:Dock(FILL)
		end
		infopanel:Dock(FILL)
		sheet:AddSheet( "Информация", infopanel, "icon16/information.png" )
		
		local function AddS(itm,b)
			
			local c= vgui.Create(itm,settingspnl,b)
			--settingslist:AddItem(c)
			c:Dock(TOP)
			return c
		end
		
		
	
	
	----------------------------------------------------


	blocklistPanel:DockPadding( 2,1,2,1 )


	local txt = blocklistPanel:Add('DLabel','infomsg')
	txt:Dock(TOP)
	txt:SetText("Черный список названий")
	txt:SetWrap(true)
	txt:SetTextColor(Color(255,255,255,255))


	
	local check = blocklistPanel:Add( "DCheckBoxLabel",'nsfwtoggle' )
	 	check:SetConVar("nsfw")
		check:SetText( "Разрешить NSFW (18+)" )
		check:SizeToContents()
		check:SetTooltip[[Разрешить загрузку контента с тегом NSFW в названиях]]
		check:DockMargin(1,0,1,1)
		check:Dock(TOP)

	local TextEntry = blocklistPanel:Add("DTextEntry", "blocklist" )
	TextEntry:SetSize(100,200)
	TextEntry:Dock( FILL )
	TextEntry:SetValue(table.concat(GetTitleBlocklist(),"\n"))
	TextEntry:SetMultiline(true)
	TextEntry:SetVerticalScrollbarEnabled(true)
	TextEntry:SetAllowNonAsciiCharacters(true)
	TextEntry:SetEditable(true)
	TextEntry:SetTooltip"Добавьте запрещенные слова (по одному на строку).\nКостюмы, названия которых содержат эти слова, будут заблокированы."
	TextEntry:SetPlaceholderText"Добавьте запрещенные слова (по одному на строку).\nКостюмы, названия которых содержат эти слова, будут заблокированы."
	function TextEntry.OnLoseFocus()
		SetTitleBlocklist(TextEntry:GetValue())
		TextEntry:SetValue(table.concat(GetTitleBlocklist(),"\n"))
	end
	----------------------------------------------------

	mdlhistpanel:DockPadding( 2,1,2,1 )

	local function hr()
		local b = AddS('EditablePanel')
		b:SetTall(2)
		b:DockMargin(1,24,1,2)
		b.Paint = function(b,w,h)
			surface.SetDrawColor(0,200,255,100)
			surface.DrawRect(0,0,w,h)
		end
		local hr_line1 = b
	end

	local scroll = mdlhistpanel:Add( "DScrollPanel",'mdlhistscroll' )
	scroll:Dock(FILL)
	local mdlhist = scroll:Add( "DIconLayout",'mdlhist' )
		mdlhist:DockMargin(4,4,4,4)
		--mdlhist:SetMultiSelect( false )
		--mdlhist:AddColumn( "#name" )
		--mdlhist:AddColumn( "#gameui_playermodel" )
		self.mdlhist = mdlhist
	
		
		mdlhist:Dock(FILL)
		mdlhist.OnRowSelected = function(mdlhist,n,itm)
			local dat = GUIGetHistory()[n]
			if not dat then return end
			if not self:WantOutfitMDL(unpack(dat)) then
				surface.PlaySound"common/warning.wav"
			end
		end

		function mdlhist:Clear()
			local chld = self:GetChildren()
			for k, v in pairs( chld ) do
				v:Remove()
			end
		end
		
	local b = mdlhistpanel:Add('DButton','choose button')
		self.btn_clearhist = b
		
		b:Dock(BOTTOM)
		
		b:SetText("Очистить историю")
		b.DoClick= function()
			GUIClearHistory()
		end
		b:DockMargin(0,5,0,0)
		b:SetImage'icon16/bin.png'
	
	
	
	local check = AddS( "DCheckBoxLabel" )
	 	check:SetConVar(Tag.."_enabled")
		check:SetText( "Включить Outfitter")
		check:SizeToContents()
		check:SetTooltip[[Переключите, если чей-то костюм был заблокирован, но должен отображаться]]
		check:DockMargin(1,0,1,1)
		local btn_en = check
		
	local check = AddS( "DCheckBoxLabel" )
		check:SetConVar(Tag.."_friendsonly")
		check:SetText( "Загружать костюмы только друзей")
		check:SetTooltip[[Блокировать костюмы игроков, не являющихся вашими друзьями]]
		check:SizeToContents()

		check:DockMargin(1,4,1,1)
	local d_5 = check

	hr()

	local slider = AddS( "DNumSlider" )
		slider:SetText( "Дистанция загрузки костюмов" )
		slider:SizeToContents()
		slider:DockPadding(0,16,0,0)
		slider.Label:Dock(TOP)
		slider.Label:DockMargin(0,-16,0,0)
		slider:SetTooltip[[Как близко должен подойти игрок, чтобы началась загрузка костюма]]

		slider:DockMargin(1,12,1,1)
		slider:SetMin( 0 )
		slider:SetMax( 5000 )
		slider:SetDecimals( 0 )
		slider:SetConVar( Tag..'_distance' )
		local sld_dist = slider
			
	local c = AddS( "DComboBox" )
	c:SetSize( 100, 20 )
	c:SetTooltip[[Режим дистанции: начинать скачивание костюмов при приближении к игроку]]
	--c.SetValue = function(c,val)
	--	local setv = val==0 and 2 or val==1 and 3 or 1 
	--	dbgn(2,"ChooseDistanceModeCtrl",val,'->',setv)
	--	c:ChooseOptionID(setv)
	--end
	local distance_mode
	c.OnSelect = function(c,val)
		distance_mode=distance_mode or GetConVar(Tag..'_distance_mode')
		local choose = val==1 and -1 or val==2 and 0 or 1
		dbgn(2,"ChooseDistanceMode", val, '->', choose )
		distance_mode:SetInt(choose)
	end
	c:AddChoice( "По умолчанию", '-1' )
	c:AddChoice( "Видеть все костюмы", '0' )
	c:AddChoice( "Только вблизи", '1' )
	
	c:SetConVar(Tag..'_distance_mode')
	local d_4 = c
	c:DockMargin(0,12,0,0)
	
	
	hr()

	local slider = AddS( "DNumSlider" )
		slider:SetText( "Максимальный размер (МБ)" )
		slider:SizeToContents()
		slider:DockPadding(0,16,0,0)
		slider.Label:Dock(TOP)
		slider.Label:DockMargin(0,-16,0,0)
		
		slider:SetTooltip[[Максимальный размер скачиваемого файла до его блокировки]]

		slider:DockMargin(1,4,1,1)
		slider:SetMin( 0 )
		slider:SetMax( 256 )
		slider:SetDecimals( 0 )
		slider:SetConVar( Tag..'_maxsize' )
		local sld_dl = slider
	--TODO
	--local check = functions:Add( "DCheckBoxLabel" )
	-- 	check:SetConVar(Tag.."_ask")
	--	check:SetText( "Ask mode")
	--	check:SizeToContents()
	--	check:Dock(TOP)
	--	check:DockMargin(1,4,1,1)
	
	
	hr()

	local check = AddS( "DCheckBoxLabel" )
	 	check:SetConVar(Tag.."_hands")
		check:SetText( "Использовать кастомные руки")
		check:SetTooltip[[Автоматически применять руки от 1-го лица для моделей]]
		check:SizeToContents() 

		check:DockMargin(1,4,1,1)
	local d_6 = check
	
	local check = AddS( "DCheckBoxLabel" )
	 	check:SetConVar(Tag.."_sounds")
		check:SetText( "Звуки интерфейса")
		check:SetTooltip[[Воспроизводить звуки уведомлений интерфейса]]
		check:SizeToContents() 

		check:DockMargin(1,4,1,1)
	local d_7 = check
	
	local check = AddS( "DCheckBoxLabel" )
	 	check:SetConVar(Tag.."_gui_focusdim")
		check:SetText( "Затемнять меню")
		check:SetTooltip[[Снижать прозрачность интерфейса, если курсор убран]]
		check:SizeToContents()
		check:DockMargin(1,4,1,1)
		
	hr()
	local check = AddS( "DCheckBoxLabel" )
		check:SetConVar(Tag.."_allow_http_test")
		check:SetText( "Разрешить костюмы не из мастерской")
		check:SetTooltip[[Разрешить загрузку по HTTP. ВНИМАНИЕ: Потенциально опасно!!!]]
		check:SizeToContents()

		check:DockMargin(1,4,1,1)




	local check = AddS( "DCheckBoxLabel" )
		check:SetConVar(Tag.."_allow_unsafe_http")
		check:SetText( "Загружать костюмы с неизвестных URL (ОПАСНО!)")
		check:SetTooltip[[По умолчанию Outfitter блокирует сторонние HTTP загрузки, но их можно включить для тестирования]]
		check:SizeToContents()

		check:DockMargin(1,4,1,1)

	hr()

	local debug = AddS( "DCheckBoxLabel" )
	 	debug:SetConVar(Tag.."_dbg")
		debug:SetText( "Отладка (Debug)")
		debug:SetTooltip[[Выводить отладочную информацию в консоль. Помогает при багрепортах.]]
		debug:SizeToContents()
 
		debug:DockMargin(1,14,1,1)
		local d_3 = debug

	local check = AddS( "DCheckBoxLabel" )
	 	check:SetConVar(Tag.."_unsafe")
		check:SetText( "Отключить проверки")
		check:SizeToContents()

		check:SetTooltip[[Отключить проверки костюмов (только для вас). Использовать не рекомендуется.]]
		check:DockMargin(1,4,1,1)
		local d_1 = check
	local check = AddS( "DCheckBoxLabel" )
	 	check:SetConVar(Tag.."_failsafe")
		check:SetText( "Защита от сбоев (Failsafe)")
		check:SizeToContents()
		check:SetTooltip[[Активируется автоматически, если обнаружен краш игры после смены костюма.]]

		check:DockMargin(1,4,1,1)
		local d_2 = check
		
	local check = AddS( "DCheckBoxLabel" )
	 	check:SetConVar(Tag.."_use_autoblacklist")
		check:SetText( "Авто-блэклист")
		check:SizeToContents()
		check:SetTooltip[[Автоматически заносить в черный список костюмы, вызывающие краши]]
		check:DockMargin(1,4,1,1)
		local d_2 = check
	hr()
	local check = AddS( "DCheckBoxLabel" )
	 	check:SetConVar(Tag.."_animfix_oldmethod")
		check:SetText( "Устаревшее: Использовать fullupdate для анимаций")
		check:SizeToContents()
		check:SetTooltip[[Ранее fullupdate был нужен для исправления анимаций. Сейчас используется другой метод.]]

		check:DockMargin(1,4,1,1)
		
	local check = AddS( "DCheckBoxLabel" )
		check:SetConVar(Tag.."_download_notifications")
		check:SetText( "Устаревшее: Уведомления о загрузке")
		check:SizeToContents()
		check:SetTooltip[[Показывать всплывающие уведомления при скачивании моделей из мастерской]]

		check:DockMargin(1,4,1,1)

	local check = AddS( "DButton" )
	 	check:SetText( "ИСПРАВИТЬ: Очистить черный список" ) 
		check:DockMargin(1,4,1,1)
		check.DoClick=function()
			RunConsoleCommand"outfitter_blacklist_clear"
		end
		check:SetImage'icon16/tag_blue_delete.png'
		
	local check = AddS( "DButton" )
	 	check:SetText( "ИСПРАВИТЬ: Сделать Fullupdate" ) 
		check:DockMargin(1,4,1,1)
		check.DoClick=function()
			Fullupdate()
		end
		check:SetImage'icon16/transmit_error.png'
		
	local check = AddS( "DButton" )
	 	check:SetText( "ИСПРАВИТЬ: Анимации локального игрока" ) 
		check:DockMargin(1,4,1,1)
		check.DoClick=function()
			FixLocalPlayerAnimations(true)
		end
		check:SetImage'icon16/transmit_error.png'
		
	local b = Add('DButton','thirdperson')
		b:SetText("Вид от 3-го лица")
		b:SetTooltip[[Включить/выключить вид от 3-го лица (если установлен соответствующий аддон)]]

		b.DoClick=function() ToggleThirdperson() end
		b:DockMargin(16,2,16,1)
		b:SetImage'icon16/find.png'
	
	
	
	--local b = Add('EditablePanel')
	--b:SetTall(1)
	--b:DockMargin(-4,24,-4,1)
	--b.Paint = function(b,w,h)
	--	surface.SetDrawColor(240,240,240,200)
	--	surface.DrawRect(0,0,w,h)
	--end
	--local hr_line1 = b
	
	--------------------------------------------------
	
	
		
	-- second layer
	local cont = functions:Add('EditablePanel','container')
	cont:SetTall(24)
	cont:Dock(BOTTOM)
		
	local b = vgui.Create('DButton',mdllist,'Bodygroups button')
		function b.Refresh(b)
			-- poor man's pcall
			co(function()
				b.mdl = false
				b:SetEnabled2(false)
				dbg("Bodygroup","BTN","Refresh")
				
				local l = UIGetMDLList()
				if not l then return end
				local chosen = UIGetChosenMDL()
				if not chosen then return false end
				local mdl = l[chosen]
				if not mdl then return false end
				if not file.Exists(mdl.Name,'workshop') and not file.Exists(mdl.Name,'GAME') then return false end
				local a = mdlinspect.Open(mdl.Name)
				a:ParseHeader()
				local parts = a:BodyPartsEx()
				local ok 
				for k,v in next,parts do
					if v.nummodels>1 then
						ok=true
						break
					end
				end
				if not ok then return end
				
				b:SetEnabled2(true)
				b.mdl = mdl
			end)
		end
		
		
		self.btn_bg= b
		b:Dock(NODOCK)
		b:SetText("")
		b:SetSize(24,24)
		b:SetTooltip[[Изменить бодигруппы]]
		b.DoClick= function()
			GUIOpenBodyGroupOverlay(self) --, b.mdl.Name)
		end
		b:SetImage'icon16/group_edit.png'
		b.PerformLayout=function(b,w,h)
			DButton.PerformLayout(b,w,h)
			
			local w2 = b:GetParent():GetCanvas():GetWide()
			
			local _,y = b:GetParent():GetSize()
			b:SetPos(w2-w-1,y-h-1)
		end
		function b.SetEnabled2(b,v)
			b:SetDisabled(not v)
			b._set_enabled = v
		end
		--b.PaintOver= function(b,w,h)
		--	if b._set_enabled then
		--		if UIGetChosenMDL() and UIGetMDLList() and LocalPlayer().latest_want~=UIGetMDLList()[UIGetChosenMDL()] then
		--			surface.SetDrawColor(55,240,55,40+25*math.sin(RealTime()*7)^2)
		--			surface.DrawRect(1,1,w-2,h-2)
		--		end
		--	end
		--end
	
	local b = cont:Add('DButton','Autowear button')
		self.btn_autowear = b
		b:SetTooltip[[Автоматически применять на серверах]]
		b:SetText("Сохранить (Autowear)")
		b:Dock(FILL)
		b:SizeToContents()
		b.DoClick = function()
			local m = DermaMenu()
				m:AddOption("Сохранить навсегда",function()
					SetAutowear()
				end):SetIcon'icon16/vcard_edit.png'
				m:AddOption("Перезагрузить модель",function()
					if co.make() then return end
					coDoAutowear()
				end):SetIcon'icon16/transmit_go.png'
			m:Open()
		end
		b:SetImage'icon16/disk.png'
	
	
	--------------------------------------------------

	
	local cont = functions:Add('EditablePanel','container')
	cont:SetTall(32)
	cont:Dock(BOTTOM)
	
	local b = cont:Add('DButton','Send button')
		self.btn_send= b
		b:Dock(LEFT)
		b:SetText("Применить на сервере")
		b:SetTooltip[[Отправить выбранный костюм всем игрокам на сервере]]
		b.DoClick= function()
			GUIBroadcastMyOutfit()
			b._set_enabled  = false
			self:GetParent():Hide()
		end
		b:SetImage'icon16/transmit.png'
		b.PerformLayout=function(b,w,h)
			DButton.PerformLayout(b,w,h)
			b:SetWide(b:GetParent():GetWide()*.5)
		end
		self.btnSendOutfit = b
		function b.SetEnabled2(b,v)
			b:SetDisabled(not v)
			b._set_enabled = v
		end
		b.PaintOver= function(b,w,h)
			if b._set_enabled then
				if UIGetChosenMDL() and UIGetMDLList() and LocalPlayer().latest_want~=UIGetMDLList()[UIGetChosenMDL()] then
					local pulse = 40+25*math.sin(RealTime()*7)^2
					draw.RoundedBox(6, 1, 1, w-2, h-2, Color(0, 200, 255, pulse))
				end
			end
		end
	
	
	
	local b = cont:Add('DButton','Clear button')
		self.btn_clear = b
		b:SetTooltip[[Удаляет костюм и восстанавливает стандартную модель]]
		b:SetText("Снять костюм")
		b:Dock(FILL)
		b:SizeToContents()
		b.DoClick= function()
			UICancelAll()
			self:DoRefresh(trychoose_mdl)
			--self:GetParent():Hide()
		end
		b:SetImage'icon16/cancel.png'
		
		
	
	local div = self:Add"DHorizontalDivider"
	div:Dock( FILL )
	
	functions:Dock(NODOCK)
	sheet:Dock(NODOCK)
	div:SetCookieName(Tag)
	div:SetLeft( functions )
	div:SetRight( sheet )
	div:SetDividerWidth( 4 ) --set the divider width. DEF: 8
	div:SetLeftMin( 150 )	 --set the minimun width of left side
	div:SetRightMin( 0 )
	div:SetLeftWidth( 300 )

	--------------------------------------------------
	
end


gui_readytosend = false
local wanting = false
local want_wsid
local want_mdl
function PANEL:WantOutfitMDL(wsid,mdl,title)
	dbg("WantOutfitMDL",wanting and "ALREADY WANTING" or "",wsid,mdl,title)
	if wanting and want_wsid == wsid then
		want_mdl = mdl
	end
	
	if wanting then return false end
	want_wsid = wsid
	want_mdl = mdl
	
	local worker=co(function()
		if wanting then return end
		wanting = true
		self:GetParent():Hide()
		dbg("WantOutfitMDL",wanting and "ALREADY WANTING" or "",wsid,mdl,title)
		local ok,err = xpcall(UIChoseWorkshop,debug.traceback,wsid)
		if not ok then ErrorNoHalt(err..'\n') wanting=false return end
		GUIOpen(nil,want_mdl)
		wanting = false
	end)
	
	return worker

end


function PANEL:WSChoose()
	self:Hide()
	if self.chosen_id then
		surface.PlaySound"npc/vort/claw_swing1.wav"
		UIChoseWorkshop(self.chosen_id)
	end
end


function GUIBroadcastMyOutfit()
	local mdl,wsid = UIBroadcastMyOutfit()
	if mdl and wsid then
		co(function()
			local self = GUIPanel()
			--if self and self.lbl_chosen:IsValid() then
			--	self.lbl_chosen:SetText( "Loading info..." )
			--end
			
			
			
			local info = co_steamworks_FileInfo(wsid)
			local title = info.title
			local self = GUIPanel()
			--if self and self.lbl_chosen:IsValid() then
			--	self.lbl_chosen:SetText( title or "" )
			--end
			if not title then return end
			GUIAddHistory(wsid,title,mdl)
		end)
	end
end

local want_n
local choosing
function GUIChooseMDL(n)
	
	dbg("GUIChooseMDL",n,choosing and "already choosing, changing" or "",want_n)
	want_n = n
	
	if choosing then return false end
	local mdllist = UIGetMDLList()
	local mdl = mdllist and mdllist[n]
	if not mdl then return false end
	
	co(function()
		if choosing then return end
		choosing = true
		UIChangeModelToID(n)
		if n~=want_n and want_n then
			dbg("CHANGE WANT OT",want_n)
			UIChangeModelToID(want_n,true)
		end
		dbg("GUIChooseMDL","FINISH",n)
		want_n = nil
		choosing = false
		GUICheckTransmit()
	end)
	return mdl
end


function GUIClearHistory()
	GUIDelHistory(-1)
end

local function SAVE(t)
	local s= json.encode(t)
	util.SetPData("0",Tag,s)
end

local function LOAD()
	local s= util.GetPData("0",Tag,false)
	if not s or s=="" or s=="nil" then return {} end
	local t = json.decode(s)
	return t or {}
end

local hist
function GUIAddHistory(wsid,title,mdl)
	if not title or not mdl or not wsid then return end
	if not hist then
		GUIGetHistory()
	end
	for k,v in next,hist do
		local wsid2,mdl2 = v[1],v[2]
		if wsid2==wsid and mdl2==mdl then return end
	end
	
	local t = {wsid,mdl,title}
	table.insert(hist,t)
	SAVE(hist)
	
	GUIRefresh()
	
	return t
end

function GUIGetHistory()
	if not hist then hist = LOAD() end
	return hist
end

function GUIDelHistory(n)
	if n<0 then table.Empty(hist) end
	local ret = table.remove(hist,n)
	SAVE(hist)
	
	GUIRefresh()
	
	return ret
end

function GUICheckTransmit()
	local gui  = GUIPanel()
	if not gui then return end
	local self = gui.content
	if not self then return end
	
	local cansend = UIGetChosenMDL() and UIGetDownloadInfoX() and UIGetMDLList()
	self.btnSendOutfit:SetEnabled2(cansend)
	self.btn_bg:Refresh()
end

function PANEL:DoRefresh(trychoose_mdl)
	dbg("doRefresh",trychoose_mdl)
	self.mdllist:Clear()
	self.btn_bg:Refresh()
	self.mdlhist:Clear()
	
	self.lbl_chosen:SetText("Пожалуйста, выберите аддон из мастерской")

	local wsid = UIGetWSID()
	
	co(function()
		self.lbl_chosen:SetText("-")

		if wsid and tonumber(wsid) then
			self.lbl_chosen:SetText( "Загрузка информации..." )
			local info = co_steamworks_FileInfo(wsid)
			if not self:IsValid() then return end
			if not self.lbl_chosen:IsValid() then return end
			
			if wsid~=UIGetWSID() then
				return
			end
			if not info or not info.title then
				self.lbl_chosen:SetText("-")
			else
				local str = ("%s (%s)"):format(info.title,string.NiceSize(info.size or 0))
				self.lbl_chosen:SetText(str)
			end
		
		elseif wsid and #wsid:find"http" then -- it's a gma download
			local ok,body,len,hdrs,code = co_head(wsid)
			if ok then
				self.lbl_chosen:SetText("GMA: Не ОК?")
			else
				local size = hdrs and hdrs["Content-Length"] and tonumber(hdrs["Content-Length"])
				self.lbl_chosen:SetText(("GMA HEAD ОК (%s)"):format(size and string.NiceSize(size) or "Размер неизвестен!"))
			end
		end
	end)

	
	local tm = UITriedMounting()
	local mdllist = UIGetMDLList()
	
	GUICheckTransmit()
	
	
	-- model list
	local chosen
	for k,dat in next,mdllist or {} do
		if trychoose_mdl and trychoose_mdl==dat.Name then
			chosen = true
		end
		local pnl = self.mdllist:AddLine( dat.Name and MDLToUI(dat.Name) or "???" )
		
		if chosen and chosen==true then
			chosen = pnl
		end
		
	end
	
	local extra = UIGetMDLListExtra()
	if extra and extra.discards then
		
		for k,dat in next,extra.discards or {} do
			local pnl = self.mdllist:AddLine( dat.Name and MDLToUI(dat.Name) or "???" )
			pnl:SetTooltip(dat.error_player or dat.error_vvd or "НЕКОРРЕКТНАЯ МОДЕЛЬ")
			local Paint = pnl.Paint or function() end
			pnl.Paint = function(pnl,w,h)
				local r = Paint(pnl,w,h)
				surface.SetDrawColor(240,30,30,120)
				surface.DrawRect(0,0,w,h)
				return r
			end
		end
	
	end
	
	for _,v in next,GUIGetHistory() do
		local wsid,mdl,title = unpack(v)

		
		local pnl = self.mdlhist:Add( 'DOWorkshopIcon' )
		pnl:SetAddon({wsid = wsid,title=MDLToUI(mdl)})
		self.mdlhist:Layout()
		pnl:SetTooltip(title .. '\n'..mdl)
		pnl._OnMousePressed = pnl.OnMousePressed
		pnl.OnMousePressed = function(pnl,mc)
			if mc==MOUSE_RIGHT then
				local m = DermaMenu()
					m:AddOption("Открыть в мастерской",function()
						gui.OpenURL(("https://steamcommunity.com/workshop/filedetails/?id=%d"):format(wsid))
					end):SetIcon'icon16/world.png'
					m:AddOption("Удалить",function()
						for n,vv in next,GUIGetHistory() do
							if vv==v then
								GUIDelHistory(n)
								return
							end
						end
					end):SetIcon'icon16/bin.png'
				m:Open()
				return
			elseif mc==MOUSE_LEFT then
				if not self:WantOutfitMDL(unpack(v))then
					surface.PlaySound"common/warning.wav"
				end
			end
			
		end
	end

	if chosen then
		if chosen~=true then
			
			dbg("SelectItem","AUTO",chosen,trychoose_mdl)
			
			self.mdllist:SelectItem(chosen)

		else
			dbg("Choose missing",trychoose_mdl)
		end
		
	end
	
	self.btn_bg:Refresh()
	
end

local factory = vgui.RegisterTable(PANEL,'EditablePanel')









-- main panel

local PANEL={}
function PANEL:Init()

	local pnl = vgui.CreateFromTable(factory,self)
	self.content = pnl
	pnl:Dock(FILL)
	
	local t=os.date"*t"
	self.m_bPaintHat = t.month==12 and t.day<=25
	
	self:SetCookieName"ofp"
	self:SetTitle"Outfitter"
	self:SetMinHeight(290)
	self:SetMinWidth(312)
	self:SetPos(32,32)
	self:SetDeleteOnClose(false)
	self.btnMinim:SetEnabled(true)
	self.btnMaxim:SetEnabled(true)
	local had_max = self:GetCookie( "pmax", "" ) == '1'
	
	if had_max then
		self:SetSize(640,400)
	else
		self:SetSize(313,293)
	end
	 
	self.btnMaxim.DoClick=function()
		self:SetSize(640,400)
		self:SetCookie( "pmax", '1' )
		had_max = true
		self:CenterVertical()
	end
	
	self:CenterVertical()
	
	if not had_max then
		self.btnMaxim.PaintOver = function(b,w,h)
			if had_max then return end
			b:NoClipping(false)
			local pulse = 255*.5 + 255*.3 * math.sin(RealTime()*4)
			draw.RoundedBox(4, -1, -1, w+2, h+2, Color(0, 255, 255, pulse * 0.3))
			surface.SetDrawColor(0, 255, 255, pulse)
			surface.DrawOutlinedRect(0,0,w,h)
			b:NoClipping(true)
		end
	end
	self.btnMinim.DoClick=function()
		self:SetSize(313,293)
		self:CenterVertical()
		
	end
	self:SetDraggable( true )
    self:SetSizable( true )
	
	local title = self.lblTitle
	if title then
		self:SetIcon'icon16/user.png'
		--local img = vgui.Create('DImage',title)
		--img:SetImage("icon16/user.png")
		--img:Dock(LEFT)
		--img.PerformLayout = function()
		--	img:SetWide(img:GetTall())
		--	title:SetTextInset(img:GetTall() + 5,0)
		--end
	
		local check = self:Add( "DCheckBoxLabel" )
	 	check:SetConVar(Tag.."_enabled")
		check:SetText( "Включить Outfitter")
		check:SizeToContents()
		check:SetTooltip[[Переключите, если чей-то костюм был заблокирован, но должен отображаться]]
		self.btnCheck = check
	end
	local OnMouseReleased = self.OnMouseReleased
	self.OnMouseReleased = function(...)
		self.OnMouseReleasedHook(...)
		return OnMouseReleased(...)
	end
	local Think = self.Think
	self.Think = function(...)
				
		Think(...)

		local hovered = self:IsHovered() or self:IsChildHovered()
		
		if hovered and not self.hadhover then
			self.hadhover = true
		end 
		
		local hasf = not outfitter_gui_focusdim:GetBool() or (hovered or not self.hadhover) or self.Dragging or self.Sizing
		if hasf~=self.hierfocused then
			self.hierfocused = hasf
			if hasf then
				self.fadeouttime=nil
				self:SetAlpha(255)
			else
				self.fadeouttime = RealTime()
			end
		end
		if self.fadeouttime then
			local f = (RealTime()-self.fadeouttime)/0.15
			f=1-f
			f=f>1 and 1 or f<0 and 0 or f
			self:SetAlpha(f*200+55)
		end
		
		local x,y=self:CursorPos()
		if x>0 and x<20 and y>0 and y<20 then
			self:SetCursor( "hand" )
		end
	end
end

function PANEL:OnMouseReleasedHook(mc)

	local x,y = self:CursorPos()
	if x<0 or x>20 then return end
	if y<0 or y>20 then return end
	
	
	if mc==MOUSE_LEFT then
		GUIAbout()
		return
	end
	
	local menu = DermaMenu()
	
	if UIGetChosenMDL() and UIGetMDLList() and LocalPlayer().latest_want~=UIGetMDLList()[UIGetChosenMDL()] then
		menu:AddOption( "Применить на сервере", function() GUIBroadcastMyOutfit() end ):SetImage'icon16/transmit.png'
	end
	
	--menu:AddLine()
	
	menu:AddOption( "Информация", function() GUIAbout() end ):SetImage'icon16/information.png'
	menu:AddOption( "Закрыть", function() self:Hide() end ):SetImage'icon16/door_out.png'
	menu:Open()
end

function PANEL:PerformLayout(w,h)
	DFrame.PerformLayout(self,w,h)
	self.btnMinim:SetEnabled(w>(self:GetMinWidth() + 5) or h>(5 + self:GetMinHeight()))
	
	local check = self.btnCheck
	local cw,ch = 0,0
	if check then
		cw,ch = check:GetSize()
	end
	
	local b = self.btnMinim or self.btnMaxim
	if b and b:IsValid() then
		local bw,bh = b:GetWide(),b:GetTall()
		local bx,by = b:GetPos()
		if check then
			check:SetPos(bx-cw-4,by+bh*.5-ch*.5+1)
			check:SetVisible(w>256)
		end
	end
end
function PANEL:Hide()
	self:SetVisible(false)
	--hook.Run("OnContextMenuClose")
	self:OnClose()
end

function PANEL:OnClose()
	self.want_thirdperson = InThirdperson()
	ToggleThirdperson(false)
end

function PANEL:Show(_,trychoose_mdl)
	--if not self:IsVisible() then
		surface.PlaySound"garrysmod/ui_return.wav"
	--end
	self:SetVisible(true)
	self:MakePopup()
	self:DoRefresh(trychoose_mdl)
	if self.want_thirdperson then
		ToggleThirdperson(true)
	end
end
function PANEL:DoRefresh(trychoose_mdl)
	if not self:IsVisible() then return end
	
	self.content:DoRefresh(trychoose_mdl)
	
end

local factory = vgui.RegisterTable(PANEL,'DFrame')

if this.m_vGUIDlg and ValidPanel(this.m_vGUIDlg) then
	m_vGUIDlg:Remove()
end


function GUIPanel()
	return ValidPanel(m_vGUIDlg) and m_vGUIDlg
end

function GUIRefresh()
	local gui = GUIPanel()
	if gui then gui:DoRefresh() end
end

local prev = rawget(_M,'m_vGUIDlg')
if ValidPanel(prev) then prev:Remove() end
m_vGUIDlg = NULL
local alerted
function GUIOpen(_,trychoose_mdl)
	

	if not ValidPanel(m_vGUIDlg) then
		local d = vgui.CreateFromTable(factory,nil,Tag..'_GUI')
		m_vGUIDlg = d
	end
	
	
	m_vGUIDlg:Show(nil,trychoose_mdl)
	
	if Derma_Message and not alerted and game.SinglePlayer() then
		alerted = true
		Derma_Message("Вы играете в одиночном режиме. Аддон Outfitter может не работать корректно.",'ВНИМАНИЕ')
	end
	
	return m_vGUIDlg
end

	

if NOUI then return end
concommand.Add(Tag..'_open',function()
	GUIOpen()
end)
--RunConsoleCommand(Tag..'_open')


  

-- button --



local icon = "icon64/outfitter.png"
icon = file.Exists("materials/"..icon,'GAME') and icon or "icon64/playermodel.png"

list.Set("DesktopWindows", Tag, {
	title		= "Outfitter",
	icon		= icon,
	width		= 1,
	height		= 1,
	onewindow	= false,
	init		= function( icon, window )
		window:GetParent():Close()
		window:Remove()
		GUIOpen()
	end
})
