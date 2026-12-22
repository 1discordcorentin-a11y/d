-- oink.industries
-- lua source: addons/pp_communications/lua/pp/communications/modules/squads/cl_net.lua
local pendingInvitation
local function closeInvitation(nonce)
    if SquadSystem.InviteNonce~=nonce then return end
    local frame=SquadSystem.inviteFrame
    if IsValid(frame) then if frame.CancelSilently then frame:CancelSilently() else frame:Remove() end end
    SquadSystem.inviteFrame=nil SquadSystem.InviteNonce=nil SquadSystem.InviteActor=nil
end
net.Receive("SquadSystem.InvitePlayer", function(bits)
    local actor=SquadSystem:ReadActorMessage(bits,MAX_EDICT_BITS+32,MAX_EDICT_BITS+32)
    if not actor then return end
    local inviter,nonce=net.ReadEntity(),net.ReadUInt(32)
    if nonce==0 then return end
    if not IsValid(inviter) then
        if pendingInvitation and pendingInvitation.nonce==nonce and PP_Core.Critical.SameActor(pendingInvitation.actor,actor) then pendingInvitation=nil end
        if SquadSystem:IsRequestActor(LocalPlayer(),actor) then closeInvitation(nonce) end
        return
    end
    if not PP_Core.Critical.OwnActor then pendingInvitation={actor=actor,inviter=inviter,nonce=nonce,expires=CurTime()+60} return end
    if SquadSystem:IsRequestActor(LocalPlayer(),actor) then pendingInvitation=nil SquadSystem:InviteFrame(inviter,nonce,actor) end
end)

hook.Add('PP_Critical_ActorChanged','SquadSystem.InvitationActor',function(ply)
    if ply~=LocalPlayer() then return end
    if SquadSystem.InviteActor and not SquadSystem:IsRequestActor(ply,SquadSystem.InviteActor) then closeInvitation(SquadSystem.InviteNonce) end
    local pending=pendingInvitation pendingInvitation=nil
    if pending and pending.expires>CurTime() and SquadSystem:IsRequestActor(ply,pending.actor) then SquadSystem:InviteFrame(pending.inviter,pending.nonce,pending.actor) end
end)

local pingTypes={
    normal={txt=SquadSystem:L("PING_Normal")},
    enemy={txt=SquadSystem:L("PING_Enemy"),enemy=true}
}

net.Receive("SquadSystem.Communication.EnemyPinged",function()
    local vector=net.ReadVector()
    local ply=net.ReadEntity()
    local kind=net.ReadString()
    local data=pingTypes[kind]
    if not data or not IsValid(ply) then return end
    local hidden = PPSensors and (PPSensors.SquadMarkerHidden or PPSensors.IdentityHidden)
    local hookName="SquadSystem.Communication.Ping."..tostring(ply:SteamID64())
    local removeTime=CurTime()+10
    local name=SquadSystem:GetPlayerDisplayName(ply)
    PP_PlayInteractionSound("summe/squadsystem/ping.mp3",0.22)
    hook.Add("HUDPaint",hookName,function()
        if removeTime<=CurTime() or not IsValid(ply) or (hidden and hidden(ply,true)) then
            hook.Remove("HUDPaint",hookName)
            return
        end
        if not IsValid(LocalPlayer()) then return end
        local distance=math.Round(LocalPlayer():GetPos():DistToSqr(vector)/40000)
        PP.UI.HUD.SquadPing(data.txt,name,vector:ToScreen(),distance,data.enemy)
    end)
end)

net.Receive("SquadSystem.MembersUpdated", function()
    local squadID = net.ReadInt(8)

    if not SquadSystem.Cache[squadID] then
        ErrorNoHaltWithStack("Impossible de trouver l'escouade dans le cache.")
        return
    end

    timer.Simple(1, function()
        SquadSystem:CreateSideboard()
    end)
end)

net.Receive("SquadSystem.Broadcast", function(len)
    local squad = LocalPlayer():GetSquad()
    if not squad then return end

    local args = net.ReadTable()

    chat.AddText(unpack(PP.UI.SquadBroadcast(squad:GetTitle(),args)))
end)

net.Receive("SquadSystem.RequestCreateSquad", function(bits)
    local actor=SquadSystem:ReadActorMessage(bits,0,0)
    if SquadSystem:IsRequestActor(LocalPlayer(),actor) then SquadSystem.Creator:Open() end
end)

net.Receive("SquadSystem.RequestCommand", function(len)
    if IsValid(SquadSystem.CommandNotify) then SquadSystem.CommandNotify:Remove() end

    local index = net.ReadString()
    local ply = net.ReadEntity()

    local typeData = SquadSystem.Config.Commands[index]
    if not typeData then return end

    SquadSystem.CommandNotify=PP.UI.CommandNotice(typeData.label or index,6,PPChar.SquadIcons and PPChar.SquadIcons[index])

    PP_PlayInteractionSound("summe/squadsystem/command.mp3", 0.25)

    hook.Run("SquadSystem.PostCommand", index, typeData, ply)
end)

net.Receive("SquadSystem.Communications", function(len)
    local index = net.ReadString()
    local ply = net.ReadEntity()
    SquadSystem:DoComms(index, ply)
end)

net.Receive("SquadSystem.RequestSquadList", function(len)
    local actor=SquadSystem:ReadActorMessage(len,0,0)
    if SquadSystem:IsRequestActor(LocalPlayer(),actor) then SquadSystem:OpenList() end
end)

