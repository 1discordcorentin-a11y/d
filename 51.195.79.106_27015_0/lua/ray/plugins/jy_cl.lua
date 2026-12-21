-- oink.industries
-- lua source: lua/ray/plugins/jy_cl.lua

local
II,
Il=
_G,
{DEI"TG9jYWxQbGF5ZXI",
DEI"Z3JvdXA",
DEI"TXNnQw",
DEI"bWVudQ",
DEI"aW5zZXJ0",
DEI"IA",
DEI"WW91IGNhbiBkZWZpbmUgdGFyZ2V0IGJ5IG5pY2tuYW1lIG9yIFVzZXJJRCAodHlwZSAnc3RhdHVzJyBpbiBjb25zb2xlIHRvIGxvb2t1cCBVc2VySUQpLiBJZiB5b3UgdHlwZSBzb21lIG51bWJlciBhcyB0YXJnZXQsIFJheSB3aWxsIHRyeSB0byBzZWFyY2ggYnkgVXNlcklELiBPdGhlcndpc2UsIGl0IHdpbGwgc2VhcmNoIGJ5IG5pY2tuYW1lLg0KVG8gZGVmaW5lIHlvdXJzZWxmIGFzIHRhcmdldCB5b3UgY2FuIHR5cGUgJ21lJy4NCg0KUmlnaHQgY2xpY2sgbWVudSBidXR0b24gdG8gcGFzcyB5b3Vyc2VsZiBhcyBmaXJzdCBhcmd1bWVudC4gSG9sZCBBTFQgd2hlbiBpc3N1aW5nIGNvbW1hbmQgdG8gbWFrZSBpdCBzaWxlbnQgKGlmIHlvdSBoYXZlIGFjY2VzcyB0byBzaWxlbnQgY29tbWFuZHMpLg0KDQo8YXJndW1lbnQ+IGlzIHJlcXVpcmVkIHRvIHJ1biBhIGNvbW1hbmQsIFthcmd1bWVudF0gaXMgbm90Lg0KWW91IGNhbiBzcGVjaWZ5IGJhbiB0aW1lIHVzaW5nIGZvcm1hdCBsaWtlICIxeTR3MmQ2aDMwbSIgKHllYXIsIHdlZWssIGRheSwgaG91ciwgbWludXRlKS4",
DEI"Y2hhdA",
DEI"QWRkVGV4dA",
DEI"LSBwcmludCBsaXN0IG9mIGNvbW1hbmRz",
DEI"d2hpdGU",
DEI"Q29tbWFuZHM",
DEI"aWNvbg",
DEI"",
DEI"Ogo",
DEI"cmF5",
DEI"R2VuZXJhbA",
DEI"IEFjY2Vzczog",
DEI"IENoYXQtcHJlZml4OiA",
DEI"cHJlZml4",
DEI"bmFtZQ",
DEI"Y29sb3Jz",
DEI"SGVscCBoYXMgYmVlbiBwcmludGVkIHRvIGNvbnNvbGUu",
DEI"SGVscA",
DEI"aGVscA",
DEI"Cg",
DEI"YWNjZXNz",
DEI"dGFibGU",
DEI"aXBhaXJz",
DEI"Cgo9PT09PT1IRUxQPT09PT09Cgo",
DEI"Lg",
DEI"ICA",
DEI"Cj09PT09PUhFTFA9PT09PT0KCg",
DEI"U29ydGVkUGFpcnM",
DEI"UGx1Z2lu"}

local
I=
II[Il[16]][Il[35]](Il[24])

local
III=
Il[7]
I:Command{Il[25],
[Il[25]]=Il[10],
[Il[2]]=Il[17],
[Il[4]]=Il[24],
[Il[13]]=Il[25],
function()


local
lI=
{}
for l,
ll in
II[Il[29]](II[Il[16]][Il[12]]())
do
if
ll[Il[2]]
then
lI[ll[Il[2]]]=lI[ll[Il[2]]]
or{}
II[Il[28]][Il[5]](lI[ll[Il[2]]],
ll)
end
end
II[Il[3]](II[Il[16]][Il[22]][Il[11]],
Il[30])
II[Il[3]](II[Il[16]][Il[22]][Il[11]],
III..
Il[26])
for IlI,
IIl in
II[Il[34]](lI)
do
II[Il[3]](II[Il[16]][Il[22]][Il[11]],
Il[26]
..
IlI..
Il[15])
for l,
ll in
II[Il[29]](IIl)
do
II[Il[3]](II[Il[16]][Il[22]][Il[11]],
Il[32]
..
ll[Il[21]]
..
(ll[Il[25]]
and
Il[6]
..
ll[Il[25]]
..
Il[31]
or
Il[14])

..
(ll[Il[20]]
and
Il[19]
..
ll[Il[20]]
..
Il[31]
or
Il[14])

..
(ll[Il[27]]
and
II[Il[1]]():IsSuperAdmin()
and
Il[18]
..
ll[Il[27]]
..
Il[31]
or
Il[14])

..
Il[26])
end
end
II[Il[3]](II[Il[16]][Il[22]][Il[11]],
Il[33])
II[Il[8]][Il[9]](II[Il[16]][Il[22]][Il[11]],
Il[23])
end}
