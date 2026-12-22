-- oink.industries
-- lua source: addons/pp_events/lua/entities/pp_minievent_gas/cl_init.lua
include("shared.lua")
function ENT:Draw() self:DrawModel() end
function ENT:StopGasAudio()
    if self.GasLoop then self.GasLoop:Stop() self.GasLoop=nil end
end
function ENT:Think()
    local p=LocalPlayer()
    local nearby=IsValid(p) and p:EyePos():DistToSqr(self:GetPos())<1600^2
    if nearby then
        if not self.GasLoop then
            self.GasLoop=CreateSound(self,"ambient/gas/steam2.wav")
            if self.GasLoop then self.GasLoop:SetSoundLevel(75) self.GasLoop:PlayEx(.32,75) end
        end
    else self:StopGasAudio() end
    self:SetNextClientThink(CurTime()+.25)
    return true
end
function ENT:OnRemove()
    self:StopGasAudio()
    self:StopSound("ambient/machines/steam_release_2.wav")
end
local function stopAll()
    for _,gas in ipairs(ents.FindByClass("pp_minievent_gas")) do
        if gas.StopGasAudio then gas:StopGasAudio() end
    end
end
hook.Add("ShutDown","PPME.GasAmbient",stopAll)
hook.Add("PreCleanupMap","PPME.GasAmbient",stopAll)

