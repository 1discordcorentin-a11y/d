-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/_clientside/cl_bf.lua

local
III,
Il=
_G,
{DEI"RW50aXR5",
DEI"R2V0SGFuZHNNb2RlbA",
DEI"eg",
DEI"Y2xfcGxheWVyY29sb3I",
DEI"cGxheWVyX0RhcmtSUA",
DEI"eA",
DEI"VHJhbnNsYXRlVG9QbGF5ZXJNb2RlbE5hbWU",
DEI"cGxheWVyX2RlZmF1bHQ",
DEI"VHJhbnNsYXRlUGxheWVySGFuZHM",
DEI"UGxheWVy",
DEI"RGlzcGxheU5hbWU",
DEI"U2V0dXBEYXRhVGFibGVz",
DEI"VGVhbW1hdGVOb0NvbGxpZGU",
DEI"Q2xhbXA",
DEI"RGFya1JQIFBsYXllciBDbGFzcw",
DEI"Rm9yY2VEdWNraW5n",
DEI"RGVhZEJvZHk",
DEI"UmVnaXN0ZXJDbGFzcw",
DEI"eQ",
DEI"bWF0aA",
DEI"VmVjdG9y",
DEI"cGxheWVyX21hbmFnZXI",
DEI"RmxvYXQ",
DEI"U3Bhd24",
DEI"QXZvaWRQbGF5ZXJz",
DEI"Y2xfd2VhcG9uY29sb3I",
DEI"Rm9yY2VVbkR1Y2tpbmc"}

local
ll=
{}
ll[Il[11]]=Il[15]
ll[Il[13]]=false
ll[Il[25]]=false
ll[Il[2]]=function(lI)


local
I=
III[Il[22]][Il[7]](lI[Il[10]]:GetModel())
return
III[Il[22]][Il[9]](I)
end
ll[Il[24]]=function(lI)


local
l=
lI[Il[10]]:GetInfo(Il[4])

local
II=
III[Il[21]](l)
II[Il[6]]=III[Il[20]][Il[14]](II[Il[6]],
0,
1)
II[Il[19]]=III[Il[20]][Il[14]](II[Il[19]],
0,
1)
II[Il[3]]=III[Il[20]][Il[14]](II[Il[3]],
0,
1)
lI[Il[10]]:SetPlayerColor(II)

local
l=
lI[Il[10]]:GetInfo(Il[26])
lI[Il[10]]:SetWeaponColor(III[Il[21]](l))
end
ll[Il[12]]=function(lI)

lI[Il[10]]:NetworkVar(Il[1],
0,
Il[17])
lI[Il[10]]:NetworkVar(Il[23],
0,
Il[16])
lI[Il[10]]:NetworkVar(Il[23],
1,
Il[27])
end
III[Il[22]][Il[18]](Il[5],
ll,
Il[8])
