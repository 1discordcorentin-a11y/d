-- oink.industries
-- lua source: addons/starfallex/lua/entities/starfall_processor/shared.lua
ENT.Type="anim"
ENT.Base="base_gmodentity"

ENT.PrintName="Starfall"
ENT.Author="Colonel Thirty Two"
ENT.Contact="initrd.gz@gmail.com"
ENT.Purpose=""
ENT.Instructions=""

ENT.Spawnable=false

ENT.Starfall=true
ENT.States={
Normal=1,
Error=2,
None=3,
}

local ENTMETA=FindMetaTable("Entity")
local Ent_IsValid,Ent_GetTable=ENTMETA.IsValid,ENTMETA.GetTable

function ENT:SetupDataTables()
self:NetworkVar("Int",0,"CPUus")
self:NetworkVar("Int",1,"CPUstate")
self:NetworkVar("Float",0,"CPUpercent")
end

function ENT:Compile(sfdata)
self:Destroy()
local newdata=sfdata~=nil
 if newdata then
 self.sfdata=sfdata
 self.owner=sfdata.owner
 sfdata.proc=self
 else
 sfdata=self.sfdata
 end

 if!(sfdata&&sfdata.files&&sfdata.files[sfdata.mainfile])then return end
 self.error=nil

 local ok,instance=SF.Instance.Compile(sfdata.files,sfdata.mainfile,self.owner,self,sfdata.superuser)
if!ok then self:Error(instance)return end
 sfdata.superuser=instance.player==SF.Superuser

 if newdata then
 local mainpp=instance.ppdata.files[instance.mainfile]
self.name=mainpp.scriptname||"Generic ( No-Name )"
self.author=mainpp.scriptauthor||"No-Author"








end

 self.instance=instance

 instance.runOnError=function(err)

if Ent_IsValid(self)then
 self:Error(err)
end
 end

 local ok,msg,traceback=instance:initialize()
if!ok then return end











 do
 net.Start("starfall_processor_clinit")
net.WriteEntity(self)
net.SendToServer()
end

 for k,v in ipairs(ents.FindByClass("starfall_screen"))do
 if v.link==self then instance:runScriptHook("componentlinked",instance.WrapObject(v))end
 end
 for k,v in ipairs(ents.FindByClass("starfall_hud"))do
 if v.link==self then instance:runScriptHook("componentlinked",instance.WrapObject(v))end
 end
end

function ENT:Destroy()
local instance=self.instance
 if instance then
 instance:runScriptHook("removed")
instance:deinitialize()
self.instance=nil
 end
end




function ENT:DependsOnFile(filename)
return self.sfdata.files[filename]~=nil
end

function ENT:GetGateName()
return self.name
end

function ENT:Error(err)
local ent_tbl=self:GetTable()
ent_tbl.error=err
 if ent_tbl.instance then

 if ent_tbl.instance.perf then
 local errus,errperc=ent_tbl.instance.perf:getCpuReadableMetrics()
ent_tbl.clErrorCPUus=errus
 ent_tbl.clErrorCPUpercent=errperc




 end
 ent_tbl.instance:deinitialize()
ent_tbl.instance=nil
 end

 local msg=string.match(err.message,"[^\n]+")||""
local traceback=err.traceback






 hook.Run("StarfallError",self,self.owner,CLIENT&&LocalPlayer()||Entity(0),self.sfdata&&self.sfdata.mainfile||"",msg,traceback)
SF.SendError(self,msg,traceback)
end

local function MenuOpen(ContextMenu,Option,Entity,Trace)
local ent=Entity
 if Entity:GetClass()=='starfall_screen'||Entity:GetClass()=="starfall_hud"then
 if!ent.link then return end
 ent=ent.link
 end
 local SubMenu=Option:AddSubMenu()
SubMenu:AddOption("Restart Clientside",function()
if!Ent_IsValid(ent)then return end
 ent:Compile()
end):SetIcon("icon16/arrow_refresh.png")

SubMenu:AddOption("Terminate Clientside",function()
if!Ent_IsValid(ent)then return end
 ent:Error({message="Terminated",traceback=""})
end):SetIcon("icon16/cancel.png")

SubMenu:AddOption("Open Global Permissions",function()
SF.Editor.openPermissionsPopup()
end):SetIcon("icon16/application_form.png")


