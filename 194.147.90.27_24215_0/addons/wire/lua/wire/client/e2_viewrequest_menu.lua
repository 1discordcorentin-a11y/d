-- oink.industries
-- lua source: addons/wire/lua/wire/client/e2_viewrequest_menu.lua
local function AnswerRequest(accepted,initiator,chip)
net.Start("WireExpression2_AnswerRequest")
net.WriteUInt(accepted,8)
net.WriteEntity(initiator)
net.WriteEntity(chip)
net.SendToServer()
end

local viewRequests={}


local function ValidateRequest(initiator,chip)
if!viewRequests[initiator]||!viewRequests[initiator][chip]then return false end
 if!IsValid(initiator)then
 viewRequests[initiator]=nil
 return false
 end
 if!IsValid(chip)||chip:GetClass()~="gmod_wire_expression2"||CurTime()>viewRequests[initiator][chip].expiry then
 viewRequests[initiator][chip]=nil
 return false
 end
 return true
end

net.Receive("WireExpression2_ViewRequest",function()
local initiator,chip,name,expiry=net.ReadEntity(),net.ReadEntity(),net.ReadString(),net.ReadFloat()
if!viewRequests[initiator]then viewRequests[initiator]={}end
 viewRequests[initiator][chip]={name=name,expiry=expiry}
end)

list.Set("DesktopWindows","WireExpression2_ViewRequestMenu",{
title="View Requests",
icon="beer/wiremod/gate_e2",
onewindow=true,

init=function(icon,window)
window:SetTitle("Expression 2 View Requests")

window:SetSize(ScrW()*0.3,ScrH()*0.6)
window:SetSizable(true)
window:SetMinWidth(ScrW()*0.1)
window:SetMinHeight(ScrH()*0.2)

window:Center()

local reqList=vgui.Create("DListView",window)
reqList:Dock(FILL)
reqList:SetMultiSelect(false)

reqList:AddColumn("ID")
reqList:AddColumn("Requested By")
reqList:AddColumn("E2 Name")
reqList:AddColumn("Expires In")

for initiator,requests in pairs(viewRequests)do
 for chip,request in pairs(requests)do
 if ValidateRequest(initiator,chip)then
 local line=reqList:AddLine(tostring(chip:EntIndex()),initiator:Nick(),request.name,tostring(math.ceil(request.expiry - CurTime())))
line.initiator=initiator
 line.chip=chip
 end
 end
 end

 local frameCounter=-1
 function reqList:Think()

frameCounter=(frameCounter+1)%10
 if frameCounter~=0 then return end

 local displayed={}
for k,line in pairs(self:GetLines())do
 if!ValidateRequest(line.initiator,line.chip)then
 self:RemoveLine(k)
else
 line:SetColumnText(4,tostring(math.ceil(viewRequests[line.initiator][line.chip].expiry - CurTime())))
if!displayed[line.initiator]then displayed[line.initiator]={}end
 displayed[line.initiator][line.chip]=true
 end
 end

 for initiator,requests in pairs(viewRequests)do
 for chip,request in pairs(requests)do
 if(!displayed[initiator]||!displayed[initiator][chip])&&ValidateRequest(initiator,chip)then
 local line=self:AddLine(tostring(chip:EntIndex()),initiator:Nick(),request.name,tostring(math.ceil(request.expiry - CurTime())))
line.initiator=initiator
 line.chip=chip
 end
 end
 end
 end

 function reqList:OnRowRightClick(id,line)
local mnu=DermaMenu()

if!ValidateRequest(line.initiator,line.chip)then
 self:RemoveLine(id)
return
 end

 mnu:AddOption("Accept Once",function()
Derma_Query(
"Are you SURE you want "..line.initiator:Nick().." to have complete access to the code in your chip '"..viewRequests[line.initiator][line.chip].name.."'?\nThis means they are able to steal and redistribute it, so you should only do this if you are certain you can trust them",
"Confirm",
"Yes",function()
if ValidateRequest(line.initiator,line.chip)then
 AnswerRequest(1,line.initiator,line.chip)
self:RemoveLine(id)
viewRequests[line.initiator][line.chip]=nil
 end
 end,
"No",function()end
)
end)
mnu:AddOption("Accept Always",function()
Derma_Query(
"Are you SURE you want "..line.initiator:Nick().." to have complete access to the code in your chip '"..viewRequests[line.initiator][line.chip].name.."' for the duration the chip entity exists?\nThis means they are able to steal and redistribute it, as well as view any modifications you make to the chip, so you should only do this if you are certain you can trust them",
"Confirm",
"Yes",function()
if ValidateRequest(line.initiator,line.chip)then
 AnswerRequest(2,line.initiator,line.chip)
self:RemoveLine(id)
viewRequests[line.initiator][line.chip]=nil
 end
 end,
"No",function()end
)
end)
mnu:AddOption("Reject",function()
if ValidateRequest(line.initiator,line.chip)then
 AnswerRequest(0,line.initiator,line.chip)
self:RemoveLine(id)
viewRequests[line.initiator][line.chip]=nil
 end
 end)
mnu:Open()
end
 end
})
