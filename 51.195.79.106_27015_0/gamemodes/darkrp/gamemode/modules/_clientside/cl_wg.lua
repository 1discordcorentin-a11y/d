-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/_clientside/cl_wg.lua

local
I,
l=
{DEI"bmV0",
DEI"SW5WZWhpY2xl",
DEI"U3RhcnQ",
DEI"Y29uc3VtaW5nX3BpY2t1cA",
DEI"Q29uc3VtaW5n",
DEI"YWN0aW9u",
DEI"Y29uc3VtaW5n",
DEI"Y29uc3VtaW5nX2VhdA",
DEI"TlVMTA",
DEI"Y29uc3VtaW5nX3NoaXBtZW50",
DEI"Y29uc3VtaW5nX3VudGlsX2Z1bGw",
DEI"QWxpdmU",
DEI"SXNEaXNhYmxlZA",
DEI"Y2hlY2s",
DEI"SU5fUkVMT0FE",
DEI"U2VuZFRvU2VydmVy",
DEI"SU5fQVRUQUNL",
DEI"SU5fQVRUQUNLMg",
DEI"TG9jYWxQbGF5ZXI",
DEI"Q291bGRVc2U",
DEI"V3JpdGVVSW50",
DEI"Z2V0UGhyYXNl",
DEI"V3JpdGVFbnRpdHk",
DEI"cmVnaXN0ZXJDb250ZXh0S2V5cw",
DEI"SXNWYWxpZA",
DEI"dGV4dA",
DEI"RGFya1JQ",
DEI"Y29uc3VtaW5nX3NwYXdu",
DEI"ZW50"},
_G
local function lI(ll)

return
function(II)

if
not
l[I[25]](II[I[29]])
then
return
end
l[I[1]][I[3]](I[5])
l[I[1]][I[23]](II[I[29]])
l[I[1]][I[21]](ll,
8)
l[I[1]][I[16]]()
II[I[29]]=l[I[9]]
end
end
l[I[27]][I[24]](I[7],
{[I[14]]=function(II)

if
not
II[I[29]]:IsValid()
then
return
true
end
end,
[l[I[17]]]={[I[6]]=lI(0),
[I[26]]=function()

return
l[I[27]][I[22]](I[8])
end},
[l[I[18]]]={[I[6]]=lI(1),
[I[26]]=function()

return
l[I[27]][I[22]](I[28])
end},
[l[I[15]]]={[I[6]]=lI(2),
[I[26]]=function()

return
l[I[27]][I[22]](I[11])
end}})
l[I[27]][I[24]](I[10],
{[I[14]]=function(II)


local
Il=
l[I[19]]()
return
not
l[I[25]](Il)
or
not
Il[I[12]](Il)
or
Il[I[2]](Il)
or
Il[I[13]](Il,
2)
or
not
l[I[25]](II[I[29]])
or
not
Il[I[20]](Il,
II[I[29]])
end,
[l[I[17]]]={[I[6]]=lI(0),
[I[26]]=function()

return
l[I[27]][I[22]](I[4])
end},
[l[I[18]]]={[I[6]]=lI(1),
[I[26]]=function()

return
l[I[27]][I[22]](I[28])
end}})
