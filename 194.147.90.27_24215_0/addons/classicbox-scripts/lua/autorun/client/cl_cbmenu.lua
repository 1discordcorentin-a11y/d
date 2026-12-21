-- oink.industries
-- lua source: addons/classicbox-scripts/lua/autorun/client/cl_cbmenu.lua
local cbdraw=classicbox.cbdraw
local rndx=classicbox.rndx
local frame

local function OpenMenu()
if IsValid(frame)then return end
 frame=vgui.Create("CBFrame")
frame:SetTitle("Меню")

local width,height=cbdraw.ScreenScale(640),cbdraw.ScreenScaleH(360)
frame:SetSizable(true)
frame:SetMinWidth(width)
frame:SetMinHeight(height)
frame:SetSize(width,height)
frame:Center()
frame:MakePopup()

local sheet=vgui.Create("DPropertySheet",frame)

local tabscroller=sheet.tabScroller
 tabscroller.btnLeft.Paint=nil
 tabscroller.btnRight.Paint=nil
 tabscroller:DockMargin(0,0,0,0)
tabscroller:SetOverlap(1)

sheet:SetFadeTime(0)
sheet:SetPadding(0)
sheet:Dock(FILL)

function sheet:Paint(w,h)
return true
 end

 local AddSheet=sheet.AddSheet

 function sheet:AddSheet(...)
local sheet_tab=AddSheet(self,...)
local tab=sheet_tab.Tab
 tab:SetFont("CBFont")

local color=tab:IsActive()&&103||66

 function tab:Paint(w,h)
color=Lerp(RealFrameTime()*5,color,(self:IsHovered()||self:IsActive())&&103||66)
surface.SetDrawColor(color,color,color)

rndx.Draw(4,0,0,w,h,nil,rndx.MANUAL_COLOR+rndx.NO_BL+rndx.NO_BR)
rndx.DrawOutlined(4,0,0,w,h,color_black,1,rndx.NO_BL+rndx.NO_BR)
cbdraw.SimpleText(self:GetText(),w/ 2,h/ 2,color_white,"CBFont","CBFont_Shadow",3,TEXT_ALIGN_CENTER,TEXT_ALIGN_CENTER)

return true
 end

 function tab:GetTabHeight()
return 20
 end

 return sheet_tab
 end

 local tabs=file.Find("cbmenu/*.lua","LUA")

for k,v in ipairs(tabs)do
 local name,panel=include("cbmenu/".. v)
sheet:AddSheet(name,panel)
end
end

hook.Add("PlayerBindPress","CBMenu_Open",function(ply,bind,pressed,code)
if code==KEY_F2 then
 OpenMenu()
end
end)

concommand.Add("classicbox_openmenu",OpenMenu)
