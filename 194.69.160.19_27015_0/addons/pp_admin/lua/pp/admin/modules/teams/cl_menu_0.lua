-- oink.industries
-- lua source: addons/pp_admin/lua/pp/admin/modules/teams/cl_menu.lua
PPStaffTeams=PPStaffTeams or {}
PPStaffTeams.UI=PPStaffTeams.UI or {}
if not PP.UI or not PP.UI.Loaded then include("darkrp/gamemode/core/bootstrap.lua").RequirePhase("ui") end
local U=PP.UI
local state=PPStaffTeams.UI
local function sendRequest(action,teamID,steamid64,search,cursor)
    net.Start("PPStaffTeams.Request")
    net.WriteString(tostring(action or "open")) net.WriteString(tostring(teamID or ""))
    if action=="page" then
        net.WriteString(string.sub(tostring(search or ""),1,64))
        net.WriteString(string.sub(tostring(cursor or ""),1,32))
    elseif steamid64~=nil then net.WriteString(tostring(steamid64)) end
    net.SendToServer()
end
function PPStaffTeams.OpenMenu(teamID) sendRequest("open",teamID or "") end
local function createMenu()
    local frame = U.Graphite.Frame("Équipes staff", 1120, 800)
    state.Frame = frame
    local tabs = U.Sidebar(frame, "Organisation", "Équipes et hiérarchie SAM")
    local content = U.Scroll(frame)
    content:Dock(FILL)
    local teamID, selectedID, catalogue, online
    local buttons, members = {}, {}
    local title = U.Label(content, "", "title", "text")
    U.Label(content, "Les membres, rangs et immunités proviennent de SAM.", "caption", "muted")
    local form = U.FormSection(content, "Ajouter un membre")
    local placeholder = "Choisir un joueur connecté"
    local combo = U.Choice(form, placeholder)
    combo:Dock(TOP)
    combo.OnSelect = function(_, _, _, steamid64) selectedID = steamid64 end
    U.ActionStrip(form, {
        {label = "Ajouter", icon = "plus", run = function()
            if not selectedID then notification.AddLegacy("Sélectionnez un joueur connecté.", NOTIFY_ERROR, 3) return end
            sendRequest("add", teamID, selectedID)
        end},
        {label = "Actualiser", icon = "refresh", run = function()
            sendRequest("page", teamID, nil, catalogue.search, catalogue.cursor)
        end}
    })
    local steam = U.Entry(form, "SteamID / SteamID64 hors ligne")
    steam:Dock(TOP)
    U.NavButton(form, "Ajouter par SteamID", "plus", function()
        local value = string.Trim(steam:GetValue() or "")
        if value == "" then notification.AddLegacy("Saisissez un SteamID ou SteamID64.", NOTIFY_ERROR, 3) return end
        sendRequest("add", teamID, value)
    end)
    local filter = U.FormSection(content, "Rechercher un membre")
    local search = U.Entry(filter, "Nom SAM ou SteamID / SteamID64")
    search:Dock(TOP)
    local function submitSearch()
        sendRequest("page", teamID, nil, string.Trim(search:GetValue() or ""), "")
    end
    search.OnEnter = submitSearch
    local navigation = U.ActionStrip(filter, {
        {label = "Rechercher", icon = "search", run = submitSearch},
        {label = "Effacer", icon = "refresh", run = function()
            search:SetValue("")
            sendRequest("page", teamID, nil, "", "")
        end},
        {label = "Précédent", icon = "back", run = function()
            local nav = state.Nav
            sendRequest("page", teamID, nil, catalogue.search, nav.history[nav.index - 1] or "")
        end},
        {label = "Suivant", icon = "next", run = function()
            sendRequest("page", teamID, nil, catalogue.search, catalogue.next)
        end}
    })
    local heading = U.Section(content, "")
    local empty = U.Empty(content, "Aucun membre dans cette équipe.")
    local function updateChoices(list)
        local changed = not online or #online ~= #list
        if not changed then
            for i, entry in ipairs(list) do
                if entry.steamid64 ~= online[i].steamid64 or entry.name ~= online[i].name then changed = true break end
            end
        end
        if not changed then return end
        online = list
        local chosen = selectedID
        selectedID = nil
        combo:Clear()
        combo:SetValue(placeholder)
        for _, entry in ipairs(list) do
            local label = entry.name .. " · " .. entry.steamid64
            combo:AddChoice(label, entry.steamid64, entry.steamid64 == chosen)
            if entry.steamid64 == chosen then selectedID = chosen end
        end
    end

    local function addMember(id)
        local item = U.FormSection(content)
        local card = U.DetailCard(item, function()
            local data = item.member
            if not data then return "", "" end
            return data.name, item.details, data.online and "En ligne" or "Hors ligne", data.online and "success" or "muted"
        end)
        local function action(kind)
            return function()
                if IsValid(item) and members[id] == item then sendRequest(kind, teamID, id) end
            end
        end
        local strip = U.ActionStrip(item, {
            {label = "Rétrograder", icon = "demote", run = action("demote")},
            {label = "Promouvoir", icon = "promote", run = action("promote")},
            {label = "Retirer", icon = "minus", kind = "danger", run = action("remove")}
        })
        item.card, item.actions = card, strip.PPButtons
        members[id] = item
        return item
    end

    for _, entry in ipairs(PPStaffTeams.GetOrderedTeams()) do
        local id = entry.id
        buttons[id] = U.NavButton(tabs, entry.definition.name, "squad", function()
            if buttons[id]:IsEnabled() then sendRequest("page", id, nil, "", "") end
        end)
    end

    function frame:ApplyTeams(payload)
        local nextPage = payload.catalogue
        local selected = payload.preferred
        local team = payload.teams[selected]
        local sameTeam = teamID == selected
        local samePage = sameTeam and catalogue.search == nextPage.search and catalogue.cursor == nextPage.cursor
        if not sameTeam then
            title:SetText(PPStaffTeams.Config.Teams[selected].name)
            steam:SetValue("")
            selectedID, online = nil, nil
        end
        -- La réponse peut précéder une nouvelle saisie dans le même champ.
        if not sameTeam or (catalogue.search ~= nextPage.search and search:GetValue() == catalogue.search) then
            search:SetValue(nextPage.search)
        end
        teamID, catalogue = selected, nextPage
        for id, button in pairs(buttons) do
            button.Active = id == teamID
            button:SetEnabled(payload.teams[id] and payload.teams[id].access == true or false)
        end
        updateChoices(payload.online or {})
        navigation.PPButtons[3]:SetEnabled(state.Nav.index > 1)
        navigation.PPButtons[4]:SetEnabled((catalogue.next or "") ~= "")
        local list = team.members or {}
        heading:SetText("Membres · Page " .. state.Nav.index .. " · " .. #list)
        empty:SetVisible(#list == 0)
        local active = {}
        for index, data in ipairs(list) do
            local id = data.steamid64
            local item = members[id] or addMember(id)
            active[id] = true
            local old = item.member
            item.member = data
            if not old or old.rank_name ~= data.rank_name or old.immunity ~= data.immunity
                or old.role ~= data.role or old.name ~= data.name or old.online ~= data.online then
                item.details = tostring(data.role or "Membre") .. " · " .. tostring(data.rank_name or "")
                    .. " · Immunité " .. tostring(data.immunity or 0) .. "\n" .. id
                item.card:InvalidateLayout()
            end
            item:SetZPos(100 + index)
            item.actions[1]:SetEnabled(data.can_demote == true)
            item.actions[2]:SetEnabled(data.can_promote == true)
            item.actions[3]:SetEnabled(data.can_remove == true)
        end
        for id, item in pairs(members) do
            if not active[id] then item:Remove() members[id] = nil end
        end
        if not samePage then content:GetVBar():SetScroll(0) end
        content:InvalidateLayout()
    end
    frame.OnRemove = function()
        if state.Frame == frame then state.Frame, state.Nav = nil, nil end
    end
    return frame
end

local function applyPage(payload)
    if payload.refresh_only and not IsValid(state.Frame) then return end
    if not PPStaffTeams.Config.Teams[payload.preferred] or not istable(payload.teams)
        or not payload.teams[payload.preferred] or not payload.teams[payload.preferred].access then return end

    local catalogue=payload.catalogue or {search="",cursor=""}
    local nav=state.Nav
    if not nav or nav.team~=payload.preferred or nav.search~=catalogue.search or catalogue.cursor=="" then
        nav={team=payload.preferred,search=catalogue.search,history={""},index=1}
    else
        local found
        for index,cursor in ipairs(nav.history) do
            if cursor==catalogue.cursor then found=index break end
        end
        if found then nav.index=found else
            for index=#nav.history,nav.index+1,-1 do nav.history[index]=nil end
            nav.history[#nav.history+1]=catalogue.cursor
            nav.index=#nav.history
        end
    end
    state.Nav = nav
    local frame = IsValid(state.Frame) and state.Frame or createMenu()
    frame:ApplyTeams(payload)
end

if not PP_Core or not PP_Core.Demand then include("darkrp/gamemode/core/bootstrap.lua").RequirePhase("demand") end
local discard = PP_Core.Demand.ReceivePrivate("PPStaffTeams.Open", applyPage)
local function closeView()
    discard()
    if IsValid(state.Frame) then state.Frame:Remove() end
end
hook.Add("PP_Critical_ActorChanged", "PPStaffTeams.CloseView", closeView)
net.Receive("PPStaffTeams.Notify",function()
    local message,success=net.ReadString(),net.ReadBool()
    if net.ReadBool() then closeView() return end
    notification.AddLegacy(message,success and NOTIFY_HINT or NOTIFY_ERROR,4)
    surface.PlaySound(success and "buttons/button14.wav" or "buttons/button10.wav")
end)

