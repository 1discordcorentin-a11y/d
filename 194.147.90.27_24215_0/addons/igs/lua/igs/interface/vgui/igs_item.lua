-- oink.industries
-- lua source: addons/igs/lua/igs/interface/vgui/igs_item.lua






local PANEL={}

local function getBottomText(ITEM,bShowDiscounted)
local iDiscFrom=bShowDiscounted&&ITEM.discounted_from

 local iReal=iDiscFrom||ITEM:GetPrice(LocalPlayer())
local real=PL_MONEY(iReal)
return real
end


local font_exists
function PANEL:Init()
self:SetSize(180,70)

if!font_exists then
 surface.CreateFont("roboto_15",{
font="roboto",
extended=true,
size=15,
})

surface.CreateFont("roboto_20",{
font="roboto",
extended=true,
size=20,
})
end
end

function PANEL:SetItem(STORE_ITEM)
self.item=STORE_ITEM

 self:SetIcon(STORE_ITEM:ICON())
self:SetName(STORE_ITEM:Name())


self:SetTitleColor(STORE_ITEM:GetHighlightColor())

self:SetSign("Действ. ".. IGS.TermToStr(STORE_ITEM:Term()))

self:SetBottomText(getBottomText(STORE_ITEM,true))

return self
end

function PANEL:SetName(sName)
(self.icon||self):SetTooltip(sName ..(self.item&&"\n\n".. self.item:Description():gsub("\n\n","\n")||""))

self.name=self.name||uigs.Create("DLabel",function(lbl)
lbl:SetTall(20)
lbl:SetFont("roboto_20")
lbl:SetTextColor(self.title_color||IGS.col.TEXT_HARD)
end,self)

self.name:SetText(sName)

return self.name
end

function PANEL:SetSign(sSignature)
self.sign=self.sign||uigs.Create("DLabel",function(lbl)
lbl:SetTall(15)
lbl:SetFont("roboto_15")
lbl:SetTextColor(IGS.col.TEXT_SOFT)
end,self)

self.sign:SetText(sSignature)

return self.sign
end

function PANEL:SetBottomText(sBottomText)
self.bottom=self.bottom||uigs.Create("DLabel",function(lbl)
lbl:SetTall(15)
lbl:SetFont("roboto_15")
lbl:SetTextColor(IGS.col.TEXT_SOFT)
lbl:SetContentAlignment(5)


end,self)

self.bottom:SetText(sBottomText)

return self.bottom
end







function PANEL:SetIcon(sIco,sMode)
if!sIco then return self end

 local bIsModel=sMode==true||sMode=="model"

if bIsModel&&!file.Exists(sIco,"GAME")then
 sIco="models/props_lab/huladoll.mdl"
end

 if!self.icon then
 local icobg=uigs.Create("Panel",self)
icobg:SetSize(40,40)
icobg:SetPos(2,2)
icobg.Paint=IGS.S.RoundedPanel

 self.icon=bIsModel&&uigs.Create("DModelPanel",function(mdl)
mdl:Dock(FILL)
mdl:DockMargin(2,2,2,2)
mdl:SetModel(sIco)

local mn,mx=mdl.Entity:GetRenderBounds()
local size=0
 size=math.max(size,math.abs(mn.x)+math.abs(mx.x))
size=math.max(size,math.abs(mn.y)+math.abs(mx.y))
size=math.max(size,math.abs(mn.z)+math.abs(mx.z))

mdl:SetFOV(30)
mdl:SetCamPos(Vector(size,size,size))
mdl:SetLookAt((mn+mx)*0.5)
mdl.LayoutEntity=function()return false end
 end,icobg)


||

uigs.Create("igs_wmat",function(ico)
ico:Dock(FILL)
ico:DockMargin(2,2,2,2)
end,icobg)
end

 if bIsModel then
 self.icon:SetModel(sIco)
else
 self.icon:SetMaterial(sIco)
end

 return self
end

function PANEL:DoClick()
IGS.WIN.Item(self.item:UID())
end

function PANEL:PerformLayout()
if self.icon then
 local x=2+40+5
 self.name:SetPos(x,2)
self.name:SetWide(self:GetWide()- x - 2)
else
 self.name:SetPos(5,2)
self.name:SetWide(self:GetWide()- 2 - 5)
end

 local nx,ny=self.name:GetPos()
self.sign:SetPos(nx,ny+self.name:GetTall()+2)
self.sign:SetWide(self.name:GetWide())

if self.bottom then
 self.bottom:SetPos(2,2+40+9)
self.bottom:SetWide(self:GetWide()- 2 - 2)
end

 if self.title_color then
 self.name:SetTextColor(self.title_color)
end
end

function PANEL:SetTitleColor(c)
self.title_color=c
end


function PANEL:Paint(w,h)
IGS.S.RoundedPanel(self,w,h)

if self.bottom then
 local bx,by=self.bottom:GetPos()

surface.SetDrawColor(IGS.col.HARD_LINE)
surface.DrawLine(bx+5,by - 2,bx+self.bottom:GetWide()- 10,by - 2)
end

 return true
end






































function PANEL:PaintOver(w,h)
if self.item&&self.item.discounted_from then



 surface.SetDrawColor(IGS.col.TEXT_SOFT)





















local tw=draw.SimpleText(
getBottomText(self.item,false),"roboto_15",
w/ 2,h - 18 - 2 - 10,IGS.col.HIGHLIGHTING,TEXT_ALIGN_CENTER
)

local start_x,start_h=(w - tw)/ 2*0.8,h -(20/ 2)
surface.DrawLine(start_x,start_h,w - start_x,start_h)
end
end


vgui.Register("igs_item",PANEL,"DButton")
