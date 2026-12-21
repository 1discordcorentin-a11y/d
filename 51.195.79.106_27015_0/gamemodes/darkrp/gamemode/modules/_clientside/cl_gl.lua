-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/_clientside/cl_gl.lua

local
I,
lII=
{DEI"ZGFya3JwLnllbGw",
DEI"c2VydmVy",
DEI"ICo",
DEI"RGFya1JQ",
DEI"QWRkVGVtcGxhdGU",
DEI"ZGFya3JwLmFkdmVydA",
DEI"V3JpdGVMaXN0",
DEI"aW5zZXJ0",
DEI"Z3JvdXA",
DEI"dGVhbQ",
DEI"aXN0YWJsZQ",
DEI"d0NoYXQ",
DEI"b29j",
DEI"Qmx1ZUNvbW1hbmQ",
DEI"R2V0Q29sb3I",
DEI"cmVnaW9u",
DEI"ICI",
DEI"Z2V0UGhyYXNl",
DEI"cGFpcnM",
DEI"Q29tbWFuZA",
DEI"VFlQRV9CT09M",
DEI"WyBHcm91cCA",
DEI"Ww",
DEI"PA",
DEI"Y29sb3Jfd2hpdGU",
DEI"OiA",
DEI"V3JpdGVWZWN0b3I",
DEI"ZTJzYXk",
DEI"VFlQRV9UQUJMRQ",
DEI"UmVnaW9u",
DEI"SXNEaXNhYmxlZA",
DEI"V3JpdGVBbmdsZQ",
DEI"UGxheWVyU3RhcnRWb2ljZQ",
DEI"V3JpdGVNYXRyaXg",
DEI"V3JpdGVTdHJpbmc",
DEI"T25QbGF5ZXJDaGF0",
DEI"bm9SZWdpb25DaGF0",
DEI"RGFya3JwQ29tbWFuZA",
DEI"bG9jYWw",
DEI"IA",
DEI"KCgg",
DEI"KiA",
DEI"ZGVhbGVyX3RpdGxl",
DEI"ZGFya3Jw",
DEI"RGVmYXVsdFRhYg",
DEI"Y2hhdF9pbl9yZWdpb24",
DEI"R00",
DEI"aGlkZVVua25vd25OYW1lcw",
DEI"cGw",
DEI"SXNWYWxpZA",
DEI"am9iY29sb3I",
DEI"ZGFya3JwLm9vYw",
DEI"VFlQRV9WRUNUT1I",
DEI"Y2l0eQ",
DEI"U3RhcnRXaXRo",
DEI"dW5wYWNr",
DEI"ZGljZV9yb2xs",
DEI"U3RhcnQ",
DEI"VFlQRV9TVFJJTkc",
DEI"bmV0",
DEI"VFlQRV9NQVRSSVg",
DEI"U2VuZFRvU2VydmVy",
DEI"UGxheWVyUHJveHk",
DEI"aG9vaw",
DEI"QWRk",
DEI"XSA",
DEI"VFlQRV9DT0xPUg",
DEI"VEVBTV9HQU5H",
DEI"V3JpdGVDb2xvcg",
DEI"ZGFya3JwLnRhbGs",
DEI"VFlQRV9BTkdMRQ",
DEI"ZGFya3JwLmRlbW90ZQ",
DEI"ZGFya3JwLmxlZ2FjeQ",
DEI"L21l",
DEI"ZGFya3JwLmdyb3Vw",
DEI"bm90aWZ5",
DEI"TW9kZXJNb2Rl",
DEI"VFlQRV9OVU1CRVI",
DEI"RmlsdGVyVGV4dA",
DEI"RmFjZUlE",
DEI"cmVxdWVzdA",
DEI"ZGFya3JwLnJvbGw",
DEI"dGFibGU",
DEI"cmF5",
DEI"VGhpbms",
DEI"V3JpdGVEb3VibGU",
DEI"ZGFya3JwLnJlcXVlc3Q",
DEI"L3JvbGw6IA",
DEI"aXNzdHJpbmc",
DEI"Tk9USUZZX0VSUk9S",
DEI"ZGFya3JwLm1l",
DEI"TWFpblRhYg",
DEI"V3JpdGVFbnRpdHk",
DEI"IF0",
DEI"PiA",
DEI"d2lyZV9lMnNheV9hbGVydA",
DEI"Z2V0bWV0YXRhYmxl",
DEI"VFlQRV9FTlRJVFk",
DEI"ZGFya3JwLnJlZ2lvbg",
DEI"aXNlbnRpdHk",
DEI"W1dpcmUgRXhwcmVzc2lvbiAyXSA",
DEI"VHlwZUlE",
DEI"ZmFjZV91bmtub3du",
DEI"UnVuQ29tbWFuZA",
DEI"Q29uZmln",
DEI"Vm9pY2VSZWNvcmQ",
DEI"TG9jYWxQbGF5ZXI",
DEI"eF93YW50c190b19kZW1vdGVfeW91X2Zvcl94",
DEI"S25vd3NGYWNlTmFtZQ",
DEI"Q29sb3I",
DEI"bnh1aQ",
DEI"SXNQbGF5ZXI",
DEI"VXNlcklE",
DEI"V3JpdGVVSW50",
DEI"SXNDb2xvcg",
DEI"V3JpdGVUYWJsZQ",
DEI"X3NwZWNpYWxDaGFubmVsTWFya2Vy",
DEI"ZGVhZF9jYW50X3NwZWFr",
DEI"Q2hhdElkZW50aXR5",
DEI"RGVmYXVsdFRhYlRlYW0",
DEI"ZGFya3JwLndoaXNwZXI",
DEI"YWlk",
DEI"YWR2ZXJ0",
DEI"c3Vi",
DEI"V3JpdGVCb29s",
DEI"YWRkVHlwZQ",
DEI"ICkp",
DEI"Ig",
DEI"ZGFya3JwLmRlYWxlcg",
DEI"Y2hhdA",
DEI"TmFtZQ"},
_G
lII[I[47]][I[36]]=function(lIlI)

