-- oink.industries
-- lua source: gamemodes/darkrp/entities/entities/weed_rack/cl_init.lua
include("shared.lua")

local ACTION_PLANT, ACTION_GROW, ACTION_HARVEST, ACTION_LOCK, ACTION_TAKE_ONE, ACTION_TAKE_ALL, ACTION_EJECT = 0, 1, 2, 3, 4, 5, 6
local EVENT_HARVEST = 0
local DRAW_DISTANCE = 1200 * 1200
local SCREEN_DISTANCE = 400 * 400
local ANIMATE_DISTANCE = 1500 * 1500
local SCREEN_CORNER = Vector(13.14, 45.4, 66)
local SCALE_CORNER = Vector(10.28, -56, 7.6)
local SCREEN_SCALE = 0.02
local SCREEN_WIDTH, SCREEN_HEIGHT = 350, 320
local SCALE_WIDTH, SCALE_HEIGHT = 300, 55
local LIGHTS = {{Vector(0, 0, 44), 140}, {Vector(0, 0, 89), 140}, {Vector(0, -53, 45), 90}}
local DOOR_TRAVEL = 40
local DOOR_OPEN_TIME, DOOR_CLOSE_TIME = 1.48, 0.9
local DOOR_OPEN_DELAY = 0.45
local DOOR_PUSH = 0.2
local NETWORK_SETTLE = 0.3
local GRAVITY = 420
local POP_TIME, SLIDE_TIME, LAND_TIME, LIFT_TIME = 0.28, 0.32, 0.3, 0.4
local LAUNCH_SPACING, TAKE_SPACING = 0.16, 0.1
local MAX_FLIGHTS, MAX_TAKE_FLIGHTS = 24, 12
local SOUND_GAP = 0.08
local CHUTE_RISE = Vector(0, 7.9, 5)
local CHUTE_REST = Vector(0, -1.18, 1.86)
local ENTRY_OFFSET = Vector(8, 3.5, 22.6)
local MIDDLE_DECK = 47
local HEAP = {
	{-4.2, -4, 0}, {4.2, -4, 0}, {-4.2, 0, 0}, {4.2, 0, 0}, {-4.2, 4, 0}, {4.2, 4, 0},
	{-3, -3.8, 1}, {3, -3.8, 1}, {-3, 0, 1}, {3, 0, 1}, {-3, 3.8, 1}, {3, 3.8, 1},
	{-4, -3.6, 2}, {4, -3.6, 2}, {-4, 0.3, 2}, {4, 0.3, 2}, {-4, 3.9, 2}, {4, 3.9, 2},
	{-4, -2.2, 3}, {4, -2.2, 3}, {-4, 2.2, 3}, {4, 2.2, 3}, {0, -1.5, 4}, {0, 1.8, 4},
}
local SPIN = Angle(540, 360, 300)
local STAGE_MODELS = {[0] = "models/nater/weedplant_pot.mdl", [1] = "models/nater/weedplant_pot_planted.mdl", [8] = "models/nater/weedplant_pot_growing7.mdl"}
for stage = 2, 7 do
	STAGE_MODELS[stage] = "models/nater/weedplant_pot_growing" .. (stage - 1) .. ".mdl"
end
local leafColor = Color(120, 200, 110)
local dustColor = Color(200, 205, 195)
local disabledText = Color(120, 120, 120, 180)

local function jitter(index, salt, amount)
	return math.sin(index * 12.9898 + salt * 78.233) * amount
end

local function smoothStep(progress)
	return progress * progress * (3 - 2 * progress)
end

local function easeOutBack(progress)
	local overshoot = 1.70158
	return 1 + (overshoot + 1) * (progress - 1) ^ 3 + overshoot * (progress - 1) ^ 2
end

local function doorCurve(progress)
	local speed = 1 / (1 - DOOR_PUSH / 2)
	if progress < DOOR_PUSH then
		return speed * progress * progress / (2 * DOOR_PUSH)
	end
	return math.min(1, speed * (DOOR_PUSH / 2 + progress - DOOR_PUSH))
end

local function arc(from, to, height, progress)
	local pos = LerpVector(progress, from, to)
	pos.z = pos.z + height * 4 * progress * (1 - progress)
	return pos
