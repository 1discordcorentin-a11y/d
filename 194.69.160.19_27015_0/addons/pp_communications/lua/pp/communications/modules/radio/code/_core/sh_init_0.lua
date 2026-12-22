-- oink.industries
-- lua source: addons/pp_communications/lua/pp/communications/modules/radio/code/_core/sh_init.lua
function aradio.L(key, ...)
    if !aradio.Lang[key] then
        print("[aradio] Missing text in language table : " .. key)
    end

    if ... and aradio.Lang[key] then
        return string.format( aradio.Lang[key], ... )
    else
        return aradio.Lang[key] or key
    end
end

function aradio.NetCD(ply, name, cd)
    if IsValid(ply) then
        name = "aradio_" .. name

        if (ply[name] or 0) + cd < CurTime() then
            ply[name] = CurTime()

            return true
        end
    end
end

function aradio:IsCommandActor(ply,actor)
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

function aradio:GetCommandActor(ply)
    local C=PP_Core and PP_Core.Critical
    local actor=C and IsValid(ply) and C.Actor(ply)
    if not self:IsCommandActor(ply,actor) then return end
    return {epoch=actor.epoch,user_id=actor.user_id,steam_id=actor.steam_id,character_id=actor.character_id,selection=actor.selection}
end

function aradio:CommandSize(bits,actor,payload)
    local expected=141+#actor.steam_id*8+payload
    return bits>=expected and bits<=expected+7
end

function aradio:ReadActorMessage(bits,minimum,maximum)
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
    function aradio:AdmitCommand(ply,correction)
        if not IsValid(ply) or not ply:IsPlayer() then return false end
        local session=budgets[ply]
        if not session or session.uid~=ply:UserID() or session.steam~=ply:SteamID64() then
            session={uid=ply:UserID(),steam=ply:SteamID64()}
            budgets[ply]=session
        end
        local key=correction and 'correction' or 'input'
        local capacity,refill=correction and 4 or 16,correction and 4 or 8
        local now=CurTime()
        local bucket=session[key] or {}
        session[key]=bucket
        bucket.tokens=math.min(capacity,(bucket.tokens or capacity)+math.max(0,now-(bucket.at or now))*refill)
        bucket.at=now
        if bucket.tokens<1 then return false end
        bucket.tokens=bucket.tokens-1
        return true
    end

    function aradio:ReadCommand(bits,ply,minimum,maximum)
        if not isnumber(bits) or bits<149+minimum or bits>301+maximum+7 or not self:AdmitCommand(ply) then return end
        local actor=self:ReadActorMessage(bits,minimum,maximum)
        if self:IsCommandActor(ply,actor) then return actor end
    end
else
    function aradio:BeginCommand(name,actor)
        actor=actor or self:GetCommandActor(LocalPlayer())
        if not self:IsCommandActor(LocalPlayer(),actor) then return false end
        net.Start(name) net.WriteUInt(PP_Core.Critical.Protocol,8) PP_Core.Critical.WriteActor(actor)
        return true
    end
end

