-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/minigames_scenarios/deathmatch/cl_deathmatch.lua
local minigames = DarkRP.Minigames
local Deathmatch = assert(minigames.scenarios.deathmatch, "Load the shared Deathmatch class before its client methods")
assert(Deathmatch.parent == DarkRP.MinigamesScenarios.BaseCombatScenario, "Deathmatch must inherit the combat base")

Deathmatch.FinishOnReload()

net.Receive("DarkRP.Minigames.DeathmatchCleanup", function()
	local center = net.ReadVector()
	local radius = net.ReadFloat()
	util.RemoveDecalsAt(center, radius, 0, false)
end)

function Deathmatch:OnFinish()
	self.orbit, self.orbitExpires = nil, nil
end

function Deathmatch:OnStart()
	self:Hook("Think", self.Think)
	self:Hook("InputMouseApply", self.InputMouseApply)
	self:Hook("CalcView", self.CalcView)
	self:Hook("PreDrawViewModel", self.HideViewModel)
	self:Hook("PreDrawPlayerHands", self.HideViewModel)
	self:Hook("HUDShouldDraw", self.HUDShouldDraw)
	self:Hook("HUDPaint", self.DrawScoreboard)
	self:Hook("StartCommand", self.StartCommand)
end

