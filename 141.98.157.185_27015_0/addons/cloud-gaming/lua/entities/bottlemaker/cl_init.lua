-- oink.industries
-- lua source: addons/cloud-gaming/lua/entities/bottlemaker/cl_init.lua
include( 'shared.lua' )

MoonshineBrewer = MoonshineBrewer || {}

local MAX_JARS = ENT.MaxJars
local JAR_SLOTS = {
	Vector(6.5, -10.8, 4.4), Vector(6.5, -3.6, 4.4), Vector(6.5, 3.6, 4.4), Vector(6.5, 10.8, 4.4),
	Vector(-2, -10.8, 7.4), Vector(-2, -3.6, 7.4), Vector(-2, 3.6, 7.4), Vector(-2, 10.8, 7.4),
}
local LIQUID_BONES, LID_BONES = {}, {}
for index = 1, MAX_JARS do
	LIQUID_BONES[index] = "liquid" .. index
	LID_BONES[index] = "lid" .. index
end
local NOZZLE_X, NOZZLE_Z = 6.5, 15.3
local LIQUID_BOTTOM, LIQUID_HEIGHT = 0.47, 4.93
local GAUGE_LOW = 0.1
local LID_DROP = 1.5
local GANTRY_SPEED, LEVEL_SPEED = 14, 2
local FILL_TIME, BOTTLE_TIME = 3, 4
local POUR_START, POUR_END, LID_START = 0.05, 0.8, 0.85
local HIDDEN = Vector(0.001, 0.001, 0.001)
local SCREEN_CORNER = Vector(14.25, -7.5, 63.2)
local SCREEN_SCALE = 15 / 256
local SCREEN_WIDTH, SCREEN_HEIGHT = 256, 109
local SCREEN_DISTANCE = 400 * 400
local SOUND_DISTANCE = 1000 * 1000
local BOIL_SOUND = "cg/moonshine/boil_loop.wav"
local SOUNDS = {
	pour = {"cg/moonshine/pour_in.wav", Vector(1, -4.5, 36)},
	bottle = {"cg/moonshine/bottle_fill.wav", Vector(4, 0, 12)},
	lid = {"cg/moonshine/lid.wav", Vector(4, 0, 12)},
	gantry = {"cg/moonshine/gantry.wav", Vector(4, 0, 20)},
	jars = {"cg/moonshine/jars.wav", Vector(8, 0, 10)},
}
local orange = Color(235, 140, 0)
local disabledText = Color(120, 120, 120, 180)

local function timeText(seconds)
	seconds = math.max(0, seconds)
	return string.format("%d:%02d", math.floor(seconds / 60), math.floor(seconds % 60))
end

local function approach(view, key, target, speed)
	local value = view[key]
	value = value && math.Approach(value, target, speed * view.step) || target
	view[key] = value
	return value
end

local function boneIndex(model, name)
	local bones = model.MoonshineBones
	if bones[name] == nil then
		bones[name] = model:LookupBone(name) || false
	end
	return bones[name]
end

local function scaleBone(model, name, height)
	if model.MoonshineScale[name] == height then return end
	model.MoonshineScale[name] = height
	local bone = boneIndex(model, name)
	if bone then
		model:ManipulateBoneScale(bone, height > 0 && Vector(1, 1, height) || HIDDEN)
		model.MoonshineDirty = true
	end
end

local function moveBone(model, name, x, y, z)
	local shown = model.MoonshineOffset[name]
	if shown && shown.x == x && shown.y == y && shown.z == z then return end
	local offset = Vector(x, y, z)
	model.MoonshineOffset[name] = offset
	local bone = boneIndex(model, name)
	if bone then
		model:ManipulateBonePosition(bone, offset)
		model.MoonshineDirty = true
	end
end

local function playSound(model, name, offset)
	if LocalPlayer():GetPos():DistToSqr(model:GetPos()) > SOUND_DISTANCE then return end
	local entry = SOUNDS[name]
	sound.Play(entry[1], model:LocalToWorld(offset || entry[2]), 65, 100, 0.7)
