-- oink.industries
-- lua source: addons/starfallex/lua/starfall/libs_sh/table.lua

local dgetmeta=debug.getmetatable





SF.RegisterLibrary("table")

return function(instance)

local table_library=instance.Libraries.table






table_library.add=table.Add





function table_library.address(target)
return string.format("%p",target)
end






table_library.clearKeys=table.ClearKeys





table_library.collapseKeyValue=table.CollapseKeyValue








table_library.concat=table.concat





table_library.copyFromTo=table.CopyFromTo





table_library.count=table.Count




table_library.empty=table.Empty






table_library.forceInsert=table.ForceInsert





table_library.getKeys=table.GetKeys





table_library.getWinningKey=table.GetWinningKey






table_library.hasValue=table.HasValue





table_library.isEmpty=table.IsEmpty






table_library.inherit=table.Inherit







table_library.insert=function(a,b,c)if c~=nil then b=math.Clamp(b,1,2^31-1)return table.insert(a,b,c)else return table.insert(a,b)end end





table_library.isSequential=table.IsSequential






table_library.keyFromValue=table.KeyFromValue






table_library.keysFromValue=table.KeysFromValue





table_library.lowerKeyNames=table.LowerKeyNames





table_library.maxn=table.maxn






table_library.random=table.Random






table_library.remove=table.remove






table_library.removeByValue=table.RemoveByValue





table_library.reverse=table.Reverse




table_library.shuffle=table.Shuffle





function table_library.sort(tbl,sorter)
if debug.getinfo(128)then error("stack overflow")end
 return table.sort(tbl,sorter)
end





table_library.sortByKey=table.SortByKey






table_library.sortByMember=table.SortByMember





table_library.sortDesc=table.SortDesc







table_library.toString=table.ToString






function table_library.copy(tbl,lookup_table)
if tbl==nil then return nil end

 local meta=dgetmeta(tbl)
if meta&&instance.object_unwrappers[meta]then return tbl end
 local copy={}
setmetatable(copy,meta)
for i,v in pairs(tbl)do
 if!istable(v)then
 copy[ i]=v
 else
 lookup_table=lookup_table||{}
lookup_table[ tbl]=copy
 if lookup_table[ v]then
 copy[ i]=lookup_table[ v]
else
 copy[ i]=table_library.copy(v,lookup_table)
end
 end
 end
 return copy
end






function table_library.merge(dest,source)

for k,v in pairs(source)do
 if istable(v)&&istable(dest[ k])&&!instance.IsSFType(v)&&!instance.IsSFType(dest[ k])then
 table_library.merge(dest[ k],v)
else
 dest[ k]=v
 end
 end

 return dest

end

end
