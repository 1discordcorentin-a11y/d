-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/_clientside/cl_yp.lua

local
l,
lI=
_G,
{DEI"UGxheWVyTG9va2luZw",
DEI"SXNWYWxpZA",
DEI"SGl0UG9z",
DEI"RW50aXR5",
DEI"VGhpbms",
DEI"aG9vaw",
DEI"TG9jYWxQbGF5ZXI",
DEI"QWRk",
DEI"U3RhcnRQb3M",
DEI"UGxheWVyTG9va0Rpc3RhbmNl",
DEI"UGxheWVyTm90TG9va2luZw"}

local
Il
l[lI[6]][lI[8]](lI[5],
lI[1],
function()


local
ll=
l[lI[7]]():GetEyeTrace()

local
I=
ll[lI[4]]

local
II=
ll[lI[3]]:Distance(ll[lI[9]])
if
not
I[lI[2]](I)
or
II>
(I[lI[10]]
or
64)

then
I=nil
end
if
I
and
I[lI[1]]
then
I[lI[1]](I,
ll[lI[3]])
end
if
I~=
Il
then
if
Il
and
Il[lI[2]](Il)
and
Il[lI[11]]
then
Il[lI[11]](Il)
end
Il=I
end
end)
