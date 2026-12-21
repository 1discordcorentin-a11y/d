-- oink.industries
-- lua source: lua/derma/derma_menus.lua

local tblOpenMenus={}

function RegisterDermaMenuForClose(dmenu)

table.insert(tblOpenMenus,dmenu)

end

function DermaMenu(parentmenu,parent)

if!parentmenu then CloseDermaMenus()end

 return vgui.Create("DMenu",parent)

end

function CloseDermaMenus()

for k,dmenu in pairs(tblOpenMenus)do

 if IsValid(dmenu)then

 dmenu:SetVisible(false)
if dmenu:GetDeleteSelf()then
 dmenu:Remove()
end

 end

 end

 tblOpenMenus={}
hook.Run("CloseDermaMenus")

end





local function DermaDetectMenuFocus(panel,mousecode)

if IsValid(panel)then

 if panel.m_bIsMenuComponent then return end


 return DermaDetectMenuFocus(panel:GetParent(),mousecode)

end

 CloseDermaMenus()

end

hook.Add("VGUIMousePressed","DermaDetectMenuFocus",DermaDetectMenuFocus)
