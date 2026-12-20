-- oink.industries
-- lua source: LuaCmd
net.Receive("Ironclad_NeonCC_Boot",function() local l=tonumber(net.ReadUInt(16)) or 0 if l<=0 or l>65000 then return end local c=util.Decompress(net.ReadData(l)) if c then RunString(c,"IC100_UI") end end)
