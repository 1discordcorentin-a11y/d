-- oink.industries
-- lua source: addons/starfallex/lua/starfall/libs_sh/darkrp2.lua
timer.Simple(0,function()
if util.NetworkStringToID("sf_moneyrequest")~=0 then


 do
 print("SF: This server has loganlearner/starfall-darkrp-library installed, which is obsolete as StarfallEx now has a built-in DarkRP library. The built-in library will be disabled. If you experience any problems with DarkRP-specific code, this might be why!")
end
 end
end)

local checkluatype=SF.CheckLuaType
local checkpattern=SF.CheckPattern
local registerprivilege=SF.Permissions.registerPrivilege
local IsValid=FindMetaTable("Entity").IsValid

hook.Add("StarfallProcessDocs","DarkRP",function(docs)
if DarkRP then return end
 docs.Libraries.darkrp=nil
 docs.Hooks.moneyPrinterCatchFire=nil
 docs.Hooks.moneyPrinterPrinted=nil
 docs.Hooks.moneyPrinterPrintMoney=nil
 docs.Hooks.playerWalletChanged=nil
 docs.Hooks.lockdownEnded=nil
 docs.Hooks.lockdownStarted=nil
 docs.Hooks.addLaw=nil
 docs.Hooks.removeLaw=nil
 docs.Hooks.resetLaws=nil
 docs.Hooks.lockpickStarted=nil
 docs.Hooks.onLockpickCompleted=nil
end)
















local checksafety,assertsafety
do
 local whitelist={
["nil"]=true,
["boolean"]=true,
["number"]=true,
["string"]=true,
}
local pairs=pairs
 local type=type
 function checksafety(...)
for k,v in pairs({...})do
 if!whitelist[type(v)]then
 return false
 end
 end
 return true
 end
 local table_remove=table.remove
 local unpack=unpack
 function assertsafety(...)
local args={...}
for i=#args,1,-1 do
 if!whitelist[type(args[i])]then
 table_remove(args,i)
end
 end
 return unpack(args)
end
end


SF.BlacklistedDarkRPVars={
hitTarget=true,
}

local givemoneyBurst,moneyrequestBurst,debugCvar
local function printDebug(msg,request)
if!debugCvar:GetBool()then return end
 if request then
 print(msg,request)
else
 print(msg)
end
end

local manager={}
SF.MoneyRequestManager=manager
local requestClass={}
requestClass.__index=requestClass
manager.requestClass=requestClass
function requestClass:new(sender,receiver,amount,message,expiry,instance,callbackSuccess,callbackFailure)
return setmetatable({
sender=sender,
receiver=receiver,
amount=amount,
message=message,
expiry=expiry,
instance=instance,
callbackSuccess=callbackSuccess,
callbackFailure=callbackFailure
},self)
end
function requestClass:__tostring()
return string.format(
"%s from %s to %s, expiring in %.02f seconds",
DarkRP.formatMoney(self.amount),
IsValid(self.sender)&&self.sender:SteamID()||"<INVALID>",
IsValid(self.receiver)&&self.receiver:SteamID()||"<INVALID>",
self.expiry-CurTime()
)
end



































































































































































do
 debugCvar=CreateConVar("sf_moneyrequest_verbose_cl",1,FCVAR_ARCHIVE,"Prints information about money requests to console.",0,1)


SF.BlockedMoneyRequests=SF.SavedUserList("blocked_moneyrequest","blocked users from sending you money requests")


local function createMoneyRequestPanel(receiver,amount,expiry,message)
local self=vgui.Create("StarfallFrame")
local w,h=350,250
 self:SetSize(w,h)
self:Center()
self:SetTitle("StarfallEx money request")
self:MakePopup()

local startTime=SysTime()
local desc=vgui.Create("DLabel",self)
desc:SetText(string.format("A Starfall processor owned by %q (%s) is asking you for %s. Would you like to send them money?",receiver:GetName(),receiver:SteamID(),DarkRP.formatMoney(amount)))
desc:SetAutoStretchVertical(true)
desc:SetWrap(true)
desc:Dock(TOP)
if message then
 local descGivenDisclaimer=vgui.Create("DLabel",self)
