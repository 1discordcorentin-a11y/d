-- oink.industries
-- lua source: lua/autorun/client/faster_functions.lua

local
IIIl,
IIlI=
{DEI"MQ",
DEI"Ym9vbA",
DEI"dG9udW1iZXI",
DEI"c3RyaW5n",
DEI"Ym9vbGVhbg",
DEI"SW52YWxpZCB0eXBlOiA",
DEI"Zmxvb3I",
DEI"SXNWYWxpZA",
DEI"Q3JlYXRlQ2xpZW50Q29uVmFy",
DEI"TG9jYWxQbGF5ZXI",
DEI"bWF0aA",
DEI"Q3JlYXRlQ2xpZW50Q29uVmFyRmFzdA",
DEI"MA",
DEI"c3Ry",
DEI"aW50ZWdlcg",
DEI"aW50",
DEI"ZXJyb3I",
DEI"bnVtYmVy",
DEI"QWRkQ2hhbmdlQ2FsbGJhY2s",
DEI"dG9zdHJpbmc",
DEI"Y3ZhcnM",
DEI"R2V0U3RyaW5n",
DEI"bnVt"},
_G
local
lI=
IIlI[IIIl[10]]

local
Il
IIlI[IIIl[10]]=function()

if
not
Il
then
local
IlI=
lI()
if
IlI
and
IlI[IIIl[8]](IlI)
then
Il=IlI
IIlI[IIIl[10]]=function()

return
Il
end
end
return
IlI
end
return
Il
end
local
IIII=
IIlI[IIIl[3]]

local
IIll=
{}
IIlI[IIIl[12]]=function(IIl,
lII,
I,
llI,
IlII)


local
ll=
IIll[IIl]
if
ll
then
return
ll[1],

ll[2]
end
local
lIl
local
lll=
IIlI[IIIl[9]](IIl,
lII,
I,
IlII)

local
II
if
llI==
IIIl[4]
or
llI==
IIIl[14]
then
II=function(IIl,
III,
l)

lIl=l
end
elseif
llI==
IIIl[5]
or
llI==
IIIl[2]
then
II=function(IIl,
III,
l)

if
l==
IIIl[13]
then
lIl=false
elseif
l==
IIIl[1]
then
lIl=true
else
lIl=(IIII(l)
or
0)

>=
1
end
end
elseif
llI==
IIIl[18]
or
llI==
IIIl[23]
then
II=function(IIl,
III,
l)

lIl=IIII(l)
or
0
end
elseif
llI==
IIIl[15]
or
llI==
IIIl[16]
then
II=function(IIl,
III,
l)

lIl=IIlI[IIIl[11]][IIIl[7]](IIII(l)
or
0)
end
end
if
not
II
then
IIlI[IIIl[17]](IIIl[6]
..
IIlI[IIIl[20]](llI))
end
IIlI[IIIl[21]][IIIl[19]](IIl,
II)
II(IIl,
nil,
lll[IIIl[22]](lll))
local function Ill()

return
lIl
end
IIll[IIl]={Ill,
lll}
return
Ill,

lll
end
