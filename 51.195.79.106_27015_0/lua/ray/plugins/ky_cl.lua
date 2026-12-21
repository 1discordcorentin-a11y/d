-- oink.industries
-- lua source: lua/ray/plugins/ky_cl.lua

local
II,
ll=
_G,
{DEI"cmF5",
DEI"aXZhbHVlcw",
DEI"c29ydA",
DEI"UmVhZExpc3Q",
DEI"UmF5Sm9pblN0YXR1cw",
DEI"SVBfTkE",
DEI"JXMlczogJWQvJWQgJXM",
DEI"bg",
DEI"TG9jYWxQbGF5ZXI",
DEI"",
DEI"bG9ja2Vk",
DEI"Sm9pbg",
DEI"TWVudQ",
DEI"UGx1Z2lu",
DEI"Og",
DEI"UmVhZEJvb2w",
DEI"bWF4bg",
DEI"bWFw",
DEI"Y29ubmVjdCA",
DEI"UmF5IEpvaW4",
DEI"UmVhZFVJbnQ",
DEI"bmFtZQ",
DEI"am9pbg",
DEI"UmVhZFN0cmluZw",
DEI"U2VuZFRvU2VydmVy",
DEI"U3RhcnQ",
DEI"dGFibGU",
DEI"UmF5Sm9pbg",
DEI"W0xvY2tlZF0g",
DEI"UnVuQ29tbWFuZA",
DEI"UmVjZWl2ZQ",
DEI"U3BlY2lhbE1lbnU",
DEI"aW5zZXJ0",
DEI"bmV0"}

local
I=
II[ll[1]][ll[14]](ll[12])
II[ll[1]][ll[32]](ll[23],
1,
function()

II[ll[34]][ll[26]](ll[5])
II[ll[34]][ll[25]]()
end)
II[ll[34]][ll[31]](ll[5],
function()


local
Ill=
II[ll[1]][ll[4]](function()

return{[ll[22]]=II[ll[34]][ll[24]](),
[ll[11]]=II[ll[34]][ll[16]](),
[ll[8]]=II[ll[34]][ll[21]](8),
[ll[17]]=II[ll[34]][ll[21]](8),
[ll[18]]=II[ll[34]][ll[24]]()}
end)
II[ll[27]][ll[3]](Ill,
function(IIl,
Il)

if
IIl[ll[11]]
~=
Il[ll[11]]
then
return
Il[ll[11]]
else
return
IIl[ll[22]]
<
Il[ll[22]]
end
end)

local
lI=
{}

local
III=
{}
for l in
II[ll[2]](Ill)
do
local
IlI=
ll[7]:format(l[ll[11]]
and
ll[29]
or
ll[10],
l[ll[22]],
l[ll[8]],
l[ll[17]],
l[ll[18]])
II[ll[27]][ll[33]](lI,
IlI)
III[IlI]=l[ll[22]]
end
II[ll[1]][ll[13]](ll[20],
lI,
nil,
function(IlI)

II[ll[1]][ll[30]](ll[23],
III[IlI])
end)
end)
II[ll[34]][ll[31]](ll[28],
function()

II[ll[9]]():ConCommand(ll[19]
..
II[ll[6]](II[ll[34]][ll[21]](32))
..
ll[15]
..
II[ll[34]][ll[21]](16))
end)
