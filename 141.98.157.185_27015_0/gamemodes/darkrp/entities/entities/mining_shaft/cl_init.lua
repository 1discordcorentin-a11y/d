-- oink.industries
-- lua source: gamemodes/darkrp/entities/entities/mining_shaft/cl_init.lua
include("shared.lua")

local activeFrame
local shafts = {}
local states = Mining.Shaft.States
local textColor = Color(230, 230, 230, 245)
local mutedColor = Color(180, 180, 180, 220)
local onColor = Color(120, 220, 120, 245)
local offColor = Color(200, 120, 120, 245)
local slotSize = 88
local pickupWidth = 140
local cartModel = "models/cg/mine_shaft/mine_cart.mdl"
local tunnelModel = "models/cg/mine_shaft/mine_tunnel.mdl"
local ropeStatic = "cg/mine_shaft/me_rope_static"
local rollSound = "ambient/machines/train_wheels_loop1.wav"
local digSound = "cg/mine_shaft/pickaxe_mining.wav"
local wheelSound = "cg/mine_shaft/wheel_loop.wav"
local stateSounds = {
	[states.Opening] = {{0, "doors/wood_move1.wav"}, {0.3, "doors/wood_stop1.wav"}},
	[states.Down] = {{1.5, "doors/wood_move1.wav"}, {2, "doors/wood_stop1.wav"}},
	[states.Up] = {{0, "doors/wood_move1.wav"}, {0.3, "plats/elevator_stop.wav"}, {1.6, "ambient/materials/rock2.wav"}},
}

local function requestWithdraw(ent, slot)
	net.Start("Mining.Shaft.Withdraw")
		net.WriteEntity(ent)
		net.WriteUInt(slot, 6)
	net.SendToServer()
end

local function requestToggle(ent)
	net.Start("Mining.Shaft.Toggle")
		net.WriteEntity(ent)
	net.SendToServer()
end

local function requestPickUp(ent)
	net.Start("Mining.Shaft.PickUp")
		net.WriteEntity(ent)
	net.SendToServer()
end

local function populateFrame(fr, ent, active, items)
	fr._miningShaftEnt = ent
	local isOwner = Fishing.Power.GetOwner(ent) == LocalPlayer()
	if IsValid(fr._toggleBtn) then
		fr._toggleBtn:SetText(active and "Stop Mining" or "Start Mining")
		fr._toggleBtn:SetWide(isOwner and fr:GetWide() - pickupWidth or fr:GetWide())
	end
	if IsValid(fr._pickupBtn) then
		fr._pickupBtn:SetVisible(isOwner)
	end

	for slot, pnl in ipairs(fr._slots) do
		pnl:SetItem(items[slot])
		pnl:Refresh()
	end
end

local function createFrame(ent)
	local fr = vgui.Create("dank_ui.frame")
	fr:SetSize(480, 520)
	fr:Center()
	fr:SetTitle("Mine Shaft")
	activeFrame = fr

	local toggle = vgui.Create("DButton", fr)
	toggle:SetSkin("material_dark")
	toggle:SetSize(fr:GetWide() - pickupWidth, 40)
	toggle:SetPos(0, 30)
	toggle:SetText("Start Mining")
	toggle.DoClick = function()
		requestToggle(ent)
	end
	fr._toggleBtn = toggle

	local pickup = vgui.Create("DButton", fr)
	pickup:SetSkin("material_dark")
	pickup:SetSize(pickupWidth, 40)
	pickup:SetPos(fr:GetWide() - pickupWidth, 30)
	pickup:SetText("Pick Up")
	pickup.DoClick = function()
		requestPickUp(ent)
	end
	fr._pickupBtn = pickup

	local rows = math.ceil(Mining.Shaft.MaxItems / 5)
	local grid = vgui.Create("DIconLayout", fr)
	grid:SetSize(slotSize * 5 + 4, slotSize * rows + rows - 1)
	grid:SetPos((fr:GetWide() - grid:GetWide()) / 2, 73)
	grid:SetSpaceX(1)
	grid:SetSpaceY(1)

	local options = {
		["Withdraw"] = {func = function(pnl) requestWithdraw(ent, pnl:GetSlot()) end},
	}
	fr._slots = {}
	for slot = 1, Mining.Shaft.MaxItems do
		local pnl = grid:Add("InventorySlot")
		pnl:SetSize(slotSize, slotSize)
		pnl:SetSlot(slot)
		pnl.m_DragSlot = nil
		pnl:Receiver("InventorySlot", function() end)
		pnl.Bank = ent
		pnl.Options = options
		pnl.DoDoubleClick = function(s)
			if s:GetItem() then
				requestWithdraw(ent, slot)
			end
		end
		fr._slots[slot] = pnl
	end

	return fr