end

MoonshineBrewer.PlaySound = playSound

local function playEvents(model, view, phase, progress, jars, target)
	local pouring = phase == "bottling" && jars < MAX_JARS
	local lidDone = pouring && progress >= LID_START
	if view.phase then
		if view.phase != phase && phase == "filling" then
			playSound(model, "pour")
		elseif view.phase != phase && pouring then
			playSound(model, "bottle")
		end
		if lidDone && !view.lidDone then
			playSound(model, "lid")
		end
		if jars < view.jars then
			playSound(model, "jars")
		end
		if view.target != target then
			playSound(model, "gantry")
		end
	end
	view.phase, view.lidDone, view.jars, view.target = phase, lidDone, jars, target
end

function MoonshineBrewer.Phase(start, finish, now)
	if finish <= 0 then return "idle", 0 end
	local total = math.max(finish - start, 0.1)
	local fill, bottle = math.min(FILL_TIME, total * 0.2), math.min(BOTTLE_TIME, total * 0.3)
	local elapsed = now - start
	if elapsed < fill then return "filling", elapsed / fill end
	if elapsed < total - bottle then return "brewing", (elapsed - fill) / (total - fill - bottle) end
	return "bottling", math.Clamp((elapsed - total + bottle) / bottle, 0, 1)
end

function MoonshineBrewer.Heating(state, now)
	local phase = MoonshineBrewer.Phase(state.start, state.finish, now)
	return phase == "filling" || phase == "brewing"
end

function MoonshineBrewer.Pour(progress)
	local fill = math.Clamp((progress - POUR_START) / (POUR_END - POUR_START), 0, 1)
	local lid = progress >= LID_START && LID_DROP * (1 - (progress - LID_START) / (1 - LID_START)) || nil
	local surface = progress > POUR_START && progress < POUR_END && LIQUID_BOTTOM + LIQUID_HEIGHT * fill || nil
	return fill, lid, surface
end

function MoonshineBrewer.Animate(model, state, now)
	model.MoonshineBones = model.MoonshineBones || {}
	model.MoonshineScale = model.MoonshineScale || {}
	model.MoonshineOffset = model.MoonshineOffset || {}
	model.MoonshineView = model.MoonshineView || {}
	local view = model.MoonshineView
	local frame = FrameNumber()
	if view.frame == frame then return end
	view.frame, view.step = frame, FrameTime()
	local phase, progress = MoonshineBrewer.Phase(state.start, state.finish, now)
	local jars = math.min(state.jars, MAX_JARS)
	local target = JAR_SLOTS[math.min(jars + 1, MAX_JARS)]
	local alcohol, dankJuice, mash = state.alcohol && 1 || GAUGE_LOW, state.dankJuice && 1 || GAUGE_LOW, 0
	if phase == "filling" then
		alcohol, dankJuice, mash = Lerp(progress, 1, GAUGE_LOW), Lerp(progress, 1, GAUGE_LOW), progress
	elseif phase == "brewing" then
		alcohol, dankJuice, mash = GAUGE_LOW, GAUGE_LOW, 1
	elseif phase == "bottling" then
		alcohol, dankJuice, mash = GAUGE_LOW, GAUGE_LOW, 1 - progress
	end
	scaleBone(model, "gauge_alc", approach(view, "alcohol", alcohol, LEVEL_SPEED))
	scaleBone(model, "gauge_dj", approach(view, "dankJuice", dankJuice, LEVEL_SPEED))
	scaleBone(model, "mash", approach(view, "mash", mash, LEVEL_SPEED))
	local x = approach(view, "gantryX", target.x, GANTRY_SPEED) - NOZZLE_X
	local y = approach(view, "gantryY", target.y, GANTRY_SPEED)
	moveBone(model, "gantry", 0, y, 0)
	moveBone(model, "nozzle", x, y, 0)
	local pouring = phase == "bottling" && jars < MAX_JARS
	local fill, lid, surface = 0
	if pouring then
		fill, lid, surface = MoonshineBrewer.Pour(progress)
	end
	if surface then
		scaleBone(model, "stream", NOZZLE_Z - target.z - surface)
		moveBone(model, "stream", x, y, 0)
	else
		scaleBone(model, "stream", 0)
	end
	for index = 1, MAX_JARS do
		local level, jarLid = index <= jars && 1 || 0, index <= jars && 0 || nil
		if pouring && index == jars + 1 then
			level, jarLid = fill, lid
		end
		scaleBone(model, LIQUID_BONES[index], level)
		scaleBone(model, LID_BONES[index], jarLid && 1 || 0)
		if jarLid then
			moveBone(model, LID_BONES[index], 0, 0, jarLid)
		end
	end
	local skin = (phase == "filling" || phase == "brewing") && 1 || 0
	if model:GetSkin() != skin then
		model:SetSkin(skin)
	end
	if model.MoonshineDirty then
		model.MoonshineDirty = false
		model:InvalidateBoneCache()
	end
	playEvents(model, view, phase, progress, jars, target)
