-- oink.industries
-- lua source: addons/pp_clinic/lua/pp/clinic/modules/augmentations/sh_previews.lua
local A=PP_Augmentations
if SERVER then
    util.AddNetworkString("PP_Aug_Preview")
    local function owned(ply,id)
        for _,char in pairs(ply.adcInformation and ply.adcInformation.arrayCharacter or {}) do
            if tonumber(char.index)==id then return true end
        end
        return false
    end
    net.Receive("PP_Aug_Preview",function(bits,ply)
        if bits~=33 or (ply.PPAugPreviewNext or 0)>CurTime() then return end
        ply.PPAugPreviewNext=CurTime()+.1
        local localSlot=net.ReadBool()
        local requested=net.ReadUInt(32)
        local id=localSlot and Aden_DC:GetCharacterUniqueID(ply,requested) or requested
        if id<=0 or not owned(ply,id) or not A.Storage then return end
        local critical=PP_Core.Critical
        local current=critical.Actor(ply)
        if not current or current.user_id~=ply:UserID() or current.steam_id~=ply:SteamID64() or current.character_id~=A.CharacterID(ply) then return end
        local actor=table.Copy(current)
        A.Storage.Load(id,function(data)
            if not data or not IsValid(ply) or not owned(ply,id) then return end
            local metadata=A.Storage.Meta[id]
            if not metadata or metadata.steamid64~=actor.steam_id then return end
            if ply:UserID()~=actor.user_id or ply:SteamID64()~=actor.steam_id or A.CharacterID(ply)~=actor.character_id
                or not critical.SameActor(actor,critical.Actor(ply)) then return end
            if localSlot and Aden_DC:GetCharacterUniqueID(ply,requested)~=id then return end
            net.Start("PP_Aug_Preview") net.WriteBool(localSlot) net.WriteUInt(requested,32)
            net.WriteTable({slots=table.Copy(data.slots),eyes=data.eyes,eyeVariant=data.eyeVariant})
            net.Send(ply)
        end)
    end)
    return
end
if A.ClearAllCharacterPreviews then A.ClearAllCharacterPreviews() end
local viewers=setmetatable({},{__mode="k"})
local nextRequest={}
function A.ClearCharacterPreview(ent)
    local state=viewers[ent]
    if state and state.visual then state.visual:ClearImplants() end
    viewers[ent]=nil
end
function A.ClearAllCharacterPreviews()
    for ent in pairs(viewers) do A.ClearCharacterPreview(ent) end
end
hook.Add("PreCleanupMap","PP.Aug.PreviewCleanup",A.ClearAllCharacterPreviews)
hook.Add("ShutDown","PP.Aug.PreviewCleanup",A.ClearAllCharacterPreviews)
local function setup(ent,state,data)
    if state.visual then state.visual:ClearImplants() end
    if not A.CreatePreviewVisual then return end
    state.visual=A.CreatePreviewVisual(ent)
    state.visual:SetupAugmentations(A.Normalize(data))
    state.model=ent:GetModel()
end
function A.AttachCharacterPreview(ent,id,localSlot)
    if not IsValid(ent) then return end
    A.ClearCharacterPreview(ent)
    id=tonumber(id) or 0
    if id<=0 then return end
    local state={id=id,localSlot=localSlot==true,nextTry=0} viewers[ent]=state
    ent:CallOnRemove("PP.Aug.PreviewCleanup",function(e) A.ClearCharacterPreview(e) end)
end

hook.Add("Think","PP.Aug.Previews",function()
    local now=CurTime()
    for ent,state in pairs(viewers) do
        if not IsValid(ent) then
            if state.visual then state.visual:ClearImplants() end
            viewers[ent]=nil
        elseif state.visual and state.model~=ent:GetModel() then
            setup(ent,state,state.visual.PreviewData)
        elseif not state.visual and now>=state.nextTry then
            state.nextTry=now+2
            local key=tostring(state.localSlot)..":"..state.id
            if now>=(nextRequest[key] or 0) then
                nextRequest[key]=now+.2
                net.Start("PP_Aug_Preview") net.WriteBool(state.localSlot) net.WriteUInt(state.id,32) net.SendToServer()
            end
        end
    end
end)
net.Receive("PP_Aug_Preview",function()
    local localSlot=net.ReadBool() local id=net.ReadUInt(32) local data=net.ReadTable()
    for ent,state in pairs(viewers) do
        if IsValid(ent) and state.id==id and state.localSlot==localSlot then setup(ent,state,data) end
    end
end)
function A.PreDrawCharacterPreview(ent)
    local state=viewers[ent]
    if state and state.visual then state.visual:PreDrawModel(ent) end
end
function A.PostDrawCharacterPreview(ent)
    local state=viewers[ent]
    if state and state.visual then state.visual:PostDrawModel(ent) end
end

