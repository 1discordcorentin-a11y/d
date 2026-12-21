-- oink.industries
-- lua source: addons/outfitter/lua/outfitter/net.lua
local Tag='outfitter'
local NTag='OF'
local NTagSkin='OFSkin'

module(Tag,package.seeall)
_M.NTagSkin=NTagSkin
_M.NTag=NTag

hook.Add("NetData",Tag,function(...)return NetData(...)end)

function SHNetworkOutfit(pl,mdl,download_info,dependency_manifest)


if!mdl then
 mdl=nil
 download_info=nil
 dependency_manifest=nil
 end

 local encoded,err=mdl&&EncodeOutfitterPayload(mdl,download_info,dependency_manifest)
dbg("NetworkOutfit",pl,mdl,download_info,DependencyManifestID(dependency_manifest),('%q'):format(tostring(encoded)),err)
if!encoded then encoded=nil end

 pl:SetNetData(NTag,encoded)
end

 do
 function CyclePlayerModel(pl)
dbgn(2,"CyclePlayerModel()")
assert(!pl||pl==LocalPlayer())
net.Start(Tag)
net.SendToServer()
end
end





function NetData(plid,k,val)
if k~=NTag then return end

 local pl=findpl(plid)
dbg("NetData",pl||plid,k,"<-",val)
if!pl then
 dbgn(11,"Skip netdata callback for",plid)
return
 end

 OnPlayerVisible(pl,net.IsPlayerVarsBurst())
end


function OnPlayerVisible(pl,initial_sendings)

local new=pl:GetNetData(NTag)
local old=pl.outfitter_nvar

 if new==old then
 return
 end

 pl.outfitter_nvar_burst=initial_sendings

 local me=LocalPlayer()
if pl==me then
 timer.Simple(1,function()

end)
end


 if pl~=me&&new then
 if!IsEnabled()then
 pl.outfitter_nvar=nil
 dbgn(2,"OnPlayerVisible","IsEnabled",pl)
return
 end

 if VisibleFilter(me,pl)then
 dbgn(2,"OnPlayerVisible","VisibleFiltering",pl)
return
 end

 if IsHighPerf()then
 dbgn(2,"OnPlayerVisible","high perf blocking")
return
 end
 end



 local mdl,download_info,dependency_manifest
 if new then
 mdl,download_info,dependency_manifest=DecodeOutfitterPayload(new)

local ret=hook.Run("CanOutfit",pl,mdl,download_info)
if ret==false then return end
 if ret~=true then
 if!IsFriendly(pl)then
 dbgn(3,"OnPlayerVisible","unfriendly",pl)
return
 end
 end
 end

 pl.outfitter_nvar=new

 hook.Run("CouldOutfit",pl,mdl,download_info)

dbgn(2,"OnPlayerVisible",pl==me&&"SKIP"||pl,mdl||"UNSET?",download_info)

if pl==me then
 dbg("OnPlayerVisible","SKIP","LocalPlayer")
return
 end

 OnChangeOutfit(pl,mdl,download_info,nil,nil,dependency_manifest)
end

hook.Add("NetworkEntityCreated",Tag,function(ent)
if ent:IsPlayer()then
 OnPlayerVisible(ent)
elseif ent:GetClass()=="class C_HL2MPRagdoll"then
 local owner=ent:GetRagdollOwner()
if IsValid(owner)then
 OnDeathRagdollCreated(ent,owner)
return
 end
 end
end)

local function OnPlayerPVS(pl,inpvs)
if inpvs==false then return end
 OnPlayerInPVS(pl)
end

hook.Add("NotifyShouldTransmit",Tag,function(pl,inpvs)
if pl:IsPlayer()then
 OnPlayerPVS(pl,inpvs)
end
end)


function NetworkOutfit(...)
return SHNetworkOutfit(LocalPlayer(),...)
end

function RequestSkin(n)

