-- oink.industries
-- lua source: addons/pp_admin/lua/pp/admin/modules/warnings/sh_contract.lua
do
PPWarnings = PPWarnings or {}
PPWarnings.Config = PPWarnings.Config or {}

local C = PPWarnings.Config
C.Category = "Projet Patate - Avertissements"
C.OpenPermission = "ppwarnings_open"
C.AddPermission = "ppwarnings_add"
C.EditPermission = "ppwarnings_edit"
C.DeletePermission = "ppwarnings_delete"
C.MaxReasonLength = 512
C.MaxSearchLength = 64
C.MaxResults = 50

end

do
local W=PPWarnings

function W.IsActor(ply,actor)
    local C=PP_Core and PP_Core.Critical
    if not C or not IsValid(ply) or not ply:IsPlayer() or not C.ValidActor(actor) then return false end
    if ply:UserID()~=actor.user_id or ply:SteamID64()~=actor.steam_id or not C.SameActor(actor,C.Actor(ply)) then return false end
    if SERVER then
        local id=Aden_DC and Aden_DC.GetCharacterUniqueID and Aden_DC:GetCharacterUniqueID(ply)
        if (tonumber(id) or ply:GetNWInt('PPChar_CharacterID',0))~=actor.character_id then return false end
    end
    return true
end

function W.Actor(ply)
    local C=PP_Core and PP_Core.Critical
    local a=C and IsValid(ply) and C.Actor(ply)
    if not W.IsActor(ply,a) then return end
    return {epoch=a.epoch,user_id=a.user_id,steam_id=a.steam_id,character_id=a.character_id,selection=a.selection}
end

function W.WriteHeader(name,ctx)
    net.Start(name) net.WriteUInt(PP_Core.Critical.Protocol,8)
    PP_Core.Critical.WriteActor(ctx.actor) net.WriteUInt(ctx.id,32) net.WriteUInt(ctx.action,3)
end

function W.ReadHeader(bits,ply)
    local C=PP_Core and PP_Core.Critical
    if not C or not C.ReadActor or not C.UInt(bits) or bits<184 or net.ReadUInt(8)~=C.Protocol then return end
    local actor=C.ReadActor(bits-43)
    if not actor or not W.IsActor(ply,actor) then return end
    return {actor=actor,id=net.ReadUInt(32),action=net.ReadUInt(3),ply=ply}
end

function W.RequestSize(bits,ctx,payload)
    local expected=176+#ctx.actor.steam_id*8+payload
    return bits>=expected and bits<=expected+7
end

end

