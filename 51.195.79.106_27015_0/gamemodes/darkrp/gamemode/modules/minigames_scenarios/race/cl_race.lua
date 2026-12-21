-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/minigames_scenarios/race/cl_race.lua
local minigames = DarkRP.Minigames
local Race = assert(minigames.scenarios.race, "Load the shared Race class before its client methods")
assert(Race.parent == minigames.Scenario, "Race must inherit Scenario")
local fenceOriginHeight = 39.8831
local frameHeight = 191.8831
local gateLine = Material("cable/blue_elec")
local checkpointColor = Color(130, 255, 90)
local finishColor = Color(65, 170, 255)
local futureColor = Color(110, 145, 120, 150)

local function navigationPlayer(self)
	local pl = LocalPlayer()
	if self.state == "finishing" or self.state == "finished" then return end
	if not IsValid(pl) or not pl:GetNWBool("match_race") then return end
	if pl:GetNWString("match_scenario", "") ~= "race" then return end
	if pl:GetNWInt("match_instance") ~= self.serverInstanceId then return end

	return pl
end

function Race:OnPrepare()
	self:CreateGateFrames()
end

function Race:CreateGateFrames()
	if self.gateMesh then self.gateMesh:Destroy() end
	self.gateMesh, self.gateFrames = nil, nil
	self.gateMesh = DarkRP.CustomMesh.Load("combine_fence")
	self.gateFrames = {}

	for _, gate in ipairs(self.track.gates) do
		local yaw = (gate.b - gate.a):Angle().y
		local first, second = Matrix(), Matrix()
		-- The edited pole starts below its origin; local +Y points into its panel.
		first:SetTranslation(gate.a + Vector(0, 0, fenceOriginHeight))
		first:SetAngles(Angle(0, yaw - 90, 0))
		second:SetTranslation(gate.b + Vector(0, 0, fenceOriginHeight))
		second:SetAngles(Angle(0, yaw + 90, 0))
		table.insert(self.gateFrames, {
			first, second,
			lineStart = gate.a + Vector(0, 0, 4),
			lineEnd = gate.b + Vector(0, 0, 4),
		})
	end
end

function Race:OnStart()
	self:Hook("PostDrawTranslucentRenderables", self.DrawGates)
	self:Hook("HUDPaint", self.DrawRaceHUD)
	self:Hook("Think", self.UpdateNavigation)
	self:Hook("minimap-bottom", self.DrawRoute)
	self:Hook("minimap-top", self.DrawMapGates)
end

function Race:UpdateNavigation()
	local pl = navigationPlayer(self)
	if not pl then
		self.navigationRoute, self.navigationMarkers, self.navigationPosition = nil, nil, nil
		self.navigationProgress = nil
		return
	end

	local gateIndex = pl:GetNWInt("match_race_gate", 1)
	local lap = pl:GetNWInt("match_race_lap", 1)
	local finished = pl:GetNWFloat("match_race_finish_time", 0) > 0
	local changed = gateIndex ~= self.navigationGate or lap ~= self.navigationLap

	if changed or finished ~= self.navigationFinished or not self.navigationMarkers then
		self.navigationRoute, self.navigationPosition = nil, nil
		self.navigationProgress = nil
		self.navigationGate, self.navigationLap, self.navigationFinished = gateIndex, lap, finished
		self.navigationMarkers = {}

		for index, gate in ipairs(self.track.gates) do
			table.insert(self.navigationMarkers, {
				pos = (gate.a + gate.b) * .5,
				color = index == #self.track.gates and finishColor
					or (index == gateIndex and not finished and checkpointColor or futureColor),
				label = tostring(index),
			})
		end
	end

	if finished then return end

	local now = CurTime()
	local driving = DarkRP.Driving
	local vehicle = pl:GetVehicle()
	local pos = IsValid(vehicle) and vehicle:GetPos() or pl:GetPos()
	self.navigationProgress = driving.UpdateMapRouteProgress(self.navigationRoute, pos, self.navigationProgress)
	if now < (self.navigationNextBuild or 0) then return end
	if self.navigationRoute and self.navigationPosition:DistToSqr(pos) <= 128 * 128 then return end

	self.navigationNextBuild = now + 1
	local forward = IsValid(vehicle) and -vehicle:GetRight() or pl:GetForward()
	local path = driving.BuildMapRoute(pos, self:GetRouteWaypoints(gateIndex, pos), forward)
	self.navigationRoute = path and driving.PrepareMapRoute(path) or nil
	self.navigationProgress = driving.UpdateMapRouteProgress(self.navigationRoute, pos)
	self.navigationPosition = pos
end

function Race:DrawRoute(map)
	local pl = navigationPlayer(self)
	if not pl or pl:GetNWFloat("match_race_finish_time", 0) > 0 then return end
	if pl:GetNWInt("match_race_gate", 1) ~= self.navigationGate then return end
	if pl:GetNWInt("match_race_lap", 1) ~= self.navigationLap then return end

	DarkRP.Driving.DrawRoute(map, self.navigationRoute, checkpointColor, nil, self.navigationProgress)
end

function Race:DrawMapGates(map)
	if not navigationPlayer(self) then return end

	DarkRP.Driving.DrawWaypoints(map, self.navigationMarkers)
end

