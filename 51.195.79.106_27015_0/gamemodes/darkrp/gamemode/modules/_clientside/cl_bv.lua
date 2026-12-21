-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/_clientside/cl_bv.lua

local
Il,
l=
{DEI"U3RvY2tTZXR0aW5ncw",
DEI"UGxheWVy",
DEI"X3N0b2Nr",
DEI"U3RvY2s",
DEI"TG9jYWxQbGF5ZXI",
DEI"c3RvY2s",
DEI"Y2xhc3M",
DEI"SXNFbXB0eQ",
DEI"bmV4dFJlc3RvY2s",
DEI"X19pbmRleA",
DEI"ZGFya3Jw",
DEI"c2V0bWV0YXRhYmxl",
DEI"bWF4c3RvY2s",
DEI"X25leHRSZXN0b2NrX3Q",
DEI"bWV0YQ"},
_G
local
IlI=
{}

local
II=
{[Il[6]]=function(ll)

return
l[Il[5]]():GetNWInt(ll[Il[7]]
..
Il[3],
l[Il[11]][Il[1]][ll[Il[7]]][Il[13]])
end,
[Il[9]]=function(ll)

return
l[Il[5]]():GetNWFloat(ll[Il[7]]
..
Il[14])
end,
[Il[13]]=function(ll)

return
l[Il[11]][Il[1]][ll[Il[7]]][Il[13]]
end}

local
I=
{[Il[8]]=function(ll)

return
ll[Il[6]]
<=
0
end}

local
IIl=
{[Il[10]]=function(ll,
lI)

return
I[lI]
or
II[lI]
and
II[lI](ll)
end}
l[Il[11]][Il[4]]=function(III)

if
not
IlI[III]
then
IlI[III]=l[Il[12]]({[Il[7]]=III},
IIl)
end
return
IlI[III]
end
l[Il[15]][Il[2]][Il[4]]=function(ll,
III)

if
ll~=
l[Il[5]]()
then
return
end
return
l[Il[11]][Il[4]](III)
end
