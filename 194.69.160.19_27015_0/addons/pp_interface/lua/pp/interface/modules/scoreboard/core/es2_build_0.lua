-- oink.industries
-- lua source: addons/pp_interface/lua/pp/interface/modules/scoreboard/core/es2_build.lua
local presentation = PPGM.Library.Presentation
function escore2:OwnsScoreboard()
    return self.config.ScoreboardOwner=="escore2"
end

local format = string.format
local clamp = math.Clamp

presentation:SetFontName("escore2")
presentation:SetFont("Montserrat")
presentation:RegisterAdaptiveFont("escore2")

presentation:SetFontName("escore2_alt")
presentation:SetFont("Preview")
presentation:RegisterAdaptiveFont("escore2_alt")

local function empty_fn() end

local function canSeeInRoster(viewer, target)
	local visibility = PPStaffSafety and PPStaffSafety.CanSeeInRoster
	return not visibility or visibility(viewer, target)
end

local function countVisiblePlayers(viewer)
	local count = 0
	for _, ply in player.Iterator() do
		if canSeeInRoster(viewer, ply) then count = count + 1 end
	end
	return count
end

local function updateStaffVisibility()
	if escore2.Update then escore2:Update() end
end

escore2.is_opened = false
escore2.EndAnim = empty_fn

local function format_time(time_format)
	local currentTime = os.date("*t")

	local hour = currentTime.hour
	local hours12 = hour
    local suffix = "AM"

    if hours12 >= 12 then
        suffix = "PM"
        if hours12 > 12 then
            hours12 = hours12 - 12
        end
    elseif hours12 == 0 then
        hours12 = 12
    end

	local final_str = presentation.text:KeyFormat(time_format, {
		["hour"] = format("%02d", hour),
		["minute"] = format("%02d", currentTime.min),
		["second"] = format("%02d", currentTime.sec),
		["hour12"] = format("%02d", hours12),
		["am_pm"] = suffix,
	})

	return final_str
end

