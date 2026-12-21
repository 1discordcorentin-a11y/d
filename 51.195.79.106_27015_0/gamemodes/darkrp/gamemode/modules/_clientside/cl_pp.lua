-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/_clientside/cl_pp.lua

local
lIl,
I=
_G,
{DEI"UG9zdERyYXdUcmFuc2x1Y2VudFJlbmRlcmFibGVz",
DEI"UmVhbFRpbWU",
DEI"aG9vaw",
DEI"bmV0",
DEI"Y29sb3Jfd2hpdGU",
DEI"bWF0aA",
DEI"cGFpcnM",
DEI"Q3VyVGltZQ",
DEI"QWRk",
DEI"VmVjdG9yUmFuZA",
DEI"UmVhZEludA",
DEI"RHJhd0JlYW0",
DEI"Y2FibGUvYmx1ZV9lbGVj",
DEI"TWF0ZXJpYWw",
DEI"cmVuZGVy",
DEI"UmVjZWl2ZQ",
DEI"U2V0TWF0ZXJpYWw",
DEI"TGlnaHRuaW5n",
DEI"VmVjdG9y",
DEI"b2Zm",
DEI"dGFibGU",
DEI"cmFuZGdlbg",
DEI"aW5zZXJ0",
DEI"UmVhZFZlY3Rvcg",
DEI"RHJhd0xpZ2h0bmluZ3M",
DEI"dmVjdG9yX3Vw"}

local
Il=
lIl[I[14]](I[13])
local function lI(III,
IIII)


local
lll=
lIl[I[19]]()
lIl[I[15]][I[17]](Il)

local
IIl=
lIl[I[6]][I[22]]:seed(IIII)
for IlI=1,
20
do
lIl[I[20]]=lIl[I[10]]()
*
256*
lIl[I[19]](1,
1,
0)
lIl[I[20]]=lIl[I[20]]
+
lIl[I[19]](lIl[I[2]]()
*
10%
1,
-
lIl[I[2]]()
*
10%
1,
lIl[I[2]]()
*
10%
1)
*
8
local
Ill=
III+
lIl[I[26]]
*
(IlI-
1)

*
500+
lll
local
ll=
III+
lIl[I[26]]
*
IlI*
500+
lIl[I[20]]
lIl[I[15]][I[12]](Ill,
ll,
64,
0,
1,
lIl[I[5]])
lll=lIl[I[20]]
end
lIl[I[6]][I[22]]:setState(IIl)
end
local
II=
{}
lIl[I[3]][I[9]](I[1],
I[25],
function(llI,
IIIl)

if
llI
or
IIIl
then
return
end
for lII,
l in
lIl[I[7]](II)
do
if
l[3]
+
0.2<=
lIl[I[8]]()
then
II[lII]=nil
else
lI(l[1],
l[2])
end
end
end)
lIl[I[4]][I[16]](I[18],
function()

lIl[I[21]][I[23]](II,
{lIl[I[4]][I[24]](),
lIl[I[4]][I[11]](32),
lIl[I[8]]()})
end)
