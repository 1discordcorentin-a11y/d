-- oink.industries
-- lua source: addons/pp_communications/lua/pp/communications/modules/squads/cl_pp_menu.lua
local PP = SquadSystem.PP
if not (_G.PP and _G.PP.UI and _G.PP.UI.Loaded) then include("pp/interface/modules/panels/bootstrap.lua") end
local UI=_G.PP.UI
hook.Remove("OnScreenSizeChanged","SquadSystem.PPResponsiveFonts")

local function isSquadHUDEnabled()
    if PPChar and isfunction(PPChar.IsHUDOptionEnabled) then
        return PPChar.IsHUDOptionEnabled("squad")
    end
    return true
end

local function isGameplayHUDVisible(ply)
    if not IsValid(ply) or not ply:Alive() then return false end
    if PPReprint and PPReprint.IsDownedHUD and PPReprint.IsDownedHUD(ply) then return false end
    if PPChar.ReadPlayerState(ply,"PPChar_NoActiveCharacter", false) then return false end
    if not isSquadHUDEnabled() then return false end
    local weapon = ply:GetActiveWeapon()
    if IsValid(weapon) and weapon:GetClass() == "gmod_camera" then return false end

    if gui.IsGameUIVisible() or gui.IsConsoleVisible() then return false end
    if _G.PP and _G.PP.HUD then
        if isfunction(_G.PP.HUD.IsCustomEnabled) and not _G.PP.HUD.IsCustomEnabled("Master") then return false end
        if isfunction(_G.PP.HUD.IsGameplayHUDVisible) and not _G.PP.HUD.IsGameplayHUDVisible(ply) then return false end
    end
    local characterMenu = Aden_DC and Aden_DC.ClientSideMenu or nil
    if characterMenu and IsValid(characterMenu.frame) and characterMenu.frame:IsVisible() then return false end
    return true
end

local function displayName(ply)
    local name = IsValid(ply) and PPChar.ReadPlayerState(ply,"PPChar_DisplayName", "") or ""
    return name ~= "" and name or (IsValid(ply) and ply:Nick() or "Opérateur")
end

local function sendRequest(action, target, value, actor, targetActor, slot)
    if action=='assign' and (not targetActor or not SquadSystem:IsRequestActor(target,targetActor)) then
        notification.AddLegacy('Les informations de ce membre ne sont pas encore disponibles. Réessayez.',NOTIFY_ERROR,4)
        return false
    end
    if not SquadSystem:BeginRequest("SquadSystem.PPChannelRequest",actor) then return false end
    net.WriteString(action)
    net.WriteEntity(IsValid(target) and target or LocalPlayer())
    net.WriteString(value)
    if action=='switch_slot' then net.WriteUInt(slot,2) end
    if action=='assign' then PP_Core.Critical.WriteActor(targetActor) end
    net.SendToServer()
    return true
end

function SquadSystem:ToggleRadioTransmit(actor)
    if not PP:CanUseMultiRadio(LocalPlayer()) then return false end
    return sendRequest("toggle_tx",LocalPlayer(),"",actor)
end

