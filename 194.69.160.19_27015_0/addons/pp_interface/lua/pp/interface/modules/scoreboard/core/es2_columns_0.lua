-- oink.industries
-- lua source: addons/pp_interface/lua/pp/interface/modules/scoreboard/core/es2_columns.lua
local presentation = PPGM.Library.Presentation
local floor, clamp, ceil, round, max = math.floor, math.Clamp, math.ceil, math.Round, math.max
local function GetLang()
    if LANG and isfunction(LANG.GetUnsafeLanguageTable) then
        return LANG.GetUnsafeLanguageTable() or {}
    end
    return {}
end

local function round_decimals(num, num_decimal_places)
    local mult = 10^(num_decimal_places or 0)
    return floor(num * mult + 0.5) / mult
end

local function lighter(clr, amount)
    amount = amount or 50
	return Color(
		clamp((tonumber(clr and clr.r) or 0) + amount, 0, 255),
		clamp((tonumber(clr and clr.g) or 0) + amount, 0, 255),
		clamp((tonumber(clr and clr.b) or 0) + amount, 0, 255),
		clamp(tonumber(clr and clr.a) or 255, 0, 255)
	)
end

local function default_sort(v1, v2, inverse)
    if inverse then
        return v1 > v2
    else
        return v1 < v2
    end
end

local function default_custom_check(self)
    return true
end

local function darkrp_custom_check(self)
    return DarkRP ~= nil
end

local function shared_topbar_func(self, pnl)
    local clr = escore2.addon:GetColors()
    local font = pnl:GetFont()
    local text = self.column_name and escore2.addon:Translate(self.column_name) or ""

    local function getArrow()
        if escore2.sort_column == self.name then
            if self.inversed_sort then
                return escore2.sort_order == "ascending" and " [↑]" or " [↓]"
            else
                return escore2.sort_order == "ascending" and " [↓]" or " [↑]"
            end
        end
        return ""
    end

    if text == "" then
		presentation:Hint(pnl, escore2.addon:Translate(pnl.name))
    end

    local shadow_clr = Color(0,0,0, 100)
    local icon = self.icon
    pnl.Paint = function(self,w,h)
        local hovered = self:IsHovered()
        local arrow = getArrow()
        local hw = w*0.5
        local hh = h*0.5

        local full_text = text .. arrow
        if text ~= "" then
			presentation.draw:ShadowText(full_text, font, hw, hh,
				hovered and clr.main.text_hover or clr.main.text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1)
        end

        if icon then
            local icon_size = h*0.25
            if text ~= "" then
				local tw, th = presentation.util:TextSize(full_text, font)
				presentation.draw:MaterialCenteredShadowed(hw - tw*0.5 - icon_size - 7, hh+1,
					icon_size, hovered and clr.main.text_hover or clr.main.icon, icon, 1, shadow_clr)
            else
				presentation.draw:MaterialCenteredShadowed(hw, hh+1, icon_size,
					hovered and clr.main.text_hover or clr.main.icon, icon, 1, shadow_clr)
				presentation.draw:ShadowText(arrow, font, hw + icon_size*2 + 5, hh,
					hovered and clr.main.text_hover or clr.main.text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1)
            end
        end
    end
end

local function UpdateIf(self, condition)
	-- Plusieurs cellules se mettent à jour ensemble. Trier une fois, juste avant le placement.
	if not condition or escore2.sort_column ~= self.name or escore2.pendingColumnSort then return end
	escore2.pendingColumnSort = self.name
	escore2:Update()
end

local function ppchar_trim(str)
    return string.Trim(tostring(str or ""))
end

local function ppchar_valid_text(str)
    str = ppchar_trim(str)
    if str == "" then return nil end
    return str
end

local function GetPPCharInfo(ply, known)
    if known ~= nil then return known or nil end
    local adapter=escore2.PPIdentity
    return adapter and adapter.Read(ply)
end

local function HasPPCharacterInfo(ply)
    return istable(GetPPCharInfo(ply))
end

local function GetPPCharRPName(ply, known)
    local info = GetPPCharInfo(ply, known)
    local name = info and ppchar_valid_text(info.display_name)
    if name then return name end

    if not (PPChar and PPChar.GetClientIdentity) and ply.getDarkRPVar then
        local rpname = ppchar_valid_text(ply:getDarkRPVar("rpname"))
        if rpname then return rpname end
    end

    return ppchar_trim(ply:Nick())
end

local function GetPPCharBranchName(ply, known)
    local info = GetPPCharInfo(ply, known)
    if not info then return "" end

    if tostring(info.char_type or "") == "temp" then
        return ppchar_valid_text(info.job_name) or ppchar_valid_text(info.temp_job_name) or "Affectation temporaire"
    end

    return ppchar_valid_text(info.branch_name) or ppchar_valid_text(info.job_name) or "Sans affectation"
end