end

net.Receive("Mining.Shaft.Inventory", function()
	local ent = net.ReadEntity()
	local active = net.ReadBool()
	local items = net.ReadInventory()

	if IsValid(activeFrame) and activeFrame._miningShaftEnt == ent then
		populateFrame(activeFrame, ent, active, items)
		return
	end

	if IsValid(activeFrame) then
		activeFrame:Remove()
		activeFrame = nil
	end

	populateFrame(createFrame(ent), ent, active, items)
end)

local function pose(ent, name, elapsed, rate, loop)
	local seq = ent:LookupSequence(name)
	if seq < 0 then return end
	if ent:GetSequence() ~= seq then
		ent:ResetSequence(seq)
		ent:SetPlaybackRate(0)
	end

	local duration = ent:SequenceDuration(seq)
	local cycle = duration > 0 and elapsed * rate / duration or 1
	if loop then
		ent:SetCycle(cycle % 1)
	else
		ent:SetCycle(math.min(cycle, 1))
	end
	ent:InvalidateBoneCache()
end

local function sequenceTime(ent, name, rate)
	local seq = ent:LookupSequence(name)
	if seq < 0 then return 0 end
	return ent:SequenceDuration(seq) / rate
end

function ENT:PoseShaft(state, elapsed)
	if state == states.Opening or state == states.Up then
		pose(self, "door_open", elapsed, 1)
	elseif state == states.Mining then
		pose(self, "wheel_roll", elapsed, 0.5, true)
	else
		pose(self, "door_close", elapsed, 1)
	end
end

function ENT:PoseCart(cart, state, elapsed)
	local riseTime = sequenceTime(self, "door_open", 1)

	if state == states.Up then
		cart:SetSkin(self:GetCartSkin())
		if elapsed < riseTime then
			cart:SetBodygroup(0, 1)
			pose(cart, "rolling_up", elapsed, 1, true)
		else
			cart:SetBodygroup(0, elapsed - 1 < Mining.Shaft.TipSeconds * 0.5 and 1 or 0)
			pose(cart, "idle", 0, 1)
		end
		return true
	end

	cart:SetBodygroup(0, 0)
	cart:SetSkin(0)

	if state == states.Opening then
		if elapsed < riseTime then
			pose(cart, "rolling_up", elapsed, 1, true)
		else
			pose(cart, "idle", 0, 1)
		end
		return true
	end

	if (state == states.Down or state == states.Idle) and elapsed < sequenceTime(self, "door_close", 1) then
		pose(cart, "rolling_down", elapsed, 1, true)
		return true
	end

	return false
end

function ENT:CartTilt(state, elapsed)
	if state ~= states.Up then return 0 end
	local tip = math.Clamp((elapsed - 1) / Mining.Shaft.TipSeconds, 0, 1)
	return math.sin(tip * math.pi) * Mining.Shaft.TipDegrees
end

function ENT:PlaceCart(cart, state, elapsed)
	local id = self:LookupAttachment("cart")
	local att = id > 0 and self:GetAttachment(id)
	if not att then return false end

	local pos, ang = att.Pos, att.Ang
	ang:RotateAroundAxis(ang:Up(), 90)

	local tilt = math.rad(self:CartTilt(state, elapsed))
	if tilt > 0 then
		local dir = self:GetForward()
		local axis = self:GetUp():Cross(dir)
		local cos, sin = math.cos(tilt), math.sin(tilt)
		local function rotate(v)
			return v * cos + axis:Cross(v) * sin + axis * axis:Dot(v) * (1 - cos)
		end
		local pivot = pos + dir * Mining.Shaft.TipPivot * Mining.Shaft.Scale
		pos = pivot + rotate(pos - pivot)
		ang = rotate(ang:Forward()):AngleEx(rotate(ang:Up()))
	end

	cart:SetPos(pos)
	cart:SetAngles(ang)
	return true
end

function ENT:GetParts()
	if not IsValid(self.Cart) then
		self.Cart = ClientsideModel(cartModel)
		if IsValid(self.Cart) then
			self.Cart:SetNoDraw(true)
			self.Cart:SetModelScale(Mining.Shaft.Scale)
		end
	end

	if not IsValid(self.Tunnel) then
		self.Tunnel = ClientsideModel(tunnelModel)
		if IsValid(self.Tunnel) then
			self.Tunnel:SetNoDraw(true)
			self.Tunnel:SetModelScale(Mining.Shaft.Scale)
		end
	end

	return self.Cart