end

local function timeText(seconds)
	seconds = math.max(0, seconds)
	return string.format("%d:%02d", math.floor(seconds / 60), math.floor(seconds % 60))
end

local function paintRow(_, w, h)
	draw.RoundedBox(0, 0, 0, w, h, DankUI.Panel)
	surface.SetDrawColor(DankUI.Outline)
	surface.DrawOutlinedRect(0, 0, w, h)
end

local function setEnabled(button, enabled)
	button:SetEnabled(enabled)
	if not enabled then
		button:SetTextColor(disabledText)
	end
end

local function shortName(ply)
	local name = ply:Nick()
	local cut = utf8.offset(name, 9)
	return cut and string.sub(name, 1, cut - 1) or name
end

function ENT:Initialize()
	self.Flights = {}
	self.Pending = 0
	self.Hold = {}
end

function ENT:SlotText(slot, now)
	if slot > self:UnlockedSlots() then return "Locked", disabledText end
	local state = self:SlotState(slot, now)
	if state == "empty" then return "Empty", disabledText end
	if state == "ready" then return "Ready", DankUI.CloudBlue end
	if state == "pot" then
		local needed = self:SlotValue("Size", slot) - self:SlotValue("Seeds", slot)
		return needed > 1 and "Needs " .. needed .. " seeds" or "Needs a seed", DankUI.TextColor
	end
	return "Growing " .. timeText(self:SlotValue("GrowEnd", slot) - now), DankUI.TextColor
end

function ENT:AttachmentLocal(name)
	self.Attachments = self.Attachments or {}
	if self.Attachments[name] == nil then
		local attachment = self:GetAttachment(self:LookupAttachment(name))
		self.Attachments[name] = attachment and self:WorldToLocal(attachment.Pos) or false
	end
	return self.Attachments[name] or nil
end

function ENT:SlotLocal(slot)
	return self:AttachmentLocal("slot" .. slot)
end