function escore2:Build()
	self.addon:LoadPreferences()
	if not escore2.addon:GetVar("subtitle") then
		print("[escore2][warning] Var from server isn't recieved.")
	end

	if self:IsValid() then escore2.bg:Remove() end
	local clr = escore2.addon:GetColors()
	local lply = LocalPlayer()

	local bg = vgui.Create("EditablePanel")
	bg:SetAlpha(0)
	bg:SetSize(presentation.scrw, presentation.scrh)
	bg:Hide()
	bg.MousePos = {["x"]=presentation.scrw*0.5, ["y"]=presentation.scrh*0.5}
	local draw_blur = escore2.addon:GetVar("blur")
	function bg:Paint(w,h)
		if draw_blur then
			presentation.draw:Blur(self,4)
		end

		draw.RoundedBox(0,0,0,w,h,clr.main.bg)
	end

	local particle_pnl = bg:Add("escore2.particle_panel")
	particle_pnl:SetSize(bg:GetWide(),bg:GetTall())

	if escore2.addon:GetVar("enable_effect") then
		local effect = (escore2.addon:GetVar("effect") or {})[1]
		if effect == "dots" then
			particle_pnl:SetEffectClass(escore2.DotsParticle)
			particle_pnl:CreateParticles(presentation:AdaptiveSize(100))
		elseif effect == "snow" then
			particle_pnl:SetEffectClass(escore2.SnowParticle)
			particle_pnl:CreateParticles(presentation:AdaptiveSize(100))
		end
	end

	local base_panel = bg:Add("DPanel")
	base_panel:SetSize(bg:GetWide()*escore2.addon:GetVar("size_w"), bg:GetTall())
	base_panel:SetX(bg:GetWide()*0.5 - base_panel:GetWide()*0.5)
	base_panel.Paint = nil

	local logo_mat
	local logo_w = presentation:AdaptiveSize(escore2.addon:GetVar("logo_w"))
	local logo_h = presentation:AdaptiveSize(escore2.addon:GetVar("logo_h"))
	local logo_url = tostring(escore2.addon:GetVar("logo_url") or "")
	escore2.addon:DownloadMaterial(logo_url, function(mat)
		if mat and not mat:IsError() then logo_mat = mat end
	end, function(errMsg)
		print("[escore2] Failed to download material <link:"..logo_url.."> Error message: ["..errMsg.."]")
	end)

	local font = presentation:AdaptiveFont("escore2", 26, 500)
	local title_pnl = base_panel:Add("DPanel")
	title_pnl:SetTall(draw.GetFontHeight(font)+logo_h)
	title_pnl:DockMargin(0,10,0,0)
	title_pnl:Dock(TOP)

	local time_fmt = (escore2.addon:GetVar("timeformat") or {})[1]
	if time_fmt == "s_12h_format" then
		time_fmt = "{hour12}:{minute} {am_pm}"
	else
		time_fmt = "{hour}:{minute}"
	end

	local format = escore2.addon:GetVar("subtitle") or ""

	local next_draw = 0
	local formatted_str = ""
	function title_pnl:Paint(w,h)

		if next_draw < RealTime() then
			local playerValid = IsValid(lply)
			formatted_str = presentation.text:KeyFormat(format, {
				["ping"] = playerValid and tostring(lply:Ping()) or "0",
				["nick"] = playerValid and tostring(lply:Nick()) or "",
				["usergroup"] = playerValid and tostring(lply:GetUserGroup()) or "user",
				["online"] = tostring(countVisiblePlayers(lply)),
				["time"] = format_time(time_fmt)
			})
			next_draw = RealTime()+1
		end
		presentation.draw:ShadowText(formatted_str, font, w*0.5, h-5,
			clr.main.sub_title, TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM, 1)

		if logo_mat then
			presentation.draw:Material((w - logo_w) / 2, 0, logo_w, logo_h, clr.default.white, logo_mat)
		elseif logo_url ~= "" and logo_w > 0 and logo_h > 0 then
			presentation.draw:ShadowText("Projet Patate", font, w / 2, logo_h / 2,
				clr.default.white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1)
		end
	end

	local topbar_font = presentation:AdaptiveFont("escore2", 26, 500)
	local topbar_pnl = base_panel:Add("DPanel")
	topbar_pnl:SetTall(draw.GetFontHeight(topbar_font)+10)
	topbar_pnl:DockMargin(0,10,8,0)
	topbar_pnl:Dock(TOP)
	topbar_pnl:InvalidateParent(true)
	topbar_pnl.Paint = function(self,w,h)

	end

	escore2:CalculateColumnWidths()
	local columns = escore2:GetAvailableColumns()
	local column_count = #columns

	for _, col_name in ipairs(columns) do
		local col_value = escore2:GetColumn(col_name)
		if not col_value then continue end
		if not col_value.init_topbar then continue end

		local middle_topbar = topbar_pnl:Add("DButton")
		middle_topbar:Dock(LEFT)
		middle_topbar:SetWide(topbar_pnl:GetWide() * col_value:GetWide())
		middle_topbar:SetText("")
		middle_topbar:SetFont(topbar_font)
		middle_topbar.name = col_name

		col_value.init_topbar(col_value, middle_topbar)

		middle_topbar.DoClick = function(self) escore2:SortByCol(self.name) end
	end

	local player_base_panel = base_panel:Add("PP.Presentation.scrollpanel")
	escore2.player_base_panel = player_base_panel
	player_base_panel:Dock(FILL)
	player_base_panel:SetScrollSpeed(16)
	local scrollbar = player_base_panel:GetVBar()
	scrollbar:SetWide(8)
	scrollbar:SetColor(clr.main.icon, clr.main.text_hover, clr.player.bg_hover)

	player_base_panel:PerformLayout()
	player_base_panel:InvalidateParent(true)
	player_base_panel.ply_child = {}
	player_base_panel.Paint = function(self,w,h)

	end

	local categoryFunctions = {}
	for column_name,column_values in pairs(escore2:GetAllColumns()) do
		if isfunction(column_values["category_name_func"]) then
			categoryFunctions[column_name] = column_values["category_name_func"]
		end
	end

	function escore2:ClearCategories()
		if not IsValid(player_base_panel) then return end
		for _, pnl in pairs(player_base_panel.category_panels or {}) do
			if IsValid(pnl) then
				pnl:Remove()
			end
		end
		player_base_panel.category_panels = {}
	end

	self.pendingColumnSort = nil
	local updatePending = false
	local roster
	local function update()

		if not IsValid(player_base_panel) then return end

		-- Seuls les en-têtes PP ont une initialisation sans effet de bord.
		-- Conserver les panneaux affichés, mais relire leur joueur et leur couleur.
		local reusable = escore2.IsCharacterCategory and escore2:IsCharacterCategory(escore2:GetColumn(escore2.sort_column))
		if not reusable then escore2:ClearCategories() end
		local previous = player_base_panel.category_panels or {}
		player_base_panel.category_panels = {}
		player_base_panel.ply_child = player_base_panel.ply_child or {}

		for i = #player_base_panel.ply_child, 1, -1 do
			local pnl = player_base_panel.ply_child[i]
			if not IsValid(pnl) or not IsValid(pnl:GetPlayer()) then
				if IsValid(pnl) then pnl:Remove() end
				table.remove(player_base_panel.ply_child, i)
				roster = nil
			else
				local ply = pnl:GetPlayer()
				if not canSeeInRoster(lply, ply) or hook.Run("escore2.player_filter", ply) then
					pnl:Hide()
				else
					pnl:Show()
				end
			end
		end

		local pos_y = 0
		local last_category = nil

		local category_font = presentation:AdaptiveFont("escore2", 30, 500)
		local list_material = escore2:GetMaterial("list.png")
		local interval = escore2.addon:GetVar("interval") or 3
		for k, v in ipairs(player_base_panel.ply_child) do
			if not v:IsVisible() then continue end
			if not IsValid(v:GetPlayer()) then continue end

			local sort_column = escore2.sort_column
			local column = escore2:GetColumn(sort_column)
			if not column then continue end

			local category = escore2:GetPlayerCategory(v:GetPlayer())

			if category ~= "" and category ~= last_category then
				last_category = category

				if not player_base_panel.category_panels[category] then
					local cat_panel = previous[category]
					if reusable and IsValid(cat_panel) and cat_panel.PPCharacterHeader then
						previous[category] = nil
					else
						cat_panel = player_base_panel:Add("escore2.category_pnl")
						cat_panel.PPCharacterHeader = reusable
					end

					cat_panel:SetSize(player_base_panel:GetWide()-8, draw.GetFontHeight(category_font) + 2)
					cat_panel:SetPos(cat_panel:GetX(), pos_y)
					cat_panel:SetText(category)
					cat_panel:SetFont(category_font)
					cat_panel:SetIcon(list_material)
					cat_panel:SetColor(clr.main.text)
					cat_panel:SetIconColor(clr.main.text)
					cat_panel:SetPlayer(v:GetPlayer())

					local init_fn = column:GetInitCategoryFunc()
					if isfunction(init_fn) then init_fn(column, cat_panel) end

					player_base_panel.category_panels[category] = cat_panel
					pos_y = pos_y + cat_panel:GetTall() + interval
				end
			end

			if v:GetY() ~= pos_y then v:SetY(pos_y) end
			pos_y = pos_y + v:GetTall() + interval
		end
		for _, panel in pairs(previous) do
			if IsValid(panel) then panel:Remove() end
		end
		player_base_panel:Rebuild()
	end

	function escore2:Update()
		if updatePending or not IsValid(player_base_panel) or not bg:IsVisible() then return end
		updatePending = true
		timer.Simple(0, function()
			updatePending = false
			if self.player_base_panel ~= player_base_panel or not IsValid(player_base_panel) or not IsValid(bg) or not bg:IsVisible() then return end
			local sort = self.pendingColumnSort
			self.pendingColumnSort = nil
			if sort and sort == self.sort_column then self:SortRows() end
			update()
		end)
	end

	local player_panel_font = presentation:AdaptiveFont("escore2", 24, 500)
	local ply_panel_tall = draw.GetFontHeight(player_panel_font)+16
	function escore2:AddPlayerPanel(ply)
		if not IsValid(player_base_panel) then return end

		local ply_panel = player_base_panel:Add("escore2.player_bar")
		ply_panel:SetWide(player_base_panel:GetWide()-8)
		ply_panel:SetTall(ply_panel_tall)
		ply_panel:SetPlayer(ply)
		ply_panel:Hide()
		ply:SetNWVarProxy("PP_StaffVanished", updateStaffVisibility)
		ply_panel:SetFont(player_panel_font)
		timer.Simple(0, function()
			if not IsValid(ply_panel) or not IsValid(ply) then return end
			ply_panel:GenerateColumns(columns)
		end)

		function ply_panel:OnOpen()
			if not escore2.addon:GetVar("multi_open") and IsValid(player_base_panel.opened_panel) then
				player_base_panel.opened_panel:Close()
			end
			player_base_panel.opened_panel = self

		end

		function ply_panel:OnClose()
			player_base_panel.opened_panel = nil
		end

		function ply_panel:OnRemove()
			self:Hide()
		end

		function ply_panel:AnimTick()
			escore2:Update()
		end

		table.insert(player_base_panel.ply_child, ply_panel)
		escore2:Update()
	end

	function escore2:RefreshPlayers()
		local _, current = player.Iterator()
		if roster == current then return false end
		roster = current
		local rows = player_base_panel.ply_child
		local indexed, used, changed = {}, 0, false
		for i = 1, #rows do
			local panel = rows[i]
			local ply = IsValid(panel) and panel:GetPlayer()
			if IsValid(ply) and panel.PPUserID == ply:UserID() and not indexed[ply] then
				indexed[ply] = true
				used = used + 1
				rows[used] = panel
			else
				if panel == player_base_panel.opened_panel then player_base_panel.opened_panel = nil end
				if IsValid(panel) then panel:Remove() end
				changed = true
			end
		end
		for i = #rows, used + 1, -1 do rows[i] = nil end
		for i = 1, #current do
			local ply = current[i]
			if not indexed[ply] and IsValid(ply) then
				self:AddPlayerPanel(ply)
				changed = true
			end
		end
		return changed
	end

	function escore2:InitPlayers()
		player_base_panel:Clear()
		player_base_panel.ply_child = {}
		player_base_panel.opened_panel = nil
		player_base_panel.category_panels = {}
		roster = nil
		self:RefreshPlayers()
	end

	-- Un seul contrôle pour le panneau visible. Aucune boucle par ligne,
	-- ni minuterie lorsque le tableau reste fermé.
	function bg:Think()
		if escore2.bg == self then escore2:UpdateLoop() end
	end

	local bottom_panel = base_panel:Add("DPanel")
	bottom_panel:SetTall(base_panel:GetTall()*0.055)
	bottom_panel:Dock(BOTTOM)
	bottom_panel:InvalidateParent(true)
	bottom_panel.Paint = nil

	local layout = bottom_panel:Add("DIconLayout")
	layout:SetTall(bottom_panel:GetTall()-15)
	layout:SetY(10)
	layout:SetStretchWidth(true)
	layout:SetSpaceX(presentation:AdaptiveSize(15))
	layout:SetLayoutDir(LEFT)
	layout.Paint = nil

	local buttons = escore2:GetBottomButtons()
	local function compare(a,b)
		return a.position < b.position
	end
	local buttons_sorted = {}
	for _,btn in pairs(buttons) do
		table.insert(buttons_sorted, btn)
	end
	table.sort(buttons_sorted, compare)

	local white = Color(255,255,255)
	for _,v in ipairs(buttons_sorted) do
		local btn = layout:Add("DButton")
		btn:SetSize(layout:GetTall(), layout:GetTall())
		btn:SetText("")

		presentation:Hint(btn, v.name, nil, TEXT_ALIGN_TOP, bg)

		function btn:Paint(w,h)
			local hovered = self:IsHovered()
			presentation.draw:MaterialCenteredShadowed(w*0.5,h*0.5,h*0.48, hovered and v.hover_color or v.color, v.icon)
		end
		function btn:DoClick()
			v:OnClick()
		end
	end

	layout:SetX(bottom_panel:GetWide()*0.5 - layout:GetWide()*0.5)

	local search_base = bg:Add("EditablePanel")
	search_base:SetSize(bg:GetWide()*0.4, ply_panel_tall)
	search_base:SetPos(bg:GetWide()*0.5 - search_base:GetWide()*0.5, bottom_panel:GetY()+bottom_panel:GetTall()*0.5-search_base:GetTall()*0.5)
	search_base.opened = false
	search_base.busy = false
	search_base:Hide()
	search_base:SetKeyboardInputEnabled(true)
	function search_base:Paint(w,h)
		draw.RoundedBox(8,0,0,w,h,clr.search.bg)
	end
	escore2.search_base = search_base
	escore2.search_text = ""

	function search_base:OnKeyCodePressed(key)
		if key == KEY_TAB or key == KEY_ENTER then
			escore2:ToggleSearch()
			return true
		end

		if key == KEY_ESCAPE then
			escore2:ToggleSearch()
			escore2:Close()
			return true
		end
	end

	local close_btn = search_base:Add("DButton")
	close_btn:Dock(LEFT)
	close_btn:SetWidth(search_base:GetTall())
	close_btn:SetText("")
	local search_btn = escore2:GetBottomButton("search")
	local mat = search_btn.icon
	function close_btn:Paint(w,h)
		local hovered = self:IsHovered()
		presentation.draw:MaterialCenteredShadowed(h*0.5,h*0.5, h*0.35,
			hovered and search_btn.hover_color or search_btn.color, mat)
	end
	function close_btn:DoClick()
		escore2:ToggleSearch()
	end

	local font = presentation:AdaptiveFont("escore2", 26, 500)
	local tentry = search_base:Add("DTextEntry")
	tentry:Dock(FILL)
	tentry:Hide()
	tentry:SetText("")
	tentry:SetFont(font)
	local text = escore2.addon:Translate("search_placeholder")
	function tentry:Paint(w,h)
		if tentry:GetText() == "" then
			draw.SimpleText(text,font,5,h*0.5-2,clr.search.text_gray,TEXT_ALIGN_LEFT,TEXT_ALIGN_CENTER)
			draw.SimpleText("Enter / Tab",font,w-20,h*0.5-1,clr.search.text,TEXT_ALIGN_RIGHT,TEXT_ALIGN_CENTER)
		end

		self:DrawTextEntryText( clr.search.text, clr.search.highlight, clr.search.text )
	end

	function tentry:OnChange()
		escore2.search_text = tentry:GetText()
		escore2:SortPanels()
	end

	hook.Remove("escore2.player_filter", "escore2.search_hook")
	hook.Add("escore2.player_filter", "escore2.search_hook", function(ply)
		if not IsValid(tentry) then
			hook.Remove("escore2.player_filter", "escore2.search_hook")
			return
		end

		local value = tentry:GetText():lower()
		if value == "" then return end
		local searchText = ""
		if escore2.GetPlayerCharacterSearchText then
			searchText = escore2.GetPlayerCharacterSearchText(ply) or ""
		else
			searchText = (ply:Nick() or ""):lower()
		end

		if not string.find(searchText, value, nil, true) then

			if string.StartsWith(ply:SteamID():lower(), value) then
				return false
			end

			if string.StartsWith(ply:SteamID64(), value) then
				return false
			end

			return true
		end
	end)

	function tentry:AllowInput( char )
		if char == "`" then return true end
		return false
	end

	function tentry:OnKeyCode(key)
		if not search_base.busy then
			search_base:OnKeyCodePressed(key)
		end
	end

	function escore2:ToggleSearch()
		if search_base.opened then
			search_base.busy = true
			bottom_panel:Show()
			search_base.opened = false

			tentry:Hide()
			tentry:SetText("")
			tentry:OnChange()
			bg:SetKeyboardInputEnabled(false)

			search_base:SetAlpha(255)
			search_base:AlphaTo(0,0.1, 0, function()
				search_base.busy = false
				search_base:Hide()
			end)

			close_btn:Dock(NODOCK)
			close_btn:SetX(0)
			close_btn:MoveTo(search_base:GetWide()*0.5 - close_btn:GetWide()*0.5, 0, 0.1, 0, -1, function()
				close_btn:Dock(LEFT)
			end)
		else
			search_base.busy = true
			bottom_panel:Hide()
			search_base.opened = true

			tentry:Show()
			tentry:RequestFocus()

			tentry:SetParent(search_base)
			tentry:SetPos(500,500)

			search_base:SetKeyboardInputEnabled(true)
			search_base:MakePopup()
			search_base:SetPopupStayAtBack( true )

			close_btn:Dock(NODOCK)
			close_btn:SetX(search_base:GetWide()*0.5 - close_btn:GetWide()*0.5)
			close_btn:MoveTo(0, 0, 0.1, 0, -1, function()
				close_btn:Dock(LEFT)
			end)

			search_base:Show()
			search_base:SetAlpha(0)
			search_base:AlphaTo(255,0.1, 0, function()
				search_base.busy = false
			end)
		end
	end

	self:InitPlayers()
	self:InitSorts()

	escore2.bg = bg
	escore2.is_opened = false
	return bg
