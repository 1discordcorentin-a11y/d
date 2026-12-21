-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/_clientside/cl_id.lua

local
Il,
IIIII=
{DEI"bG9jYWxpemVk",
DEI"cg",
DEI"U2V0TWF0ZXJpYWw",
DEI"c2NlbmU",
DEI"VmVjdG9yUmFuZA",
DEI"Y29udGV4dA",
DEI"bnhzaG9w",
DEI"cGhhc2U",
DEI"QW5nbGU",
DEI"c2l6ZQ",
DEI"bGlnaHRz",
DEI"bm93b3JsZA",
DEI"UmVnaXN0ZXJDb21wb25lbnQ",
DEI"aGlkZW54c2hvcA",
DEI"cA",
DEI"ZGVmYXVsdA",
DEI"bGlnaHRJZHM",
DEI"dHJhbnNmb3Jt",
DEI"aXBhaXJz",
DEI"b3duZWRIYXRz",
DEI"YW5nbGVfemVybw",
DEI"R2V0SGFuZGxl",
DEI"RGllVGltZQ",
DEI"Y29sb3I",
DEI"c2lu",
DEI"",
DEI"bWFuaXB1bGF0aW9uT2Zmc2V0",
DEI"SXNNYW5pcHVsYXRpbmc",
DEI"U2V0TldTdHJpbmc",
DEI"R2V0TldTdHJpbmc",
DEI"dmVjdG9yX29yaWdpbg",
DEI"cGFpcnM",
DEI"TG9jYWxUb1dvcmxk",
DEI"dHlwZQ",
DEI"YnJpZ2h0bmVzcw",
DEI"Y29sb3Jfd2hpdGU",
DEI"TWF0ZXJpYWw",
DEI"U2l6ZQ",
DEI"b3NjaWxsYXRpb24",
DEI"ZGF0YQ",
DEI"ZGFya3Jw",
DEI"RXhwaXJlTGlnaHQ",
DEI"d2VhcmFibGVz",
DEI"bmV4dEhhdENoZWNr",
DEI"bG9jYWxl",
DEI"R2V0Q29tcG9uZW50",
DEI"cmVuZGVy",
DEI"bW9kZWw",
DEI"UmVtb3ZlSGF0cw",
DEI"QnJpZ2h0bmVzcw",
DEI"R2V0VXA",
DEI"ZW50aXR5",
DEI"cGVyaW9k",
DEI"SW5pdGlhbGl6ZQ",
DEI"bWFuaXB1bGF0aW5n",
DEI"eQ",
DEI"bWF4",
DEI"c2xvdHM",
DEI"U2NlbmU",
DEI"RHJhd1Nwcml0ZQ",
DEI"Y2xhc3M",
DEI"c3R5bGU",
DEI"UG9z",
DEI"YXBwbGllZA",
DEI"R2V0T2Zmc2V0",
DEI"b3JkZXI",
DEI"VGhpbms",
DEI"R2V0VGltZQ",
DEI"ZHJhd0hhdA",
DEI"bWF0ZXJpYWw",
DEI"R2V0Tm9EcmF3",
DEI"VXBkYXRl",
DEI"U2NlbmVDb21wb25lbnQ",
DEI"cG9z",
DEI"Q29sb3I",
DEI"YXBwZWFyYW5jZQ",
DEI"c3ByaXRlcy9saWdodF9pZ25vcmV6",
DEI"U2V0U3ViTWF0ZXJpYWw",
DEI"Yg",
DEI"QWxsb2NhdGVMaWdodElk",
DEI"Zw",
DEI"RHJhdw",
DEI"YW5nbGVz",
DEI"cG9zaXRpb24",
DEI"bnhfd2Vhcl8",
DEI"U3R5bGU",
DEI"YWN0aXZlTGlnaHRz",
DEI"c3VibWF0ZXJpYWxz",
DEI"bWF0aA",
DEI"UmVtb3Zl",
DEI"SXNWYWxpZA",
DEI"c3ByaXRl",
DEI"Q1NIYXRz",
DEI"c3BlZWQ",
DEI"YmVhY29ucw",
DEI"Q3VyVGltZQ",
DEI"dGFibGU",
DEI"RHluYW1pY0xpZ2h0"},
_G
local
IlI=
IIIII[Il[41]][Il[59]]

local
Illl=
IIIII[Il[61]](IIIII[Il[41]][Il[73]])

local
IlIll=
IIIII[Il[61]](IIIII[Il[41]][Il[73]])

local
IIlIl=
IIIII[Il[61]](IIIII[Il[41]][Il[73]])

local
lIIl=
IIIII[Il[61]](IIIII[Il[41]][Il[73]])
local function IIlll(l)


local
IIIll=
l[Il[52]]:GetComponent(Il[48])
return
IIIll
and
IIIll[Il[22]](IIIll)
end
Illl[Il[54]]=function(III)

III[Il[64]]={}
III[Il[72]](III)
end
Illl[Il[72]]=function(III)


