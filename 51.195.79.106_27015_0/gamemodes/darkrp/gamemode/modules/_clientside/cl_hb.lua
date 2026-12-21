-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/_clientside/cl_hb.lua

local
IIIl,
IlII=
_G,
{DEI"SGVhZGVy",
DEI"c3Bhd25tZW51",
DEI"U2V0VGV4dENvbG9y",
DEI"SXRlbXM",
DEI"bm9saW1pdHM",
DEI"Q3JlYXRlQ29uVmFy",
DEI"SXRlbU5hbWU",
DEI"ZGFya3JwIHJlc3RyaWN0aW9ucw",
DEI"cG5sQ2FudmFz",
DEI"UmVsb2FkRXZlcnl0aGluZw",
DEI"dG9vbHNfZXh0cmFfYWxsb3c",
DEI"Z19TcGF3bk1lbnU",
DEI"U2V0Qm9vbA",
DEI"YmFja2lwYWlycw",
DEI"V2lyZVRvb2xQYW5lbA",
DEI"QWRkQ2hhbmdlQ2FsbGJhY2s",
DEI"R2V0Q2hpbGRyZW4",
DEI"Y2xfZHJhd3NwYXduZWZmZWN0",
DEI"Q29weQ",
DEI"TG9hZFRvb2xzRnJvbVRhYmxl",
DEI"R2V0TmFtZQ",
DEI"Q29sb3I",
DEI"cGFpcnM",
DEI"R0FNRU1PREU",
DEI"dGFibGU",
DEI"aXBhaXJz",
DEI"TGlzdA",
DEI"dG9vbHNfZXh0cmE",
DEI"cmF5",
DEI"TmFtZQ",
DEI"Y3ZhcnM",
DEI"cmVtb3Zl",
DEI"SGFzQWNjZXNz",
DEI"R2V0Qm9vbA",
DEI"VG9vbFBhbmVscw",
DEI"MQ",
DEI"R2V0VG9vbHM",
DEI"VG9vbFBhbmVs",
DEI"T3JpZ2luYWxUb29sVGFibGU",
DEI"aG9vaw",
DEI"RGFya1JQLkZvcmNlU3Bhd25FZmZlY3Q",
DEI"V2hldGhlciB0byBkcmF3IHRoZSBzcGF3biBlZmZlY3Qgd2hlbiBzcGF3bmluZyBvYmplY3RzLg",
DEI"dG9vbHM",
DEI"VG9vbE1lbnU",
DEI"QWRk",
DEI"RkNWQVJfQVJDSElWRQ",
DEI"UmF5VXBkYXRlUmFuaw",
DEI"cmVzdHJpY3Rpb25z"}

local
Ill=
IIIl[IlII[6]](IlII[18],
IlII[36],
IIIl[IlII[46]],
IlII[42])
local function l()

if
not
Ill[IlII[34]](Ill)
then
Ill[IlII[13]](Ill,
true)
end
end
IIIl[IlII[31]][IlII[16]](IlII[18],
l,
IlII[41])
l()
if
not
IIIl[IlII[29]]
then
return
end
IIIl[IlII[40]][IlII[45]](IlII[47],
IlII[8],
function()


local
lII=
IIIl[IlII[24]][IlII[48]]

local
IIlI=
IIIl[IlII[29]][IlII[33]](IlII[5])

local
llI=
IIIl[IlII[29]][IlII[33]](IlII[28])

local
II=
IIIl[IlII[25]][IlII[19]](IIIl[IlII[2]][IlII[37]]())
for IlI,
IIII in
IIIl[IlII[26]](II)
do
for ll,
IIl in
IIIl[IlII[14]](IIII[IlII[4]])
do
for lI,
Il in
IIIl[IlII[14]](IIl)
do
if
not
IIlI
and
lII[IlII[43]][Il[IlII[7]]]
and
not(llI
and
lII[IlII[11]][Il[IlII[7]]])

then
IIIl[IlII[25]][IlII[32]](IIl,
lI)
end
end
if#
IIl==
0
then
IIIl[IlII[25]][IlII[32]](IIII[IlII[4]],
ll)
end
end
end
for lIl,
I in
IIIl[IlII[23]](IIIl[IlII[12]][IlII[44]][IlII[35]])
do
if
I[IlII[21]](I)
==
IlII[38]
then
I[IlII[27]]:Clear()
I[IlII[20]](I,
II[lIl][IlII[4]])
for IIll,
III in
IIIl[IlII[23]](I[IlII[27]][IlII[9]]:GetChildren())
do
for IIll,
lll in
IIIl[IlII[23]](III[IlII[17]](III))
do
if
lll==
III[IlII[1]]
then
continue
end
if
lII[IlII[43]][lll[IlII[30]]]
then
lll[IlII[3]](lll,
IIIl[IlII[22]](255,
180,
180))
end
end
end
elseif
I[IlII[21]](I)
==
IlII[15]
then
I[IlII[39]]=II[lIl][IlII[4]]
I[IlII[10]](I)
end
end
end)
