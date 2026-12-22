-- oink.industries
-- lua source: addons/pp_clinic/lua/pp/clinic/modules/augmentations/sh_state_codec.lua
local A=PP_Augmentations
if not PP_Core or not PP_Core.Critical then include("darkrp/gamemode/core/bootstrap.lua").RequirePhase("critical") end
local C=PP_Core.Critical
A.StateSchemaVersion=1
local fields={}
for _,field in ipairs(A.StateFields) do fields[#fields+1]={field[1],field[2],field[3]} end
C.DefineSchema(4,fields)

local function readRuntimeValues(ply,previous)
    local fields=A.StateFields
    local values
    if not previous or #previous~=#fields then values={} end
    local private = SERVER and ply.PP_AugPrivate
    for i,field in ipairs(fields) do
        local value
        if field.private then
            if private then value = private[field[1]] end
            if value == nil then value = field[3] end
        else
            value = ply[field.getter](ply,field[1],field[3])
        end
        if values then
            values[i]=value
        elseif value~=previous[i] then
            values={}
            for index=1,i-1 do values[index]=previous[index] end
            values[i]=value
        end
    end
    return values or previous
end

function A.RuntimeValues(ply)
    return readRuntimeValues(ply)
end

if SERVER then
    local runtimeValues=A.RuntimeValues
    function A.TryRuntimeValues(ply,previous)
        if A.RuntimeValues==runtimeValues then return readRuntimeValues(ply,previous) end
    end
end

function A.RuntimeTable(values)
    if not C.ValidateTyped(4,values) then return nil end
    local result={}
    for i,field in ipairs(A.StateFields) do result[field[1]]=values[i] end
    return result
end