end

function escore2:IsValid()
	return IsValid(escore2.bg)
end

function escore2:IsOpened()
	return escore2.is_opened
end

function escore2:Open()
	if self.addon:GetVar("toggle_mode") and self:IsOpened() then
		self:Close()
		return
	end

	self:EndAnim()

	if not self:IsValid() or self.rebuildOnOpen then
		self.rebuildOnOpen = nil
		escore2:Build()
	end
	escore2.bg:Show()
	escore2:SortPanels()
	gui.EnableScreenClicker( true )
	input.SetCursorPos( escore2.bg.MousePos["x"], escore2.bg.MousePos["y"] )

	escore2.EndAnim = presentation:NewAnimation(0.1, 0, 0.9, function()
		escore2.EndAnim = empty_fn
		if not IsValid(escore2.bg) then return end
		escore2.is_opened = true
		escore2.bg:SetAlpha(255)
	end, function(frac)
		if not IsValid(escore2.bg) then return 1 end

		escore2.bg:SetAlpha(clamp(255*frac, 0, 255))
	end)
end

function escore2:Close()
    if not IsValid(escore2.bg) then return end
	if IsValid(escore2.search_base) and escore2.search_base.opened then
		return
	end

	self:EndAnim()

	local mx, my = input.GetCursorPos()
	escore2.bg.MousePos["x"] = mx
	escore2.bg.MousePos["y"] = my
	gui.EnableScreenClicker( false )

	escore2.is_opened = false
	escore2.bg:Hide()
	escore2.bg:SetAlpha(0)
	escore2.EndAnim = empty_fn