local
IllI=
IIlll(III)
if
not
IIIII[Il[91]](IllI)
then
return
end
local
IIIl=
III[Il[52]][Il[4]][Il[6]]

local
lIII=
IIIl
and
IIIl[Il[45]]

local
IllII=
III[Il[40]][Il[88]]
or{}
for I in
IIIII[Il[32]](III[Il[64]])
do
if
IllII[I]
==
nil
then
IllI[Il[78]](IllI,
I)
III[Il[64]][I]=nil
end
end
for I,
llI in
IIIII[Il[32]](IllII)
do
local
IIIIl=
llI
if
IIIII[Il[34]](llI)
==
Il[97]
then
IIIIl=lIII
and
llI[Il[1]]
and
llI[Il[1]][lIII]
or
llI[Il[16]]
end
IllI[Il[78]](IllI,
I,
IIIIl)
III[Il[64]][I]=IIIIl
end
end
IlIll[Il[54]]=function(III)

III[Il[20]]={}
III[Il[58]]={}
III[Il[72]](III)
end
IlIll[Il[49]]=function(III)


local
IllI=
IIlll(III)

local
IlII=
false
for IIll in
IIIII[Il[32]](III[Il[20]]
or{})
do
if
IIIII[Il[91]](IllI)
and
IllI[Il[93]]
then
for IIl,
IIlII in
IIIII[Il[32]](IllI[Il[93]])
do
if
IIlII==
IIll
then
IllI[Il[93]][IIl]=nil
end
end
end
if
IIIII[Il[91]](IIll)
then
IIll[Il[90]](IIll)
end
III[Il[20]][IIll]=nil
IlII=true
end
if
IlII
and
IIIII[Il[91]](IllI)
then
IllI[Il[44]]=nil
end
end
IlIll[Il[72]]=function(III)


local
IllI=
IIlll(III)
if
not
IIIII[Il[91]](IllI)
then
return
end
if
IIIII[Il[7]][Il[14]]
or
IllI[Il[71]](IllI)
then
III[Il[49]](III)
return
end
local
lIl=
III[Il[40]][Il[58]]
or{}

local
lII=
false
for IIl,
lll in
IIIII[Il[32]](III[Il[58]])
do
if
lIl[IIl]
==
nil
then
if
IllI[Il[30]](IllI,
Il[85]
..
IIl)
==
lll
then
IllI[Il[29]](IllI,
Il[85]
..
IIl,
Il[26])
end
III[Il[58]][IIl]=nil
lII=true
end
end
for IIl,
Ill in
IIIII[Il[32]](lIl)
do
if
IllI[Il[30]](IllI,
Il[85]
..
IIl)
~=
Ill
then
IllI[Il[29]](IllI,
Il[85]
..
IIl,
Ill)
lII=true
end
III[Il[58]][IIl]=Ill
end
if
lII
then
IllI[Il[44]]=nil
end
end
IlIll[Il[67]]=function(III)

III[Il[72]](III)
end
IlIll[Il[82]]=function(III)


local
IllI=
IIlll(III)
if
not
IIIII[Il[91]](IllI)
then
return
end
if
IIIII[Il[7]][Il[14]]
or
IllI[Il[71]](IllI)
then
III[Il[49]](III)
return
end
local
IlIIl=
{}
for II,
IIll in
IIIII[Il[32]](IllI[Il[93]]
or{})
do
IlIIl[IIll]=true
end
IIIII[Il[7]][Il[69]](IllI,
IllI,
true,
true)
for II,
IIll in
IIIII[Il[32]](IllI[Il[93]]
or{})
do
if
not
IlIIl[IIll]
then
III[Il[20]][IIll]=true
end
end
for IIll in
IIIII[Il[32]](III[Il[20]])
do
if
not
IIIII[Il[91]](IIll)
then
III[Il[20]][IIll]=nil
end
end
end
IlIll[Il[90]]=function(III)

III[Il[49]](III)

local
IllI=
IIlll(III)
if
not
IIIII[Il[91]](IllI)
then
return
end
for IIl,
Ill in
IIIII[Il[32]](III[Il[58]]
or{})
do
if
IllI[Il[30]](IllI,
Il[85]
..
IIl)
==
Ill
then
IllI[Il[29]](IllI,
Il[85]
..
IIl,
Il[26])
end
end
IllI[Il[44]]=nil
end
IIlIl[Il[28]]=function(III)


local
llll=
III[Il[52]]

local
IIIl=
llll[Il[4]][Il[6]]

local
lllI=
IIIl
and
IIIl[Il[55]]

local
IlIlI=
llll[Il[46]](llll,
Il[18])
return
lllI~=
nil
and(lllI==
llll[Il[40]]
or
lllI==
III[Il[40]]
or
IlIlI
and
lllI==
IlIlI[Il[40]])

end
IIlIl[Il[65]]=function(III)