end
lII[I[64]][I[65]](I[33],
I[118],
function(IIIl)

if
IIIl[I[50]](IIIl)
and
IIIl==
lII[I[107]]()
then
local
IlIl=
IIIl[I[31]](IIIl,
3)
if
IlIl
then
lII[I[44]][I[76]](lII[I[90]],
4,
IlIl,
true)
return
true
end
end
end)
lII[I[64]][I[65]](I[85],
I[118],
function()

if
lII[I[107]]():IsValid()
and
lII[I[107]]():IsDisabled(3)
and
lII[I[107]]():IsSpeaking()
then
lII[I[4]][I[106]](false)
end
end)
lII[I[4]][I[119]]=function(IlI)

if
not
lII[I[4]][I[105]][I[48]]
then
return
IlI
end
local
IIlll=
lII[I[107]]()
if
lII[I[50]](IIlll)
and
IIlll[I[77]](IIlll)
then
return
IlI
end
local
IIlI=
IlI
if
lII[I[63]]
and
lII[I[97]](IlI)
==
lII[I[63]]
then
IIlI=IlI[I[49]]
if
not
lII[I[50]](IIlI)
and
IlI[I[122]]
==
415950607
then
return
IlI
end
elseif
lII[I[11]](IlI)
then
IIlI=nil
end
if
lII[I[100]](IIlI)
and
lII[I[50]](IIlI)
and
IIlI[I[112]](IIlI)
then
if
lII[I[4]][I[109]](IIlI)
then
return
IlI
end
return
lII[I[4]][I[18]](I[103]),

IIlI[I[80]](IIlI,
true)[I[51]]
end
return
lII[I[4]][I[18]](I[103]),