end

concommand.Add("escore2_open", function()
	escore2:Open()
end)

concommand.Add("escore2_close", function()
	escore2:Close()
end)

concommand.Add("escore2_rebuild", function()
	escore2:Build()
end)

concommand.Add("escore2_clear_cache", function()
	escore2.addon:ClearDownloadCache()
	escore2:Build()
end)

hook.Add("InitPostEntity", "escore2.removehooks", function()

	local hadVisibleScoreboard = IsValid(escore2.bg) and escore2.bg:IsVisible()
	if isfunction(escore2.EndAnim) then pcall(escore2.EndAnim, escore2) end
	if IsValid(escore2.bg) then escore2.bg:Remove() end
	escore2.bg = nil
	escore2.is_opened = false
	escore2.EndAnim = empty_fn

	if hadVisibleScoreboard then gui.EnableScreenClicker(false) end

end)

hook.Add( "ScoreboardShow", "escore2.show", function()
    if not escore2:OwnsScoreboard() then return end

	escore2:Open()

    return false
end )

hook.Add( "ScoreboardHide", "escore2.hide", function()
    if not escore2:OwnsScoreboard() then return end
	if escore2.addon:GetVar("toggle_mode") then return false end
	escore2:Close()
    return false
end )

hook.Add("escore2_skin_changed","escore2.skin_changed_reload",function(skin_name)
	if escore2:IsValid() then
		escore2:Build()
	end
end)