local function GetPPCharGradeName(ply, known)
    local info = GetPPCharInfo(ply, known)
    if not info then return "" end
    return ppchar_valid_text(info.grade_name) or "Non renseigné"
end

local function GetPPCharJobName(ply, known)
    local info = GetPPCharInfo(ply, known)
    if not info then return "" end
    return ppchar_valid_text(info.job_name) or GetPPCharBranchName(ply, info)
end

local function GetPPCharSpecName(ply, known)
    local info = GetPPCharInfo(ply, known)
    if not info then return "" end
    return ppchar_valid_text(info.specialization_name) or "Non renseignée"
end

local function GetPPCharTypeName(ply, known)
    local info = GetPPCharInfo(ply, known)
    if not info then return "" end
    local charType = tostring(info.char_type or "")
    if charType == "main" then return "Principal" end
    if charType == "secondary" then return "Secondaire" end
    if charType == "temp" then return "Temporaire" end
    return charType ~= "" and charType or "Inconnu"
end

local function GetPPCharBranchColor(ply,fallback)
    return escore2.PPIdentity.Color(ply,fallback)
end

local function GetPPCharCategoryName(ply, known)
    local info = GetPPCharInfo(ply, known)
    if info then return GetPPCharBranchName(ply, info) end
    if PPChar then return "Sans personnage" end
    return ""
end

local ppchar_type_order = {
    main = 1,
    secondary = 2,
    temp = 3,
}

local function GetPPCharBranchSortKey(ply, known)
    local info = GetPPCharInfo(ply, known)
    if not info then return "zzzz|" .. string.lower(GetPPCharRPName(ply, false)) end

    local typeID = tostring(info.char_type or "")
    local typeOrder = ppchar_type_order[typeID] or 9
    local branch = string.lower(GetPPCharBranchName(ply, info) or "")
    local branchID = string.lower(tostring(info.branch_id or info.job_id or ""))
    return string.format("%02d|%s|%s", typeOrder, branch, branchID)
end

local function PPCharCategoryInit(self, panel)
    if not IsValid(panel:GetPlayer()) then return end
    local clr = GetPPCharBranchColor(panel:GetPlayer(), escore2.addon:GetColors().main.text)
    panel:SetColor(clr)
    panel:SetIconColor(clr)
    panel:SetIcon(self.icon or escore2:GetMaterial("list.png"))
end

local function ppchar_text_sort(ply1, ply2, inverse, getter)
    local category1 = GetPPCharBranchSortKey(ply1)
    local category2 = GetPPCharBranchSortKey(ply2)
    if category1 ~= category2 then
        return default_sort(category1, category2, not inverse)
    end

    local v1 = string.lower(tostring(getter(ply1) or ""))
    local v2 = string.lower(tostring(getter(ply2) or ""))
    if v1 ~= v2 then
        return default_sort(v1, v2, not inverse)
    end

    return default_sort(ply1:SteamID64(), ply2:SteamID64(), not inverse)
end