local instance=ent.instance

 if instance&&instance.player==LocalPlayer()then
 if ent:GetReuploadOnReload()then
 SubMenu:AddOption("Disable reupload on reload",function()
if!Ent_IsValid(ent)then return end
 ent:SetReuploadOnReload(false)
end):SetIcon("icon16/cross.png")
else
 SubMenu:AddOption("Enable reupload on reload",function()
if!Ent_IsValid(ent)then return end
 ent:SetReuploadOnReload(true)
end):SetIcon("icon16/tick.png")
end
 end

 if instance&&instance.player~=SF.Superuser&&(instance.permissionRequest&&instance.permissionRequest.overrides&&table.Count(instance.permissionRequest.overrides)>0
||instance.permissionOverrides&&table.Count(instance.permissionOverrides)>0)then
 SubMenu:AddOption("Overriding Permissions",function()
if!Ent_IsValid(ent)then return end
 local pnl=vgui.Create("SFChipPermissions")
if pnl then pnl:OpenForChip(ent)end
 end)
end
end

properties.Add("starfall",{
MenuLabel="StarfallEx",
Order=999,
MenuIcon="icon16/starfall_icon.png",
Filter=function(self,ent,ply)
if!Ent_IsValid(ent)then return false end

 return ent.Starfall||ent.link&&ent.link.Starfall
 end,
MenuOpen=MenuOpen,
Action=function(self,ent)end
})

local hudsToSync=setmetatable({},{__index=function(t,k)local r={}t[k]=r return r end})
local function syncHud(ply,chip,activator,enabled)
if next(hudsToSync)==nil then
 hook.Add("Think","SF_SyncHud",function()
for ply,v in pairs(hudsToSync)do
 for chip,tbl in pairs(v)do
 net.Start("starfall_hud_set_enabled")
net.WriteEntity(ply)
net.WriteEntity(chip)
net.WriteEntity(tbl[1])
net.WriteBool(tbl[2])
do net.SendToServer()end
 end
 hudsToSync[ply]=nil
 end
 hook.Remove("Think","SF_SyncHud")
end)
end
 hudsToSync[ply][chip]={activator||game.GetWorld(),enabled}
end

net.Receive("starfall_hud_set_enabled",function(len,sender)
local ply=net.ReadEntity()


local chip=net.ReadEntity()
local activator=net.ReadEntity()
local enabled=net.ReadBool()
if Ent_IsValid(ply)&&ply:IsPlayer()&&Ent_IsValid(chip)&&chip.ActiveHuds then
 SF.EnableHud(ply,chip,activator,enabled,true)
end
end)

local function runHudHooks(ply,chip,activator,enabled)
local instance=chip.instance
 if instance then
 instance:runScriptHook(enabled&&"hudconnected"||"huddisconnected",instance.WrapObject(activator),instance.WrapObject(ply))
instance:RunHook(enabled&&"starfall_hud_connected"||"starfall_hud_disconnected",activator,ply)
end
end

local function isVehicleOrHudControlsLocked(activator)
if activator.locksControls then
 return activator
 end
 activator=SF.HudVehicleLinks[activator]
if activator then
 for v in pairs(activator)do
 if v.locksControls then
 return v
 end
 end
 end
end















































do
 local Hint_FirstPrint=true
 function SF.EnableHud(ply,chip,activator,enabled,dontsync)
enabled=enabled||nil
 local changed=chip.ActiveHuds[ply]~=enabled
 chip.ActiveHuds[ply]=enabled

 if changed then
 local enabledBy=Ent_IsValid(chip.owner)&&(" by "..chip.owner:Nick())||""
if enabled then
 if Hint_FirstPrint then
 LocalPlayer():ChatPrint("Starfall HUD enabled"..enabledBy..". NOTE: Type 'sf_hud_unlink' in the console to disconnect yourself from all HUDs.")
Hint_FirstPrint=nil
 else
 LocalPlayer():ChatPrint("Starfall HUD enabled"..enabledBy..".")
end
 else
 LocalPlayer():ChatPrint("Starfall HUD disconnected"..enabledBy..".")
end
 runHudHooks(ply,chip,activator,enabled)
if!dontsync then syncHud(ply,chip,activator,enabled)end
 end
 end

 concommand.Add("sf_hud_unlink",function()
local ply=LocalPlayer()
for k,v in ipairs(ents.FindByClass("starfall_processor"))do
 if v.ActiveHuds[ply]then
 SF.EnableHud(ply,v,nil,false)

local instance=v.instance
 if instance&&instance.permissionOverrides then
 instance.permissionOverrides.enablehud=nil
 end
 end
 end
 ply:ChatPrint("Disconnected from all Starfall HUDs.")
end)
end

function SF.LinkEnt(self,ent,transmit)
local changed=self.link~=ent
 if changed then
 local oldlink=self.link
 self.link=ent

 if Ent_IsValid(oldlink)then
 local instance=oldlink.instance
 if instance then
 instance:runScriptHook("componentunlinked",instance.WrapObject(self))
end
 end
 if Ent_IsValid(ent)then
 local instance=ent.instance
 if instance then
 instance:runScriptHook("componentlinked",instance.WrapObject(self))
end
 end
 end










end
