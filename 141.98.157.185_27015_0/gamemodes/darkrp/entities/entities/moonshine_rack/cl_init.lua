-- oink.industries
-- lua source: gamemodes/darkrp/entities/entities/moonshine_rack/cl_init.lua
include("shared.lua")

local ACTION_BUY, ACTION_FILL, ACTION_TAKE, ACTION_LOCK, ACTION_EJECT = 0, 1, 2, 3, 4
local DRAW_DISTANCE = 1200 * 1200
local SCREEN_DISTANCE = 400 * 400
local SCREEN_CORNER = Vector(18.64, 86.4, 66)
local SCREEN_SCALE = 0.02
local SCREEN_WIDTH, SCREEN_HEIGHT = 350, 320
local LIGHTS = {{Vector(0, -49, 70), 120}, {Vector(0, 0, 70), 120}, {Vector(0, 49, 70), 120}}
local DOOR_TRAVEL = 34
local DOOR_OPEN_TIME, DOOR_CLOSE_TIME = 1.48, 0.9
local DOOR_OPEN_DELAY = 0.45
local DOOR_PUSH = 0.2
local DOOR_SOUND = Vector(19, 0, 45)
local HIDDEN = Vector(0.001, 0.001, 0.001)
local JAR_MODEL = "models/cg/moonshine_rack/moonshine_jar.mdl"
local SLIDE_TIME = 0.8
local DRIP_TOP, DRIP_LENGTH = 31.15, 6
local glowMaterial = Material("sprites/light_glow02_add")
local orange = Color(235, 140, 0)
local lampBrewing = Color(90, 255, 120)
local lampIdle = Color(255, 170, 60)
local disabledText = Color(120, 120, 120, 180)

local function doorCurve(progress)
	local speed = 1 / (1 - DOOR_PUSH / 2)
	if progress < DOOR_PUSH then
		return speed * progress * progress / (2 * DOOR_PUSH)
	end
	return math.min(1, speed * (DOOR_PUSH / 2 + progress - DOOR_PUSH))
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

local function screenAngle(ang)
	ang:RotateAroundAxis(ang:Up(), 90)
	ang:RotateAroundAxis(ang:Forward(), 90)
	return ang
end

local function smooth(progress)
	progress = math.Clamp(progress, 0, 1)
	return progress * progress * (3 - 2 * progress)
end

local function slidePosition(from, to, progress)
	local drop = math.Clamp((progress - 0.6) / 0.4, 0, 1)
	return Vector(Lerp(smooth(progress / 0.4), from.x, to.x), Lerp(smooth((progress - 0.4) / 0.2), from.y, to.y), Lerp(drop * drop, from.z, to.z))
end

function ENT:SlotText(slot, now)
	if slot > self:UnlockedSlots() then return "Locked", disabledText end
	local state = self:SlotState(slot)
	if state == "empty" then return "Empty", disabledText end
	if state == "brewing" then
		local finish = self:SlotValue("BrewEnd", slot)
		if MoonshineBrewer.Phase(self:SlotValue("BrewStart", slot), finish, now) == "bottling" then return "Bottling", DankUI.CloudBlue end
		return "Brewing " .. timeText(finish - now), DankUI.CloudBlue
	end
	if state == "full" then return "Full " .. self:SlotValue("Jars", slot) .. "/" .. MoonshineRack.MaxJars(), DankUI.Red end
	local alcohol, dankJuice = self:SlotValue("Alcohol", slot), self:SlotValue("DankJuice", slot)
	if not alcohol and not dankJuice then return "Needs both", orange end
	return alcohol and "Needs Dank Juice" or "Needs Alcohol", orange
end

function ENT:AttachmentLocal(name)
	self.Attachments = self.Attachments or {}
	if self.Attachments[name] == nil then
		local attachment = self:GetAttachment(self:LookupAttachment(name))
		self.Attachments[name] = attachment and self:WorldToLocal(attachment.Pos) or false
	end
	return self.Attachments[name] or nil
end

function ENT:Prop(key, path)
	self.Props = self.Props or {}
	local model = self.Props[key]
	if IsValid(model) then return model end
	model = ClientsideModel(path)
	if not IsValid(model) then return end
	model:SetNoDraw(true)
	self.Props[key] = model
	return model
end