local function ppchar_draw_centered_column(self, pnl, main_pnl, getter, colorGetter)
    local ply = main_pnl:GetPlayer()
    local clr = main_pnl.clr.player.text
    local next_draw = 0
    local identityRevision
    local val = ""
    pnl.Paint = function(pnl, w,h)
        local revision = escore2.PPIdentity.Revision
        if next_draw < RealTime() or identityRevision ~= revision then
            local new_val = getter(ply) or ""
            UpdateIf(self, identityRevision == revision and val ~= new_val)
            val = new_val
            clr = colorGetter and colorGetter(ply, main_pnl) or main_pnl.clr.player.text
            identityRevision = revision
            next_draw = RealTime()+1
        end
        if val ~= "" then
			presentation.draw:ShadowText(val, main_pnl.font, w*0.5, h*0.5, clr, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
    end
end

escore2.GetPlayerDisplayName = function(ply) return GetPPCharRPName(ply) end
escore2.GetPlayerCharacterSearchText = function(ply)
    local info = GetPPCharInfo(ply) or false
    local parts = {
        GetPPCharRPName(ply, info),
        IsValid(ply) and ply:Nick() or "",
        GetPPCharBranchName(ply, info),
        GetPPCharJobName(ply, info),
        GetPPCharGradeName(ply, info),
        GetPPCharSpecName(ply, info),
        GetPPCharTypeName(ply, info),
        IsValid(ply) and ply:SteamID() or "",
        IsValid(ply) and ply:SteamID64() or ""
    }
    return string.lower(table.concat(parts, " "))
end

-- Les clés ne vivent que le temps de table.sort. Une nouvelle ouverture,
-- recherche ou présentation repart de l'identité autorisée pour ce visiteur.
-- Les colonnes d'extensions et les comparateurs remplacés gardent leur chemin.
local rosterKeys = {}
function escore2:IsCharacterCategory(column)
    return column and column:GetCategoryNameFunc() == GetPPCharCategoryName
        and column:GetInitCategoryFunc() == PPCharCategoryInit
end
function escore2:PrepareCharacterSort(inverse)
    local getter = rosterKeys[self.sort_fn]
    if not getter then return end
    local column = self:GetColumn(self.sort_column)
    if not column or column.sort_func ~= self.sort_fn or column:GetCategoryNameFunc() ~= GetPPCharCategoryName then return end

    local query = getter == GetPPCharRPName and self.search_text or ""
    local entries = {}
    local function entry(ply)
        local found = entries[ply]
        if found then return found end
        local info = GetPPCharInfo(ply) or false
        local label = getter(ply, info) or ""
        local row = {
            category = GetPPCharCategoryName(ply, info),
            branch = GetPPCharBranchSortKey(ply, info),
            text = string.lower(tostring(label))
        }
		if query ~= "" then row.distance = presentation.text.distance(query, label) end
        entries[ply] = row
        return row
    end

    return function(first, second)
        local left, right = entry(first), entry(second)
        if left.category ~= right.category then return default_sort(left.category, right.category, not inverse) end
        if left.distance ~= right.distance then return left.distance > right.distance end
        if left.branch ~= right.branch then return default_sort(left.branch, right.branch, not inverse) end
        if left.text ~= right.text then return default_sort(left.text, right.text, not inverse) end
        return default_sort(first:SteamID64(), second:SteamID64(), not inverse)
    end
end

local column = escore2:NewColumn("col_nickname")
column:SetFixedWide(0.28)
column:SetInitTopbarFunc(shared_topbar_func)
column:SetCustomCheckFunc(default_custom_check)
column:SetIcon(escore2:GetMaterial("user.png"))

column:SetInitPlayerbarFunc(function(self, pnl, main_pnl)
    local clr = escore2.addon:GetColors()
    local l_ply = LocalPlayer()
    local ply = main_pnl:GetPlayer()
    local dock_margin = floor(pnl:GetTall()*0.12)

    local is_me = l_ply == ply
    local is_friend = ply:GetFriendStatus() == "friend"

	local avatar = pnl:Add("PP.Presentation.circle_avatar")
    avatar:SetSize(main_pnl:GetTall()-dock_margin*2, main_pnl:GetTall()-dock_margin*2)
    avatar:SetPlayer(ply, 128)
    avatar:DockMargin(dock_margin,dock_margin,dock_margin,dock_margin)
    avatar:Dock(LEFT)

    local nickname_pnl = pnl:Add("DPanel")
    nickname_pnl:Dock(FILL)

    local next_draw = 0
    local identityRevision
    local val = ""
    local isAFK = false
    local you_format = escore2.addon:Translate("you_format") or "%s"
    local friend_format = escore2.addon:Translate("friend_format") or "%s"
    nickname_pnl.Paint = function(_, w,h)

        local revision = escore2.PPIdentity.Revision
        if next_draw < RealTime() or identityRevision ~= revision then
            local new_val = GetPPCharRPName(ply)
            UpdateIf(self, identityRevision == revision and val ~= new_val)
            val = new_val
            isAFK = ply:GetNW2Bool("PP_AFK", false)
            identityRevision = revision
            next_draw = RealTime()+1
        end

        local text_clr = clr.player.text
        local text = val
        if is_me then
            text_clr = clr.player.me
            text = string.format(you_format, text)
        elseif is_friend then
            text_clr = clr.player.friend
            text = string.format(friend_format, text)
        end
        if isAFK then text = "[AFK] " .. text end
        local x = 5
        if PPStaffSafety and PPStaffSafety.ShowVanishBadge(l_ply, ply) then
            local size = math.min(h - 2, draw.GetFontHeight(pnl:GetFont()))
            PP.UI.DrawIcon("camouflage", x, math.floor((h - size) / 2), size, PP.UI.Color("secondary"))
            x = x + size + 4
        end
        draw.SimpleText(text, pnl:GetFont(), x, h*0.5-1, text_clr, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end
end)

column:SetInversedSort(true)
column:SetSortFunc(function(ply1, ply2, inverse)
    if escore2.search_text ~= "" then

		local d1 = presentation.text.distance(escore2.search_text, GetPPCharRPName(ply1))
		local d2 = presentation.text.distance(escore2.search_text, GetPPCharRPName(ply2))

        if d1 ~= d2 then
            return d1 > d2
        end
    end

    return ppchar_text_sort(ply1, ply2, inverse, GetPPCharRPName)
end)

column:SetCategoryNameFunc(GetPPCharCategoryName)
rosterKeys[column.sort_func] = GetPPCharRPName
column:SetInitCategoryFunc(PPCharCategoryInit)

local column = escore2:NewColumn("col_job")
if CLIENT and presentation:IsTTT() then column:SetName("col_role") end
column:SetInitTopbarFunc(shared_topbar_func)
column:SetCustomCheckFunc(default_custom_check)
column:SetIcon(escore2:GetMaterial("job.png"))

local function ttt_isbody_found(ply)
    return ply:GetNWBool("body_found", false)
end

local function is_founded_dead_or_spec(ply)
    return (ply:IsDeadTerror() and ttt_isbody_found(ply)) or (not ply:IsDeadTerror() and ply:IsSpec())
end

local function GetJobValue(ply)
	if presentation:IsTTT() then
        local L = GetLang()

        if (ply:IsDeadTerror() and ttt_isbody_found(ply)) then
            local role = ply:GetRoleStringRaw()
            return role and L[role]
        elseif (not ply:IsDeadTerror() and ply:IsSpec()) then
            return L["spectators"] or "n/a"
        else
            local role = ply:GetRoleStringRaw()
            return role and L[role]
        end
    elseif DarkRP ~= nil then
        return isfunction(ply.getDarkRPVar) and ply:getDarkRPVar("job") or "?"
    elseif HasPPCharacterInfo(ply) then
        return GetPPCharJobName(ply)
    else
        return "?"
    end
end

local role_colors = {
    traitor = Color(255, 45, 45, 255),
    innocent = Color(45, 255, 45, 255),
    detective = Color(93, 93, 255),
    dead = Color(100,100,100)
};

column:SetInitPlayerbarFunc(function(self, pnl, main_pnl)
    local ply = main_pnl:GetPlayer()

    local next_draw = 0
    local identityRevision
    local job = GetJobValue(ply)
    local jobcolor = team.GetColor(ply:Team()) or main_pnl.clr.player.text
    pnl.Paint = function(pnl, w,h)

        local revision = escore2.PPIdentity.Revision
        if next_draw < RealTime() or identityRevision ~= revision then
            local newjob = GetJobValue(ply)
            UpdateIf(self, identityRevision == revision and job ~= newjob)
            job = newjob

			if presentation:IsTTT() then
                jobcolor = role_colors.innocent

                if (is_founded_dead_or_spec(ply)) then
                    jobcolor = role_colors.dead
                elseif ply:GetTraitor() then
                    jobcolor = role_colors.traitor
                elseif ply:GetDetective() then
                    jobcolor = role_colors.detective
                end
            elseif HasPPCharacterInfo(ply) then
                jobcolor = GetPPCharBranchColor(ply, main_pnl.clr.player.text)
            else
                jobcolor = team.GetColor(ply:Team()) or main_pnl.clr.player.text
				jobcolor = lighter(jobcolor)
            end

            identityRevision = revision
            next_draw = RealTime()+1
        end

        if job then
			presentation.draw:ShadowText(job, main_pnl.font, w*0.5,
				h*0.5, jobcolor, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
    end
end)

column:SetInversedSort(true)
column:SetSortFunc(function(ply1,ply2, inverse)
    if escore2.search_text ~= "" then

		local d1 = presentation.text.distance(escore2.search_text, ply1:Nick())
		local d2 = presentation.text.distance(escore2.search_text, ply2:Nick())

        if d1 ~= d2 then
            return default_sort(d1, d2, true)
        end
    end

	if presentation:IsTTT() then
        local category1 = GetJobValue(ply1) or ""
        local category2 = GetJobValue(ply2) or ""
        if category1 ~= category2 then
            return default_sort(category1, category2, not inverse)
        end

        local category1 = is_founded_dead_or_spec(ply1) and 1 or 2
        local category2 = is_founded_dead_or_spec(ply2) and 1 or 2

        if category1 ~= category2 then
            return default_sort(category1, category2, not inverse)
        end
    elseif DarkRP then
        local category1 = "1"
        local category2 = "2"
        if DarkRP ~= nil then
            local jobTable1 = isfunction(ply1.getJobTable) and ply1:getJobTable() or {}
            local jobTable2 = isfunction(ply2.getJobTable) and ply2:getJobTable() or {}
            category1 = istable(jobTable1) and tostring(jobTable1.category or "") or ""
            category2 = istable(jobTable2) and tostring(jobTable2.category or "") or ""
        end

        if category1 ~= category2 then
            return default_sort(category1, category2, not inverse)
        end

        local job1 = GetJobValue(ply1) or "1"
        local job2 = GetJobValue(ply2) or "2"

        if job1 ~= job2 then
            return default_sort(job1, job2, not inverse)
        end
    elseif HasPPCharacterInfo(ply1) or HasPPCharacterInfo(ply2) then
        return ppchar_text_sort(ply1, ply2, inverse, GetPPCharJobName)
    end

    local nick1 = GetPPCharRPName(ply1) or "1"
    local nick2 = GetPPCharRPName(ply2) or "2"

    if nick1 ~= nick2 then
        return default_sort(nick1, nick2, not inverse)
    end

    return default_sort(ply1:SteamID64(), ply2:SteamID64(), not inverse)
end)

column:SetCategoryNameFunc(function(ply)
    if not IsValid(ply) then return end

	if presentation:IsTTT() then
        return GetJobValue(ply) or "n/a"
    elseif DarkRP ~= nil then
        if escore2.addon:GetVar("merge_jobs") then
            local job_table = (ply.getJobTable and ply:getJobTable()) or {}
            return job_table["category"] or ""
        else
            return GetJobValue(ply) or ""
        end
    elseif HasPPCharacterInfo(ply) then
        return GetPPCharCategoryName(ply)
    end
end)

local category_colors = {}
if DarkRP and isfunction(DarkRP.getCategories) then
    local categories = DarkRP.getCategories()
    for _, v in ipairs(istable(categories) and istable(categories.jobs) and categories.jobs or {}) do
        local clr = v["color"]
        if clr then
            clr = table.Copy(clr)
			clr = lighter(clr, 120)
            category_colors[v["name"]] = clr
        end
    end
end

column:SetInitCategoryFunc(function(self, panel)
    local ply = panel:GetPlayer()
    local skin_clr = escore2.addon:GetColors()
    if escore2.addon:GetVar("merge_jobs") then
        local clr = category_colors[panel:GetText()]

		if presentation:IsTTT() then
            clr = role_colors.innocent
            if is_founded_dead_or_spec(ply) then
                clr = role_colors.dead
            elseif ply:GetTraitor() then
                clr = role_colors.traitor
            elseif ply:GetDetective() then
                clr = role_colors.detective
            end
        elseif HasPPCharacterInfo(ply) then
            clr = GetPPCharBranchColor(ply, skin_clr.player.text)
        end

        if clr then
            panel:SetColor(clr)
            panel:SetIconColor(clr)
        end
    else
        if not IsValid(ply) then return end

        local clr = skin_clr.player.text
		if presentation:IsTTT() then
            clr = role_colors.innocent
            if is_founded_dead_or_spec(ply) then
                clr = role_colors.dead
            elseif ply:GetTraitor() then
                clr = role_colors.traitor
            elseif ply:GetDetective() then
                clr = role_colors.detective
            end
        elseif HasPPCharacterInfo(ply) then
            clr = GetPPCharBranchColor(ply, skin_clr.player.text)
        else
            clr = team.GetColor(ply:Team()) or skin_clr.player.text
			clr = lighter(clr, 120)
        end

        panel:SetColor(clr)
        panel:SetIconColor(clr)
    end
    panel:SetIcon(self.icon)
end)

local column = escore2:NewColumn("col_pp_branch")
column:SetInitTopbarFunc(shared_topbar_func)
column:SetCustomCheckFunc(default_custom_check)
column:SetIcon(escore2:GetMaterial("job.png"))

column:SetInitPlayerbarFunc(function(self, pnl, main_pnl)
    ppchar_draw_centered_column(self, pnl, main_pnl, GetPPCharBranchName, function(ply, main_pnl)
        return GetPPCharBranchColor(ply, main_pnl.clr.player.text)
    end)
end)
column:SetInversedSort(true)
column:SetSortFunc(function(ply1, ply2, inverse)
    return ppchar_text_sort(ply1, ply2, inverse, GetPPCharBranchName)
end)
column:SetCategoryNameFunc(GetPPCharCategoryName)
rosterKeys[column.sort_func] = GetPPCharBranchName
column:SetInitCategoryFunc(PPCharCategoryInit)

local column = escore2:NewColumn("col_pp_grade")
column:SetInitTopbarFunc(shared_topbar_func)
column:SetCustomCheckFunc(default_custom_check)
column:SetIcon(escore2:GetMaterial("star.png"))

column:SetInitPlayerbarFunc(function(self, pnl, main_pnl)
    ppchar_draw_centered_column(self, pnl, main_pnl, GetPPCharGradeName)
end)
column:SetInversedSort(true)
column:SetSortFunc(function(ply1, ply2, inverse)
    return ppchar_text_sort(ply1, ply2, inverse, GetPPCharGradeName)
end)
column:SetCategoryNameFunc(GetPPCharCategoryName)
rosterKeys[column.sort_func] = GetPPCharGradeName
column:SetInitCategoryFunc(PPCharCategoryInit)

local column = escore2:NewColumn("col_pp_specialization")
column:SetInitTopbarFunc(shared_topbar_func)
column:SetCustomCheckFunc(default_custom_check)
column:SetIcon(escore2:GetMaterial("copy.png"))

column:SetInitPlayerbarFunc(function(self, pnl, main_pnl)
    ppchar_draw_centered_column(self, pnl, main_pnl, GetPPCharSpecName)
end)
column:SetInversedSort(true)
column:SetSortFunc(function(ply1, ply2, inverse)
    return ppchar_text_sort(ply1, ply2, inverse, GetPPCharSpecName)
end)
column:SetCategoryNameFunc(GetPPCharCategoryName)
rosterKeys[column.sort_func] = GetPPCharSpecName
column:SetInitCategoryFunc(PPCharCategoryInit)

local column = escore2:NewColumn("col_pp_type")
column:SetInitTopbarFunc(shared_topbar_func)
column:SetCustomCheckFunc(default_custom_check)
column:SetIcon(escore2:GetMaterial("list.png"))

column:SetInitPlayerbarFunc(function(self, pnl, main_pnl)
    ppchar_draw_centered_column(self, pnl, main_pnl, GetPPCharTypeName)
end)
column:SetInversedSort(true)
column:SetSortFunc(function(ply1, ply2, inverse)
    return ppchar_text_sort(ply1, ply2, inverse, GetPPCharTypeName)
end)
column:SetCategoryNameFunc(GetPPCharCategoryName)
rosterKeys[column.sort_func] = GetPPCharTypeName
column:SetInitCategoryFunc(PPCharCategoryInit)

local column = escore2:NewColumn("col_rank")
column:SetInitTopbarFunc(shared_topbar_func)
column:SetCustomCheckFunc(default_custom_check)
column:SetIcon(escore2:GetMaterial("star.png"))

-- Une même mise en forme est partagée par toutes les lignes du même rang et de la même police.
local rankStyles, rankSource = {}, nil
local function rankStyle(ranks, group, id, id64, font)
	if rankSource ~= ranks then
		rankStyles, rankSource = {}, ranks
	end
	local row = istable(ranks) and (ranks[id] or ranks[id64] or ranks[group])
	if row and row.rank_draw == false then return end
	local styles = rankStyles[font]
	if not styles then
		styles = {}
		rankStyles[font] = styles
	end
	local key = row or group
	if styles[key] then return styles[key] end
	local first = row and row.rank_color1 or color_white
	local last = row and row.rank_color2 or color_white
	local text = row and row.rank_name or group
	local style = {gradient = presentation.draw:GradientText(text, font, first, last)}
	if row and row.rank_glow then
		style.halo = presentation.util:ColorMean(first, last)
		style.halo.a = 20
	end
	styles[key] = style

	return style
end

column:SetInitPlayerbarFunc(function(self, pnl, main)
	local ply, font = main:GetPlayer(), main.font
	local material = presentation:GetMaterial("radial_gradient.png")
	local settings = escore2.addon.values
	local source, group, style
	local deadline = 0
	pnl.Paint = function(_, w, h)
		local now = RealTime()
		if now >= deadline or source ~= settings.rank_form then
			if not IsValid(ply) then return end
			local current = ply:GetUserGroup() or "?"
			UpdateIf(self, current ~= group)
			source, group, deadline = settings.rank_form, current, now + 3
			style = rankStyle(source, group, ply:SteamID(), ply:SteamID64(), font)
		end
		if not style then return end
		style.gradient:Draw(w / 2, h / 2, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		if style.halo then
			local width = style.gradient.info.text_w
			presentation.draw:Material(w / 2 - width, -4, width * 2, h + 10, style.halo, material)
		end
	end
end)

column:SetSortFunc(function(ply1,ply2, inverse)
    local v1 = ply1:GetUserGroup() or ""
    local v2 = ply2:GetUserGroup() or ""

    if v1 == v2 then
        return default_sort(ply1:SteamID64(), ply2:SteamID64(), inverse)
    else
        return default_sort(v1, v2, inverse)
    end
end)

column:SetCategoryNameFunc(function(ply)
    return ply:GetUserGroup() or "user"
end)

column:SetInitCategoryFunc(function(self, panel)
    panel:SetIcon(self.icon)
end)

local column = escore2:NewColumn("col_darkrpmoney")
column:SetInitTopbarFunc(shared_topbar_func)
column:SetCustomCheckFunc(darkrp_custom_check)
column:SetIcon(escore2:GetMaterial("wallet.png"))

column:SetInitPlayerbarFunc(function(self, pnl, main_pnl)
    local ply = main_pnl:GetPlayer()
    local clr = main_pnl.clr.player.money
    local fmt_k = escore2.addon:Translate("money_format_k") or "%s"
    local fmt_m = escore2.addon:Translate("money_format_m") or "%s"
    local fmt_b = escore2.addon:Translate("money_format_b") or "%s"

    local next_draw = 0
    local val = 0
    local text = ""

    pnl.Paint = function(pnl, w,h)
        if next_draw < RealTime() then
            local new_val = isfunction(ply.getDarkRPVar) and tonumber(ply:getDarkRPVar("money")) or 0
            UpdateIf(self, val ~= new_val)
            val = new_val

            local fmt = "%s"

            if val >= 1000000000 then
                new_val = new_val / 1000000000
                fmt = fmt_b
            elseif val >= 1000000 then
                new_val = new_val / 1000000
                fmt = fmt_m
            elseif val >= 10000 then
                new_val = new_val / 1000
                fmt = fmt_k
            end

            text = DarkRP.formatMoney( round_decimals(new_val, 2) )
            text = string.format(fmt, text)

            next_draw = RealTime()+1
        end
        draw.SimpleText(text, main_pnl.font, w*0.5, h*0.5, clr, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
end)

column:SetSortFunc(function(ply1,ply2, inverse)
    local value1 = isfunction(ply1.getDarkRPVar) and tonumber(ply1:getDarkRPVar("money")) or 0
    local value2 = isfunction(ply2.getDarkRPVar) and tonumber(ply2:getDarkRPVar("money")) or 0
    return default_sort(value1, value2, inverse)
end)

local column = escore2:NewColumn("col_frags")
column:SetFixedWide(0.05)
column:SetInitTopbarFunc(shared_topbar_func)
column:SetCustomCheckFunc(default_custom_check)
column:SetName("")
column:SetIcon(escore2:GetMaterial("kill.png"))

column:SetInitPlayerbarFunc(function(self, pnl, main_pnl)
    local ply = main_pnl:GetPlayer()
    local clr = main_pnl.clr.player.text
    local next_draw = 0
    local val = ""
    pnl.Paint = function(pnl, w,h)
        if next_draw < RealTime() then
            local new_val = ply:Frags() or ""
            UpdateIf(self, val ~= new_val)
            val = new_val
            next_draw = RealTime()+1
        end
        draw.SimpleText(val, main_pnl.font, w*0.5, h*0.5, clr, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
end)
column:SetSortFunc(function(ply1,ply2, inverse)
    local v1 = ply1:Frags() or 0
    local v2 = ply2:Frags() or 0
    return default_sort(v1, v2, inverse)
end)

local column = escore2:NewColumn("col_deaths", "col_frags")
column:SetIcon(escore2:GetMaterial("skull.png"))
column:SetInitPlayerbarFunc(function(self, pnl, main_pnl)
    local ply = main_pnl:GetPlayer()
    local clr = main_pnl.clr.player.text
    local next_draw = 0
    local val = ""
    pnl.Paint = function(pnl, w,h)
        if next_draw < RealTime() then
            local new_val = ply:Deaths() or ""
            UpdateIf(self, val ~= new_val)
            val = new_val
            next_draw = RealTime()+1
        end
        draw.SimpleText(val, main_pnl.font, w*0.5, h*0.5, clr, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
end)
column:SetSortFunc(function(ply1,ply2, inverse)
    local v1 = ply1:Deaths() or 0
    local v2 = ply2:Deaths() or 0
    return default_sort(v1, v2, inverse)
end)

local column = escore2:NewColumn("col_time")
column:SetIcon(escore2:GetMaterial("time.png"))
column:SetCustomCheckFunc(default_custom_check)
column:SetInitTopbarFunc(shared_topbar_func)
column:SetInitPlayerbarFunc(function(self, pnl, main_pnl)
    local ply = main_pnl:GetPlayer()
	local clr = main_pnl.clr.player.time
    if not ply.GetUTimeTotalTime then
        pnl.Paint = function(pnl, w,h)
            draw.SimpleText("-", main_pnl.font, w*0.5, h*0.5, clr, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
        return
    end

    local next_draw = 0
    local val = ""
	local duration = ""
    pnl.Paint = function(pnl, w,h)
        if next_draw < RealTime() then
            local new_val = ply:GetUTimeTotalTime() or ""
            UpdateIf(self, val ~= new_val)
            val = new_val
			duration = presentation.util:NiceTime(val)
            next_draw = RealTime()+1
        end
		draw.SimpleText(duration,
            main_pnl.font,
            w*0.5, h*0.5,
            clr,
            TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER
        )
    end
end)
column:SetSortFunc(function(ply1,ply2, inverse)
    if not ply1.GetUTimeTotalTime or not ply2.GetUTimeTotalTime then return false end
    local v1 = ply1:GetUTimeTotalTime() or 0
    local v2 = ply2:GetUTimeTotalTime() or 0
    return default_sort(v1, v2, inverse)
end)

local column = escore2:NewColumn("col_level")
column:SetIcon(escore2:GetMaterial("level.png"))
column:SetCustomCheckFunc(function()
    if not GlorifiedLeveling and not LevelSystemConfiguration then
        return false
    end
    return true
end)
column:SetFixedWide(0.05)
column:SetInitTopbarFunc(shared_topbar_func)
column:SetName("")

local function get_level_value(ply)
	if not IsValid(ply) then return 0 end
	if GlorifiedLeveling and isfunction(GlorifiedLeveling.GetPlayerLevel) then
		return tonumber(GlorifiedLeveling.GetPlayerLevel(ply)) or 1
	end
	if LevelSystemConfiguration and isfunction(ply.getDarkRPVar) then
		return tonumber(ply:getDarkRPVar("level")) or 0
	end
	return 0
end

column:SetInitPlayerbarFunc(function(self, pnl, main_pnl)
    local ply = main_pnl:GetPlayer()
	local clr = main_pnl.clr.player.time
    if not GlorifiedLeveling and not LevelSystemConfiguration then
        pnl.Paint = function(pnl, w,h)
            draw.SimpleText("-", main_pnl.font, w*0.5, h*0.5, clr, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
        return
    end

    local next_draw = 0
    local val = ""
    pnl.Paint = function(pnl, w,h)
        if next_draw < RealTime() then
			local new_val = get_level_value(ply)
            UpdateIf(self, val ~= new_val)
            val = new_val
            next_draw = RealTime()+1
        end

        draw.SimpleText(val,
            main_pnl.font,
            w*0.5, h*0.5,
            clr,
            TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER
        )
    end
end)
column:SetSortFunc(function(ply1,ply2, inverse)
	if not GlorifiedLeveling and not LevelSystemConfiguration then return false end

	local v1 = get_level_value(ply1)
	local v2 = get_level_value(ply2)
    return default_sort(v1, v2, inverse)
end)

local column = escore2:NewColumn("col_ttt_karma")
column:SetInitTopbarFunc(shared_topbar_func)
column:SetCustomCheckFunc(function()
	if not presentation:IsTTT() then return false end
    return true
end)
column:SetIcon(escore2:GetMaterial("copy.png"))

column:SetInitPlayerbarFunc(function(self, pnl, main_pnl)
    local ply = main_pnl:GetPlayer()
    local clr = main_pnl.clr.player.text
    local next_draw = 0
    local val = 0
    pnl.Paint = function(pnl, w,h)
        if next_draw < RealTime() then
            local new_val = ply:GetBaseKarma() or 0
            UpdateIf(self, val ~= new_val)
            val = new_val
            next_draw = RealTime()+1
        end
        draw.SimpleText(floor(val), main_pnl.font, w*0.5, h*0.5, clr, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
end)
column:SetSortFunc(function(ply1,ply2, inverse)
    local v1 = ply1:GetBaseKarma() or 0
    local v2 = ply2:GetBaseKarma() or 0
    return default_sort(v1, v2, inverse)
end)

local column = escore2:NewColumn("col_buttons")
column:SetFixedWide(0.08)
column:SetCustomCheckFunc(default_custom_check)

column:SetInitTopbarFunc(function(self, pnl)
    local clr = escore2.addon:GetColors()
    pnl:SetMouseInputEnabled(false)
    pnl.Paint = nil
end)

column:SetInitPlayerbarFunc(function(self, pnl, main_pnl)
    local ply = main_pnl:GetPlayer()
    local clr = escore2.addon:GetColors()
	local font = presentation:AdaptiveFont("escore2", 20, 500)

    local next_draw = 0
    local ping = 0
    local postfix = escore2.addon:Translate("ping_postfix")
    local label = ping .. postfix
    local tw, th = 0, 0

    local bar_w = pnl:GetTall()*0.1
    local bar_h = ceil(pnl:GetTall()*0.3)
    local bar_gap = ceil(pnl:GetTall()*0.03)

    local bar_bg = clr.ping.bg
    local ping_ok = clr.ping.good
    local ping_medium = clr.ping.medium
    local ping_bad = clr.ping.bad
    local text_col = clr.ping.text

    local get_ping_col = function()
        local clr = ping_ok
        if ping <= 50 then
            clr = ping_ok
        elseif ping <= 100 then
            clr = ping_medium
        else
            clr = ping_bad
        end
        return clr
    end

    pnl.Paint = function(s, w,h)
        if next_draw < RealTime() then
            local new_ping = ply:Ping()
            UpdateIf(self, ping ~= new_ping)
            ping = new_ping

			label = ping .. postfix
			tw, th = presentation.util:TextSize(label, font)
            next_draw = RealTime()+1
        end

        draw.SimpleText(label, font, w-5, h*0.5, text_col, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)

        local x = w - tw - 10 - bar_w-bar_gap
        local y = h-(h-bar_h)*0.5+2

        local clr = get_ping_col()

        draw.RoundedBox(0,x,y-bar_h, bar_w, bar_h, ping <= 50 and clr or bar_bg)
        x = ceil(x-bar_w-bar_gap)

        draw.RoundedBox(0,x,y-ceil(bar_h*0.6), bar_w, ceil(bar_h*0.6), ping <= 100 and clr or bar_bg)
        x = ceil(x-bar_w-bar_gap)

        draw.RoundedBox(0,x,y-ceil(bar_h*0.3), bar_w, ceil(bar_h*0.3), ping <= 1000 and clr or bar_bg)
        x = ceil(x-bar_w-bar_gap)
    end
end)

if IsValid(escore2.bg) then
    escore2:Build()
end