end

function ENT:IsLit(state)
	return state ~= states.Idle or (self:GetRunning() and self:GetFuel() > 0)
end

function ENT:DumpOre()
	local bin = self:GetBin()
	if not IsValid(bin) or not IsValid(self.Cart) then return end

	local from = self.Cart:GetPos() + (self:GetForward() + self:GetUp()) * 18 * Mining.Shaft.Scale
	local to = bin:WorldSpaceCenter() + Vector(0, 0, 6)
	self.Chunks = self.Chunks or {}
	for i, class in ipairs(string.Explode(",", self:GetNW2String(Mining.Shaft.TripVar, ""))) do
		local ore = Mining.OreItems[class]
		local chunk = ore and ClientsideModel(ore.model)
		if IsValid(chunk) then
			chunk:SetModelScale(Mining.Shaft.BinPieceScale)
			chunk:SetNoDraw(true)
			table.insert(self.Chunks, {
				ent = chunk,
				from = from + VectorRand() * 4,
				to = to + VectorRand() * 6,
				start = CurTime() + i * 0.08,
				spin = AngleRand(),
			})
		end
	end
end

function ENT:DrawChunks()
	if not self.Chunks then return end

	for i = #self.Chunks, 1, -1 do
		local chunk = self.Chunks[i]
		local t = (CurTime() - chunk.start) / 0.55
		if t >= 1 or not IsValid(chunk.ent) then
			if IsValid(chunk.ent) then
				chunk.ent:Remove()
			end
			table.remove(self.Chunks, i)
		elseif t >= 0 then
			local pos = LerpVector(t, chunk.from, chunk.to)
			pos.z = pos.z + math.sin(t * math.pi) * 25
			chunk.ent:SetPos(pos)
			chunk.ent:SetAngles(chunk.spin * t)
			chunk.ent:DrawModel()
		end
	end
end

function ENT:IsShaftOpen(state, elapsed)
	if state == states.Opening or state == states.Up then return true end
	return (state == states.Down or state == states.Idle) and elapsed < sequenceTime(self, "door_close", 1)
end

function ENT:GetStatus(state)
	if state == states.Mining then
		return "Mining " .. math.max(0, math.ceil(self:GetStateEnd() - CurTime())) .. "s", onColor
	elseif state ~= states.Idle then
		return "Mining", onColor
	elseif self:GetRunning() and self:GetFuel() <= 0 then
		return "No coal", offColor
	elseif self:GetRunning() then
		return "Waiting", offColor
	end
	return "Stopped", offColor
end

function ENT:IsCartMoving(state, elapsed)
	if state == states.Down then return elapsed < 1.6 end
	if state == states.Opening or state == states.Up then
		return elapsed < sequenceTime(self, "door_open", 1) + 0.3
	end
	return false
end

function ENT:SetLoop(key, path, play, volume, pitch)
	self.Loops = self.Loops or {}
	local patch = self.Loops[key]
	if not play then
		if patch and patch:IsPlaying() then
			patch:Stop()
		end
		return
	end

	if not patch then
		patch = CreateSound(self, path)
		patch:SetSoundLevel(70)
		self.Loops[key] = patch
	end
	if not patch:IsPlaying() then
		patch:PlayEx(volume, pitch)
	end
end

function ENT:Think()
	local state = self:GetState()
	local elapsed = CurTime() - self:GetStateStart()
	local near = LocalPlayer():GetPos():DistToSqr(self:GetPos()) < 1440000

	self:SetLoop("roll", rollSound, near and self:IsCartMoving(state, elapsed), 0.5, 60)
	self:SetLoop("wheel", wheelSound, near and state == states.Mining, 0.35, 100)

	if near and state == states.Mining then
		if CurTime() >= (self.NextDig or 0) then
			self.NextDig = CurTime() + math.max(SoundDuration(digSound), 1)
			self:EmitSound(digSound, 70, 100, 1)
		end
	elseif self.NextDig then
		self.NextDig = nil
		self:StopSound(digSound)
	end
	if state ~= states.Up then
		self.Dumped = nil
	elseif not self.Dumped and elapsed >= 1.5 then
		self.Dumped = true
		if near and self:GetCartSkin() > 0 then
			self:DumpOre()
		end
	end

	if state == self.LastState then return end

	self.LastState = state
	if elapsed > 1 then return end

	for _, row in ipairs(stateSounds[state] or {}) do
		timer.Simple(row[1], function()
			if IsValid(self) and self:GetState() == state then
				self:EmitSound(row[2], 70)
			end
		end)
	end
