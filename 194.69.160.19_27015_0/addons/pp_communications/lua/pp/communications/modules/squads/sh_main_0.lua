-- oink.industries
-- lua source: addons/pp_communications/lua/pp/communications/modules/squads/sh_main.lua
SquadSystem.Cache = SquadSystem.Cache or {}
SquadSystem.SquadObj = SquadSystem.SquadObj or {}
SquadSystem.SquadObj.__index = SquadSystem.SquadObj or {}

function SquadSystem:GetPlayerDisplayName(ply, info)
    if not IsValid(ply) or not ply:IsPlayer() then return "Personnage inconnu" end

    if PPChar and isfunction(PPChar.GetPlayerCharacterInfo) then
        info = info or PPChar.GetPlayerCharacterInfo(ply)
        local displayName = istable(info) and string.Trim(tostring(info.display_name or "")) or ""
        if displayName ~= "" then return displayName end
    end

    local networkedName = string.Trim(PPChar.ReadPlayerState(ply,"PPChar_DisplayName", ""))
    return networkedName ~= "" and networkedName or ply:Nick()
end

function SquadSystem.SquadObj:GetTitle()
    return self.name or "INCONNUE"
end

function SquadSystem.SquadObj:GetID()
    return self.id or -1
end

function SquadSystem.SquadObj:GetMembers()

    local id = self:GetID()
    local matches = {}
    -- La liste moteur est déjà une suite d'indices numériques ordonnés.
    for _, ply in player.Iterator() do
        if id == ply:GetSquadID() then matches[#matches + 1] = ply end
    end

    return matches
end

function SquadSystem.SquadObj:GetOwner(members)
    if not istable(members) then members = self:GetMembers() end

    for k, ply in pairs(members) do
        if ply:GetSquadPosition() == 1 then
            return ply
        end
    end

    for k, ply in pairs(members) do
        if ply:IsSquadLeader() then
            return ply
        end
    end

    return false
end

function SquadSystem.SquadObj:IsPublic()
    return self.public
end

local PLAYER = FindMetaTable("Player")

function PLAYER:GetSquad()
    local squadID = PPChar.ReadPlayerState(self,"SquadSystem.SquadID", -1)
    if squadID == -1 then return false end

    local squad = SquadSystem.Cache[squadID]
    if not squad then return false end

    return squad
end

function PLAYER:GetSquadID()
    return PPChar.ReadPlayerState(self,"SquadSystem.SquadID", -1)
end

function PLAYER:IsMemberOfSquad(squadIDToCheck)
    local squadID = PPChar.ReadPlayerState(self,"SquadSystem.SquadID", -1)
    if squadID == -1 then return false end

    return squadID == squadIDToCheck
end

function PLAYER:GetSquadPosition()
    local pos = PPChar.ReadPlayerState(self,"SquadSystem.SquadPosition", #SquadSystem.Config.Positions)

    if pos == -1 then return #SquadSystem.Config.Positions end

    return pos
end

function PLAYER:IsSquadLeader()
    local pos = PPChar.ReadPlayerState(self,"SquadSystem.SquadPosition", #SquadSystem.Config.Positions)

    if pos == 1 or pos == 2 then
        return true
    end
    return false
end

function Squad(index)
    return SquadSystem.Cache[index]
end

function SquadSystem:GetPrimaryColor()
    return SquadSystem.Config.Theme.primary or color_white
end

function SquadSystem:IsRequestActor(ply,actor)
    local C=PP_Core and PP_Core.Critical
    if not C or not IsValid(ply) or not ply:IsPlayer() or not C.ValidActor(actor) then return false end
    if ply:UserID()~=actor.user_id or ply:SteamID64()~=actor.steam_id or not C.SameActor(actor,C.Actor(ply)) then return false end
    if SERVER then
        local id=Aden_DC and Aden_DC.GetCharacterUniqueID and Aden_DC:GetCharacterUniqueID(ply)
        id=tonumber(id) or ply:GetNWInt('PPChar_CharacterID',0)
        if id~=actor.character_id then return false end
    end
    return true
end

function SquadSystem:GetRequestActor(ply)
    local C=PP_Core and PP_Core.Critical
    local actor=C and IsValid(ply) and C.Actor(ply)
    if not self:IsRequestActor(ply,actor) then return end
    return {epoch=actor.epoch,user_id=actor.user_id,steam_id=actor.steam_id,character_id=actor.character_id,selection=actor.selection}
end

function SquadSystem:RequestSize(bits,actor,payload)
    local expected=141+#actor.steam_id*8+payload
    return bits>=expected and bits<=expected+7
end

function SquadSystem:ReadActorMessage(bits,minimum,maximum)
    local C=PP_Core and PP_Core.Critical
    if not C or not C.ReadActor or not C.UInt(bits) or bits<149+minimum or bits>301+maximum+7 then return end
    if net.ReadUInt(8)~=C.Protocol then return end
    local actor=C.ReadActor(bits-8)
    if not actor then return end
    local payload=bits-141-#actor.steam_id*8
    if payload<minimum or payload>maximum+7 then return end
    return actor
end

if SERVER then
    local budgets=setmetatable({}, {__mode='k'})
    local limits={input={16,8},comm={4,1},manage={6,2},invite={4,0.5},create={2,0.2}}
    local fanout={}
    local function take(bucket,capacity,refill,cost)
        local now=CurTime()
        bucket.tokens=math.min(capacity,(bucket.tokens or capacity)+math.max(0,now-(bucket.at or now))*refill)
        bucket.at=now
        if bucket.tokens<cost then return false end
        bucket.tokens=bucket.tokens-cost
        return true
    end

    function SquadSystem:AdmitAction(ply,kind)
        local limit=limits[kind]
        if not limit or not IsValid(ply) or not ply:IsPlayer() then return false end
        local session=budgets[ply]
        if not session or session.uid~=ply:UserID() or session.steam~=ply:SteamID64() then
            session={uid=ply:UserID(),steam=ply:SteamID64()}
            budgets[ply]=session
        end
        session[kind]=session[kind] or {}
        return take(session[kind],limit[1],limit[2],1)
    end

    function SquadSystem:ReserveFanout(cost)
        if not isnumber(cost) or cost<0 or cost>65536 then return false end
        return take(fanout,65536,32768,cost)
    end

    function SquadSystem:ReadRequest(bits,ply,minimum,maximum)
        if not isnumber(bits) or bits<149+minimum or bits>301+maximum+7 or not self:AdmitAction(ply,'input') then return end
        local actor=self:ReadActorMessage(bits,minimum,maximum)
        if self:IsRequestActor(ply,actor) then return actor end
    end

    function SquadSystem:SendActorMessage(name,ply,actor)
        actor=actor or self:GetRequestActor(ply)
        if not self:IsRequestActor(ply,actor) then return false end
        net.Start(name) net.WriteUInt(PP_Core.Critical.Protocol,8) PP_Core.Critical.WriteActor(actor)
        return true
    end

    function SquadSystem:ReadRequestTarget(bits,sourceActor,tail)
        local target=net.ReadEntity()
        local actor=PP_Core.Critical.ReadActor(bits-141-#sourceActor.steam_id*8-MAX_EDICT_BITS-tail)
        if not self:IsRequestActor(target,actor) or not self:RequestSize(bits,sourceActor,MAX_EDICT_BITS+133+#actor.steam_id*8+tail) then return end
        return target,actor
    end
else
    function SquadSystem:BeginRequest(name,actor)
        actor=actor or self:GetRequestActor(LocalPlayer())
        if not self:IsRequestActor(LocalPlayer(),actor) then return false end
        net.Start(name) net.WriteUInt(PP_Core.Critical.Protocol,8) PP_Core.Critical.WriteActor(actor)
        return true
    end

    function SquadSystem:BeginTargetRequest(name,target)
        local actor=self:GetRequestActor(target)
        if not actor then
            notification.AddLegacy('Les informations de ce membre ne sont pas encore disponibles. Réessayez.',NOTIFY_ERROR,4)
            return false
        end
        if not self:BeginRequest(name) then return false end
        net.WriteEntity(target) PP_Core.Critical.WriteActor(actor)
        return true
    end
end