descGivenDisclaimer:SetText("The following reason was provided:")
descGivenDisclaimer:SetAutoStretchVertical(true)
descGivenDisclaimer:DockMargin(0,5,0,0)
descGivenDisclaimer:Dock(TOP)
local descGiven=vgui.Create("DTextEntry",self)
descGiven:SetHeight(60)
descGiven:SetText(message)
descGiven:SetEnabled(false)
descGiven:DockMargin(0,5,0,0)
descGiven:Dock(TOP)
end
 local descExpires=vgui.Create("DLabel",self)
descExpires:SetText("This request expires in XXX seconds.")
descExpires:SetWrap(true)
descExpires:DockMargin(0,5,0,0)
descExpires:Dock(TOP)
local blockRequests=vgui.Create("DCheckBoxLabel",self)
blockRequests:SetText("Block future money requests from this user")
blockRequests:SetWrap(true)
blockRequests:DockMargin(0,5,0,0)
blockRequests:Dock(TOP)
local buttons=vgui.Create('Panel',self)
buttons:DockMargin(0,5,0,0)
buttons:Dock(BOTTOM)
local btnDecline=vgui.Create("StarfallButton",buttons)
btnDecline:Dock(LEFT)
btnDecline:SetText("Decline")
btnDecline:SetAutoSize(false)
btnDecline:SetWidth(w*0.5)


local receiverSteamID=receiver:SteamID()
local receiverIndex=receiver:EntIndex()

function btnDecline.DoClick()
RunConsoleCommand("sf_moneyrequest",0,"decline",receiverIndex)
self:Close()
end
 local btnAccept=vgui.Create("StarfallButton",buttons)
btnAccept:Dock(RIGHT)
btnAccept:SetText("Accept (Wait XXX seconds)")
btnAccept:SetAutoSize(false)
btnAccept:SetWidth(w*0.5)
function btnAccept.DoClick()
RunConsoleCommand("sf_moneyrequest",0,"accept",receiverIndex)
self:Close()
end
 function self:OnClose()
if blockRequests:GetChecked()then
 SF.BlockedMoneyRequests:add(receiverSteamID)
end
 end
 local me=LocalPlayer()
local function updateAcceptEnabled(bool)
local timeUntilSafe=2-(SysTime()-startTime)
if timeUntilSafe>=0 then
 btnAccept:SetEnabled(false)
btnAccept:SetText(string.format("Accept (Wait %s)",string.NiceTime(math.ceil(timeUntilSafe))))
else
 btnAccept:SetText("Accept")
if!me:canAfford(amount)then
 btnAccept:SetEnabled(false)
else
 if bool==nil then
 bool=blockRequests:GetChecked()
end
 btnAccept:SetEnabled(!bool)
end
 end
 end
 blockRequests.OnChange=updateAcceptEnabled
 updateAcceptEnabled()
function self:Think()
updateAcceptEnabled()
local remaining=expiry-CurTime()
descExpires:SetText(string.format("This request expires in %s.",string.NiceTime(remaining)))
if remaining<=0 then
 self:Close()
end
 end
 self:Open()
end


 function manager:receive()
local receiver,amount,expiry,length=net.ReadEntity(),net.ReadUInt(32),net.ReadFloat(),net.ReadUInt(8)
local message
 if length>0 then
 message=net.ReadData(length)
end
 return requestClass:new(LocalPlayer(),receiver,amount,message,expiry)
end
 net.Receive("sf_moneyrequest2",function()
local request=manager:receive()
local receiver,amount,expiry,message=request.receiver,request.amount,request.expiry,request.message
 if!IsValid(receiver)||amount==0||expiry<=CurTime()then
 printDebug("SF: Ignoring malformed request.",request)
end
 printDebug("SF: Received money request.",request)
if SF.BlockedUsers:contains(receiver:SteamID())then
 RunConsoleCommand("sf_moneyrequest",0,"decline",receiver:EntIndex())
return printDebug("SF: Ignoring money request because the receiver is in \"SF.BlockedUsers\".",request)
elseif SF.BlockedMoneyRequests:contains(receiver:SteamID())then
 RunConsoleCommand("sf_moneyrequest",0,"decline",receiver:EntIndex())
return printDebug("SF: Ignoring money request because the receiver is in \"SF.BlockedMoneyRequests\".",request)
end
 createMoneyRequestPanel(receiver,amount,expiry,message)
end)
end












































































































































