function ENT:BrewerState(slot)
	self.SlotStates = self.SlotStates or {}
	local state = self.SlotStates[slot] or {}
	self.SlotStates[slot] = state
	state.alcohol, state.dankJuice = self:SlotValue("Alcohol", slot), self:SlotValue("DankJuice", slot)
	state.start, state.finish = self:SlotValue("BrewStart", slot), self:SlotValue("BrewEnd", slot)
	state.jars = self:SlotValue("Jars", slot)
	state.full = self:SlotState(slot) == "full"
	return state
end

function ENT:DoorFraction(now)
	local door = self.Door
	return Lerp(doorCurve(math.Clamp((now - door.at) / door.time, 0, 1)), door.from, door.to)
end

function ENT:UpdateDoors(now)
	local wanted = not self:GetLocked()
	local door = self.Door
	if not door then
		door = {open = wanted, from = wanted and 1 or 0, to = wanted and 1 or 0, at = 0, time = DOOR_CLOSE_TIME}
		self.Door = door
	elseif door.open ~= wanted then
		door.from, door.to, door.open = self:DoorFraction(now), wanted and 1 or 0, wanted
		door.at = now + (wanted and DOOR_OPEN_DELAY or 0)
		door.time = wanted and DOOR_OPEN_TIME or DOOR_CLOSE_TIME
		sound.Play(wanted and "cg/drug_vault/unlock.wav" or "cg/drug_vault/lock.wav", self:LocalToWorld(DOOR_SOUND), 70, 100, 0.8)
	end
	local fraction = self:DoorFraction(now)
	if fraction == door.shown then return end
	door.shown = fraction
	local left, right = self:LookupBone("door_l"), self:LookupBone("door_r")
	if left then
		self:ManipulateBonePosition(left, Vector(0, -DOOR_TRAVEL * fraction, 0))
	end
	if right then
		self:ManipulateBonePosition(right, Vector(0, DOOR_TRAVEL * fraction, 0))
	end
end

function ENT:SetDrip(scale)
	if self.Drip == scale then return end
	self.Drip = scale
	local bone = self:LookupBone("drip")
	if bone then
		self:ManipulateBoneScale(bone, scale > 0 and Vector(1, 1, scale) or HIDDEN)
	end
end

function ENT:LiftBottling(now)
	local latest
	for slot = 1, MoonshineRack.Slots do
		if self:BrewingToCrate(slot) then
			local phase, progress = MoonshineBrewer.Phase(self:SlotValue("BrewStart", slot), self:SlotValue("BrewEnd", slot), now)
			if phase == "bottling" and (not latest or progress > latest) then
				latest = progress
			end
		end
	end
	return latest
end

function ENT:UpdateSlide(now, fresh)
	local crate, shown = self:GetCrateJars(), self.CrateShown
	if not fresh or crate < shown then
		if fresh then
			MoonshineBrewer.PlaySound(self, "jars")
		end
		self.CrateShown, self.SlideStart = crate, nil
		return
	end
	if shown == crate then return end
	self.SlideStart = self.SlideStart or now
	if now - self.SlideStart < SLIDE_TIME then return end
	self.CrateShown = shown + 1
	self.SlideStart = self.CrateShown < crate and now or nil
	MoonshineBrewer.PlaySound(self, "jars", self:AttachmentLocal("cell" .. self.CrateShown))
end

function ENT:UpdateLift(now, fresh)
	local lift, progress = self:AttachmentLocal("lift"), self:LiftBottling(now)
	local fill, lid, surface = 0
	if progress then
		fill, lid, surface = MoonshineBrewer.Pour(progress)
	end
	if fresh and progress and not self.LiftPouring then
		MoonshineBrewer.PlaySound(self, "bottle", lift)
	end
	if fresh and lid and not self.LiftLid then
		MoonshineBrewer.PlaySound(self, "lid", lift)
	end
	self.LiftPouring, self.LiftLid = progress ~= nil, lid ~= nil
	self.LiftFill, self.LiftLidOffset = fill, lid
	self:SetDrip(lift and surface and (DRIP_TOP - lift.z - surface) / DRIP_LENGTH or 0)
end

