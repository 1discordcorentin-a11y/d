-- oink.industries
-- lua source: gamemodes/sandbox/gamemode/spawnmenu/controls/ctrlcolor.lua

local PANEL={}

function PANEL:Init()

self.Mixer=vgui.Create("DColorMixer",self)
self.Mixer:Dock(FILL)

self:SetTall(245)

end

function PANEL:PerformLayout(x,y)



local targetWidth=272


 local s=math.max((self:GetWide()- targetWidth)/ 2,0)
self.Mixer:DockMargin(s,8,s,0)


self.OldMixerW=self.OldMixerW||self.Mixer:GetWide()


local ColorRows=math.ceil(#self.Mixer.Palette:GetChildren()/ 3)


local bSize=math.floor(self:GetWide()/ ColorRows)
self.Mixer.Palette:SetButtonSize(math.min(bSize,17))

end

function PANEL:Paint()

end

function PANEL:SetLabel(text)self.Mixer:SetLabel(text)end
function PANEL:SetConVarR(cvar)self.Mixer:SetConVarR(cvar)end
function PANEL:SetConVarG(cvar)self.Mixer:SetConVarG(cvar)end
function PANEL:SetConVarB(cvar)self.Mixer:SetConVarB(cvar)end
function PANEL:SetConVarA(cvar)self.Mixer:SetConVarA(cvar)end
function PANEL:GetConVarR()return self.Mixer:GetConVarR()end
function PANEL:GetConVarG()return self.Mixer:GetConVarG()end
function PANEL:GetConVarB()return self.Mixer:GetConVarB()end
function PANEL:GetConVarA()return self.Mixer:GetConVarA()end

vgui.Register("CtrlColor",PANEL,"DPanel")
