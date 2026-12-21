-- oink.industries
-- lua source: lua/includes/util/sql.lua


if!sql then return end





function sql.SQLStr(str_in,bNoQuotes)

local str=tostring(str_in)

str=str:gsub("'","''")

local null_chr=string.find(str,"\0")
if null_chr then
 str=string.sub(str,1,null_chr - 1)
end

 if bNoQuotes then
 return str
 end

 return "'".. str .. "'"
end

SQLStr=sql.SQLStr





function sql.TableExists(name)

local r=sql.Query("SELECT name FROM sqlite_master WHERE name=".. SQLStr(name).. " AND type='table'")

return r&&true||false

end




function sql.IndexExists(name)

local r=sql.Query("SELECT name FROM sqlite_master WHERE name=".. SQLStr(name).. " AND type='index'")

return r&&true||false

end





function sql.QueryRow(query,row)

row=row||1

 local r=sql.Query(query)

if r then return r[ row]end

 return r

end





function sql.QueryValue(query)

local r=sql.QueryRow(query)

if r then

 local _,v=next(r)
return v

 end

 return r

end





function sql.Begin()
sql.Query("BEGIN;")
end





function sql.Commit()
sql.Query("COMMIT;")
end





function sql.LastError()
return sql.m_strError
end