hook.Add("escore2_settings_changed", "escore2.onsettings_change", function(_, changes)
	-- Les cellules lisent déjà la table actualisée. Conserver la liste et sa position.
	if istable(changes) and next(changes) == "rank_form" and not next(changes, "rank_form") then
		return
	end
	if escore2:IsValid() then escore2.rebuildOnOpen = true end
end)

hook.Remove("OnReloaded","escore2.on_gm_reload")

hook.Add( "OnScreenSizeChanged", "escore2.onscreenchange", function(oldw,oldh)

	if escore2:IsValid() then
		escore2.bg:Remove()
	end

end)

local ppCategoryRefreshPending = false
local function refreshCharacterCategories()
    -- L'ouverture trie toujours la liste avec le dernier état disponible.
    if ppCategoryRefreshPending or not IsValid(escore2.bg) or not escore2.bg:IsVisible() then return end
    ppCategoryRefreshPending = true
    timer.Simple(0, function()
        ppCategoryRefreshPending = false
        if escore2:IsValid() then escore2:SortPanels() end
    end)
end

hook.Add("PPChar_IdentityUpdated", "escore2.character_categories", function(_, _, changes)
    if not changes or changes.PPChar_NoActiveCharacter then
        refreshCharacterCategories()
    elseif changes.PP_StaffVanished then
        updateStaffVisibility()
    end
end)
local function refreshPresentation()
    escore2.PPIdentity.Revision = escore2.PPIdentity.Revision + 1
    refreshCharacterCategories()
