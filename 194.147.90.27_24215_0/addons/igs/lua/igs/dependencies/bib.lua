-- oink.industries
-- lua source: addons/igs/lua/igs/dependencies/bib.lua
bib=bib||{}

function bib.set(key,value)
sql.Query([[
		REPLACE INTO `bib`(`key`,`value`)
		VALUES (]].. sql.SQLStr(key).. ",".. sql.SQLStr(value).. [[)
	]])
end

function bib.get(key,fallback)
return sql.QueryValue([[
		SELECT `value`
		FROM `bib`
		WHERE `key` = ]].. sql.SQLStr(key)
)||fallback
end

function bib.delete(key)
sql.Query([[
		DELETE FROM `bib`
		WHERE `key` = ]].. sql.SQLStr(key)
)
end

function bib.getAll()
local t=sql.Query([[
		SELECT `key`,`value`
		FROM `bib`
	]])||{}

local kv={}
for _,v in ipairs(t)do
 kv[v.key]=v.value
 end

 return kv
end

function bib.reset()
sql.Query([[
		DELETE FROM `bib`
	]])
end

sql.Query([[
	CREATE TABLE IF NOT EXISTS `bib` (
		`key`   TEXT NOT NULL UNIQUE,
		`value` TEXT,
		PRIMARY KEY(key)
	);
]])








function bib.getBool(k,bFallback)
local v=bib.get(k)
if v==nil then
 return bFallback
 end

 return v=="t"
end

function bib.setBool(k,b)
bib.set(k,b&&"t"||"f")
end












function bib.getNum(k,iFallback)
return tonumber(bib.get(k,iFallback))
end

function bib.setNum(k,i)
bib.set(k,i)
end

function bib.increment(k,i_)
local i=bib.getNum(k,0)+(i_||1)
bib.setNum(k,i)
return i
end
