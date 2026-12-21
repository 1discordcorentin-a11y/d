-- oink.industries
-- lua source: lua/weapons/gmod_tool/stools/glide_engine_stream.lua
TOOL.Category="Glide"
TOOL.Name="#tool.glide_engine_stream.name"

TOOL.Information={
{name="left"},
{name="right"},
{name="reload"}
}

local function GetGlideVehicle(trace)
local ent=trace.Entity

 if Glide.DoesEntitySupportEngineStreamPreset(ent)then
 return ent
 end

 return false
end

function TOOL:CanSendData(veh)
if CLIENT&&!veh.OnCreateEngineStream then
 return false
 end

 local t=CurTime()

if self.fireCooldown&&t<self.fireCooldown then
 return false
 end

 self.fireCooldown=t+1

 return true
end

function TOOL:LeftClick(trace)
if!game.SinglePlayer()&&!IsFirstTimePredicted()then return end

 local veh=GetGlideVehicle(trace)
if!veh then return false end
 if!self:CanSendData(veh)then return end





 do
 local data=Glide.lastStreamPresetData

 if!data then
 Glide.Notify({
text="#tool.glide_engine_stream.no_data",
icon="materials/icon16/cancel.png",
sound="glide/ui/radar_alert.wav",
immediate=true
})

return false
 end

 data=Glide.FromJSON(Glide.lastStreamPresetData)

if table.IsEmpty(data)then
 Glide.Print("The Engine Stream data is empty!")
return false
 end

 Glide.StartCommand(Glide.CMD_UPLOAD_ENGINE_STREAM_PRESET,false)
net.WriteEntity(veh)
Glide.WriteTable(data)
net.SendToServer()
end

 return true
end

function TOOL:RightClick(_trace)
if!game.SinglePlayer()&&!IsFirstTimePredicted()then return end





 do
 Glide:OpenSoundEditor()
end

 return false
end

function TOOL:Reload(trace)
local veh=GetGlideVehicle(trace)
if!veh then return false end
 if!self:CanSendData(veh)then return false end





 return true
end

function TOOL.BuildCPanel(panel)
panel:Help("#tool.glide_engine_stream.desc")
end