end

hook.Add("PPChar_PresentationUpdated", "escore2.character_presentation", refreshPresentation)
hook.Add("SAM.ChangedPlayerRank", "escore2.vanish", updateStaffVisibility)
hook.Add("SAM.LoadedRanks", "escore2.vanish", updateStaffVisibility)
hook.Add("EntityNetworkedVarChanged", "escore2.character_categories", function(ent, key, old, new)
    if key ~= "PP_Core.RosterStaff" and key ~= "PPChar_IsStaff" then return end
    if ent ~= LocalPlayer() or old == new then return end
    if key == "PPChar_IsStaff" then refreshPresentation() end
    updateStaffVisibility()
end)

function escore2:GetCurrentPlayerList()
	local player_list = {}
	if not IsValid(escore2.player_base_panel) then return player_list end

	for _,pnl in ipairs(escore2.player_base_panel.ply_child or {}) do
		local ply = IsValid(pnl) and pnl:GetPlayer()
		if not IsValid(ply) then continue end
		player_list[ply:SteamID64()] = true
	end

	return player_list
end

-- Les entités d'une zone distante peuvent réapparaître sans nouvel
-- événement de connexion, par exemple après une mise à jour complète.
-- La liste du moteur change seulement aux arrivées et aux départs.
function escore2:UpdateLoop()
    if not IsValid(self.bg) or not self.bg:IsVisible() then return end
    if self:RefreshPlayers() then self:SortPanels() end
end

hook.Remove("player_connect_client", "escore2.on_player_connected")
timer.Remove("es2.update_loop")

if escore2:IsValid() then
	escore2:Build()
end

