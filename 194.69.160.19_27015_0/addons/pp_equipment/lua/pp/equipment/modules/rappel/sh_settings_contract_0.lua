-- oink.industries
-- lua source: addons/pp_equipment/lua/pp/equipment/modules/rappel/sh_settings_contract.lua
PPRappelSettingsRPC=PPRappelSettingsRPC or {}
local R=PPRappelSettingsRPC
R.Fields={
    ['Rappel.MaxDistanceChange']={key='maxDistance',kind='uint'},
    ['Rappel.SetSlowDescendSpeed']={key='slowDescendSpeed',kind='uint'},
    ['Rappel.SetFastDescendSpeed']={key='fastDescendSpeed',kind='uint'},
    ['Rappel.SetAscendSpeed']={key='AscendSpeed',kind='uint'},
    ['Rappel.ChangeSnapOnDistance']={key='shouldSnap',kind='bool'},
    ['Rappel.SetRopeCutSound']={key='ropeCutSound',kind='text'},
    ['Rappel.ChangeHelicopterDropOffset']={key='heliOffsets',kind='offset'}
}
local function core()
    local C=PP_Core and PP_Core.Critical
    if not istable(C) then return end
    for _,name in ipairs({"Actor","ValidActor","SameActor","UInt","WriteActor","ReadActor"}) do
        if not isfunction(C[name]) then return end
    end
    return C
end
local function uint(value,max) local C=core() return C and C.UInt(value) and value<=(max or 4294967295) end
local function text(value,max,empty) return isstring(value) and #value<=max and (empty or #value>0) end
local function writeText(value,width) net.WriteUInt(#value,width) if #value>0 then net.WriteData(value,#value) end end
function R.Actor(p)
    local C=core()
    if not C or not IsValid(p) or not p:IsPlayer() then return end
    local actor=C.Actor(p)
    if C.ValidActor(actor) and actor.user_id==p:UserID() and actor.steam_id==p:SteamID64() then return table.Copy(actor) end
end
function R.IsActor(p,actor)
    local C=core() local current=R.Actor(p)
    if not current or not C.SameActor(current,actor) then return false end
    if SERVER then
        local id=Aden_DC and Aden_DC.GetCharacterUniqueID and Aden_DC:GetCharacterUniqueID(p)
        if (tonumber(id) or p:GetNWInt('PPChar_CharacterID',0))~=actor.character_id then return false end
    end
    return true
end
function R.WriteRequest(channel,ctx,value)
    local C=core() local field=R.Fields[channel]
    if not field or not istable(ctx) or not C or not C.ValidActor(ctx.actor) or not uint(ctx.nonce) or ctx.nonce==0 then return false end
    if field.kind=='uint' and not uint(value,65535) or field.kind=='bool' and not isbool(value)
        or field.kind=='text' and not text(value,512,true)
        or field.kind=='offset' and (not istable(value) or not text(value.class,128) or not uint(value.height,65535)) then return false end
    net.Start(channel) net.WriteUInt(1,8) C.WriteActor(ctx.actor) net.WriteUInt(ctx.nonce,32)
    if field.kind=='uint' then net.WriteUInt(value,16)
    elseif field.kind=='bool' then net.WriteBool(value)
    elseif field.kind=='text' then writeText(value,10)
    else writeText(value.class,8) net.WriteUInt(value.height,16) end
    return true
end
function R.ReadHeader(bits)
    local C=core()
    if not C or not uint(bits,8192) or bits<181 or net.ReadUInt(8)~=1 then return end
    local actor=C.ReadActor(bits-40) if not actor then return end
    local ctx={actor=actor,nonce=net.ReadUInt(32),header_bits=173+#actor.steam_id*8}
    if uint(ctx.nonce) and ctx.nonce>0 and bits>=ctx.header_bits then return ctx end
end
function R.ReadRequest(channel,bits,ctx)
    local field=R.Fields[channel] if not field then return end
    local left=bits-ctx.header_bits
    local function readUInt(width)
        if left<width then left=-1 return end
        left=left-width return net.ReadUInt(width)
    end
    local function readText(width,max,empty)
        local count=readUInt(width)
        if not count or count>max or left<count*8 then left=-1 return end
        left=left-count*8 local value=count>0 and net.ReadData(count) or ''
        if not text(value,max,empty) or #value~=count then left=-1 return end
        return value
    end
    local value
    if field.kind=='uint' then value=readUInt(16)
    elseif field.kind=='bool' then
        if left<1 then return end
        left=left-1 value=net.ReadBool()
    elseif field.kind=='text' then value=readText(10,512,true)
    else
        local class=readText(8,128,false) local height=readUInt(16)
        if class and height then value={class=class,height=height} end
    end
    if left>=0 and left<=7 then return value end
end
function R.WriteAccessRequest(ctx)
    local C=core()
    if not C or not istable(ctx) or not C.ValidActor(ctx.actor) or not uint(ctx.nonce) or ctx.nonce==0 then return false end
    net.Start('Rappel.NetworkData') net.WriteUInt(1,8) C.WriteActor(ctx.actor) net.WriteUInt(ctx.nonce,32)
    return true
end
function R.ReadAccessResponse()
    local C=core()
    if not C then return end
    local actor=C.ReadActor()
    if not actor then return end
    local nonce=net.ReadUInt(32)
    if not uint(nonce) or nonce==0 then return end
    return {actor=actor,nonce=nonce},net.ReadBool()
end