function ENT:UpdateCrate(now)
	local fresh = self.CrateSeen ~= nil and now - self.CrateSeen < 1
	self.CrateSeen = now
	self:UpdateSlide(now, fresh)
	self:UpdateLift(now, fresh)
end

function ENT:Think()
	local now, heating = CurTime(), false
	for slot = 1, MoonshineRack.Slots do
		if self:SlotValue("Brewer", slot) then
			local state = self:BrewerState(slot)
			heating = heating or MoonshineBrewer.Heating(state, now)
		end
	end
	MoonshineBrewer.UpdateLoop(self, heating)
	self:SetNextClientThink(now + 0.5)
	return true
end

function ENT:Brewer(slot)
	local pos = self:SlotValue("Brewer", slot) and self:AttachmentLocal("slot" .. slot)
	if not pos then
		local old = self.Props and self.Props["brewer" .. slot]
		if IsValid(old) then
			old.MoonshineView = nil
		end
		return
	end
	local model = self:Prop("brewer" .. slot, MoonshineRack.BrewerModel)
	if not model then return end
	model:SetPos(self:LocalToWorld(pos))
	model:SetAngles(self:GetAngles())
	return model
end

function ENT:DrawBrewers(now, flags)
	for slot = 1, MoonshineRack.Slots do
		local model = self:Brewer(slot)
		if model then
			MoonshineBrewer.Animate(model, self:BrewerState(slot), now)
			model:SetupBones()
			model:DrawModel(flags)
		end
	end
end

function ENT:DrawJar(pos, fill, lid, flags)
	local model = self:Prop("jar", JAR_MODEL)
	if not model then return end
	model.JarBones = model.JarBones or {liquid = model:LookupBone("liquid"), lid = model:LookupBone("lid")}
	local bones = model.JarBones
	if bones.liquid then
		model:ManipulateBoneScale(bones.liquid, fill > 0 and Vector(1, 1, fill) or HIDDEN)
	end
	if bones.lid then
		model:ManipulateBoneScale(bones.lid, lid and Vector(1, 1, 1) or HIDDEN)
		model:ManipulateBonePosition(bones.lid, Vector(0, 0, lid or 0))
	end
	model:SetPos(self:LocalToWorld(pos))
	model:SetAngles(self:GetAngles())
	model:InvalidateBoneCache()
	model:SetupBones()
	model:DrawModel(flags)
end

function ENT:DrawCrate(now, flags)
	local shown = self.CrateShown or 0
	for cell = 1, shown do
		local pos = self:AttachmentLocal("cell" .. cell)
		if pos then
			self:DrawJar(pos, 1, 0, flags)
		end
	end
	local lift = self:AttachmentLocal("lift")
	if not lift then return end
	local target = self.SlideStart and self:AttachmentLocal("cell" .. (shown + 1))
	if target then
		self:DrawJar(slidePosition(lift, target, (now - self.SlideStart) / SLIDE_TIME), 1, 0, flags)
	elseif not self.SlideStart and shown < self:CrateLimit() then
		self:DrawJar(lift, self.LiftFill or 0, self.LiftLidOffset, flags)
	end
end

function ENT:DrawLights()
	for index, light in ipairs(LIGHTS) do
		local dynamic = DynamicLight(self:EntIndex() + (index - 1) * 4096)
		if dynamic then
			dynamic.pos = self:LocalToWorld(light[1])
			dynamic.r, dynamic.g, dynamic.b = 255, 140, 50
			dynamic.brightness = 1.2
			dynamic.decay = 1000
			dynamic.size = light[2]
			dynamic.dietime = CurTime() + 0.2
		end
	end
end

function ENT:DrawGlow()
	render.SetMaterial(glowMaterial)
	for slot = 1, MoonshineRack.Slots do
		local state = self:SlotState(slot)
		local pos = state ~= "empty" and self:AttachmentLocal("lamp" .. slot)
		if pos then
			local color = state == "brewing" and lampBrewing or state == "full" and DankUI.Red or lampIdle
			render.DrawSprite(self:LocalToWorld(pos), 5, 5, color)
		end
	end
end