function Race:OnFinish()
	if self.gateMesh then self.gateMesh:Destroy() end
	self.gateMesh, self.gateFrames = nil, nil
	self.navigationRoute, self.navigationMarkers, self.navigationPosition = nil, nil, nil
	self.navigationNextBuild = nil
	self.navigationProgress = nil
end

function Race:DrawGates(depth, skybox)
	if depth or skybox then return end
	if not self.gateMesh or not self.gateFrames then return end

	local pl = LocalPlayer()
	local nextGate = pl:GetNWInt("match_race_gate", 1)
	local finished = pl:GetNWFloat("match_race_finish_time", 0) > 0
	render.SuppressEngineLighting(true)

	for index, frames in ipairs(self.gateFrames) do
		local active = index == nextGate and not finished
		local color = index == #self.track.gates and finishColor or checkpointColor
		render.SetBlend(active and 1 or .2)
		self.gateMesh:Draw(frames[1])
		self.gateMesh:Draw(frames[2])
		-- render.SetMaterial(gateLine)
		-- render.DrawBeam(frames.lineStart, frames.lineEnd, 4, 0, 1, color)
	end

	render.SetBlend(1)
	render.SuppressEngineLighting(false)
end

function Race:DrawScoreboard()
	local pl = LocalPlayer()
	if not IsValid(pl) or not pl:GetNWBool("match_race") then return end
	if pl:GetNWInt("match_instance") ~= self.serverInstanceId then return end

	local players = minigames.GetScoreboardPlayers(self)
	table.sort(players, function(first, second)
		local firstPlace = first:GetNWInt("match_race_place", 0)
		local secondPlace = second:GetNWInt("match_race_place", 0)
		if firstPlace <= 0 then firstPlace = math.huge end
		if secondPlace <= 0 then secondPlace = math.huge end
		if firstPlace ~= secondPlace then return firstPlace < secondPlace end

		return first:EntIndex() < second:EntIndex()
	end)

	local rows = {}
	local colors = minigames.ScoreboardColors
	for index, racer in ipairs(players) do
		local finishTime = racer:GetNWFloat("match_race_finish_time", 0)
		local lap = racer:GetNWInt("match_race_lap", 1)
		local laps = math.max(1, racer:GetNWInt("match_race_laps", 1))
		local gate = racer:GetNWInt("match_race_gate", 1)
		local progress = math.Clamp(((lap - 1) * #self.track.gates + gate - 1) / (laps * #self.track.gates), 0, 1)
		local color = racer == pl and colors.localPlayer or colors.opponent
		if finishTime > 0 and racer:GetNWInt("match_race_place") == 1 then color = colors.winner end
		local place = racer:GetNWInt("match_race_place", 0)
		if place <= 0 then place = index end

		table.insert(rows, {
			label = place .. ". " .. racer:Nick(),
			value = finishTime > 0 and string.format("%.2f", finishTime) or string.format("%d%%", math.floor(progress * 100)),
			color = color,
		})
	end

	table.insert(rows, {label = DarkRP.getPhrase("match_scoreboard_lap"),
		value = pl:GetNWInt("match_race_lap", 1) .. "/" .. pl:GetNWInt("match_race_laps", 1)})
	table.insert(rows, {label = DarkRP.getPhrase("match_scoreboard_gate"),
		value = pl:GetNWInt("match_race_gate", 1) .. "/" .. #self.track.gates})
	local startsAt = pl:GetNWFloat("match_race_starts_at", 0)
	local finishTime = pl:GetNWFloat("match_race_finish_time", 0)
	local elapsed = finishTime > 0 and finishTime or math.max(0, CurTime() - startsAt)
	table.insert(rows, {label = DarkRP.getPhrase("match_scoreboard_time"), value = string.format("%.2f", elapsed)})
	minigames.DrawScoreboard(rows)
end

function Race:DrawRaceHUD()
	local pl = LocalPlayer()
	if not pl:GetNWBool("match_race") then return end

	local x, y = ScrW() * .5, yscale(90)
	local startsAt = pl:GetNWFloat("match_race_starts_at", 0)
	local remaining = startsAt - CurTime()
	local finishTime = pl:GetNWFloat("match_race_finish_time", 0)
	local place = pl:GetNWInt("match_race_place", 1)
	local title = DarkRP.getPhrase("match_race_title")

	if remaining > 0 then
		title = DarkRP.getPhrase("match_race_countdown", math.ceil(remaining))
	elseif finishTime > 0 then
		title = DarkRP.getPhrase("match_race_finished", place, string.format("%.2f", finishTime))
	elseif remaining > -2 then
		title = DarkRP.getPhrase("match_race_go")
	end

	draw.BeautyText(title, "nx_hud", "nx_hud_shadow", x, y, color_white, .5, 0)
	self:DrawScoreboard()

	if remaining <= 0 and finishTime <= 0 then
		local gateIndex = pl:GetNWInt("match_race_gate", 1)
		local gate = self.track.gates[gateIndex]
		if not gate then return end

		local screen = ((gate.a + gate.b) * .5 + Vector(0, 0, frameHeight + 24)):ToScreen()
		if not screen.visible then return end

		draw.BeautyText(DarkRP.getPhrase(gateIndex == #self.track.gates and "match_race_finish" or "match_race_checkpoint"),
			"nx_hud_small", "nx_hud_small_shadow", screen.x, screen.y,
			gateIndex == #self.track.gates and finishColor or checkpointColor, .5, 1)
	end
end

