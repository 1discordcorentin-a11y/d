-- oink.industries
-- lua source: lua/weapons/gmod_tool/stools/easy_adv_ballsocket.lua


TOOL.Category="Constraints"
TOOL.Name="Easy Advanced Ballsocket"

TOOL.ClientConVar[ "xlock"]=0
TOOL.ClientConVar[ "ylock"]=0
TOOL.ClientConVar[ "zlock"]=0
TOOL.ClientConVar[ "onlyrotation"]=1
TOOL.ClientConVar[ "nocollide"]=1
TOOL.ClientConVar[ "lockvalue"]=0.1

 do
 language.Add("tool.easy_adv_ballsocket.name","Easy Advanced Ballsocket")
language.Add("tool.easy_adv_ballsocket.desc","It does Magic's!")
language.Add("tool.easy_adv_ballsocket.0","Primary: Select first entity.")
language.Add("tool.easy_adv_ballsocket.1","Primary: Select second entity.")
language.Add("tool.easy_adv_ballsocket.xlock","Lock X-Axis.")
language.Add("tool.easy_adv_ballsocket.ylock","Lock Y-Axis.")
language.Add("tool.easy_adv_ballsocket.zlock","Lock Z-Axis.")
language.Add("tool.easy_adv_ballsocket.onlyrotation","Free Movement.")
language.Add("tool.easy_adv_ballsocket.nocollide","No-Collide Entities.")
end

local function IsReallyValid(Ent)
if Ent&&Ent:IsValid()&&!Ent:IsPlayer()||Ent:IsWorld()then return true end
end

local function MessagePlayer(Ply,Msg)
Ply:SendLua("GAMEMODE:AddNotify('".. Msg .. "',NOTIFY_GENERIC,7);")
end

function TOOL:LeftClick(trace)
local Ent=trace.Entity
 local Ply=self:GetOwner()
if!IsReallyValid(Ent)then return false end

 if self:GetStage()==0 then if Ent:IsWorld()then return false end end

 do return true end

























































end

function TOOL:Reload(trace)
if!(self:GetStage()==0)then return false end

 local Ply=self:GetOwner()

local Ent=trace.Entity
 if!IsReallyValid(Ent)then return false end

 do return true end








end

function TOOL.BuildCPanel(Panel)
Panel:AddControl("Header",{
Text="Easy Advanced Ballsocket",
Description="Settings:"
})

Panel:AddControl("CheckBox",{
Label="#tool.easy_adv_ballsocket.xlock",
Description="",
Command="easy_adv_ballsocket_xlock"
})

Panel:AddControl("CheckBox",{
Label="#tool.easy_adv_ballsocket.ylock",
Description="",
Command="easy_adv_ballsocket_ylock"
})

Panel:AddControl("CheckBox",{
Label="#tool.easy_adv_ballsocket.zlock",
Description="",
Command="easy_adv_ballsocket_zlock"
})

Panel:AddControl("Label",{
Text=""
})

Panel:AddControl("CheckBox",{
Label="#tool.easy_adv_ballsocket.onlyrotation",
Description="",
Command="easy_adv_ballsocket_onlyrotation"
})

Panel:AddControl("CheckBox",{
Label="#tool.easy_adv_ballsocket.nocollide",
Description="",
Command="easy_adv_ballsocket_nocollide"
})
end
