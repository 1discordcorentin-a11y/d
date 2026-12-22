-- oink.industries
-- lua source: addons/pp_communications/lua/pp/communications/modules/squads/sh_catalog_codec.lua
if not PP_Core or not PP_Core.Critical then
    local project=include('darkrp/gamemode/core/bootstrap.lua')
    project.RequirePhase('critical')
end
local C=PP_Core.Critical
SquadSystem.CatalogSchemaVersion=1
function SquadSystem.CatalogRecords(cache)
    local records={}
    for _,squad in pairs(cache) do
        records[#records+1]={squad.id,tostring(squad.name or ''),squad.public==true,squad.ppManaged==true,tostring(squad.ppBranchID or '')}
    end
    table.sort(records,function(a,b) return a[1]<b[1] end)
    return records
end

local function validate(records)
    if not istable(records) then return end
    local bits,last=32,0
    for key in pairs(records) do if not C.UInt(key) or key<1 or key>#records then return end end
    for _,r in ipairs(records) do
        if not istable(r) or #r~=5 or not C.UInt(r[1]) or r[1]<=last or r[1]>2147483647
            or not isstring(r[2]) or type(r[3])~='boolean' or type(r[4])~='boolean' or not isstring(r[5]) then return end
        last=r[1] bits=bits+98+(#r[2]+#r[5])*8
    end
    return bits
end

local function write(records)
    net.WriteUInt(#records,32)
    for _,r in ipairs(records) do
        net.WriteInt(r[1],32) net.WriteUInt(#r[2],32) if #r[2]>0 then net.WriteData(r[2],#r[2]) end
        net.WriteBool(r[3]) net.WriteBool(r[4]) net.WriteUInt(#r[5],32) if #r[5]>0 then net.WriteData(r[5],#r[5]) end
    end
end

local function read()
    local count=net.ReadUInt(32)
    if not count or count>320 then return end
    local records={}
    for i=1,count do
        local id,length=net.ReadInt(32),net.ReadUInt(32)
        if not length or length>3840 then return end
        local name=length>0 and net.ReadData(length) or ''
        local public,managed=net.ReadBool(),net.ReadBool()
        length=net.ReadUInt(32) if not length or length>3840 then return end
        records[i]={id,name,public,managed,length>0 and net.ReadData(length) or ''}
    end
    if validate(records) then return records end
end
C.DefineSchema(5,{}, {validate=validate,write=write,read=read})

