-- oink.industries
-- lua source: addons/starfallex/lua/starfall/libs_cl/sql.lua
local checkluatype=SF.CheckLuaType

SF.Permissions.registerPrivilege("sql","Perform actions on the local SQLite database.","Allows users to perform actions on the local SQLite database.",{client={default=1}})





SF.RegisterLibrary("sql")


return function(instance)
local checkpermission=instance.player~=SF.Superuser&&SF.Permissions.check||function()end

local sql_library=instance.Libraries.sql




function sql_library.query(query)
checkpermission(instance,nil,"sql")
checkluatype(query,TYPE_STRING)

local query=sql.Query(query)

if query==false then
 SF.Throw("Error running query: ".. sql.LastError(),2)
end
 return query
end




function sql_library.tableExists(tabname)
checkpermission(instance,nil,"sql")
checkluatype(tabname,TYPE_STRING)

return sql.TableExists(tabname)
end




function sql_library.tableRemove(tabname)
checkpermission(instance,nil,"sql")
checkluatype(tabname,TYPE_STRING)

if!sql.TableExists(tabname)then return false end
 sql.Query("DROP TABLE ".. tabname)
return true
end





function sql_library.SQLStr(str,bNoQuotes)
checkpermission(instance,nil,"sql")
checkluatype(str,TYPE_STRING)
checkluatype(bNoQuotes,TYPE_BOOL)

return sql.SQLStr(str,bNoQuotes)
end

end
