-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/_clientside/cl_st.lua

local
Il,
ll=
_G,
{DEI"UHJlc2V0TWF4SFA",
DEI"c3FydA",
DEI"Q0xJRU5U",
DEI"Q2xhbXA",
DEI"cHJvcGQ",
DEI"Z21vZF93aXJlX2J1dHRvbg",
DEI"a2V5cGFk",
DEI"R2V0TW9kZWxCb3VuZHM",
DEI"R2V0Q2xhc3M",
DEI"aHVnZQ",
DEI"bWF0aA",
DEI"TWF4SFA",
DEI"a2V5cGFkX3dpcmU",
DEI"Um91bmQ",
DEI"Z21vZF93aXJlX2V4cHJlc3Npb24y",
DEI"Z21vZF93aXJlX3RyaWdnZXI",
DEI"bWF4aHA"}
Il[ll[5]]=Il[ll[5]]
or{}
Il[ll[5]][ll[1]]={[ll[16]]=500,
[ll[6]]=200,
[ll[15]]=200,
[ll[7]]=200,
[ll[13]]=200}

local
lI=
2/
3
Il[ll[5]][ll[12]]=function(l)


local
III=
l[ll[17]]
if
not
III
then
local
II,
I=
l[ll[8]](l)
if
Il[ll[3]]
and
not(II
or
I)

then
return
Il[ll[11]][ll[10]]
end
III=Il[ll[5]][ll[1]][l[ll[9]](l)]
or
Il[ll[11]][ll[14]](Il[ll[11]][ll[4]](Il[ll[11]][ll[2]]((I[1]
-
II[1])

*
(I[2]
-
II[2])

*
(I[3]
-
II[3])

*
lI),
10,
1000))
l[ll[17]]=III
end
return
III
end
