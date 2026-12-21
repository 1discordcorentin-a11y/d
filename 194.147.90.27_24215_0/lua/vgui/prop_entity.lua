-- oink.industries
-- lua source: lua/vgui/prop_entity.lua







DEFINE_BASECLASS("DProperty_Generic")

local PANEL={}

function PANEL:Init()
end

function PANEL:Setup(vars)

vars=vars||{}

BaseClass.Setup(self,vars)

local btn=self:Add("DButton")
btn:Dock(LEFT)
btn:DockMargin(0,1,4,1)
btn:SetWide(24)
btn:SetText("")
btn:SetImage("icon16/wand.png")


btn.DoClick=function(s)


s:SetEnabled(false)

util.worldpicker.Start(function(tr)

self:SetEnabled(true)

if!IsValid(tr.Entity)then return end


 self:ValueChanged(tr.Entity:EntIndex(),true)

end)

end


 self.IsEnabled=function(slf)
return btn:IsEnabled()
end
 local oldSetEnabled=self.SetEnabled
 self.SetEnabled=function(slf,b)
btn:SetEnabled(b)
oldSetEnabled(b)
end

end

derma.DefineControl("DProperty_Entity","",PANEL,"DProperty_Generic")