RunConsoleCommand("cl_playerskin",tostring(n||1))

net.Start(NTagSkin)
net.WriteUInt(n||1,10)
net.SendToServer()
end

local NTagDebug='OFDebug'
_M.NTagDebug=NTagDebug



function SendDebugOutfitToBot(bot)
if!IsValid(bot)then return false,"no target"end
 if!bot:IsBot()then return false,"not a bot"end

 local me=LocalPlayer()
local mdl,download_info,skin,bodygroups,dep_manifest=me:OutfitInfo()
if!mdl then return false,"no outfit"end

 local bg={}
for k,v in pairs(bodygroups||{})do
 bg[#bg+1]=("%s=%d"):format(k,v)
end

 dbg("SendDebugOutfitToBot",bot,mdl,download_info,"skin",skin,"bodygroups",table.concat(bg,","))

net.Start(NTagDebug)
net.WriteEntity(bot)
net.WriteString(mdl)
net.WriteString(download_info&&tostring(download_info)||"")
net.WriteString(json.encode(dep_manifest||{}))
net.WriteUInt(skin||1,10)
net.WriteString(table.concat(bg,","))
net.SendToServer()

return true
end



function SendDebugClearOutfit(bot)
if!IsValid(bot)then return false,"no target"end
 if!bot:IsBot()then return false,"not a bot"end

 dbg("SendDebugClearOutfit",bot)

net.Start(NTagDebug)
net.WriteEntity(bot)
net.WriteString("")
net.WriteString("")
net.WriteString("")
net.WriteUInt(1,10)
net.WriteString("")
net.SendToServer()

return true
end

concommand.Add("outfitter_debug_setbot_outfit",function(pl,cmd,args)
local me=LocalPlayer()
if!IsValid(me)then return end

 local developer=GetConVar("developer")
if!developer||!developer:GetBool()||!me:IsAdmin()then
 chat.AddText("[Outfitter] Requires developer 1 and admin")
return
 end

 local bot
 local arg=tonumber(args[1])
if arg then
 bot=Entity(arg)
else
 local tr=me:GetEyeTrace()
if tr&&tr.Hit&&tr.HitNonWorld&&IsValid(tr.Entity)then
 bot=tr.Entity
 end
 end
 if!IsValid(bot)||!bot:IsBot()then
 chat.AddText("[Outfitter] Aim at a bot or pass its Entity index")
return
 end

 local ok,err=SendDebugOutfitToBot(bot)
if ok then
 chat.AddText("[Outfitter] Copied your outfit to ".. bot:Nick().. " (".. bot:EntIndex().. ")")
else
 chat.AddText("[Outfitter] ".. tostring(err))
end
end,nil,"Copy your outfit (model, skin, bodygroups) to the bot you're aiming at (developer 1 + admin)")

concommand.Add("outfitter_debug_clearbot_outfit",function(pl,cmd,args)
local me=LocalPlayer()
if!IsValid(me)then return end

 local developer=GetConVar("developer")
if!developer||!developer:GetBool()||!me:IsAdmin()then
 chat.AddText("[Outfitter] Requires developer 1 and admin")
return
 end

 local bot
 local arg=tonumber(args[1])
if arg then
 bot=Entity(arg)
else
 local tr=me:GetEyeTrace()
if tr&&tr.Hit&&tr.HitNonWorld&&IsValid(tr.Entity)then
 bot=tr.Entity
 end
 end
 if!IsValid(bot)||!bot:IsBot()then
 chat.AddText("[Outfitter] Aim at a bot or pass its Entity index")
return
 end

 local ok,err=SendDebugClearOutfit(bot)
if ok then
 chat.AddText("[Outfitter] Cleared the outfit of ".. bot:Nick().. " (".. bot:EntIndex().. ")")
else
 chat.AddText("[Outfitter] ".. tostring(err))
end
end,nil,"Remove the outfit from the bot you're aiming at (developer 1 + admin)")