if
III[Il[28]](III)
then
local
IIllI=
III[Il[52]][Il[4]][Il[6]][Il[27]]
if
IIllI
then
return
IIllI[Il[84]],

IIllI[Il[83]]
end
return
IIIII[Il[31]],

IIIII[Il[21]]
end
local
lI=
IIIII[Il[89]][Il[25]](III[Il[52]][Il[4]]:GetTime()
*
(III[Il[40]][Il[94]]
or
1)

+
(III[Il[40]][Il[8]]
or
0)
)

local
lIll=
III[Il[40]][Il[84]]
or
IIIII[Il[31]]

local
llII=
III[Il[40]][Il[83]]
or
IIIII[Il[21]]
return
lIll*
lI,

IIIII[Il[9]](llII[Il[15]]
*
lI,
llII[Il[56]]
*
lI,
llII[Il[2]]
*
lI)
end
IIlIl[Il[67]]=function(III)

if
III[Il[28]](III)
and
not
III[Il[52]][Il[4]][Il[6]][Il[27]]
then
return
end
III[Il[52]]:UpdateSpatial()
end
lIIl[Il[54]]=function(III)

III[Il[17]]={}
III[Il[87]]={}
III[Il[72]](III)
end
lIIl[Il[42]]=function(III,
I)

if
not
III[Il[87]]
or
not
III[Il[87]][I]
then
return
end
local
IIlI=
IIIII[Il[98]](III[Il[17]][I])
if
IIlI
then
IIlI[Il[23]]=IIIII[Il[96]]()
-
1
end
III[Il[87]][I]=nil
end
lIIl[Il[72]]=function(III)

III[Il[70]]=IIIII[Il[37]](III[Il[40]][Il[92]]
or
Il[77])
for I in
IIIII[Il[32]](III[Il[17]])
do
if
not(III[Il[40]][Il[11]]
and
III[Il[40]][Il[11]][I])

then
III[Il[42]](III,
I)
III[Il[17]][I]=nil
end
end
end
lIIl[Il[82]]=function(III)


local
IllI=
IIlll(III)
if
not
IIIII[Il[91]](IllI)
then
return
end
local
lIlI=
III[Il[52]][Il[4]]

local
ll=
IIIII[Il[89]][Il[57]](III[Il[40]][Il[53]]
or.25,
.001)

local
IIIlI=
lIlI[Il[68]](lIlI)
%
(ll*
2)

<
ll
and
1
or
0
local
IlIl=
IllI[Il[51]](IllI)
IIIII[Il[47]][Il[3]](III[Il[70]])
for I,
IIII in
IIIII[Il[19]](III[Il[40]][Il[11]]
or{})
do
if
IIII[Il[74]]
and(IIII[Il[66]]
==
nil
or
IIIlI==
IIII[Il[66]])

then
local
IlIII=
IIII[Il[24]]
or
IIIII[Il[36]]

local
llIl=
IllI[Il[33]](IllI,
IIII[Il[74]])
if
not
III[Il[17]][I]
then
III[Il[17]][I]=lIlI[Il[80]](lIlI)
end
local
IIlI=
IIIII[Il[98]](III[Il[17]][I])
if
IIlI
then
IIlI[Il[63]]=llIl
IIlI[Il[38]]=III[Il[40]][Il[10]]
or
300
IIlI[Il[23]]=IIIII[Il[96]]()
+
ll
IIlI[Il[2]]=IlIII[Il[2]]
IIlI[Il[81]]=IlIII[Il[81]]
IIlI[Il[79]]=IlIII[Il[79]]
IIlI[Il[50]]=III[Il[40]][Il[35]]
or
6
IIlI[Il[86]]=III[Il[40]][Il[62]]
or
5
IIlI[Il[12]]=true
III[Il[87]][I]=true
end
IIIII[Il[47]][Il[60]](llIl+
IlIl+
IIIII[Il[5]](),
32,
32,
IlIII)
IIIII[Il[47]][Il[60]](llIl+
IlIl+
IIIII[Il[5]](),
32,
32,
IIIII[Il[75]](255,
255,
255,
127))
IIIII[Il[47]][Il[60]](llIl,
512,
512,
IIIII[Il[75]](IlIII[Il[2]],
IlIII[Il[81]],
IlIII[Il[79]],
5))
IIIII[Il[47]][Il[60]](llIl,
1024,
1024,
IIIII[Il[75]](IlIII[Il[2]],
IlIII[Il[81]],
IlIII[Il[79]],
1))
else
III[Il[42]](III,
I)
end
end
end
lIIl[Il[90]]=function(III)

for I in
IIIII[Il[32]](III[Il[17]]
or{})
do
III[Il[42]](III,
I)
end
III[Il[17]]={}
end
IlI[Il[13]](Il[76],
Illl)
IlI[Il[13]](Il[43],
IlIll)
IlI[Il[13]](Il[39],
IIlIl)
IlI[Il[13]](Il[95],
lIIl)