function ENT:HeapPose(index)
	local basket = self:AttachmentLocal("basket")
	if not basket then return end
	local i = math.Clamp(index, 1, #HEAP)
	local slot, seed = HEAP[i], i - 1
	return basket + Vector(slot[1] + jitter(seed, 3, 0.4), slot[2] + jitter(seed, 4, 0.4), slot[3] * 3.2 + 2.48),
		Angle(jitter(seed, 2, 20), 90 + jitter(seed, 5, 20) + (seed % 2) * 180, 70 + jitter(seed, 1, 15))
end

function ENT:PotModel(path)
	self.PotModels = self.PotModels or {}
	local model = self.PotModels[path]
	if IsValid(model) then return model end
	model = ClientsideModel(path)
	if not IsValid(model) then return end
	model:SetNoDraw(true)
	self.PotModels[path] = model
	return model
end

function ENT:BudModel()
	if IsValid(self.Bud) then return self.Bud end
	local item = Inventory.GetItem("weed")
	local model = item and ClientsideModel(item.Model)
	if not IsValid(model) then return end
	model:SetNoDraw(true)
	local mins, maxs = model:GetModelRenderBounds()
	model.AnchorCenter = (mins + maxs) * 0.5
	self.Bud = model
	return model
end

function ENT:DrawBud(center, ang, scale, squash)
	local model = self:BudModel()
	if not model then return end
	local offset = LocalToWorld(model.AnchorCenter * scale, angle_zero, vector_origin, ang)
	model:SetPos(self:LocalToWorld(center - offset))
	model:SetAngles(self:LocalToWorldAngles(ang))
	model:SetModelScale(scale)
	if squash and squash ~= 1 then
		local matrix = Matrix()
		matrix:Scale(Vector(1 + (1 - squash) * 0.6, 1 + (1 - squash) * 0.6, squash))
		model:EnableMatrix("RenderMultiply", matrix)
	end
	model:SetupBones()
	model:DrawModel()
	if squash and squash ~= 1 then
		model:DisableMatrix("RenderMultiply")
	end
end

function ENT:ShownBasket()
	local networked = self:GetBasket()
	local seen = self.BasketSeen
	if not seen or seen.value ~= networked then
		seen = {value = networked, at = CurTime()}
		self.BasketSeen = seen
	end
	if self.Shown == nil or ((self.Pending or 0) <= 0 and CurTime() - seen.at >= NETWORK_SETTLE) then
		self.Shown = networked
	end
	return self.Shown
end

function ENT:ScaleValue()
	return self:ShownBasket() + (self.ScaleExtra or 0)
end

function ENT:PlaySound(path, pos, level, pitch, volume)
	local now = CurTime()
	self.SoundAt = self.SoundAt or {}
	if now - (self.SoundAt[path] or 0) < SOUND_GAP then return end
	self.SoundAt[path] = now
	sound.Play(path, pos, level, pitch, volume)
end

function ENT:Particles(pos, count, speed, color)
	self.Emitter = self.Emitter or ParticleEmitter(pos)
	if not self.Emitter then return end
	self.Emitter:SetPos(pos)
	for index = 1, count do
		local direction = Vector(math.cos(index / count * math.pi * 2), math.sin(index / count * math.pi * 2), 0.4)
		local particle = self.Emitter:Add("particle/particle_smokegrenade", pos)
		if particle then
			particle:SetVelocity(direction * speed * 6 + VectorRand() * speed)
			particle:SetDieTime(0.5)
			particle:SetStartAlpha(80)
			particle:SetEndAlpha(0)
			particle:SetStartSize(1.5)
			particle:SetEndSize(4)
			particle:SetRoll(math.Rand(0, 360))
			particle:SetColor(color.r, color.g, color.b)
			particle:SetAirResistance(40)
		end
	end
end

function ENT:AddFlight(flight)
	flight.spinDirection = math.random(0, 1) == 0 and -1 or 1
	self.Pending = (self.Pending or 0) + 1
	self.Flights[#self.Flights + 1] = flight
end

function ENT:QueueHarvest(total, entries)
	local units = 0
	for _, entry in ipairs(entries) do
		units = units + entry.amount
	end
	local before = total - units
	self.Shown = math.min(self.Shown or before, before)
	local per = math.max(1, math.ceil(units / MAX_FLIGHTS))
	local start = math.max(CurTime(), self.NextLaunch or 0)
	local count = before
	for _, entry in ipairs(entries) do
		local from = self:SlotLocal(entry.slot)
		local sent = 0
		while from and sent < entry.amount do
			local amount = math.min(per, entry.amount - sent)
			local flight = {kind = "in", slot = entry.slot, from = from, amount = amount, total = count + amount}
			if not self:BuildPath(flight) then break end
			sent, count = sent + amount, count + amount
			flight.start = math.max(start, (self.LastLanding or 0) + LAUNCH_SPACING - flight.landAt)
			self.LastLanding = flight.start + flight.landAt
			self:AddFlight(flight)
			self.Hold[entry.slot] = math.max(self.Hold[entry.slot] or 0, flight.start + POP_TIME)
			start = flight.start + LAUNCH_SPACING
		end
	end
	self.NextLaunch = start
end

function ENT:QueueTake(total, amount)
	local count = total + amount
	local per = math.ceil(amount / math.min(amount, MAX_TAKE_FLIGHTS))
	local start = math.max(CurTime(), self.NextLaunch or 0)
	while count > total do
		local take = math.min(per, count - total)
		local pos, ang = self:HeapPose(math.min(count, #HEAP))
		if not pos then break end
		count = count - take
		self:AddFlight({kind = "out", from = pos, fromAng = ang, amount = take, total = count, start = start})
		start = start + TAKE_SPACING
	end
	self.NextLaunch = start
end

function ENT:BuildPath(flight)
	local basket, chute = self:AttachmentLocal("basket"), self:AttachmentLocal("chute")
	if not basket or not chute then return false end
	local seed = flight.total * 3 + flight.slot
	local plant = flight.from + Vector(jitter(seed, 6, 3), jitter(seed, 7, 3), 28 + jitter(seed, 8, 5))
	local popped = plant + Vector(0, 0, 6)
	local target, targetAng = self:HeapPose(flight.total)
	local legs = {{"pop", POP_TIME, plant, popped}}
	if flight.slot <= 3 then
		local top, exit = chute + CHUTE_RISE + CHUTE_REST, chute + CHUTE_REST
		top.x = math.Clamp(popped.x, -4, 4)
		exit.x = top.x
		local distance = popped:Distance(top)
		legs[2] = {"hop", 0.3 + distance / 220, popped, top, 6 + distance * 0.06}
		legs[3] = {"slide", SLIDE_TIME, top, exit}
		legs[4] = {"drop", math.sqrt(2 * math.max(exit.z - target.z, 1) / GRAVITY), exit, target}
	else
		local entry = basket + ENTRY_OFFSET
		local distance = popped:Distance(entry)
		legs[2] = {"toss", 0.45 + distance / 260, popped, entry, math.max(0, math.min(6 + distance * 0.05, MIDDLE_DECK - math.max(popped.z, entry.z)))}
		legs[3] = {"drop", math.sqrt(2 * math.max(entry.z - target.z, 1) / GRAVITY), entry, target}
	end
	legs[#legs + 1] = {"land", LAND_TIME, target, target}
	local at = 0
	for _, leg in ipairs(legs) do
		leg.at = at
		at = at + leg[2]
	end
	flight.legs, flight.landAt, flight.endAt, flight.targetAng = legs, legs[#legs].at, at, targetAng
	return true
end

function ENT:FlightPose(flight, elapsed)
	if flight.kind == "out" then
		if elapsed >= LIFT_TIME then return end
		local progress = elapsed / LIFT_TIME
		local ang = flight.fromAng
		return flight.from + Vector(0, 0, 12 * smoothStep(progress)), Angle(ang.p, ang.y + 360 * progress * flight.spinDirection, ang.r), 1 - progress * progress, "lift"
	end
	if not flight.legs and not self:BuildPath(flight) then return end
	if elapsed >= flight.endAt then return end
	local leg = flight.legs[1]
	for _, candidate in ipairs(flight.legs) do
		if elapsed >= candidate.at then
			leg = candidate
		end
	end
	local name, duration, from, to = leg[1], leg[2], leg[3], leg[4]
	local progress = math.Clamp((elapsed - leg.at) / duration, 0, 1)
	local decay = (1 - math.min(elapsed / flight.landAt, 1)) ^ 2
	local target = flight.targetAng
	local ang = Angle(target.p + SPIN.p * decay, target.y + SPIN.y * decay * flight.spinDirection, target.r + SPIN.r * decay)
	if name == "pop" then
		return LerpVector(smoothStep(progress), from, to), ang, Lerp(easeOutBack(progress), 0.3, 1), name
	elseif name == "hop" or name == "toss" then
		local pos = arc(from, to, leg[5], progress)
		if name == "hop" then
			pos.x = pos.x + 16 * progress * (1 - progress)
		end
		return pos, ang, 1, name
	elseif name == "slide" then
		return LerpVector(progress * progress, from, to), ang, 1, name
	elseif name == "drop" then
		local fall = progress * duration
		local pos = LerpVector(smoothStep(progress), from, to)
		pos.z = math.max(from.z - 0.5 * GRAVITY * fall * fall, to.z)
		return pos, ang, 1, name
	end
	local bounce = math.abs(math.sin(progress * math.pi * 2)) * (1 - progress) * 1.2
	return to + Vector(0, 0, bounce), target, 1, name, 1 - 0.18 * math.sin(math.min(progress * 4, 1) * math.pi) * (1 - progress)
end

function ENT:CountTake(flight)
	if flight.counted then return end
	flight.counted = true
	self.Shown = math.min(self.Shown or flight.total, flight.total)
	self.Pending = math.max(0, (self.Pending or 1) - 1)
end

function ENT:PhaseEffects(flight, phase)
	local pose = flight.pose
	local pos = self:LocalToWorld(pose and pose.pos or flight.from)
	if phase == "pop" then
		self:Particles(pos, 6, 2, leafColor)
		self:PlaySound("garrysmod/balloon_pop_cute.wav", pos, 60, 135 + math.random(-10, 10), 0.3)
	elseif phase == "slide" then
		self:PlaySound("physics/metal/metal_sheet_impact_soft2.wav", pos, 60, 125, 0.35)
	elseif phase == "land" then
		self:Particles(pos, 4, 1.5, dustColor)
		self:PlaySound("physics/rubber/rubber_tire_impact_soft1.wav", pos, 60, 105, 0.6)
		self:PlaySound("buttons/blip1.wav", self:LocalToWorld(SCALE_CORNER), 55, 150, 0.25)
		if flight.total == flight.amount then
			self:PlaySound("physics/metal/metal_grate_impact_soft1.wav", pos, 60, 110, 0.4)
		end
	elseif phase == "lift" then
		self:Particles(pos, 4, 1.5, leafColor)
		self:PlaySound("physics/body/body_medium_impact_soft1.wav", pos, 60, 145, 0.35)
		self:PlaySound("buttons/blip1.wav", self:LocalToWorld(SCALE_CORNER), 55, 120, 0.25)
	end
end

function ENT:EnterPhase(flight, phase, elapsed)
	local first = flight.phase == nil
	flight.phase = phase
	if flight.kind == "out" and first then
		self:CountTake(flight)
	end
	if phase == "land" and not flight.extra then
		flight.extra = true
		self.ScaleExtra = (self.ScaleExtra or 0) + flight.amount
	end
	local startedAt = 0
	for _, leg in ipairs(flight.legs or {}) do
		if leg[1] == phase then
			startedAt = leg.at
		end
	end
	if elapsed - startedAt < 0.25 then
		self:PhaseEffects(flight, phase)
	end
end

function ENT:FinishFlight(flight)
	if flight.kind == "out" then
		self:CountTake(flight)
		return
	end
	if flight.extra then
		self.ScaleExtra = math.max(0, (self.ScaleExtra or 0) - flight.amount)
	end
	self.Shown = math.max(self.Shown or 0, flight.total)
	self.Pending = math.max(0, (self.Pending or 1) - 1)
end

function ENT:UpdateFlights()
	local frame = FrameNumber()
	if self.FlightFrame == frame then return end
	self.FlightFrame = frame
	local now = CurTime()
	for index = #self.Flights, 1, -1 do
		local flight = self.Flights[index]
		local elapsed = now - flight.start
		if elapsed >= 0 then
			local pos, ang, scale, phase, squash = self:FlightPose(flight, elapsed)
			if not pos then
				self:FinishFlight(flight)
				table.remove(self.Flights, index)
			else
				flight.pose = {pos = pos, ang = ang, scale = scale, squash = squash}
				if phase ~= flight.phase then
					self:EnterPhase(flight, phase, elapsed)
				end
			end
		end
	end
end

function ENT:DoorFraction(now)
	local door = self.Door
	return Lerp(doorCurve(math.Clamp((now - door.at) / door.time, 0, 1)), door.from, door.to)
end

function ENT:UpdateDoor(now)
	local wanted = not self:GetLocked()
	local door = self.Door
	if not door then
		door = {open = wanted, from = wanted and 1 or 0, to = wanted and 1 or 0, at = 0, time = DOOR_CLOSE_TIME}
		self.Door = door
	elseif door.open ~= wanted then
		door.from, door.to, door.open = self:DoorFraction(now), wanted and 1 or 0, wanted
		door.at = now + (wanted and DOOR_OPEN_DELAY or 0)
		door.time = wanted and DOOR_OPEN_TIME or DOOR_CLOSE_TIME
		sound.Play(wanted and "cg/drug_vault/unlock.wav" or "cg/drug_vault/lock.wav", self:LocalToWorld(Vector(14, 20, 50)), 70, 100, 0.8)
	end
	local fraction = self:DoorFraction(now)
	if fraction == door.shown then return end
	door.shown = fraction
	local bone = self:LookupBone("door")
	if bone then
		self:ManipulateBonePosition(bone, Vector(0, -DOOR_TRAVEL * fraction, 0))
	end
end

function ENT:DrawPots(now)
	for slot = 1, WeedRack.Slots do
		local pos = self:SlotState(slot, now) ~= "empty" and self:SlotLocal(slot)
		local stage = (self.Hold[slot] or 0) > now and 8 or self:SlotStage(slot, now)
		local model = pos and self:PotModel(STAGE_MODELS[stage])
		if model then
			model:SetPos(self:LocalToWorld(pos))
			model:SetAngles(self:LocalToWorldAngles(Angle(0, slot * 60, 0)))
			model:SetupBones()
			model:DrawModel()
		end
	end
end

function ENT:DrawHeap()
	for index = 1, math.min(self:ShownBasket(), #HEAP) do
		local pos, ang = self:HeapPose(index)
		if not pos then return end
		self:DrawBud(pos, ang, 1)
	end
end

function ENT:DrawFlights()
	for _, flight in ipairs(self.Flights) do
		local pose = flight.phase and flight.pose
		if pose then
			self:DrawBud(pose.pos, pose.ang, pose.scale, pose.squash)
		end
	end
end

function ENT:DrawContents(now)
	self:DrawPots(now)
	self:DrawHeap()
	self:DrawFlights()
end

function ENT:DrawLights()
	for index, light in ipairs(LIGHTS) do
		local dynamic = DynamicLight(self:EntIndex() + (index - 1) * 4096)
		if dynamic then
			dynamic.pos = self:LocalToWorld(light[1])
			dynamic.r, dynamic.g, dynamic.b = 170, 60, 255
			dynamic.brightness = 1.4
			dynamic.decay = 1000
			dynamic.size = light[2]
			dynamic.dietime = CurTime() + 0.2
		end
	end
end

function ENT:DrawScreen(now)
	local ang = self:GetAngles()
	ang:RotateAroundAxis(ang:Up(), 90)
	ang:RotateAroundAxis(ang:Forward(), 90)
	cam.Start3D2D(self:LocalToWorld(SCREEN_CORNER), ang, SCREEN_SCALE)
		surface.SetDrawColor(DankUI.Background)
		surface.DrawRect(0, 0, SCREEN_WIDTH, SCREEN_HEIGHT)
		draw.SimpleText("WEED RACK", "dank_ui.medium", 14, 12, DankUI.TextColor)
		draw.SimpleText(self:GetLocked() and "LOCKED" or "OPEN", "dank_ui.small", SCREEN_WIDTH - 14, 20, self:GetLocked() and DankUI.Red or DankUI.CloudBlue, TEXT_ALIGN_RIGHT)
		surface.SetDrawColor(DankUI.Outline)
		surface.DrawRect(14, 54, SCREEN_WIDTH - 28, 2)
		for slot = 1, WeedRack.Slots do
			local y = 58 + (slot - 1) * 36
			local text, color = self:SlotText(slot, now)
			draw.SimpleText(tostring(slot), "dank_ui.20", 18, y + 18, DankUI.TextColor, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			draw.SimpleText(text, "dank_ui.20", SCREEN_WIDTH - 18, y + 18, color, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
		end
		surface.SetDrawColor(DankUI.Outline)
		surface.DrawRect(14, 276, SCREEN_WIDTH - 28, 2)
		draw.SimpleText("Basket", "dank_ui.20", 18, 298, DankUI.TextColor, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		draw.SimpleText(self:ScaleValue() .. "/" .. self:BasketLimit() .. " oz", "dank_ui.20", SCREEN_WIDTH - 18, 298, DankUI.CloudBlue, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
	cam.End3D2D()
end

function ENT:DrawScale()
	local ang = self:GetAngles()
	ang:RotateAroundAxis(ang:Up(), 90)
	ang:RotateAroundAxis(ang:Forward(), 90)
	cam.Start3D2D(self:LocalToWorld(SCALE_CORNER), ang, SCREEN_SCALE)
		surface.SetDrawColor(DankUI.Background)
		surface.DrawRect(0, 0, SCALE_WIDTH, SCALE_HEIGHT)
		draw.SimpleText(self:ScaleValue() .. " oz", "dank_ui.30", SCALE_WIDTH - 16, SCALE_HEIGHT / 2, DankUI.CloudBlue, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
	cam.End3D2D()
end

function ENT:Draw()
	local now = CurTime()
	self:UpdateDoor(now)
	self:DrawModel()
	if LocalPlayer():GetPos():DistToSqr(self:GetPos()) > DRAW_DISTANCE then return end
	self:UpdateFlights()
	self:DrawContents(now)
	render.RenderFlashlights(function()
		self:DrawContents(now)
	end)
	self:DrawLights()
end

function ENT:DrawTranslucent()
	self:DrawModel()
	if LocalPlayer():GetPos():DistToSqr(self:GetPos()) > SCREEN_DISTANCE then return end
	self:DrawScreen(CurTime())
	self:DrawScale()
end

function ENT:OnRemove()
	for _, model in pairs(self.PotModels or {}) do
		if IsValid(model) then
			model:Remove()
		end
	end
	if IsValid(self.Bud) then
		self.Bud:Remove()
	end
	if self.Emitter then
		self.Emitter:Finish()
		self.Emitter = nil
	end
end

local menu

local function sendAction(rack, action, slot)
	net.Start("WeedRack.Action")
		net.WriteEntity(rack)
		net.WriteUInt(action, 3)
		net.WriteUInt(slot or 0, 3)
	net.SendToServer()
end

local function addButton(frame, x, y, w, think, click)
	local button = vgui.Create("DButton", frame)
	button:SetSize(w, 40)
	button:SetPos(x, y)
	button.Think = think
	button.DoClick = click
	return button
end

local function openMenu(rack, isOwner)
	if IsValid(menu) then
		menu:Remove()
	end
	local frame = vgui.Create("dank_ui.frame")
	menu = frame
	frame:SetSize(380, isOwner and 508 or 458)
	frame:Center()
	frame:SetTitle("Weed Rack")
	local frameThink = frame.Think
	frame.Think = function(self)
		if frameThink then
			frameThink(self)
		end
		if not IsValid(rack) or LocalPlayer():GetPos():DistToSqr(rack:GetPos()) > WeedRack.UseRange ^ 2 then
			self:Close()
		end
	end
	local list = vgui.Create("dank_ui.scroll", frame)
	list:SetPos(10, 37)
	list:SetSize(frame:GetWide() - 20, 312)
	list:SetSpacing(3)
	for slot = 1, WeedRack.Slots do
		local row = vgui.Create("DPanel", list)
		row:SetSize(list:GetWide(), 46)
		row.Paint = paintRow
		local title = DankUI.CreateLabel(row, "", "dank_ui.small")
		title:SetPos(10, 3)
		local status = DankUI.CreateLabel(row, "", "dank_ui.small")
		status:SetPos(10, 23)
		local grow = vgui.Create("DButton", row)
		grow:SetSize(130, 30)
		grow:SetPos(row:GetWide() - 202, 8)
		grow.DoClick = function()
			sendAction(rack, ACTION_GROW, slot)
		end
		local eject = vgui.Create("DButton", row)
		eject:SetText("Eject")
		eject:SetSize(56, 30)
		eject:SetPos(row:GetWide() - 66, 8)
		eject.DoClick = function()
			sendAction(rack, ACTION_EJECT, slot)
		end
		row.Think = function()
			if not IsValid(rack) then return end
			local size = rack:SlotValue("Size", slot)
			local text, color = rack:SlotText(slot, CurTime())
			local slotOwner = rack:SlotValue("SlotOwner", slot)
			local name = IsValid(slotOwner) and slotOwner ~= LocalPlayer() and shortName(slotOwner) or "Pot " .. slot
			title:SetText(name .. (size > 1 and "  x" .. size or ""))
			title:SizeToContents()
			status:SetText(text)
			status:SetTextColor(color)
			status:SizeToContents()
			local _, growPrice = WeedRack.Prices(rack, LocalPlayer())
			eject:SetVisible(size > 0 and (isOwner or slotOwner == LocalPlayer()))
			grow:SetVisible(size > 0)
			setEnabled(grow, rack:SlotState(slot) == "pot" and not rack:FormulaProblem(LocalPlayer(), slot))
			grow:SetText(size >= WeedRack.MaxSize and "Max size" or "Formula " .. DarkRP.formatMoney(growPrice))
		end
		list:AddItem(row)
	end
	local basket = vgui.Create("DPanel", frame)
	basket:SetPos(10, 352)
	basket:SetSize(frame:GetWide() - 20, 46)
	basket.Paint = paintRow
	local basketLabel = DankUI.CreateLabel(basket, "", "dank_ui.small")
	basketLabel:SetPos(10, 13)
	local takeAll = vgui.Create("DButton", basket)
	takeAll:SetText("Take all")
	takeAll:SetSize(70, 30)
	takeAll:SetPos(basket:GetWide() - 80, 8)
	takeAll.DoClick = function()
		sendAction(rack, ACTION_TAKE_ALL)
	end
	local takeOne = vgui.Create("DButton", basket)
	takeOne:SetText("Take 1")
	takeOne:SetSize(60, 30)
	takeOne:SetPos(basket:GetWide() - 146, 8)
	takeOne.DoClick = function()
		sendAction(rack, ACTION_TAKE_ONE)
	end
	basket.Think = function()
		if not IsValid(rack) then return end
		local stored = rack:GetBasket()
		basketLabel:SetText("Basket: " .. stored .. "/" .. rack:BasketLimit() .. " oz")
		basketLabel:SizeToContents()
		setEnabled(takeAll, stored > 0)
		setEnabled(takeOne, stored > 0)
	end
	local half = (frame:GetWide() - 30) / 2
	addButton(frame, 10, 404, half, function(button)
		if not IsValid(rack) then return end
		local seedPrice = WeedRack.Prices(rack, LocalPlayer())
		local cost, first = 0, nil
		for slot = 1, WeedRack.Slots do
			if rack:SlotState(slot) == "pot" then
				local slotCost = seedPrice * (rack:SlotValue("Size", slot) - rack:SlotValue("Seeds", slot))
				first = first or slotCost
				cost = cost + slotCost
			end
		end
		setEnabled(button, cost > 0 and WeedRack.CanBuySupplies(LocalPlayer()) and LocalPlayer():canAfford(first))
		button:SetText(cost > 0 and "Plant all - " .. DarkRP.formatMoney(cost) or "Nothing to plant")
	end, function()
		sendAction(rack, ACTION_PLANT)
	end)
	addButton(frame, 20 + half, 404, half, function(button)
		if not IsValid(rack) then return end
		local ready = 0
		for slot = 1, WeedRack.Slots do
			if rack:SlotState(slot) == "ready" then
				ready = ready + 1
			end
		end
		setEnabled(button, ready > 0)
		button:SetText(ready > 0 and "Harvest all (" .. ready .. ")" or "Nothing ready")
	end, function()
		sendAction(rack, ACTION_HARVEST)
	end)
	if isOwner then
		local third = (frame:GetWide() - 40) / 3
		addButton(frame, 10, 454, third, function(button)
			if IsValid(rack) then
				button:SetText(rack:GetLocked() and "Unlock rack" or "Lock rack")
			end
		end, function()
			sendAction(rack, ACTION_LOCK)
		end)
		addButton(frame, 20 + third, 454, third, function(button)
			button:SetText("Access")
		end, function()
			RackAccess.OpenMenu(rack)
		end)
		addButton(frame, 30 + third * 2, 454, third, function(button)
			button:SetText("Upgrades")
		end, function()
			RackUpgrades.OpenMenu(rack)
		end)
	end
end

net.Receive("WeedRack.Menu", function()
	local rack = net.ReadEntity()
	local isOwner = net.ReadBool()
	if IsValid(rack) then
		openMenu(rack, isOwner)
	end
end)

net.Receive("WeedRack.Event", function()
	local rack = net.ReadEntity()
	local kind = net.ReadUInt(1)
	local total = net.ReadUInt(8)
	local count = net.ReadUInt(3)
	local entries = {}
	for index = 1, count do
		entries[index] = {slot = net.ReadUInt(3), amount = net.ReadUInt(8)}
	end
	if not IsValid(rack) or rack:GetClass() ~= "weed_rack" or not rack.Flights then return end
	if LocalPlayer():GetPos():DistToSqr(rack:GetPos()) > ANIMATE_DISTANCE then return end
	if kind == EVENT_HARVEST then
		rack:QueueHarvest(total, entries)
	elseif entries[1] then
		rack:QueueTake(total, entries[1].amount)
	end
end)

