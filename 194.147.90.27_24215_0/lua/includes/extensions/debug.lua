-- oink.industries
-- lua source: lua/includes/extensions/debug.lua

if!debug then return end





















function debug.Trace()

local level=1

 Msg("\nTrace:\n")

while true do

 local info=debug.getinfo(level,"Sln")
if!info then break end

 if(info.what)=="C"then

 Msg(string.format("\t%i: C function\t\"%s\"\n",level,info.name))

else

 Msg(string.format("\t%i: Line %d\t\"%s\"\t\t%s\n",level,info.currentline,info.name,info.short_src))

end

 level=level+1

 end

 Msg("\n")

end