lII[I[25]]
end
lII[I[130]][I[5]](I[87],
function(IIIl,
lllI)

return
lII[I[25]],

lII[I[4]][I[18]](I[81]),

IIIl,

lII[I[110]](255,
0,
0),

I[26],

lllI
end)
lII[I[130]][I[5]](I[82],
function(IIIl,
llII,
lIII)


local
IIIlI,
lI=
lII[I[4]][I[119]](IIIl)
if
not
lII[I[89]](IIIlI)
then
IIIlI=lII[I[50]](IIIl)
and
IIIl[I[131]](IIIl)
or
lII[I[4]][I[18]](I[103])
end
return
lII[I[25]],

I[88],

lI
or
lII[I[25]],

lII[I[4]][I[18]](I[57],
IIIlI,
llII,
lIII)
end)
lII[I[130]][I[5]](I[73],
function(lll,
llIl,
IlII,
ll,
IlI)

if
IlI
then
local
IIll,
lI=
lII[I[4]][I[119]](IlI)
if
IIll~=
IlI
then
return
lI,

IIll,

IlII,

I[26],

ll
end
end
return
lll,

llIl,

IlII,

I[26],

ll
end)

local
II=
true
local
IIII=
function(IIIl,
lllI,
III,
IIlIl,
Ill,
IIllI)


local
lIIl=
{}

local
llll=
lII[I[11]](IIIl)
and
IIIl[I[49]]
or
IIIl
if
llll==
lII[I[107]]()
and
III
and
II
then
II=false
lII[I[12]][I[92]]:AddPlashque(lII[I[4]][I[18]](I[96]),
function()

lII[I[84]][I[104]](I[28],
0)
end,
lII[I[25]],
lII[I[110]](0x21,
0x96,
0xF3),
lII[I[110]](0x42,
0xA5,
0xF5),
lII[I[110]](0x1E,
0x88,
0xE5))
end
if
III
then
lII[I[83]][I[8]](lIIl,
I[101])
end
if
Ill
and
Ill[1]
then
lII[I[83]][I[65]](lIIl,
Ill[1])
end
lllI=lII[I[111]][I[79]](lllI)

local
IIIll
if
IIllI
then
IIIl,
IIIll=lII[I[4]][I[119]](IIIl)
end
if
lllI[I[55]](lllI,
I[74])
then
lII[I[83]][I[65]](lIIl,
{IIlIl,
I[42],
IIIll
or
IIlIl,
IIIl,
IIlIl,
I[40],
lllI[I[124]](lllI,
4),
I[3]})
else
if
IIIll
then
lII[I[83]][I[8]](lIIl,
IIIll)
end
lII[I[83]][I[65]](lIIl,
{IIIl,
IIlIl,
I[26],
lllI})
end
if
Ill
and
Ill[2]
then
lII[I[83]][I[65]](lIIl,
Ill[2])
end
return
lII[I[56]](lIIl)
end
lII[I[130]][I[5]](I[70],
function(IIIl,
lllI,
III)

return
IIII(IIIl,
lllI,
III,
lII[I[25]],
nil,
true)
end)
lII[I[130]][I[5]](I[91],
function(IIIl,
lllI)


local
IIll,
lI=
lII[I[4]][I[119]](IIIl)
return
lII[I[25]],

I[42],

lI
or
lII[I[25]],

IIll,

lII[I[25]],

I[40],

lII[I[111]][I[79]](lllI),

I[3]
end)

local
IIl=
lII[I[110]](128,
128,
128)
lII[I[130]][I[5]](I[121],
function(IIIl,
lllI,
III)

return
IIII(IIIl,
lllI,
III,
IIl,
nil,
true)
end)

local
IllI=
lII[I[110]](255,
150,
150)
lII[I[130]][I[5]](I[1],
function(IIIl,
lllI,
III)

return
IIII(IIIl,
lllI,
III,
IllI,
{{IllI,
I[41]},
{I[127]}},
true)
end)

local
IIIIl=
lII[I[110]](0x60,
0x7d,
0x8b)
lII[I[130]][I[5]](I[52],
function(IIIl,
lllI,
III)

return
IIII(IIIl,
lllI,
III,
lII[I[25]],
{{{[I[117]]=I[54]},
IIIIl,
I[23]
..
lII[I[4]][I[18]](I[13])
..
I[66]}})
end)

