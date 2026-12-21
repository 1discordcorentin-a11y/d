-- oink.industries
-- lua source: addons/igs/lua/igs/interface/core.lua
IGS.WIN=IGS.WIN||{}

surface.CreateFont("igs.40",{font="roboto",extended=true,size=40,weight=500})
surface.CreateFont("igs.24",{font="roboto",extended=true,size=24,weight=400})
surface.CreateFont("igs.22",{font="roboto",extended=true,size=22,weight=400})
surface.CreateFont("igs.20",{font="roboto",extended=true,size=20,weight=400})
surface.CreateFont("igs.19",{font="roboto",extended=true,size=19,weight=400})
surface.CreateFont("igs.18",{font="roboto",extended=true,size=18,weight=400})
surface.CreateFont("igs.17",{font="roboto",extended=true,size=15,weight=550})
surface.CreateFont("igs.15",{font="roboto",extended=true,size=15,weight=550})

uigs=uigs||{}
function uigs.Create(t,f,p)
local cb,parent=f,p

 if!isfunction(f)then
 parent,cb=f,nil
 end

 local v=vgui.Create(t,parent)
if cb then cb(v,parent)end
 return v
end


local function dep()IGS.WIN.Deposit()end
local rndx=classicbox.rndx

function IGS.UI(x,y,w,h)
if!IGS.IsLoaded()then
 LocalPlayer():ChatPrint("[CB] Автодонат не загружен")
return
 end

 if!IGS.C then
 LocalPlayer():ChatPrint("[CB] Автодонат установлен неправильно. Сообщите администрации")
return
 end

 local mf=uigs.Create("igs_frame",function(self)

self:SetSize(w,h)
self:MakePopup()

if x&&y then
 self:SetPos(x,y)
else
 self:Center()
end
 end)


uigs.Create("igs_button",function(self)
function self:UPDBalance()
self.bal=LocalPlayer():IGSFunds()
self:SetText("Баланс: ".. IGS.SignPrice(self.bal))
end

 self:SetPos(20,0)
self:SetSize(150,27)
self:UPDBalance()
self:SetTooltip("Открыть список покупок")
self.Think=function(s)
if s.bal~=LocalPlayer():IGSFunds()then
 s:UPDBalance()
end
 end

 local add=uigs.Create("igs_button",mf)
add:SetPos(20+150+2,0)
add:SetSize(27,27)
add:SetText("+")
add:SetTooltip("Пополнение счета")
add:SetActive(true)

add.DoClick=dep
 self.DoClick=dep
 end,mf)

mf.activity=uigs.Create("igs_tabbar",function(self)
self:SetPos(0,mf:GetTitleHeight())
self:SetSize(math.max(w/ 1.5,380),mf:GetTall()- mf:GetTitleHeight())
end,mf)



local x,y=mf.activity:GetPos()
mf.sidebar=uigs.Create("igs_sidebar",mf)
mf.sidebar:SetSize(mf:GetWide()- mf.activity:GetWide(),mf.activity:GetTall()+1+1)
mf.sidebar:SetPos(x+mf.activity:GetWide(),y - 1)
mf.sidebar.PaintOver=function(_,_,h)
surface.SetDrawColor(IGS.col.HARD_LINE)
surface.DrawLine(0,0,0,h)
end
 mf.sidebar.header.Paint=function(_,w,h)
rndx.Draw(0,0,0,w,h,IGS.col.FRAME_HEADER)

surface.SetDrawColor(IGS.col.HARD_LINE)
surface.DrawLine(0,h - 1,w,h - 1)
end

 mf.sidebar.activity=uigs.Create("igs_multipanel",mf.sidebar.sidebar)
mf.sidebar.activity:Dock(FILL)

function mf.sidebar:AddPanel(panel,active)
return self.activity:AddPanel(panel,active)
end

 function mf.sidebar:Show(iPanelID)
return self.activity:SetActivePanel(iPanelID)
end

 function mf.sidebar:AddPage(sTitle)
return uigs.Create("Panel",function(bg)
bg.side=uigs.Create("igs_scroll")

bg.SidePanelID=self:AddPanel(bg.side)
bg.side:SetSize(self:GetSize())
bg.OnOpen=function(s)
self:SetTitle(sTitle)
self:Show(s.SidePanelID)



if bg.OnOpenOver then
 bg.OnOpenOver()
end
 end
 end,self)
end


 hook.Run("IGS.CatchActivities",mf.activity,mf.sidebar)

return mf
end




function IGS.AddTextBlock(scroll,sTitle,sText)

return scroll:AddItem(uigs.Create("Panel",function(pnl)
local y=3


 if sTitle then
 for _,line in ipairs(string.Wrap("igs.20",sTitle,scroll:GetWide()- 5 - 5))do
 local t=uigs.Create("DLabel",pnl)
t:SetPos(5,y)
t:SetFont("igs.20")
t:SetText(line)
t:SetTextColor(IGS.col.TEXT_HARD)
t:SizeToContents()

y=y+t:GetTall()
end

 y=y+2
 end

 for _,line in ipairs(string.Wrap("igs.18",sText,scroll:GetWide()- 5 - 5))do
 local lbl=uigs.Create("DLabel",pnl)
lbl:SetPos(5,y)
lbl:SetFont("igs.18")
lbl:SetText(line)
lbl:SetTextColor(IGS.col.TEXT_SOFT)
lbl:SizeToContents()

y=y+lbl:GetTall()
end

 pnl:SetTall(y+10)
end))
end

function IGS.AddButton(pScroll,sName,fDoClick)

return pScroll:AddItem(uigs.Create("Panel",function(pan)
pan.button=uigs.Create("igs_button",function(s)
s:SetSize(pScroll:GetWide()- 5 - 5,50)
s:SetPos(5,5)
s:SetText(sName)
s.DoClick=fDoClick
 end,pan)

pan:SetTall(pan.button:GetTall()+5)
end))
end