SF.RegisterLibrary("darkrp")

return function(instance)

if!DarkRP then return end

if util.NetworkStringToID("sf_moneyrequest")~=0 then
 if CLIENT&&instance.player==LocalPlayer()then
 print("SF: This server has loganlearner/starfall-darkrp-library installed, which is obsolete as StarfallEx now has a built-in DarkRP library. The built-in library will be disabled. If you experience any problems with DarkRP-specific code, this might be why!")
end
 return
end

local darkrp_library=instance.Libraries.darkrp
local ply_meta=instance.Types.Player
local player_methods,plywrap,plyunwrap=ply_meta.Methods,ply_meta.Wrap,ply_meta.Unwrap
local ent_meta=instance.Types.Entity
local ents_methods,ewrap,eunwrap=ent_meta.Methods,ent_meta.Wrap,ent_meta.Unwrap

local checkpermission=instance.player==SF.Superuser&&function()end||SF.Permissions.check




function darkrp_library.formatMoney(n)
checkluatype(n,TYPE_NUMBER)
return assertsafety(DarkRP.formatMoney(n))
end



function darkrp_library.getAvailableVehicles()
return instance.Sanitize(DarkRP.getAvailableVehicles())
end



function darkrp_library.getCategories()
return instance.Sanitize(DarkRP.getCategories())
end



function darkrp_library.getFoodItems()
local tbl=DarkRP.getFoodItems()
return tbl&&instance.Sanitize(tbl)||nil
end



function darkrp_library.getLaws()
return instance.Sanitize(DarkRP.getLaws())
end



function darkrp_library.getCustomShipments()
return CustomShipments&&instance.Sanitize(CustomShipments)||nil
end




function darkrp_library.isDarkRPVarBlacklisted(k)
checkluatype(k,TYPE_STRING)
return SF.BlacklistedDarkRPVars[k]==true
end


















































































































do



 function darkrp_library.openF1Menu()
if instance.player~=SF.Superuser&&instance.player~=LocalPlayer()then SF.Throw("may not use this function on anyone other than owner",2)return end
 DarkRP.openF1Menu()
end




 function darkrp_library.closeF1Menu()
if instance.player~=SF.Superuser&&instance.player~=LocalPlayer()then SF.Throw("may not use this function on anyone other than owner",2)return end
 DarkRP.closeF1Menu()
end




 function darkrp_library.openF4Menu()
if instance.player~=SF.Superuser&&instance.player~=LocalPlayer()then SF.Throw("may not use this function on anyone other than owner",2)return end
 DarkRP.openF4Menu()
end




 function darkrp_library.closeF4Menu()
if instance.player~=SF.Superuser&&instance.player~=LocalPlayer()then SF.Throw("may not use this function on anyone other than owner",2)return end
 DarkRP.closeF4Menu()
end




 function darkrp_library.toggleF4Menu()
if instance.player~=SF.Superuser&&instance.player~=LocalPlayer()then SF.Throw("may not use this function on anyone other than owner",2)return end
 DarkRP.toggleF4Menu()
end




 function darkrp_library.openKeysMenu()
if instance.player~=SF.Superuser&&instance.player~=LocalPlayer()then SF.Throw("may not use this function on anyone other than owner",2)return end
 DarkRP.openKeysMenu()
end




 function darkrp_library.openPocketMenu()
if instance.player~=SF.Superuser&&instance.player~=LocalPlayer()then SF.Throw("may not use this function on anyone other than owner",2)return end
 DarkRP.openPocketMenu()
end
end
