function ENT:DrawScreen(now)
	cam.Start3D2D(self:LocalToWorld(SCREEN_CORNER), screenAngle(self:GetAngles()), SCREEN_SCALE)
		surface.SetDrawColor(DankUI.Background)
		surface.DrawRect(0, 0, SCREEN_WIDTH, SCREEN_HEIGHT)
		draw.SimpleText("MOONSHINE", "dank_ui.medium", 14, 12, DankUI.TextColor)
		draw.SimpleText(self:GetLocked() and "LOCKED" or "OPEN", "dank_ui.small", SCREEN_WIDTH - 14, 20, self:GetLocked() and DankUI.Red or DankUI.CloudBlue, TEXT_ALIGN_RIGHT)
		surface.SetDrawColor(DankUI.Outline)
		surface.DrawRect(14, 54, SCREEN_WIDTH - 28, 2)
		for slot = 1, MoonshineRack.Slots do
			local y = 64 + (slot - 1) * 38
			local text, color = self:SlotText(slot, now)
			draw.SimpleText(tostring(slot), "dank_ui.20", 18, y + 20, DankUI.TextColor, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			draw.SimpleText(text, "dank_ui.20", SCREEN_WIDTH - 18, y + 20, color, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
		end
		local crateY = 64 + MoonshineRack.Slots * 38 + 20
		draw.SimpleText("Crate", "dank_ui.20", 18, crateY, DankUI.TextColor, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		draw.SimpleText(self:GetCrateJars() .. "/" .. self:CrateLimit(), "dank_ui.20", SCREEN_WIDTH - 18, crateY, DankUI.TextColor, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
		surface.SetDrawColor(DankUI.Outline)
		surface.DrawRect(14, 262, SCREEN_WIDTH - 28, 2)
		local jars = self:TotalJars()
		draw.SimpleText(jars == 1 and "1 jar" or jars .. " jars", "dank_ui.20", 18, 291, DankUI.TextColor, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		draw.SimpleText(DarkRP.formatMoney(jars * Prices.CPEffectedPrice("moonshine")), "dank_ui.20", SCREEN_WIDTH - 18, 291, DankUI.CloudBlue, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
	cam.End3D2D()
end

function ENT:DrawBrewerScreens(now)
	for slot = 1, MoonshineRack.Slots do
		local model = self:Brewer(slot)
		if model then
			MoonshineBrewer.DrawScreen(model, self:BrewerState(slot), now)
		end
	end
end

function ENT:Draw(flags)
	local now = CurTime()
	self:UpdateDoors(now)
	self:UpdateCrate(now)
	self:DrawModel(flags)
	if LocalPlayer():GetPos():DistToSqr(self:GetPos()) > DRAW_DISTANCE then return end
	self:DrawBrewers(now, flags)
	self:DrawCrate(now, flags)
	render.RenderFlashlights(function()
		self:DrawBrewers(now, flags)
		self:DrawCrate(now, flags)
	end)
	self:DrawLights()
end

function ENT:DrawTranslucent(flags)
	local distance = LocalPlayer():GetPos():DistToSqr(self:GetPos())
	local now = CurTime()
	if distance <= DRAW_DISTANCE then
		self:DrawBrewers(now, flags)
		self:DrawCrate(now, flags)
	end
	self:DrawModel(flags)
	if distance > DRAW_DISTANCE then return end
	self:DrawGlow()
	if distance > SCREEN_DISTANCE then return end
	self:DrawScreen(now)
	self:DrawBrewerScreens(now)
end

function ENT:OnRemove()
	MoonshineBrewer.StopLoop(self)
	for _, model in pairs(self.Props or {}) do
		if IsValid(model) then
			model:Remove()
		end
	end
end

local menu

local function sendAction(rack, action, slot, ingredient)
	net.Start("MoonshineRack.Action")
		net.WriteEntity(rack)
		net.WriteUInt(action, 3)
		net.WriteUInt(slot or 0, 3)
		net.WriteUInt(ingredient or 0, 1)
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

local function addRow(list, rack, slot, isOwner)
	local row = vgui.Create("DPanel", list)
	row:SetSize(list:GetWide(), 46)
	row.Paint = paintRow
	local title = DankUI.CreateLabel(row, "Brewer " .. slot, "dank_ui.small")
	title:SetPos(10, 3)
	local status = DankUI.CreateLabel(row, "", "dank_ui.small")
	status:SetPos(10, 23)
	local right = row:GetWide() - 66
	local buttons = {}
	for index, name in ipairs(MoonshineRack.Ingredients) do
		local button = vgui.Create("DButton", row)
		button:SetText("+ " .. MoonshineRack.IngredientNames[name])
		button:SetSize(110, 30)
		button:SetPos(right - (3 - index) * 116, 8)
		button.DoClick = function()
			sendAction(rack, ACTION_BUY, slot, index - 1)
		end
		buttons[name] = button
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
		local occupied = rack:SlotState(slot) ~= "empty"
		local slotOwner = rack:SlotValue("SlotOwner", slot)
		local name = IsValid(slotOwner) and slotOwner ~= LocalPlayer() and shortName(slotOwner) or "Brewer " .. slot
		title:SetText(occupied and name .. " - " .. rack:SlotValue("Jars", slot) .. "/" .. MoonshineRack.MaxJars() .. " jars" or "Brewer " .. slot)
		title:SizeToContents()
		local text, color = rack:SlotText(slot, CurTime())
		status:SetText(text)
		status:SetTextColor(color)
		status:SizeToContents()
		local affordable = MoonshineRack.CanBuyIngredients(LocalPlayer()) and LocalPlayer():canAfford(MoonshineRack.IngredientPrice(rack, LocalPlayer()))
		for name, button in pairs(buttons) do
			local needed = rack:NeedsIngredient(slot, name)
			button:SetVisible(needed)
			setEnabled(button, needed and affordable)
		end
		eject:SetVisible(occupied and (isOwner or slotOwner == LocalPlayer()))
	end
	list:AddItem(row)
end

local function openMenu(rack, isOwner)
	if IsValid(menu) then
		menu:Remove()
	end
	local frame = vgui.Create("dank_ui.frame")
	menu = frame
	frame:SetSize(460, isOwner and 352 or 302)
	frame:Center()
	frame:SetTitle("Moonshine Rack")
	local frameThink = frame.Think
	frame.Think = function(self)
		if frameThink then
			frameThink(self)
		end
		if not IsValid(rack) or LocalPlayer():GetPos():DistToSqr(rack:GetPos()) > MoonshineRack.UseRange ^ 2 then
			self:Close()
		end
	end
	local list = vgui.Create("dank_ui.scroll", frame)
	list:SetPos(10, 37)
	list:SetSize(frame:GetWide() - 20, 208)
	list:SetSpacing(3)
	for slot = 1, MoonshineRack.Slots do
		addRow(list, rack, slot, isOwner)
	end
	local half = (frame:GetWide() - 30) / 2
	addButton(frame, 10, 252, half, function(button)
		if not IsValid(rack) then return end
		local missing = rack:MissingIngredients()
		local price = MoonshineRack.IngredientPrice(rack, LocalPlayer())
		setEnabled(button, missing > 0 and MoonshineRack.CanBuyIngredients(LocalPlayer()) and LocalPlayer():canAfford(price))
		button:SetText(missing > 0 and "Fill all - " .. DarkRP.formatMoney(price * missing) or "Nothing to fill")
	end, function()
		sendAction(rack, ACTION_FILL)
	end)
	addButton(frame, 20 + half, 252, half, function(button)
		if not IsValid(rack) then return end
		local jars = rack:TotalJars()
		setEnabled(button, jars > 0)
		button:SetText(jars > 0 and "Take jars (" .. jars .. ")" or "No jars yet")
	end, function()
		sendAction(rack, ACTION_TAKE)
	end)
	if isOwner then
		local third = (frame:GetWide() - 40) / 3
		addButton(frame, 10, 302, third, function(button)
			if IsValid(rack) then
				button:SetText(rack:GetLocked() and "Unlock rack" or "Lock rack")
			end
		end, function()
			sendAction(rack, ACTION_LOCK)
		end)
		addButton(frame, 20 + third, 302, third, function(button)
			button:SetText("Access")
		end, function()
			RackAccess.OpenMenu(rack)
		end)
		addButton(frame, 30 + third * 2, 302, third, function(button)
			button:SetText("Upgrades")
		end, function()
			RackUpgrades.OpenMenu(rack)
		end)
	end
end

net.Receive("MoonshineRack.Menu", function()
	local rack = net.ReadEntity()
	local isOwner = net.ReadBool()
	if IsValid(rack) then
		openMenu(rack, isOwner)
	end
end)

