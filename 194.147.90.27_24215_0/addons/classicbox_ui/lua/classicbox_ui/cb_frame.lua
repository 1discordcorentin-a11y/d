-- oink.industries
-- lua source: addons/classicbox_ui/lua/classicbox_ui/cb_frame.lua
local PANEL={}

local cbdraw=classicbox.cbdraw
local rndx=classicbox.rndx

function PANEL:Init()
self.btnMaxim:SetVisible(false)
self.btnMinim:SetVisible(false)

function self.lblTitle:Paint(w,h)
cbdraw.SimpleText(self:GetText(),0,0,color_white,"CBFont","CBFont_Shadow",3)
return true
 end

 local color=88
 local button_mat=Material("classicbox_ui/button_close.png")

function self.btnClose:Paint(w,h)
color=Lerp(RealFrameTime()*5,color,self:IsHovered()&&103||88)
surface.SetDrawColor(color,color,color)
rndx.Draw(5,0,0,w,h,nil,rndx.MANUAL_COLOR)
rndx.DrawMaterial(5,0,0,w,h,color_white,button_mat)

return true
 end
end

local color_base=classicbox.enums.color_base

function PANEL:Paint(w,h)
rndx.Draw(5,0,0,w,h,color_base)
rndx.DrawOutlined(5,0,0,w,h,color_black,1)
end

function PANEL:PerformLayout(w,h)
self.lblTitle:SetSize(w - 16 - 10,16)
self.lblTitle:SetPos(5,5)

self.btnClose:SetSize(16,16)
self.btnClose:SetPos(w - 16 - 5,5)
end

vgui.Register("CBFrame",PANEL,"DFrame")
