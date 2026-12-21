-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/_clientside/cl_mh.lua

local
Il,
lI=
_G,
{DEI"SW5pdFBvc3RFbnRpdHk",
DEI"QWRk",
DEI"Z2FtZQ",
DEI"SXNWYWxpZA",
DEI"c291bmQv",
DEI"cnBfcm9ja2ZvcmRfbng",
DEI"R2V0TWFw",
DEI"Z2V0UGhyYXNl",
DEI"UGxheQ",
DEI"RXhpdFNwYXduVmlldw",
DEI"R0FNRU1PREU",
DEI"em9tYmllc19zdGFydA",
DEI"aG9vaw",
DEI"U2V0VmVjdG9y",
DEI"VmVjdG9y",
DEI"JGZvZ2NvbG9y",
DEI"bWFwcy9ycF9yb2NrZm9yZF9ueF9idWlsZDQ4Ni9ncmluY2hmb3gvbmF0dXJlL3dhdGVyMDFfMTQ3MTNfLTE0MDYxXzQ4OA",
DEI"bWFwcy9ycF9yb2NrZm9yZF9ueF9idWlsZDQ4Ni9ncmluY2hmb3gvbmF0dXJlL3dhdGVyMDFfYm90dG9tbGVzc18xNDcxM18tMTQwNjFfNDg4",
DEI"TmlnaHQ",
DEI"TG9jYWxQbGF5ZXI",
DEI"U2V0Vm9sdW1l",
DEI"aGFsbG93ZWVu",
DEI"TWF0ZXJpYWw",
DEI"c291bmQ",
DEI"Y2hhdA",
DEI"SXNFcnJvcg",
DEI"em9tYmllc19lbmQ",
DEI"Q29sb3I",
DEI"UGxheUZpbGU",
DEI"cGFpcnM",
DEI"Q29uZmln",
DEI"R00",
DEI"bm9wbGF5",
DEI"RGFya1JQ",
DEI"QWRkVGV4dA",
DEI"RGF5"}
if
not(Il[lI[32]]
or
Il[lI[11]])[lI[31]][lI[22]]
then
return
end
if
not
Il[lI[3]][lI[7]]():find(lI[6])
then
return
end
local function II(IIl)

if
not(Il[lI[20]]():IsValid()
and
Il[lI[20]]():GetNWBool(lI[10]))

then
return
end
Il[lI[24]][lI[29]](lI[5]
..
IIl,
lI[33],
function(l)

if
not
Il[lI[4]](l)
then
return
end
l[lI[21]](l,
0.3)
l[lI[9]](l)
end)
end
Il[lI[13]][lI[2]](lI[19],
lI[22],
function()

Il[lI[25]][lI[35]](Il[lI[28]](255,
64,
64),
Il[lI[34]][lI[8]](lI[12]))
end)
Il[lI[13]][lI[2]](lI[36],
lI[22],
function()

Il[lI[25]][lI[35]](Il[lI[28]](64,
255,
64),
Il[lI[34]][lI[8]](lI[27]))
end)
Il[lI[13]][lI[2]](lI[1],
lI[22],
function()

for III,
I in
Il[lI[30]]({lI[17],
lI[18]})
do
local
ll=
Il[lI[23]](I)
if
not
ll[lI[26]](ll)
then
ll[lI[14]](ll,
lI[16],
Il[lI[15]](0,
0.7,
0.6)
*
0.7)
end
end
end)
