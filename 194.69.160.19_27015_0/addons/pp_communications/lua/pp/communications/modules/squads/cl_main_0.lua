-- oink.industries
-- lua source: addons/pp_communications/lua/pp/communications/modules/squads/cl_main.lua
function SquadSystem:RequestSquadKick(target)
    if not IsValid(LocalPlayer()) or not LocalPlayer().IsSquadLeader then return end
    if not LocalPlayer():IsSquadLeader() then return end

    if not self:BeginTargetRequest("SquadSystem.RequestSquadKick",target) then return false end
    net.SendToServer()
end

function SquadSystem:RequestPositionChange(target, pos)
    if not IsValid(LocalPlayer()) or not LocalPlayer().IsSquadLeader then return end
    if not LocalPlayer():IsSquadLeader() then return end

    if not self:BeginTargetRequest("SquadSystem.RequestPositionChange",target) then return false end
    net.WriteInt(pos, 8)
    net.SendToServer()
end

function SquadSystem:RequestInvitation(ply)
    if not self:BeginTargetRequest("SquadSystem.InvitePlayer",ply) then return false end
    net.SendToServer()
end

function SquadSystem:RequestLeave()
    if not self:BeginRequest("SquadSystem.RequestLeave") then return false end
    net.SendToServer()
end

function SquadSystem:RequestCommunication(index)
    if not self:BeginRequest("SquadSystem.RequestCommunication") then return false end
    net.WriteString(index)
    net.SendToServer()
end

function SquadSystem:RequestCommand(index)
    if not self:BeginRequest("SquadSystem.RequestCommand") then return false end
    net.WriteString(index)
    net.SendToServer()
end

function SquadSystem:RequestJoinPublic(id,actor)
    if not self:BeginRequest("SquadSystem.RequestJoinPublic",actor) then return false end
    net.WriteUInt(id, 6)
    net.SendToServer()
end

function SquadSystem:DrawServiceMarker(ply,x,y)
    local shape,medical="circle",false
    if PPServiceEquipment then shape,medical=PPServiceEquipment.GetMarker(ply) end
    PP.UI.HUD.ServiceMarker(shape,medical,x,y)
end
hook.Add("HUDPaint", "SquadSystem.DrawMembers", function()
    if not SquadSystem:NametagsEnabled() then return end
    local hud = PP and PP.HUD
    if hud and hud.IsTabletFocusActive and hud.IsTabletFocusActive() then return end
    local me = LocalPlayer()
    if not IsValid(me) or not me.GetSquad or (PPReprint and PPReprint.IsPrinting(me)) then return end

    local markers, policy = SquadSystem.MemberMarkers, SquadSystem.PP
    if not policy or not markers or not markers.Position then return end
    if policy:GetPlayerForce(me) == "EM" or not me:GetSquad() then return end
    local read, stamp, users = markers.Position
    if markers.HUDReader then read, stamp, users = markers.HUDReader() end
    if not read then return end
    local squadMembers = policy:GetSubSquadMembers(me, users)
    local interbranch = PPChar.ReadPlayerState(me,"PP_SubSquad", "") == policy.CrossBranchMode
    for _, ply in ipairs(squadMembers) do
        if ply == me or not IsValid(ply) then continue end
        local pos
        if stamp then pos=read(ply,stamp) else pos=read(ply) end
        if not pos then continue end
        pos = pos:ToScreen()
        if pos.visible then
            local nameColor = interbranch and SquadSystem.PP:GetPlayerBranchColor(ply) or color_white
            local shape,medical="circle",false
            local info = PPChar.GetPlayerCharacterInfo and PPChar.GetPlayerCharacterInfo(ply)
            if PPServiceEquipment then shape,medical=PPServiceEquipment.GetMarker(ply,info) end
            PP.UI.HUD.SquadMember(SquadSystem:GetPlayerDisplayName(ply,info),pos,nameColor,shape,medical)
        end
    end
end)

local showNametags
function SquadSystem:NametagsEnabled()
    if showNametags == nil then showNametags = tobool(cookie.GetNumber("SquadSystem.Nametags", false)) end
    return showNametags
end

function SquadSystem:ToggleNametags()
    showNametags = not SquadSystem:NametagsEnabled()
    cookie.Set("SquadSystem.Nametags", showNametags and "1" or "0")
end

hook.Add("InitPostEntity", "SquadSystem.OnLoad", function()
    SquadSystem.RequestCatalog()
end)

local requests = {}
local requestsHook = "SquadSystem.Communications.Active"
local function drawRequests(depth, skybox)
    if depth or skybox then return end
    local viewer = LocalPlayer()
    if not IsValid(viewer) then return end
    local now = CurTime()
    local eye, fov = EyePos(), viewer:GetFOV()
    local bob = math.sin(now * 3) * 4
    local alpha = math.abs(math.cos(now)) * 255
    local anchor = PP.HUD and PP.HUD.GetOverheadPosition
    local typing = PP.HUD and PP.HUD.IsPlayerTyping
    for ply, request in pairs(requests) do
        if request.expires <= now or not IsValid(ply) or (PPSensors and PPSensors.IdentityHidden(ply)) then
            requests[ply] = nil
        else
            local pos = anchor and anchor(ply) or ply:GetPos() + Vector(0, 0, 79)
            local delta = pos - eye
            local scale = PP.UI.HUD.OverheadScale(delta:Length(), fov)
            -- Réserver les lignes du métier, du nom et de la saisie éventuelle.
            pos.z = pos.z + ((typing and typing(ply) and 122 or 88) + bob) * scale
            PP.UI.World.CommunicationBubble(pos, Angle(0, delta:Angle().y - 90, 90), scale * 1.18,
                request.message, request.icon, alpha)
        end
    end
    if not next(requests) then hook.Remove("PostDrawTranslucentRenderables", requestsHook) end
end

function SquadSystem:DoComms(index, ply)
    if not IsValid(ply) or not ply:IsPlayer() then return end
    local data = SquadSystem.Config.Communications[index]
    if not data then return end
    if not next(requests) then hook.Add("PostDrawTranslucentRenderables", requestsHook, drawRequests) end
    requests[ply] = {
        expires = CurTime() + 10, message = data.overheadMsg,
        icon = PPChar.SquadIcons and PPChar.SquadIcons[index] or "radio"
    }
    PP_PlayInteractionSound("summe/squadsystem/comms.mp3", 0.22)
end

hook.Add("SquadSystem.PostCommand", "SquadSystem.PlayLocalizedCommandSound", function(index, data, ply)
    if index == "All-around defense!" or index == "Defend position!" then
        local rand = math.random(1, 12)
        PP_PlayInteractionSound(string.format("summe/squadsystem/immersive/commands/defend/variant (%s).mp3", rand), 0.3)
        return
    end

    if index == "All units! Attack!" then
        local rand = math.random(1, 8)
        PP_PlayInteractionSound(string.format("summe/squadsystem/immersive/commands/attack/variant (%s).mp3", rand), 0.3)
        return
    end

    if index == "Cease fire!" or index == "Seek cover!" then
        local rand = math.random(1, 4)
        PP_PlayInteractionSound(string.format("summe/squadsystem/immersive/commands/hold/variant (%s).mp3", rand), 0.3)
        return
    end

    if index == "Spread out!" then
        local rand = math.random(1, 3)
        PP_PlayInteractionSound(string.format("summe/squadsystem/immersive/commands/spread_out/variant (%s).mp3", rand), 0.3)
        return
    end

    if index == "Assemble!" then
        PP_PlayInteractionSound("summe/squadsystem/immersive/commands/other/assemble.mp3", 0.3)
        return
    end
end)

