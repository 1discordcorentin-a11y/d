-- oink.industries
-- lua source: addons/starfallex/lua/starfall/libs_sh/json.lua
local util=util

local max_json=CreateConVar("sf_json_maxsize",16,FCVAR_ARCHIVE,"The max megabytes of json data able to be encoded/decoded.")





SF.RegisterLibrary("json")


return function(instance)
local json_library=instance.Libraries.json

local function CheckCyclic(tbl,parents)
parents[tbl]=true
 for _,v in pairs(tbl)do
 if type(v)=="table"then
 if parents[v]then SF.Throw("Cannot encode a table with cyclic references",2)end
 CheckCyclic(v,parents)
end
 end
 parents[tbl]=nil
end




function json_library.encode(tbl,prettyPrint)
SF.CheckLuaType(tbl,TYPE_TABLE)
if#SF.TableToString(tbl,instance)>max_json:GetInt()*1e6 then SF.Throw("Input table data size exceeds max allowed!",2)end
 CheckCyclic(tbl,{})

return util.TableToJSON(instance.Unsanitize(tbl),prettyPrint)
end





function json_library.decode(s,ignoreConversions)
SF.CheckLuaType(s,TYPE_STRING)
if#s>max_json:GetInt()*1e6 then SF.Throw("Input json data exceeds max allowed!",2)end
 return instance.Sanitize(util.JSONToTable(s,false,ignoreConversions))
end

end
