-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/_clientside/cl_ch.lua

local
I,
ll=
_G,
{DEI"UmVhZFVJbnQ",
DEI"QmFzZUNsYXNz",
DEI"R00",
DEI"aG9vaw",
DEI"UGxheWVyU3RhcnRWb2ljZQ",
DEI"SFVEU2hvdWxkRHJhdw",
DEI"QWRk",
DEI"UmVjZWl2ZQ",
DEI"UmVhZEVudGl0eQ",
DEI"Q0h1ZFdlYXBvblNlbGVjdGlvbg",
DEI"UnVu",
DEI"SXNWYWxpZA",
DEI"UGxheWVyRW5kVm9pY2U",
DEI"T25QbGF5ZXJDaGFuZ2VkVGVhbQ",
DEI"SW5pdFBvc3RFbnRpdHk",
DEI"bmV0",
DEI"ZGlzYWJsZWQ",
DEI"TG9jYWxQbGF5ZXI",
DEI"T25QbGF5ZXJDaGF0"}
I[ll[3]][ll[5]]=function(II,
l)

if
l==
I[ll[18]]()
then
return
end
II[ll[2]]:PlayerStartVoice(l)
end
I[ll[3]][ll[13]]=function(II,
l)

if
l==
I[ll[18]]()
then
return
end
II[ll[2]]:PlayerEndVoice(l)
end
I[ll[3]][ll[19]]=function(II)

end
I[ll[3]][ll[15]]=function(II)

end
I[ll[16]][ll[8]](ll[14],
function()


local
lI=
I[ll[16]][ll[9]]()
if
not
lI[ll[12]](lI)
then
return
end
I[ll[4]][ll[11]](ll[14],
lI,
I[ll[16]][ll[1]](8),
I[ll[16]][ll[1]](8))
end)
I[ll[4]][ll[7]](ll[6],
ll[17],
function(Il)

if
Il==
ll[10]
and
I[ll[18]]():IsDisabled(2)
then
return
false
end
end)
