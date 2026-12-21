-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/_clientside/cl_uo.lua

local
lI,
l=
{DEI"TG9hZFNldHRpbmdz",
DEI"U0VSVkVS",
DEI"Y29uc3RydWN0b3I",
DEI"bmV0",
DEI"R2V0UHJvZml0",
DEI"R2V0UG9z",
DEI"ZW50",
DEI"R2V0T3duZXI",
DEI"QW5nbGU",
DEI"eQ",
DEI"U2V0UHJvZml0",
DEI"R2V0VGVhbQ",
DEI"cmVzb3VyY2Vz",
DEI"c2hvcC5zZXRwcm9maXQ",
DEI"cHJvZml0",
DEI"V3JpdGVOZXQ",
DEI"Y2xhc3M",
DEI"UmVhZEVudGl0eQ",
DEI"TG9jYWxUb1dvcmxk",
DEI"U2hvcA",
DEI"UmVhZE5ldA",
DEI"Q0xJRU5U",
DEI"R2V0QW5nbGVz",
DEI"V3JpdGVFbnRpdHk",
DEI"Qmx1ZUNvbW1hbmQ",
DEI"ZGFya3Jw",
DEI"R2V0UmVzb3VyY2Vz"},
_G
l[lI[26]][lI[20]]=l[lI[17]]()
l[lI[26]][lI[20]][lI[3]]=function(II,
Il)

II[lI[7]]=Il
if
l[lI[2]]
then
II[lI[11]](II,
30,
false)
II[lI[1]](II)
end
end
l[lI[26]][lI[20]][lI[8]]=function(II)

return
II[lI[7]]
end
l[lI[26]][lI[20]][lI[12]]=function(II)

return
II[lI[7]]:IsPlayer()
and
II[lI[7]]:Team()
or
II[lI[7]]:GetTeam()
end
l[lI[26]][lI[20]][lI[5]]=function(II)

return
II[lI[7]]:IsPlayer()
and(II[lI[7]]:getDarkRPVar(lI[15])
or
0)

or
II[lI[7]]:GetProfit()
end
l[lI[26]][lI[20]][lI[27]]=function(II)

return
II[lI[7]]:getDarkRPVar(lI[13])
or
0
end
l[lI[26]][lI[20]][lI[6]]=function(II)

return
II[lI[7]]:GetPos()
end
l[lI[26]][lI[20]][lI[23]]=function(II)

return
II[lI[7]]:IsPlayer()
and
l[lI[9]](0,
II[lI[7]]:EyeAngles()[lI[10]],
0)
or
II[lI[7]]:GetAngles()
end
l[lI[26]][lI[20]][lI[19]]=function(II,
...)

return
II[lI[7]]:LocalToWorld(...)
end
l[lI[26]][lI[20]][lI[16]]=function(II)

l[lI[4]][lI[24]](II[lI[7]])
end
l[lI[26]][lI[20]][lI[21]]=function(II)

return
l[lI[4]][lI[18]]()
end
if
l[lI[22]]
then
l[lI[26]][lI[20]][lI[11]]=function(II,
I)

l[lI[25]](lI[14],
I)
end
end
