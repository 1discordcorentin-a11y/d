-- oink.industries
-- lua source: addons/classicbox-scripts/lua/autorun/client/cl_hudpickup.lua
hook.Add("PostGamemodeLoaded","HUDPickup_Custom",function()
local cbdraw=classicbox.cbdraw
 local rndx=classicbox.rndx

 GAMEMODE.PickupHistory={}
GAMEMODE.PickupHistoryLast=0
 GAMEMODE.PickupHistoryTop=ScrH()/ 2
 GAMEMODE.PickupHistoryWide=300
 GAMEMODE.PickupHistoryCorner=surface.GetTextureID("gui/corner8")

cbdraw.CreateFont("CustomHUDPickup",{
font="Roboto",
extended=true,
size=14,
shadow=true
},1)

local function AddGenericPickup(self,itemname)
local pickup={
time=CurTime(),
name=itemname,
holdtime=5,
font="CustomHUDPickup",
shadowfont="CustomHUDPickup_Shadow",
fadein=0.04,
fadeout=0.3
}

surface.SetFont(pickup.font)
pickup.width,pickup.height=surface.GetTextSize(pickup.name)

local history=self.PickupHistory
 if#history>=15 then table.remove(history,1)end

 table.insert(history,pickup)
self.PickupHistoryLast=pickup.time

 return pickup
 end

 function GAMEMODE:HUDWeaponPickedUp(weapon)
if!LocalPlayer():IsValid()||!LocalPlayer():Alive()||!IsValid(weapon)||!isfunction(weapon.GetPrintName)then return end

 local pickup=AddGenericPickup(self,weapon:GetPrintName())
pickup.color=Color(255,200,50)
end

 function GAMEMODE:HUDItemPickedUp(itemname)
if!LocalPlayer():IsValid()||!LocalPlayer():Alive()then return end

 local pickup=AddGenericPickup(self,"#".. itemname)
pickup.color=Color(180,255,180)
end

 function GAMEMODE:HUDAmmoPickedUp(itemname,amount)
if!LocalPlayer():IsValid()||!LocalPlayer():Alive()then return end

 local text="#".. itemname .. "_ammo"

for _,v in ipairs(self.PickupHistory)do
 if v.name==text then
 v.amount=tostring(tonumber(v.amount)+amount)
v.time=CurTime()- v.fadein

 return
 end
 end

 local pickup=AddGenericPickup(self,text)
pickup.color=Color(180,200,255)
pickup.amount=tostring(amount)

local w,h=surface.GetTextSize(pickup.amount)
pickup.width=pickup.width+w+16
 end

 local draw_flags=rndx.NO_TR+rndx.NO_BR+rndx.MANUAL_COLOR

 function GAMEMODE:HUDDrawPickupHistory()
local x,y=ScrW()- self.PickupHistoryWide - 20,self.PickupHistoryTop
 local tall=0
 local wide=0

 for k,v in ipairs(self.PickupHistory)do
 if v.time>=CurTime()then continue end

 if v.y==nil then v.y=y end
 v.y=(v.y*5+y)/ 6

 local delta=(v.time+v.holdtime)- CurTime()
delta=delta/ v.holdtime

 local alpha=255

 if delta>1 - v.fadein then
 alpha=math.Clamp((1 - delta)*(255/ v.fadein),0,255)
elseif delta<v.fadeout then
 alpha=math.Clamp(delta*(255/ v.fadeout),0,255)
end

 v.x=x+self.PickupHistoryWide -(self.PickupHistoryWide*(alpha/ 255))


local rx,ry,rw,rh=math.Round(v.x - 4),math.Round(v.y -(v.height/ 2)- 4),math.Round(self.PickupHistoryWide+9),math.Round(v.height+8)
local color=v.color

 surface.SetDrawColor(0,0,0,alpha - 15)
rndx.Draw(8,rx,ry,rw,rh,nil,rndx.MANUAL_COLOR)

surface.SetDrawColor(color.r,color.g,color.b,alpha)
rndx.Draw(8,rx,ry,v.height+4,rh,nil,draw_flags)

surface.SetDrawColor(0,0,0,alpha)
rndx.DrawOutlined(8,rx,ry,rw,rh,nil,1,rndx.MANUAL_COLOR)


surface.SetTextColor(0,0,0,alpha)
surface.SetFont(v.shadowfont)

local tX,tY=v.x+v.height+8,(ry+(rh/ 2))- v.height/ 2

 for i=1,5 do
 surface.SetTextPos(tX,tY)
surface.DrawText(v.name)
end


 surface.SetTextColor(color.r,color.g,color.b,alpha)
surface.SetFont(v.font)
surface.SetTextPos(tX,tY)
surface.DrawText(v.name)

if v.amount then

 surface.SetTextColor(0,0,0,alpha)
surface.SetFont(v.shadowfont)

tX,tY=surface.GetTextSize(v.amount)
tX,tY=v.x+self.PickupHistoryWide - tX,ry+(rh/ 2)- tY/ 2

 for i=1,5 do
 surface.SetTextPos(tX,tY)
surface.DrawText(v.amount)
end


 surface.SetTextColor(color.r,color.g,color.b,alpha)
surface.SetFont(v.font)
surface.SetTextPos(tX,tY)
surface.DrawText(v.amount)
end

 y=y+v.height+16
 tall=tall+v.height+18
 wide=math.max(wide,v.width+v.height+24)

if alpha==0 then
 table.remove(self.PickupHistory,k)
end
 end

 self.PickupHistoryTop=(self.PickupHistoryTop*5+(ScrH()*0.75 - tall)/ 2)/ 6
 self.PickupHistoryWide=(self.PickupHistoryWide*5+wide)/ 6
 end
end)
