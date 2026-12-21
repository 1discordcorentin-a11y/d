-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/_clientside/cl_dx.lua

local
lI,
ll=
{DEI"U2V0U3ViTWF0ZXJpYWw",
DEI"bnVtYmVyT2ZNYXRlcmlhbHM",
DEI"TmV0d29ya0VudGl0eUNyZWF0ZWQ",
DEI"QWRk",
DEI"aG9vaw",
DEI"Q29uZmln",
DEI"bnVsbA",
DEI"UmVuZGVySG9vaw",
DEI"R2V0UG9z",
DEI"SXNDYXI",
DEI"RXllUG9z",
DEI"R2V0TWF0ZXJpYWxz",
DEI"RHJhd01vZGVs",
DEI"Y2FyX2xvZHM",
DEI"RGFya1JQ",
DEI"Y2FyTG9kc0FwcGxpZWQ"},
_G
if
not
ll[lI[15]][lI[6]][lI[14]]
then
return
end
local
I=
2500^
2
local function Il(III)

if
III[lI[9]](III):DistToSqr(ll[lI[11]]())
<
I
then
if
III[lI[16]]
then
for II=15,
III[lI[2]]
-
1
do
III[lI[1]](III,
II,
nil)
end
III[lI[16]]=false
end
else
if
not
III[lI[16]]
then
for II=15,
III[lI[2]]
-
1
do
III[lI[1]](III,
II,
lI[7])
end
III[lI[16]]=true
end
end
III[lI[13]](III)
end
ll[lI[5]][lI[4]](lI[3],
lI[14],
function(l)

if
l[lI[10]](l)
then
l[lI[2]]=#
l[lI[12]](l)
l[lI[8]](l,
lI[14],
0,
Il)
end
end)
