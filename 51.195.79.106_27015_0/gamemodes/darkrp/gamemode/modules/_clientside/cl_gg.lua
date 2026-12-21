-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/_clientside/cl_gg.lua

local
lI,
IIl=
_G,
{DEI"R2V0QWxs",
DEI"R2V0TldJbnQ",
DEI"RGFya1JQR3JvdXBDaGF0cw",
DEI"Z2V0UmFkaW9NYXRlcw",
DEI"R0FNRU1PREU",
DEI"aXBhaXJz",
DEI"bmV4dA",
DEI"aGFzUmFkaW9Hcm91cA",
DEI"cmFkaW9jaGFubmVs",
DEI"cGxheWVy"}
lI[IIl[4]]=function(III)


local
ll=
III[IIl[2]](III,
IIl[9])

local
Il=
{}
if
ll>
0
then
for l,
II in
lI[IIl[6]](lI[IIl[10]][IIl[1]]())
do
if
II[IIl[2]](II,
IIl[9])
==
ll
then
Il[II]=true
end
end
else
for l,
I in
lI[IIl[7]],

lI[IIl[5]][IIl[3]]
do
if
I(III)
then
for l,
II in
lI[IIl[6]](lI[IIl[10]][IIl[1]]())
do
if
I(II)
and
II[IIl[2]](II,
IIl[9])
==
0
then
Il[II]=true
end
end
break
end
end
end
return
Il
end
lI[IIl[8]]=function(III)

for l,
I in
lI[IIl[7]],

lI[IIl[5]][IIl[3]]
do
if
I(III)
then
return
true
end
end
end