end

function ENT:Draw()
	shafts[self] = true

	local state = self:GetState()
	local elapsed = CurTime() - self:GetStateStart()
	self:PoseShaft(state, elapsed)
	local ropeMaterial = (state == states.Mining or self:IsCartMoving(state, elapsed)) and "" or ropeStatic
	if self.RopeMaterial ~= ropeMaterial then
		self.RopeMaterial = ropeMaterial
		self:SetSubMaterial(2, ropeMaterial)
	end
	self:DrawModel()

	local cart = self:GetParts()
	self.CartVisible = IsValid(cart) and self:PlaceCart(cart, state, elapsed) and self:PoseCart(cart, state, elapsed)
	if self.CartVisible then
		cart:DrawModel()
	end

	self:DrawChunks()
	render.RenderFlashlights(function()
		self:DrawChunks()
	end)

	if LocalPlayer():GetPos():DistToSqr(self:GetPos()) > 160000 then return end

	local ang = LocalPlayer():EyeAngles()
	ang:RotateAroundAxis(ang:Forward(), 90)
	ang:RotateAroundAxis(ang:Right(), 90)

	local owner = Fishing.Power.GetOwner(self)
	local ownerName = IsValid(owner) and owner:Nick() or "Unowned"
	local statusText, statusColor = self:GetStatus(state)

	cam.Start3D2D(self:GetPos() + Vector(0, 0, 165 * Mining.Shaft.Scale), ang, 0.15)
		draw.SimpleText("Mine Shaft", "dank_ui.small", 0, 0, textColor, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		draw.SimpleText("Owner: " .. ownerName, "dank_ui.small", 0, 18, mutedColor, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		draw.SimpleText(statusText, "dank_ui.small", 0, 36, statusColor, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	cam.End3D2D()
end

function ENT:DrawTunnel()
	local pos, ang = self:GetPos(), self:GetAngles()

	render.ClearStencil()
	render.SetStencilEnable(true)
	render.SetStencilWriteMask(255)
	render.SetStencilTestMask(255)
	render.SetStencilReferenceValue(1)
	render.SetStencilCompareFunction(STENCILCOMPARISONFUNCTION_ALWAYS)
	render.SetStencilPassOperation(STENCILOPERATION_REPLACE)
	render.SetStencilFailOperation(STENCILOPERATION_KEEP)
	render.SetStencilZFailOperation(STENCILOPERATION_KEEP)

	render.OverrideColorWriteEnable(true, false)
	render.OverrideDepthEnable(true, false)
	cam.Start3D2D(pos, ang, Mining.Shaft.Scale)
		surface.SetDrawColor(255, 255, 255, 255)
		surface.DrawRect(-93, -30, 140, 60)
	cam.End3D2D()
	render.OverrideDepthEnable(false)
	render.OverrideColorWriteEnable(false)

	render.SetStencilCompareFunction(STENCILCOMPARISONFUNCTION_EQUAL)
	render.SetStencilPassOperation(STENCILOPERATION_KEEP)
	render.DepthRange(0, 0.8)

	self.Tunnel:SetPos(pos)
	self.Tunnel:SetAngles(ang)
	self.Tunnel:DrawModel()
	if self.CartVisible and IsValid(self.Cart) then
		self.Cart:DrawModel()
	end

	render.DepthRange(0, 1)
	render.SetStencilEnable(false)
end

function ENT:OnRemove()
	shafts[self] = nil
	for _, patch in pairs(self.Loops or {}) do
		patch:Stop()
	end
	if IsValid(self.Cart) then
		self.Cart:Remove()
	end
	if IsValid(self.Tunnel) then
		self.Tunnel:Remove()
	end
	for _, chunk in ipairs(self.Chunks or {}) do
		if IsValid(chunk.ent) then
			chunk.ent:Remove()
		end
	end
end

hook.Add("PreDrawTranslucentRenderables", "Mining.Shaft.Tunnel", function(depth, skybox)
	if depth or skybox then return end

	local eye = EyePos()
	for ent in pairs(shafts) do
		if not IsValid(ent) then
			shafts[ent] = nil
		elseif IsValid(ent.Tunnel) and eye:DistToSqr(ent:GetPos()) < 1000000 and ent:IsShaftOpen(ent:GetState(), CurTime() - ent:GetStateStart()) then
			ent:DrawTunnel()
		end
	end
end)