function SquadSystem:OpenPPMenu(fromProjectRadial)
    if fromProjectRadial ~= true then return end
    local ply = LocalPlayer()
    local actor=self:GetRequestActor(ply)
    if not actor then return false end
    if not PP:IsRadioPlayer(ply) then
        notification.AddLegacy("Sélectionnez un personnage pour accéder aux fréquences radio.", NOTIFY_ERROR, 4)
        PP_PlayInteractionSound("buttons/button10.wav")
        return
    end
    if IsValid(self.PPMenu) then self.PPMenu:Remove() end
    local squadPlayer = PP:IsSquadPlayer(ply)

    local modes = {{label="GLOBAL BRANCHE",value=PP.GlobalMode}}
    if not squadPlayer then
        modes = {{label="GLOBAL",value=PP.GlobalMode}}
    elseif PP:GetPlayerForce(ply) == "EM" then
        for _, branch in ipairs(PP:GetOperationalBranches()) do
            modes[#modes + 1] = {
                label = PP:BranchCode(branch.id) .. " GLOBAL",
                value = PP:GetGlobalBranchMode(branch.id)
            }
        end
    elseif PP:IsInterestPlayer(ply) then
        for _, groupName in ipairs(PP.InterestSubSquads) do
            modes[#modes + 1] = {label = groupName, value = groupName}
        end
    elseif PP:CanChooseOwnSquad(ply) or PP:IsOfficer(ply) then
        for _, subSquad in ipairs(PP.SubSquads) do
            if subSquad ~= PP.GlobalMode and not PP:IsInterRadioMode(subSquad) then modes[#modes + 1] = {label = subSquad, value = subSquad} end
        end
    else
        local assignedMode = PPChar.ReadPlayerState(ply,"PP_SubSquad", PP.GlobalMode)
        if assignedMode ~= PP.GlobalMode and not PP:IsInterRadioMode(assignedMode) then
            modes[#modes + 1] = {label = assignedMode, value = assignedMode}
        end
    end
	for _, channel in ipairs(PP.BreachedModes or {}) do
		modes[#modes + 1] = {label = "FIMNet · " .. channel.label, value = channel.value}
	end
    local interModes
    if PP:CanUseMultiRadio(ply) then
        modes[#modes+1]={label="INTER-FIM",value=PP.CrossBranchMode}
        modes[#modes+1]={label="FORMATION",value=PP.TrainingMode}
        if squadPlayer and (PP:GetPlayerForce(ply)=="EM" or PP:IsOfficer(ply)) then modes[#modes+1]={label="ÉTAT-MAJOR",value=PP.CommandMode} end
        interModes=modes
    end
    local ownSquadModes
    if PP:CanChooseOwnSquad(ply) then
        ownSquadModes={}
        for _,mode in ipairs(PP:GetAvailableSubSquads(ply)) do ownSquadModes[#ownSquadModes+1]={label=mode,value=mode} end
    end
    local frame
    local function active() return self.PPMenu==frame and IsValid(frame) and self:IsRequestActor(ply,actor) end
    local function selectionState(target,key,targetActor)
        if not active() or not IsValid(target) or targetActor and not self:IsRequestActor(target,targetActor) then return end
        local identity=PPChar.GetClientIdentity(target)
        if not identity then return end
        local C=PP_Core.Critical
        return {actor=C.ActorKey(actor)..":"..C.ActorKey(targetActor or actor),revision=identity.gameplay_revision or 0,value=PPChar.ReadPlayerState(target,key,"")}
    end
    frame=UI.RosterWindow(not squadPlayer and "Fréquences radio" or PP:GetRadioBranch(ply) == "liberateurs" and "Escouades Libérateurs"
        or PP:GetPlayerForce(ply) == "CMO" and "Escouades CMO" or PP:IsInterestPlayer(ply) and "Groupe d'intérêt" or "Escouades",{
        modes=modes,
        ownSquadModes=ownSquadModes,
        ownSquadLabel=function() return PPChar.ReadPlayerState(ply,"PP_SubSquad",PP.GlobalMode) end,
        ownSquadState=function() return selectionState(ply,"PP_SubSquad") end,
        onOwnSquad=function(value) return active() and sendRequest("self_assign",ply,value,actor) end,
        channelLabel=function() return IsValid(ply) and PPChar.ReadPlayerState(ply,"PP_RadioBranchChannel","Fréquence indisponible") or "" end,
        channelState=function() return selectionState(ply,"PP_RadioBranchMode") end,
        onChannel=function(value) return active() and sendRequest("switch_slot",ply,value,actor,nil,1) end,
        interModes=interModes,
        interChannelLabel=function() return IsValid(ply) and PPChar.ReadPlayerState(ply,"PP_RadioInterChannel","Fréquence indisponible") or "" end,
        interChannelState=function() return selectionState(ply,"PP_RadioInterMode") end,
        onInterChannel=function(value) return active() and sendRequest("switch_slot",ply,value,actor,nil,2) end,
        onTransmit=function() if active() then SquadSystem:ToggleRadioTransmit(actor) end end,
        transmitLabel=function()
            return "Parler sur : Radio "..(PPChar.ReadPlayerState(ply,"PP_RadioTransmitSlot","branch")=="inter" and "2" or "1")
        end,
        members=function()
            if not IsValid(ply) or not squadPlayer then return {} end
            local branchID=PPChar.ReadPlayerState(ply,"PP_SquadBranch","")
            local commandView=PP:GetPlayerForce(ply)=="EM"
            local members={}
            for _,member in ipairs(player.GetAll()) do
                local force=PP:GetPlayerForce(member)
                if commandView and PP:IsSquadPlayer(member) and (force=="FIM" or force=="FIS")
                    or not commandView and (PPChar.ReadPlayerState(member,"PP_SquadBranch","")==branchID
                        or PP:IsSameSubSquad(ply,member)) then members[#members+1]=member end
            end
            table.sort(members,function(a,b) return string.lower(displayName(a))<string.lower(displayName(b)) end)
            local rows={}
            for _,member in ipairs(members) do
                local target=member
                local targetActor=SquadSystem:GetRequestActor(target)
                local choices
                if PP:CanAssignSquads(ply) and PP:IsSquadPlayer(target)
                    and (commandView or PPChar.ReadPlayerState(target,"PP_SquadBranch","")==branchID) then
                    choices={} for _,squad in ipairs(PP:GetAvailableSubSquads(target)) do choices[#choices+1]={label=squad,value=squad} end
                end
                local branch=PPChar.ReadPlayerState(target,"PPChar_BranchName",PPChar.ReadPlayerState(target,"PP_SquadBranch","FIM"))
                rows[#rows+1]={id=target:EntIndex(),name=displayName(target),highlight=target==ply,
                    detail=branch.." · "..PPChar.ReadPlayerState(target,"PP_SubSquad",PP.GlobalMode).." · "..PPChar.ReadPlayerState(target,"PP_RadioChannel","Hors fréquence"),
                    choices=choices,valueLabel=PPChar.ReadPlayerState(target,"PP_SubSquad",PP.GlobalMode),
                    selectionState=function() return selectionState(target,"PP_SubSquad",targetActor) end,
                    select=function(value) return active() and IsValid(target) and PP:CanAssignSquads(ply) and sendRequest("assign",target,value,actor,targetActor) end}
            end
            return rows
        end
    })
    self.PPMenu=frame
    local think=frame.Think
    frame.Think=function(panel)
        if not active() then panel:Remove() return end
        if think then think(panel) end
    end
end

function SquadSystem:CreateSideboard()
    local ply = LocalPlayer()
    if not IsValid(ply) or not PP:IsSquadPlayer(ply) or not isSquadHUDEnabled() then
        if IsValid(self.Sideboard) then self.Sideboard:Remove() end
        return
    end
    if IsValid(self.Sideboard) then
        self.Sideboard:InvalidateLayout()
        return
    end
    local function sidebarData(localPlayer)
        local squad=PP:GetPlayerForce(localPlayer)=="EM" and "État-major" or PPChar.ReadPlayerState(localPlayer,"PP_SubSquad",PP.GlobalMode)
        return {title=squad,detail=PPChar.ReadPlayerState(localPlayer,"PP_RadioChannel","Fréquence indisponible"),icon="squad"}
    end
    local panel=UI.Create("DPanel")
    self.Sideboard=panel
    panel:SetZPos(-100) panel:SetMouseInputEnabled(false) panel:SetKeyboardInputEnabled(false)
    local function layoutSideboard(self)
        UI.HUD.WithScale(function()
            local localPlayer=LocalPlayer()
            if not IsValid(localPlayer) then return end
            local x,y,width=UI.HUD.SidebarBounds()
            local height=UI.HUD.SidebarLayout(sidebarData(localPlayer),width).h
            if self:GetWide()~=width or self:GetTall()~=height then self:SetSize(width,height) end
            self:SetPos(x,y)
        end)
    end

    panel.PerformLayout=layoutSideboard
    layoutSideboard(panel)
    local function paintSideboard(self,w,h)
        local localPlayer=LocalPlayer()
        if not isGameplayHUDVisible(localPlayer) or not PP:IsSquadPlayer(localPlayer) then return end
        if UI.HUD.GetRect("tacticalRadio") then return end
        local drawn=UI.HUD.Sidebar(sidebarData(localPlayer),0,0,w)
        if math.abs(h-drawn)>1 then self:SetTall(drawn) end
    end

    panel.Paint = function(self, w, h)
        return UI.HUD.WithScale(function()
            if PPReprint and PPReprint.DrawHUDModule then
                return PPReprint.DrawHUDModule("squad", paintSideboard, self, w, h)
            end
            return paintSideboard(self, w, h)
        end)
    end
    panel.Open = function() end
    panel.Close = function() end
end

function SquadSystem:CreateRadial()
    return
end

local pendingLayout = false
local function refreshSideboard()
    if pendingLayout then return end
    pendingLayout = true
    timer.Simple(0, function()
        pendingLayout = false
        if SquadSystem then SquadSystem:CreateSideboard() end
    end)
end
hook.Add("PPChar_IdentityUpdated", "SquadSystem.PPCoherentState", function(ply, _, changes)
    if ply ~= LocalPlayer() then return end
    if changes and not (changes.PP_SubSquad or changes.PP_RadioChannel or changes.PPChar_NoActiveCharacter
        or changes.PP_SquadBranch or changes["SquadSystem.SquadID"]) then return end
    refreshSideboard()
end)
hook.Add("InitPostEntity", "SquadSystem.PPCreateSideboard", function() timer.Simple(2, refreshSideboard) end)
hook.Add("OnScreenSizeChanged", "SquadSystem.PPRelayoutSideboard", refreshSideboard)
hook.Add("PP.UI.LayoutChanged", "SquadSystem.PPScaleSideboard", function()
    if IsValid(SquadSystem.Sideboard) then SquadSystem.Sideboard:InvalidateLayout(true) end
end)
hook.Add("PPChar.HUDOptionChanged", "SquadSystem.PPHUDVisibility", function(key, enabled)
    if key ~= "squad" then return end
    if enabled then
        refreshSideboard()
    elseif IsValid(SquadSystem.Sideboard) then
        SquadSystem.Sideboard:Remove()
    end
end)
hook.Add("PPChar.HUDMasterChanged", "SquadSystem.PPMasterHUDVisibility", function(enabled)
    if enabled then
        refreshSideboard()
    elseif IsValid(SquadSystem.Sideboard) then
        SquadSystem.Sideboard:Remove()
    end
end)