local
Illl=
lII[I[110]](0xff,
0xeb,
0x3b)
lII[I[130]][I[5]](I[6],
function(IIIl,
lllI,
III)

return
IIII(IIIl,
lllI,
III,
Illl,
{{{[I[117]]=I[54]},
Illl,
lII[I[4]][I[18]](I[123])
..
I[40]}})
end)

local
IIIII=
lII[I[110]](0x21,
0x96,
0xf3)
lII[I[130]][I[5]](I[75],
function(IIIl,
lllI,
III)

return
IIII(IIIl,
lllI,
III,
lII[I[25]],
{{{[I[117]]=I[9]},
IIIII,
I[22]},
{IIIII,
I[94]}})
end)

local
llI=
lII[I[110]](0xB0,
0xBE,
0xC5)
lII[I[130]][I[5]](I[99],
function(IIIl,
lllI)

return{[I[117]]=I[16]},

IIIIl,

I[24]
..
(lII[I[4]][I[18]](I[46])
or
I[30])

..
I[95],

IIIl,

llI,

I[26],

lII[I[111]][I[79]](lllI)
end)
lII[I[130]][I[5]](I[72],
function(IIIl,
lllI)

return
IIIl,

lII[I[25]],

I[40],

lII[I[4]][I[18]](I[108]),

I[17],

lII[I[111]][I[79]](lllI),

I[128]
end)
lII[I[130]][I[5]](I[129],
function(l,
IIll)

return
lII[I[10]][I[15]](lII[I[68]]),

lII[I[4]][I[18]](I[43]),

lII[I[25]],

I[26],

lII[I[4]][I[18]](l,
IIll)
end)
lII[I[130]][I[126]](I[9],
true)
lII[I[130]][I[126]](I[39],
true)
lII[I[130]][I[126]](I[54],
true)
lII[I[130]][I[126]](I[123],
true)
if
not
lII[I[2]][I[37]]
then
lII[I[130]][I[126]](I[16],
true)
end
lII[I[130]][I[45]]=I[39]
lII[I[130]][I[120]]=I[9]
lII[I[14]]=function(lIll,
...)

lII[I[60]][I[58]](I[14])
lII[I[60]][I[35]](lIll)
lII[I[84]][I[7]]{...}
lII[I[60]][I[62]]()
end
local
lIl=
{[lII[I[59]]]=function(IIlII)

lII[I[60]][I[35]](IIlII)
end,
[lII[I[78]]]=function(IIlII)

lII[I[60]][I[86]](IIlII)
end,
[lII[I[29]]]=function(IIlII)

lII[I[60]][I[116]](IIlII)
end,
[lII[I[21]]]=function(IIlII)

lII[I[60]][I[125]](IIlII)
end,
[lII[I[98]]]=function(IIlII)

if
IIlII[I[50]](IIlII)
and
IIlII[I[112]](IIlII)
then
lII[I[60]][I[114]](IIlII[I[113]](IIlII),
16)
else
lII[I[60]][I[93]](IIlII)
end
end,
[lII[I[53]]]=function(IIlII)

lII[I[60]][I[27]](IIlII)
end,
[lII[I[71]]]=function(IIlII)

lII[I[60]][I[32]](IIlII)
end,
[lII[I[61]]]=function(IIlII)

lII[I[60]][I[34]](IIlII)
end,
[lII[I[67]]]=function(IIlII)

lII[I[60]][I[69]](IIlII)
end}
lII[I[4]][I[20]]=function(lIll,
...)

lII[I[60]][I[58]](I[38])
lII[I[60]][I[35]](lIll)
for Il,
IlIII in
lII[I[19]]{...}
do
lII[I[60]][I[125]](true)
lIl[lII[I[115]](IlIII)
and
lII[I[67]]
or
lII[I[102]](IlIII)](IlIII)
end
lII[I[60]][I[125]](false)
lII[I[60]][I[62]]()
end