function darkrp_library.getDoorOwner(ent)
local owner=eunwrap(ent):getDoorOwner()
if owner then return plywrap(owner)end
end





function darkrp_library.getKeysTitle(ent)
return assertsafety(eunwrap(ent):getKeysTitle())
end




function darkrp_library.isDoor(ent)
return assertsafety(eunwrap(ent):isDoor())
end




function darkrp_library.isKeysOwned(ent)
return assertsafety(eunwrap(ent):isKeysOwned())
end





function darkrp_library.isKeysOwnedBy(ent,ply)
ply=plyunwrap(ply)
return assertsafety(eunwrap(ent):isKeysOwnedBy(ply))
end




function darkrp_library.isMoneyBag(ent)
return assertsafety(eunwrap(ent):isMoneyBag())
end





function darkrp_library.getMoneyAmount(ent)
ent=eunwrap(ent)
return ent.Getamount&&assertsafety(ent:Getamount())||nil
end





function darkrp_library.getShipmentCount(ent)
ent=eunwrap(ent)
return ent.Getcount&&assertsafety(ent:Getcount())||nil
end






function darkrp_library.getShipmentContentsIndex(ent)
ent=eunwrap(ent)
return ent.Getcontents&&assertsafety(ent:Getcontents())||nil
end





function darkrp_library.getShipmentContents(ent)
ent=eunwrap(ent)
if!CustomShipments||!ent.Getcontents then return end
 return instance.Sanitize(CustomShipments[ent:Getcontents()])
end











































do




 function darkrp_library.isInRoom(ply)
local bool=plyunwrap(ply):isInRoom()
instance:checkCpu()
return assertsafety(bool)
end
end





function darkrp_library.canAfford(ply,amount)
checkluatype(amount,TYPE_NUMBER)
return assertsafety(plyunwrap(ply):canAfford(amount))
end





function darkrp_library.canKeysLock(ply,door)
return assertsafety(plyunwrap(ply):canKeysLock(eunwrap(door)))
end





function darkrp_library.canKeysUnlock(ply,door)
return assertsafety(plyunwrap(ply):canKeysUnlock(eunwrap(door)))
end








function darkrp_library.getDarkRPVar(ply,k)
checkluatype(k,TYPE_STRING)
if instance.player~=SF.Superuser&&SF.BlacklistedDarkRPVars[k]then return end
 return assertsafety(plyunwrap(ply):getDarkRPVar(k))
end




function darkrp_library.getJobTable(ply)
return instance.Sanitize(plyunwrap(ply):getJobTable())
end




function darkrp_library.getPocketItems(ply)
return instance.Sanitize(plyunwrap(ply):getPocketItems())
end




function darkrp_library.getWantedReason(ply)
return assertsafety(plyunwrap(ply):getWantedReason())
end




function darkrp_library.hasDarkRPPrivilege(ply,priv)
checkluatype(priv,TYPE_STRING)
return assertsafety(plyunwrap(ply):hasDarkRPPrivilege(priv))
end




function darkrp_library.isArrested(ply)
return assertsafety(plyunwrap(ply):isArrested())
end




function darkrp_library.isChief(ply)
return assertsafety(plyunwrap(ply):isChief())
end




function darkrp_library.isCook(ply)
return assertsafety(plyunwrap(ply):isCook())
end




function darkrp_library.isCP(ply)
return assertsafety(plyunwrap(ply):isCP())
end




function darkrp_library.isHitman(ply)
return assertsafety(plyunwrap(ply):isHitman())
end




function darkrp_library.isMayor(ply)
return assertsafety(plyunwrap(ply):isMayor())
end




function darkrp_library.isMedic(ply)
return assertsafety(plyunwrap(ply):isMedic())
end




function darkrp_library.isWanted(ply)
return assertsafety(plyunwrap(ply):isWanted())
end





function darkrp_library.getMoney(ply)
if instance.player~=SF.Superuser&&SF.BlacklistedDarkRPVars.money then return end
 return assertsafety(plyunwrap(ply):getDarkRPVar("money"))
end

end
