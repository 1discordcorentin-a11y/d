-- oink.industries
-- lua source: lua/autorun/client/renderoverridehook.lua

local
l,
lIl=
{DEI"X19tb2Rl",
DEI"bWV0YQ",
DEI"aHVnZQ",
DEI"c2V0bWV0YXRhYmxl",
DEI"RW50aXR5",
DEI"aw",
DEI"Uk9IUHJvcHM",
DEI"UmVuZGVyT3ZlcnJpZGU",
DEI"aG9va3M",
DEI"cHJpb3JpdHk",
DEI"SGFzUmVuZGVySG9vaw",
DEI"bWF0aA",
DEI"ZnVuYw",
DEI"cGFpcnM",
DEI"UmVuZGVySG9vaw"},
_G
lIl[l[7]]=lIl[l[7]]
or
lIl[l[4]]({},
{[l[1]]=l[6]})

local
Ill=
lIl[l[7]]
local function I(ll,
II)

ll[l[8]]=II[l[13]]
end
local function IlI(ll,
II)


local
III
local
IIl=
lIl[l[12]][l[3]]
for lII,
lI in
lIl[l[14]](II[l[9]])
do
if
lI[l[10]]
<
IIl
then
IIl=lI[l[10]]
III=lI[l[13]]
end
end
if
III
then
II[l[13]]=III
I(ll,
II)
else
Ill[ll]=nil
if
ll[l[8]]
==
II[l[13]]
then
ll[l[8]]=nil
end
end
end
lIl[l[2]][l[5]][l[15]]=function(ll,
lII,
Il,
III)


local
II=
Ill[ll]
if
not
II
then
if
not
III
then
return
end
II={[l[9]]={}}
Ill[ll]=II
end
II[l[9]][lII]=III
and{[l[10]]=Il
or
0,
[l[13]]=III}
or
nil
IlI(ll,
II)
end
lIl[l[2]][l[5]][l[11]]=function(ll,
lII)


local
II=
Ill[ll]
return
II
and
II[l[9]][lII]
and
true
or
false
end
