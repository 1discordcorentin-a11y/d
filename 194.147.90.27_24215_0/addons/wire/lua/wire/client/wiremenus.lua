-- oink.industries
-- lua source: addons/wire/lua/wire/client/wiremenus.lua
local Categories={
"Favourites",
"Chips, Gates",
"Visuals",
"Detection",
"Input, Output",
"Vehicle Control",
"Physics",
"Other",
"Memory",
"Advanced",
"Tools",
"Options",
}

hook.Add("AddToolMenuCategories","WireCategories",function()
for i=1,#Categories do
 local Category=Categories[i]
spawnmenu.AddToolCategory("Wire",Category,Category)
end
end)

local function WireTab()
spawnmenu.AddToolTab("Wire","Wire")


local oldspawnmenuAddToolMenuOption=spawnmenu.AddToolMenuOption
 function spawnmenu.AddToolMenuOption(tab,category,...)
if tab=="Main"&&string.lower(string.Left(category,4))=="wire"then tab="Wire"end
 oldspawnmenuAddToolMenuOption(tab,category,...)
end

end
hook.Add("AddToolMenuTabs","WireTab",WireTab)

local devs={}
function AddWireAdminMaxDevice(pluralname,dev)
devs[pluralname]=dev
end

local function BuildAdminControlPanel(Panel)
for name,dev in pairs(devs)do
 local slider=Panel:NumSlider(name,"sbox_max"..dev,0,999,0)
end
end

local function AddWireAdminControlPanelMenu()
spawnmenu.AddToolMenuOption("Utilities","Admin","WireAdminControlPanel","Max Wire Devices","","",BuildAdminControlPanel,{})
end
hook.Add("PopulateToolMenu","AddAddWireAdminControlPanelMenu",AddWireAdminControlPanelMenu)