end

local function screenStatus(state, now)
	local phase = MoonshineBrewer.Phase(state.start, state.finish, now)
	if phase != "idle" then
		local progress = math.Clamp((now - state.start) / math.max(state.finish - state.start, 0.1), 0, 1)
		if phase == "bottling" then return "Bottling", "", progress, DankUI.TextColor end
		return "Brewing", timeText(state.finish - now), progress, DankUI.TextColor
	end
	if state.full then return "Full", "", 1, DankUI.TextColor end
	if state.alcohol && state.dankJuice then return "Ready", "", 0, DankUI.TextColor end
	if !state.alcohol && !state.dankJuice then return "Needs both", "", 0, orange end
	return state.alcohol && "Needs Dank Juice" || "Needs Alcohol", "", 0, orange
end

function MoonshineBrewer.DrawScreen(model, state, now)
	if LocalPlayer():GetPos():DistToSqr(model:GetPos()) > SCREEN_DISTANCE then return end
	local title, right, progress, titleColor = screenStatus(state, now)
	local ang = model:GetAngles()
	ang:RotateAroundAxis(ang:Up(), 90)
	ang:RotateAroundAxis(ang:Forward(), 90)
	cam.Start3D2D(model:LocalToWorld(SCREEN_CORNER), ang, SCREEN_SCALE)
		surface.SetDrawColor(DankUI.Background)
		surface.DrawRect(0, 0, SCREEN_WIDTH, SCREEN_HEIGHT)
		surface.SetDrawColor(DankUI.Outline)
		surface.DrawOutlinedRect(0, 0, SCREEN_WIDTH, SCREEN_HEIGHT)
		draw.SimpleText(title, "dank_ui.20", 10, 21, titleColor, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		draw.SimpleText(right, "dank_ui.20", SCREEN_WIDTH - 10, 21, DankUI.TextColor, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
		surface.SetDrawColor(DankUI.Panel)
		surface.DrawRect(10, 43, SCREEN_WIDTH - 20, 10)
		surface.SetDrawColor(DankUI.CloudBlue)
		surface.DrawRect(10, 43, (SCREEN_WIDTH - 20) * progress, 10)
		draw.SimpleText("Alc", "dank_ui.small", 10, 81, state.alcohol && DankUI.TextColor || orange, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		draw.SimpleText("DJ", "dank_ui.small", 52, 81, state.dankJuice && DankUI.TextColor || orange, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		draw.SimpleText("Jars " .. state.jars .. "/" .. MAX_JARS, "dank_ui.small", SCREEN_WIDTH - 10, 81, DankUI.TextColor, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
	cam.End3D2D()
end

function MoonshineBrewer.UpdateLoop(ent, heating)
	if ent.MoonshineBoiling == heating then return end
	ent.MoonshineBoiling = heating
	if heating then
		ent.MoonshineBoil = ent.MoonshineBoil || CreateSound(ent, BOIL_SOUND)
		ent.MoonshineBoil:SetSoundLevel(60)
		ent.MoonshineBoil:PlayEx(0.45, 100)
	elseif ent.MoonshineBoil then
		ent.MoonshineBoil:FadeOut(1.5)
	end
end

function MoonshineBrewer.StopLoop(ent)
	ent.MoonshineBoiling = nil
	if ent.MoonshineBoil then
		ent.MoonshineBoil:Stop()
	end
end

local menu

local function AddButton(fr, y, think, click)
	local btn = vgui.Create("DButton", fr)
	btn:SetSize(fr:GetWide() - 20, 40)
	btn:SetPos(10, y)
	btn.Think = think
	btn.DoClick = click
	return btn
end

local function setEnabled(button, enabled)
	button:SetEnabled(enabled)
	if !enabled then
		button:SetTextColor(disabledText)
	end
end

net.Receive("Moonshine.Menu", function()
	local ent = net.ReadEntity()
	if !IsValid(ent) then return end

	if IsValid(menu) then menu:Remove() end
	local fr = vgui.Create("dank_ui.frame")
	menu = fr
	fr:SetSize(260, 200)
	fr:Center()
	fr:SetTitle("Moonshine Brewer")

	local function IngredientButton(y, name, slot, getFilled)
		AddButton(fr, y, function(btn)
			if !IsValid(ent) then fr:Close() return end
			if getFilled(ent) then
				btn:SetText(name .. " - Added")
				btn:SetEnabled(false)
			else
				local cost = ent.IngredientPrice
				local discountPercent = hook.Run("DarkRP.PriceDiscount", LocalPlayer(), ent, "entity")
				if discountPercent then
					cost = math.Round(cost - (cost * discountPercent))
				end
				btn:SetText("Buy " .. name .. " - " .. DarkRP.formatMoney(cost))
				btn:SetEnabled(true)
			end
		end, function()
			net.Start("Moonshine.Buy")
			net.WriteEntity(ent)
			net.WriteUInt(slot, 1)
			net.SendToServer()
		end)
	end

	IngredientButton(40, "Alcohol", 0, function(e) return e:GetBottleOne() end)
	IngredientButton(90, "Dank Juice", 1, function(e) return e:GetBottleTwo() end)

	AddButton(fr, 140, function(btn)
		if !IsValid(ent) then fr:Close() return end
		local jars = ent:GetJars()
		setEnabled(btn, jars > 0)
		btn:SetText(jars > 0 && "Take jars (" .. jars .. ")" || "No jars yet")
	end, function()
		net.Start("Moonshine.Take")
		net.WriteEntity(ent)
		net.SendToServer()
	end)
end)

function ENT:BrewerState()
	local state = self.MoonshineState || {}
	self.MoonshineState = state
	local brewing = self:GetBrewing()
	state.alcohol, state.dankJuice = self:GetBottleOne(), self:GetBottleTwo()
	state.start = brewing && self:GetBrewStart() || 0
	state.finish = brewing && self:GetBrewEnd() || 0
	state.jars = self:GetJars()
	state.full = state.jars >= MAX_JARS
	return state
end

function ENT:Think()
	MoonshineBrewer.UpdateLoop(self, MoonshineBrewer.Heating(self:BrewerState(), CurTime()))
	self:SetNextClientThink(CurTime() + 0.5)
	return true
end

function ENT:Draw(flags)
	MoonshineBrewer.Animate(self, self:BrewerState(), CurTime())
	self:DrawModel(flags)
end

function ENT:DrawTranslucent(flags)
	local state = self:BrewerState()
	MoonshineBrewer.Animate(self, state, CurTime())
	self:DrawModel(flags)
	MoonshineBrewer.DrawScreen(self, state, CurTime())
end

function ENT:OnRemove()
	MoonshineBrewer.StopLoop(self)
end
