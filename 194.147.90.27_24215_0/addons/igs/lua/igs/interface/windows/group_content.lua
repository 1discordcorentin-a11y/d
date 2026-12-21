-- oink.industries
-- lua source: addons/igs/lua/igs/interface/windows/group_content.lua
local function getSpacePanel()
return uigs.Create("Panel",function(self)
self:Dock(TOP)
self:SetTall(3)
end)
end

function IGS.WIN.Group(sGroupUID)
local GROUP=IGS.GetGroup(sGroupUID)
assert(GROUP,"Incorrect group: ".. tostring(sGroupUID))

surface.PlaySound("ambient/weather/rain_drip1.wav")

return uigs.Create("igs_frame",function(bg)
bg:SetTitle(GROUP:Name())
bg:MakePopup()

local cellW,cellH
 function bg:AddIGSItem(ITEM,nameInGroup)
local it=uigs.Create("igs_item"):SetItem(ITEM)
it:SetName(nameInGroup||ITEM:Name())

if!cellW then
 cellW,cellH=it:GetSize()
end

 it:SetSize(cellW*1.3,cellH)
it.DoClick=function()

IGS.WIN.Item(ITEM:UID())
end

 bg.scroll:AddItem(it)
end

 bg.scroll=uigs.Create("igs_scroll",bg)
bg.scroll:Dock(FILL)
bg.scroll:SetPadding(6)


bg.scroll:AddItem(getSpacePanel())
for _,v in pairs(GROUP:Items())do
 local ITEM=v.item
 if v.item:CanSee(LocalPlayer())then
 bg:AddIGSItem(ITEM,v.name)
end
 end
 bg.scroll:AddItem(getSpacePanel())


bg:SetSize((cellW||220)*1.3,300)
end)
end
