-- oink.industries
-- lua source: gamemodes/darkrp/entities/entities/drug_vault/cl_init.lua
include("shared.lua")

local EVENT_DEPOSIT, EVENT_WITHDRAW, EVENT_DENIED, EVENT_FULL = 0, 1, 2, 3
local DRAW_DISTANCE = 1200 * 1200
local SCREEN_DISTANCE = 400 * 400
local ANIMATE_DISTANCE = 1500 * 1500
local FLOOR = 6.5
local TRAY_LOW, TRAY_HIGH = -41.2, 41.2
local TUBE_CLEAR_Y = -32
local GROUP_GAP = 2.5
local BEND_RADIUS = 5
local LAUNCH_SPACING = 0.35
local MIN_SPACING = 0.1
local BATCH_TIME = 8
local MAX_FLIGHTS_PER_EVENT = 100
local MAX_ACTIVE_FLIGHTS = 30
local PHASE_SOUND_GAP = 0.15
local NETWORK_SETTLE = 0.3
local DOOR_TRAVEL = 40
local DOOR_OPEN_TIME, DOOR_CLOSE_TIME = 1.48, 0.9
local DOOR_OPEN_DELAY = 0.45
local DOOR_PUSH = 0.2
local SLIDE_TIME = 0.4
local TUBE_SCALE = 0.35
local PULL_TIME, TUBE_TIME, POP_TIME, FALL_TIME, LAND_TIME = 0.6, 1.1, 0.15, 0.6, 0.35
local LIFT_TIME, EXIT_TIME, HAND_TIME = 0.35, 0.2, 0.45
local SCREEN_CORNER = Vector(13.14, 45.4, 66)
local SCREEN_SCALE = 0.02
local SCREEN_WIDTH, SCREEN_HEIGHT = 350, 320
local LAYOUT_ORDER = {"meth", "weed", "weed_brick", "cocaine", "weed_pack", "moonshine"}
local HEAP_SPREADS = {15, 12, 9.5, 7.5, 6}
local SHAPES = {
	weed = {kind = "heap", size = 6.2, layer = 3.4, scale = 1, lie = true, cap = 24},
	meth = {kind = "heap", size = 6.8, layer = 4, scale = 0.5, lie = false, cap = 18},
	cocaine = {kind = "stack", orient = {{20.1, 90}, {15.2, 0}}, height = 6.25, scale = 1, base = 5, maxHeight = 11, columns = 3, cap = 30},
	weed_brick = {kind = "stack", orient = {{20.6, 90}, {15.5, 0}}, height = 8, scale = 0.65, base = 3, maxHeight = 8, columns = 2, cap = 12},
	weed_pack = {kind = "rows", width = 8.8, scale = 1, rows = {6, 0.5, -5}, cap = 12},
	moonshine = {kind = "rows", width = 6.4, scale = 1, rows = {6.2, 0, -6.2}, cap = 12},
}
local GLOW_COLORS = {
	weed = Color(90, 255, 90),
	weed_pack = Color(90, 255, 90),
	weed_brick = Color(90, 255, 90),
	cocaine = Color(255, 255, 255),
	meth = Color(1, 241, 249),
	moonshine = Color(255, 190, 90),
}
local LANDING_SOUNDS = {
	weed = "physics/rubber/rubber_tire_impact_soft1.wav",
	weed_pack = "physics/plastic/plastic_box_impact_soft1.wav",
	weed_brick = "physics/plastic/plastic_box_impact_soft2.wav",
	cocaine = "physics/cardboard/cardboard_box_impact_soft1.wav",
	meth = "physics/glass/glass_impact_soft1.wav",
	moonshine = "physics/glass/glass_impact_soft1.wav",
}
local INBOUND_PHASES = {pull = 0, tube = PULL_TIME, pop = PULL_TIME + TUBE_TIME, fall = PULL_TIME + TUBE_TIME + POP_TIME, land = PULL_TIME + TUBE_TIME + POP_TIME + FALL_TIME}
local OUTBOUND_PHASES = {lift = 0, tube = LIFT_TIME, exit = LIFT_TIME + TUBE_TIME, hand = LIFT_TIME + TUBE_TIME + EXIT_TIME}
local white = Color(255, 255, 255)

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

local function sortByDistanceFromMiddle(positions)
	local order = {}
	for index = 1, #positions do
		order[index] = index
	end
	table.sort(order, function(left, right)
		local leftDistance, rightDistance = math.abs(positions[left]), math.abs(positions[right])
		if leftDistance ~= rightDistance then
			return leftDistance < rightDistance
		end
		return left < right
	end)
	return order
end

local heapSlotCache = {}
local function heapSlots(shape, spread)
	local cacheKey = shape.size .. ":" .. spread
	if heapSlotCache[cacheKey] then return heapSlotCache[cacheKey] end
	local layers, depth = 7, math.min(9.2, spread)
	local slots = {}
	for layer = 0, layers - 1 do
		local shrink = 1 - layer / (layers + 1)
		local along, across = spread * shrink, depth * shrink
		local count = math.max(1, math.floor(math.pi * along * across / shape.size ^ 2 + 0.5))
		for slot = 0, count - 1 do
			local radius = math.sqrt((slot + 0.5) / count)
			local theta = slot * 2.399963 + layer * 0.9
			local x, y = across * radius * math.cos(theta), along * radius * math.sin(theta)
			slots[#slots + 1] = {key = math.sqrt((x / depth) ^ 2 + (y / spread) ^ 2) + layer / layers, x = x, y = y, layer = layer}
		end
	end
	table.sort(slots, function(left, right) return left.key < right.key end)
	heapSlotCache[cacheKey] = slots
	return slots
end

local function heapWidth(shape, visible, spread)
	local slots = heapSlots(shape, spread)
	local reach = 0
	for index = 1, math.min(visible, #slots) do
		reach = math.max(reach, math.abs(slots[index].y))
	end
	return 2 * (reach + shape.size * 0.6)
end

local function stackWidth(columnWidth, columns)
	return columns * columnWidth + (columns - 1) * 1
end

local function rowsWidth(shape, columns)
	return columns * shape.width + (columns - 1) * 0.8
end

local function widthRange(shape, visible)
	if shape.kind == "heap" then
		return heapWidth(shape, visible, HEAP_SPREADS[1]), heapWidth(shape, visible, HEAP_SPREADS[#HEAP_SPREADS])
	elseif shape.kind == "stack" then
		return stackWidth(shape.orient[1][1], math.min(shape.columns, math.ceil(visible / shape.base))), shape.orient[#shape.orient][1]
	end
	return rowsWidth(shape, math.ceil(visible / #shape.rows)), shape.width
end

local function fitHeap(shape, visible, budget)
	for _, spread in ipairs(HEAP_SPREADS) do
		local width = heapWidth(shape, visible, spread)
		if width <= budget + 0.01 then
			return width, spread, visible
		end
	end
	local spread = HEAP_SPREADS[#HEAP_SPREADS]
	while visible > 1 and heapWidth(shape, visible, spread) > budget + 0.01 do
		visible = visible - 1
	end
	return heapWidth(shape, visible, spread), spread, visible
end

local function fitStack(shape, visible, budget)
	local preferred = math.min(shape.columns, math.ceil(visible / shape.base))
	local options = {}
	for _, orient in ipairs(shape.orient) do
		for columns = 1, preferred do
			options[#options + 1] = {width = stackWidth(orient[1], columns), columns = columns, columnWidth = orient[1], yaw = orient[2]}
		end
	end
	table.sort(options, function(left, right) return left.width > right.width end)
	local chosen = options[#options]
	for _, option in ipairs(options) do
		if option.width <= budget + 0.01 then
			chosen = option
			break
		end
	end
	return chosen.width, chosen, math.min(visible, chosen.columns * shape.maxHeight)
end

local function fitRows(shape, visible, budget)
	local rows = #shape.rows
	local columns = math.max(1, math.min(math.ceil(visible / rows), math.floor((budget + 0.8) / (shape.width + 0.8))))
	return rowsWidth(shape, columns), columns, math.min(visible, columns * rows)
end

local function fitGroup(shape, visible, budget)
	if shape.kind == "heap" then
		return fitHeap(shape, visible, budget)
	elseif shape.kind == "stack" then
		return fitStack(shape, visible, budget)
	end
	return fitRows(shape, visible, budget)
end

local function clearance(low, high)
	local top = 91
	if low < 7 and high > -7 then
		top = math.min(top, 75)
	end
	if low < -4 and high > -37 then
		top = math.min(top, 81.5)
	end
	if low < TUBE_CLEAR_Y then
		top = math.min(top, 28)
	end
	return top
end

local function budgetGroups(present, widest, least, room)
	local heaps, others = {}, {}
	for _, key in ipairs(present) do
		if SHAPES[key].kind == "heap" then
			heaps[#heaps + 1] = key
		else
			others[#others + 1] = key
		end
	end
	local fair = room / #present
	local rest = room
	for _, key in ipairs(heaps) do
		rest = rest - math.min(widest[key], math.max(least[key], fair))
	end
	local budget, othersWidest, othersLeast, othersExtra = {}, 0, 0, 0
	for _, key in ipairs(others) do
		budget[key] = widest[key]
		othersWidest = othersWidest + widest[key]
		othersLeast = othersLeast + least[key]
		othersExtra = othersExtra + widest[key] - least[key]
	end
	if othersWidest > rest then
		local spare = math.max(0, rest - othersLeast)
		if othersExtra <= 0 then
			othersExtra = 1
		end
		for _, key in ipairs(others) do
			budget[key] = least[key] + (widest[key] - least[key]) * spare / othersExtra
		end
	end
	return heaps, others, budget
end

function DrugVault.Arrange(counts)
	local present, want, widest, least = {}, {}, {}, {}
	for _, key in ipairs(LAYOUT_ORDER) do
		if (counts[key] or 0) > 0 then
			present[#present + 1] = key
			want[key] = math.min(counts[key], SHAPES[key].cap)
			local high, low = widthRange(SHAPES[key], want[key])
			widest[key], least[key] = high, math.min(high, low)
		end
	end
	if #present == 0 then return {} end
	local trayLength = TRAY_HIGH - TRAY_LOW
	local leastTotal = 0
	for _, key in ipairs(present) do
		leastTotal = leastTotal + least[key]
	end
	local gap = leastTotal + GROUP_GAP * (#present - 1) > trayLength and 1 or GROUP_GAP
	local room = trayLength - gap * (#present - 1)
	local heaps, others, budget = budgetGroups(present, widest, least, room)
	local fits, used = {}, 0
	for _, key in ipairs(others) do
		fits[key] = {fitGroup(SHAPES[key], want[key], budget[key])}
		used = used + fits[key][1]
	end
	local heapWant = 0
	for _, key in ipairs(heaps) do
		heapWant = heapWant + widest[key]
	end
	if heapWant <= 0 then
		heapWant = 1
	end
	for _, key in ipairs(heaps) do
		fits[key] = {fitGroup(SHAPES[key], want[key], math.min(widest[key], (room - used) * widest[key] / heapWant))}
	end
	local total = gap * (#present - 1)
	for _, key in ipairs(present) do
		total = total + fits[key][1]
	end
	local regions, y = {}, math.max(TRAY_LOW, -total / 2)
	for _, key in ipairs(present) do
		regions[#regions + 1] = {key = key, low = y, high = y + fits[key][1], visible = fits[key][3], param = fits[key][2]}
		y = y + fits[key][1] + gap
	end
	local deficit = 0
	for _, region in ipairs(regions) do
		if SHAPES[region.key].kind ~= "heap" then
			deficit = math.max(deficit, TUBE_CLEAR_Y - region.low)
		end
	end
	local shift = math.max(0, math.min(deficit, TRAY_HIGH - regions[#regions].high))
	for _, region in ipairs(regions) do
		region.low, region.high = region.low + shift, region.high + shift
	end
	return regions
end

local function heapItems(shape, region)
	local items = {}
	local middle = (region.low + region.high) / 2
	local top = math.min(clearance(region.low, region.high), 40)
	local slots = heapSlots(shape, region.param)
	for index = 1, math.min(region.visible, #slots) do
		local slot, seed = slots[index], index - 1
		local z = FLOOR + slot.layer * shape.layer + shape.size * 0.4
		if z + shape.size * 0.5 <= top then
			local tiltX, tiltY = jitter(seed, 1, 25), jitter(seed, 2, 25)
			if shape.lie then
				tiltX, tiltY = 70 + jitter(seed, 1, 25), jitter(seed, 2, 30)
			end
			items[#items + 1] = {
				pos = Vector(slot.x + jitter(seed, 3, 0.6), middle + slot.y + jitter(seed, 4, 0.6), z),
				ang = Angle(tiltY, (seed * 137.5) % 360, tiltX),
				anchor = "center"
			}
		end
	end
	return items
end

local function stackItems(shape, region)
	local items, option = {}, region.param
	local positions, caps, heights = {}, {}, {}
	for column = 1, option.columns do
		local y = region.low + (column - 1) * (option.columnWidth + 1) + option.columnWidth / 2
		positions[column] = y
		caps[column] = math.min(shape.maxHeight, math.floor((clearance(y - option.columnWidth / 2, y + option.columnWidth / 2) - FLOOR) / shape.height))
		heights[column] = 0
	end
	local order = sortByDistanceFromMiddle(positions)
	for seed = 0, region.visible - 1 do
		local chosen
		for _, column in ipairs(order) do
			if heights[column] < math.min(shape.base, caps[column]) then
				chosen = column
				break
			end
		end
		if not chosen then
			for _, column in ipairs(order) do
				if heights[column] < caps[column] and (not chosen or heights[column] < heights[chosen]) then
					chosen = column
				end
			end
		end
		if not chosen then break end
		items[#items + 1] = {
			pos = Vector(jitter(seed, 5, 0.5), positions[chosen] + jitter(seed, 6, 0.4), FLOOR + heights[chosen] * shape.height),
			ang = Angle(0, option.yaw + jitter(seed, 7, 2.5), 0),
			anchor = "floor"
		}
		heights[chosen] = heights[chosen] + 1
	end
	return items
end

local function rowItems(shape, region)
	local items, positions = {}, {}
	for column = 1, region.param do
		positions[column] = region.low + (column - 1) * (shape.width + 0.8) + shape.width / 2
	end
	local order = sortByDistanceFromMiddle(positions)
	for _, rowX in ipairs(shape.rows) do
		for _, column in ipairs(order) do
			if #items >= region.visible then
				return items
			end
			items[#items + 1] = {pos = Vector(rowX, positions[column], FLOOR), ang = Angle(0, 90 + jitter(#items, 8, 4), 0), anchor = "floor"}
		end
	end
	return items
end

function DrugVault.GroupItems(region)
	local shape = SHAPES[region.key]
	if shape.kind == "heap" then
		return heapItems(shape, region)
	elseif shape.kind == "stack" then
		return stackItems(shape, region)
	end
	return rowItems(shape, region)
end

local function filletPath(corners)
	local points = {corners[1]}
	for index = 2, #corners - 1 do
		local incoming = (corners[index] - corners[index - 1]):GetNormalized()
		local outgoing = (corners[index + 1] - corners[index]):GetNormalized()
		local center = corners[index] - incoming * BEND_RADIUS + outgoing * BEND_RADIUS
		for step = 0, 10 do
			local angle = math.pi / 2 * step / 10
			points[#points + 1] = center - outgoing * (BEND_RADIUS * math.cos(angle)) + incoming * (BEND_RADIUS * math.sin(angle))
		end
	end
	points[#points + 1] = corners[#corners]
	local lengths, total = {0}, 0
	for index = 2, #points do
		total = total + points[index]:Distance(points[index - 1])
		lengths[index] = total
	end
	return {points = points, lengths = lengths, total = total}
end

local function pathPoint(path, fraction)
	local target = math.Clamp(fraction, 0, 1) * path.total
	for index = 2, #path.points do
		if path.lengths[index] >= target then
			local span = path.lengths[index] - path.lengths[index - 1]
			local progress = span > 0 and (target - path.lengths[index - 1]) / span or 0
			return LerpVector(progress, path.points[index - 1], path.points[index]), (path.points[index] - path.points[index - 1]):GetNormalized()
		end
	end
	local last = #path.points
	return path.points[last], (path.points[last] - path.points[last - 1]):GetNormalized()
end

local function entryName(group, itemClass)
	local variation = Pharmacy and Pharmacy.StrainVariations and Pharmacy.StrainVariations[itemClass]
	if not variation then return group.name end
	if group.key == "weed_pack" then
		return "Packed " .. variation.name
	elseif group.key == "weed_brick" then
		return variation.name .. " bricks"
	end
	return variation.name
end

function ENT:Initialize()
	self.Shown = {}
	self.Pending = {}
	self.Flights = {}
	self.ScreenValues = {}
	self.ScreenPulses = {}
	self.PhaseSoundAt = {}
	self.NetworkSeen = {}
end

function ENT:AttachmentLocal(name)
	self.Attachments = self.Attachments or {}
	if self.Attachments[name] == nil then
		local attachment = self:GetAttachment(self:LookupAttachment(name))
		self.Attachments[name] = attachment and self:WorldToLocal(attachment.Pos) or false
	end
	return self.Attachments[name] or nil
end

function ENT:TubePath()
	if self.Path ~= nil then return self.Path or nil end
	local corners = {}
	for _, name in ipairs({"tube1", "tube2", "tube3", "tube4", "tube5", "outlet"}) do
		local point = self:AttachmentLocal(name)
		if not point then
			self.Path = false
			return
		end
		corners[#corners + 1] = point
	end
	self.Path = filletPath(corners)
	return self.Path
end

function ENT:ItemModel(group)
	self.ItemModels = self.ItemModels or {}
	local model = self.ItemModels[group.key]
	if IsValid(model) then return model end
	local item = Inventory.GetItem(group.entity)
	model = item and ClientsideModel(item.Model)
	if not IsValid(model) then return end
	model:SetNoDraw(true)
	if item.Material then
		model:SetMaterial(item.Material)
	end
	local mins, maxs = model:GetModelRenderBounds()
	model.AnchorCenter = (mins + maxs) * 0.5
	model.AnchorFloor = mins.z
	self.ItemModels[group.key] = model
	return model
end

function ENT:ShownCount(group)
	local networked = self:GetGroupCount(group)
	local seen = self.NetworkSeen[group.index]
	if not seen or seen.value ~= networked then
		seen = {value = networked, at = CurTime()}
		self.NetworkSeen[group.index] = seen
	end
	if self.Shown[group.index] == nil or ((self.Pending[group.index] or 0) <= 0 and CurTime() - seen.at >= NETWORK_SETTLE) then
		self.Shown[group.index] = networked
	end
	return self.Shown[group.index]
end

function ENT:ShownCounts()
	local counts = {}
	for _, group in ipairs(DrugVault.Groups) do
		counts[group.key] = self:ShownCount(group)
	end
	return counts
end

function ENT:LayoutFor(counts)
	local layout = {}
	for _, region in ipairs(DrugVault.Arrange(counts)) do
		layout[region.key] = DrugVault.GroupItems(region)
	end
	return layout
end

function ENT:CurrentLayout()
	local counts = self:ShownCounts()
	local parts = {}
	for _, key in ipairs(LAYOUT_ORDER) do
		parts[#parts + 1] = counts[key]
	end
	local layoutKey = table.concat(parts, ",")
	if layoutKey ~= self.LayoutKey then
		self.PreviousLayout = self.Layout
		self.Layout = self:LayoutFor(counts)
		self.LayoutKey = layoutKey
		self.LayoutChangedAt = CurTime()
	end
	return self.Layout
end

function ENT:ItemColor(group, itemIndex)
	if group.key == "meth" then
		local item = Inventory.GetItem(group.entity)
		return item and item.Color or white
	end
	local parts = self.Composition and self.Composition[group.index]
	if not parts then return white end
	local covered = 0
	for _, part in ipairs(parts) do
		covered = covered + part.amount
		if itemIndex <= covered then
			return self:ClassColor(part.class)
		end
	end
	return white
end

function ENT:ClassColor(itemClass)
	local variation = Pharmacy and Pharmacy.StrainVariations and Pharmacy.StrainVariations[itemClass]
	return variation and variation.color or white
end

function ENT:ItemCenter(model, item, scale)
	local offset = model.AnchorCenter * scale
	if item.anchor == "floor" then
		offset = Vector(offset.x, offset.y, model.AnchorFloor * scale)
	end
	local origin = item.pos - LocalToWorld(offset, angle_zero, vector_origin, item.ang)
	return origin + LocalToWorld(model.AnchorCenter * scale, angle_zero, vector_origin, item.ang)
end

function ENT:DrawItem(model, center, ang, scale, color, squash)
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
	render.SetColorModulation(color.r / 255, color.g / 255, color.b / 255)
	model:DrawModel()
	if squash and squash ~= 1 then
		model:DisableMatrix("RenderMultiply")
	end
end

function ENT:DrawStacks()
	local layout = self:CurrentLayout()
	local slide = self.LayoutChangedAt and math.Clamp((CurTime() - self.LayoutChangedAt) / SLIDE_TIME, 0, 1) or 1
	for _, group in ipairs(DrugVault.Groups) do
		local items = layout[group.key]
		local model = items and self:ItemModel(group)
		if model then
			local scale = SHAPES[group.key].scale
			local previous = slide < 1 and self.PreviousLayout and self.PreviousLayout[group.key]
			for index, item in ipairs(items) do
				local center, ang = self:ItemCenter(model, item, scale), item.ang
				if previous and previous[index] then
					local eased = smoothStep(slide)
					center = LerpVector(eased, self:ItemCenter(model, previous[index], scale), center)
					ang = LerpAngle(eased, previous[index].ang, ang)
				end
				self:DrawItem(model, center, ang, scale, self:ItemColor(group, index))
			end
		end
	end
end

function ENT:LandingSpot(flight)
	local group = DrugVault.Groups[flight.group]
	local model = self:ItemModel(group)
	local counts = self:ShownCounts()
	counts[group.key] = flight.total
	local items = self:LayoutFor(counts)[group.key]
	local item = items and items[math.min(flight.total, #items)]
	if not model or not item then
		return {center = Vector(0, 0, FLOOR + 4), ang = angle_zero}
	end
	return {center = self:ItemCenter(model, item, SHAPES[group.key].scale), ang = item.ang}
end

function ENT:InboundPose(flight, elapsed)
	local path, intake, tubeStart = self:TubePath(), self:AttachmentLocal("intake"), self:AttachmentLocal("tube1")
	if not path or not intake or not tubeStart then return end
	if flight.intake and elapsed >= PULL_TIME then return end
	if elapsed < PULL_TIME then
		local pull = elapsed / PULL_TIME
		local rim = intake + Vector(6, 0, 2)
		if pull < 0.4 then
			local progress = pull / 0.4
			local pos = LerpVector(progress, flight.origin, rim)
			pos.z = pos.z + math.sin(progress * math.pi) * 10
			return pos, Angle(0, progress * 360, 0), 1, "pull"
		end
		local progress = (pull - 0.4) / 0.6
		local turn = progress * math.pi * 4
		local radius = 6 * (1 - progress)
		local pos = Vector(intake.x + math.cos(turn) * radius, intake.y + math.sin(turn) * radius, Lerp(progress, intake.z + 2, tubeStart.z))
		return pos, Angle(0, math.deg(turn) * 2, 30), Lerp(progress, 1, TUBE_SCALE), "pull"
	end
	elapsed = elapsed - PULL_TIME
	if elapsed < TUBE_TIME then
		local pos, direction = pathPoint(path, smoothStep(elapsed / TUBE_TIME))
		local ang = direction:Angle()
		ang:RotateAroundAxis(direction, elapsed * 720)
		return pos, ang, TUBE_SCALE, "tube"
	end
	elapsed = elapsed - TUBE_TIME
	local outlet = path.points[#path.points]
	if elapsed < POP_TIME then
		local progress = elapsed / POP_TIME
		return outlet - Vector(0, 0, 2 * progress), Angle(0, flight.spin, 0), Lerp(easeOutBack(progress), TUBE_SCALE, 1), "pop"
	end
	elapsed = elapsed - POP_TIME
	flight.target = flight.target or self:LandingSpot(flight)
	local target = flight.target
	if elapsed < FALL_TIME then
		local progress = elapsed / FALL_TIME
		local start = outlet - Vector(0, 0, 2)
		local across = smoothStep(progress)
		local pos = Vector(Lerp(across, start.x, target.center.x), Lerp(across, start.y, target.center.y), Lerp(progress * progress, start.z, target.center.z))
		local decay = (1 - progress) ^ 2
		return pos, Angle(target.ang.p + 300 * decay, target.ang.y + 220 * decay * flight.spinDirection, target.ang.r + 160 * decay), 1, "fall"
	end
	elapsed = elapsed - FALL_TIME
	if elapsed < LAND_TIME then
		local progress = elapsed / LAND_TIME
		local bounce = math.abs(math.sin(progress * math.pi * 2)) * (1 - progress) * 1.5
		local squash = 1 - 0.15 * math.sin(math.min(progress * 4, 1) * math.pi) * (1 - progress)
		return target.center + Vector(0, 0, bounce), target.ang, 1, "land", squash
	end
end

function ENT:OutboundPose(flight, elapsed)
	local path, intake, tubeStart = self:TubePath(), self:AttachmentLocal("intake"), self:AttachmentLocal("tube1")
	if not path or not intake or not tubeStart then return end
	local outlet = path.points[#path.points]
	if not flight.startCenter then
		local group = DrugVault.Groups[flight.group]
		local model = self:ItemModel(group)
		local counts = self:ShownCounts()
		counts[group.key] = flight.total + flight.amount
		local items = self:LayoutFor(counts)[group.key]
		local item = items and items[math.min(flight.total + flight.amount, #items)]
		flight.startCenter = model and item and self:ItemCenter(model, item, SHAPES[group.key].scale) or Vector(0, 0, FLOOR + 4)
		flight.startAng = item and item.ang or angle_zero
	end
	if elapsed < LIFT_TIME then
		local progress = elapsed / LIFT_TIME
		local wobble = math.sin(progress * math.pi * 6) * (1 - progress) * 1.5
		return LerpVector(progress * progress, flight.startCenter, outlet - Vector(0, 0, 2)) + Vector(wobble, 0, 0), flight.startAng, Lerp(progress, 1, TUBE_SCALE), "lift"
	end
	elapsed = elapsed - LIFT_TIME
	if elapsed < TUBE_TIME then
		local pos, direction = pathPoint(path, 1 - smoothStep(elapsed / TUBE_TIME))
		local ang = direction:Angle()
		ang:RotateAroundAxis(direction, elapsed * 720)
		return pos, ang, TUBE_SCALE, "tube"
	end
	elapsed = elapsed - TUBE_TIME
	local mouth = intake + Vector(0, 0, 4)
	if elapsed < EXIT_TIME then
		local progress = elapsed / EXIT_TIME
		return LerpVector(progress, tubeStart, mouth), Angle(0, progress * 360, 0), Lerp(easeOutBack(progress), TUBE_SCALE, 1), "exit"
	end
	elapsed = elapsed - EXIT_TIME
	if elapsed < HAND_TIME then
		local progress = elapsed / HAND_TIME
		local hand = IsValid(flight.actor) and self:WorldToLocal(flight.actor:GetShootPos() + flight.actor:GetAimVector() * 16 - Vector(0, 0, 10)) or mouth + Vector(0, 0, 20)
		local pos = LerpVector(smoothStep(progress), mouth, hand)
		pos.z = pos.z + math.sin(progress * math.pi) * 8
		return pos, Angle(0, 360 * progress, 0), Lerp(progress, 1, 0.2), "hand"
	end
end

function ENT:PhaseSound(phase, path, pos, level, pitch, volume)
	local now = CurTime()
	if now - (self.PhaseSoundAt[phase] or 0) < PHASE_SOUND_GAP then return end
	self.PhaseSoundAt[phase] = now
	sound.Play(path, pos, level, pitch, volume)
end

function ENT:PhaseEffects(flight, phase)
	local group = DrugVault.Groups[flight.group]
	local intake, path = self:AttachmentLocal("intake"), self:TubePath()
	if phase == "pull" and intake then
		self:Particles(self:LocalToWorld(intake + Vector(0, 0, 4)), 10, 7, true)
		self:PhaseSound(phase, "ambient/levels/labs/teleport_preblast_suckin1.wav", self:LocalToWorld(intake), 65, 120, 0.6)
	elseif phase == "tube" then
		self:PhaseSound(phase, "physics/nearmiss/whoosh_large1.wav", self:LocalToWorld(Vector(0, -36, 60)), 65, 110, 0.6)
	elseif phase == "pop" and path then
		self:Particles(self:LocalToWorld(path.points[#path.points]), 8, 3, false)
		self:PhaseSound(phase, "npc/dog/dog_pneumatic1.wav", self:LocalToWorld(path.points[#path.points]), 65, 110, 0.6)
	elseif phase == "land" and flight.target then
		self:Particles(self:LocalToWorld(flight.target.center), 6, 4, false)
		self:PhaseSound(phase, LANDING_SOUNDS[group.key], self:LocalToWorld(flight.target.center), 60, 100, 0.7)
		self:PulseScreen(group, flight.amount)
	elseif phase == "lift" then
		self:PhaseSound(phase, "hl1/ambience/port_suckout1.wav", self:GetPos(), 65, 120, 0.5)
		self:PulseScreen(group, -flight.amount)
	elseif phase == "exit" and intake then
		self:Particles(self:LocalToWorld(intake + Vector(0, 0, 4)), 8, 3, false)
		self:PhaseSound(phase, "npc/dog/dog_pneumatic1.wav", self:LocalToWorld(intake), 65, 120, 0.6)
	end
end

function ENT:EnterPhase(flight, phase, elapsed)
	local firstPhase = flight.phase == nil
	flight.phase = phase
	local group = DrugVault.Groups[flight.group]
	if flight.outward and firstPhase then
		self.Shown[group.index] = math.min(self.Shown[group.index] or flight.total, flight.total)
		self.Pending[group.index] = math.max(0, (self.Pending[group.index] or 1) - 1)
	end
	local starts = flight.outward and OUTBOUND_PHASES or INBOUND_PHASES
	if elapsed - starts[phase] < 0.25 then
		self:PhaseEffects(flight, phase)
	end
end

function ENT:FinishFlight(flight)
	if flight.outward or flight.intake then return end
	local index = flight.group
	self.Shown[index] = math.max(self.Shown[index] or 0, flight.total)
	self.Pending[index] = math.max(0, (self.Pending[index] or 1) - 1)
end

function ENT:UpdateFlights()
	local frame = FrameNumber()
	if self.FlightFrame == frame then return end
	self.FlightFrame = frame
	local now, active = CurTime(), 0
	for _, flight in ipairs(self.Flights) do
		if flight.phase then
			active = active + 1
		end
	end
	self.Glow = nil
	for index = #self.Flights, 1, -1 do
		local flight = self.Flights[index]
		if not flight.phase and now >= flight.start and active >= MAX_ACTIVE_FLIGHTS then
			flight.start = now + 0.05
		end
		local elapsed = now - flight.start
		if elapsed >= 0 then
			elapsed = elapsed + (flight.offset or 0)
			local center, ang, scale, phase, squash
			if flight.outward then
				center, ang, scale, phase = self:OutboundPose(flight, elapsed)
			else
				center, ang, scale, phase, squash = self:InboundPose(flight, elapsed)
			end
			if not center then
				self:FinishFlight(flight)
				table.remove(self.Flights, index)
			else
				if phase ~= flight.phase then
					if not flight.phase then
						active = active + 1
					end
					self:EnterPhase(flight, phase, elapsed)
				end
				flight.pose = {center = center, ang = ang, scale = scale, squash = squash}
				if phase == "tube" and not self.Glow then
					self.Glow = {center = center, color = GLOW_COLORS[DrugVault.Groups[flight.group].key]}
				end
			end
		end
	end
end

function ENT:DrawFlights()
	for _, flight in ipairs(self.Flights) do
		local pose = flight.pose
		if pose and flight.phase then
			local group = DrugVault.Groups[flight.group]
			local model = self:ItemModel(group)
			if model then
				local color = group.key == "meth" and self:ItemColor(group, 1) or self:ClassColor(flight.class)
				self:DrawItem(model, pose.center, pose.ang, SHAPES[group.key].scale * pose.scale, color, pose.squash)
			end
		end
	end
end

function ENT:DrawContents()
	self:DrawStacks()
	self:DrawFlights()
	render.SetColorModulation(1, 1, 1)
end

function ENT:Particles(pos, count, speed, inward)
	self.Emitter = self.Emitter or ParticleEmitter(pos)
	if not self.Emitter then return end
	self.Emitter:SetPos(pos)
	for index = 1, count do
		local direction = Vector(math.cos(index / count * math.pi * 2), math.sin(index / count * math.pi * 2), 0)
		local particle = self.Emitter:Add("particle/particle_smokegrenade", inward and pos + direction * 7 or pos)
		if particle then
			particle:SetVelocity(inward and (direction * -speed * 4 + Vector(0, 0, -12)) or (direction * speed * 6 + VectorRand() * speed))
			particle:SetDieTime(0.6)
			particle:SetStartAlpha(70)
			particle:SetEndAlpha(0)
			particle:SetStartSize(2)
			particle:SetEndSize(5)
			particle:SetRoll(math.Rand(0, 360))
			particle:SetColor(210, 210, 215)
			particle:SetAirResistance(40)
		end
	end
end

function ENT:DrawLights()
	local now = CurTime()
	local light = DynamicLight(self:EntIndex())
	if light then
		light.pos = self:LocalToWorld(Vector(0, 0, 72))
		if self:GetHackUntil() > 0 then
			light.r, light.g, light.b = 255, 30, 30
			light.brightness = 1 + math.abs(math.sin(now * 5)) * 1.5
		else
			light.r, light.g, light.b = 190, 90, 255
			light.brightness = 1 + math.sin(now * 1.5) * 0.2
			if self:GetHacked() and math.sin(now * 13) > 0.97 then
				light.brightness = 0.2
			end
		end
		light.size = 160
		light.decay = 1000
		light.dietime = now + 0.1
	end
	if self.Glow then
		local glow = DynamicLight(self:EntIndex() + 4096)
		if glow then
			glow.pos = self:LocalToWorld(self.Glow.center)
			glow.r, glow.g, glow.b = self.Glow.color.r, self.Glow.color.g, self.Glow.color.b
			glow.brightness = 3
			glow.size = 70
			glow.decay = 2000
			glow.dietime = now + 0.1
		end
	end
end

function ENT:RequestSync()
	if self.Composition or (self.SyncRequestedAt and self.SyncRequestedAt > CurTime() - 3) then return end
	if self:GetWeed() + self:GetWeedPack() + self:GetWeedBrick() <= 0 then return end
	if (DrugVault.NextSyncRequest or 0) > CurTime() then return end
	DrugVault.NextSyncRequest = CurTime() + 0.5
	self.SyncRequestedAt = CurTime()
	net.Start("DrugVault.Sync")
		net.WriteEntity(self)
	net.SendToServer()
end

local function doorCurve(progress)
	local speed = 1 / (1 - DOOR_PUSH / 2)
	if progress < DOOR_PUSH then
		return speed * progress * progress / (2 * DOOR_PUSH)
	end
	return math.min(1, speed * (DOOR_PUSH / 2 + progress - DOOR_PUSH))
end

function ENT:DoorFraction(now)
	local door = self.Door
	return Lerp(doorCurve(math.Clamp((now - door.at) / door.time, 0, 1)), door.from, door.to)
end

function ENT:UpdateDoor(now)
	local wanted = not self:GetLocked() or self:GetHacked()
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

function ENT:Draw()
	self:UpdateDoor(CurTime())
	self:DrawModel()
	if LocalPlayer():GetPos():DistToSqr(self:GetPos()) > DRAW_DISTANCE then return end
	self:RequestSync()
	self:UpdateFlights()
	self:DrawContents()
	render.RenderFlashlights(function()
		self:DrawContents()
	end)
	self:DrawLights()
end

function ENT:PulseScreen(group, delta)
	self.ScreenPulses[group.index] = {at = CurTime(), text = (delta > 0 and "+" or "-") .. math.abs(delta) .. group.unit}
end

function ENT:ScreenValue(group, now)
	local value = self.ScreenValues[group.index]
	local target = self:ShownCount(group)
	if not value then
		value = {from = target, to = target, at = now}
		self.ScreenValues[group.index] = value
	end
	local progress = math.Clamp((now - value.at) / 0.4, 0, 1)
	local shown = Lerp(progress, value.from, value.to)
	if target ~= value.to then
		value.from, value.to, value.at = shown, target, now
	end
	return math.floor(shown + 0.5)
end

function ENT:TrackScreenState(now)
	local soundPos = self:LocalToWorld(Vector(14, 49, 62))
	local hacking = self:GetHackUntil() > 0
	if hacking and not self.WasHacking then
		sound.Play("ambient/alarms/klaxon1.wav", soundPos, 75, 100, 0.5)
		self.NextKeyClick = now
	end
	if hacking and now >= (self.NextKeyClick or 0) then
		sound.Play("ambient/machines/keyboard_fast1_1second.wav", soundPos, 60, 100, 0.5)
		self.NextKeyClick = now + 1
	end
	if not hacking and self.WasHacking and not self:GetHacked() then
		self.BlockedAt = now
		sound.Play("buttons/button8.wav", soundPos, 65, 100, 0.6)
	end
	self.WasHacking = hacking
	local hacked = self:GetHacked()
	if not hacked and self.WasHacked then
		self.SecureAt = now
	end
	self.WasHacked = hacked
	local locked = self:GetLocked()
	if self.WasLocked ~= nil and locked ~= self.WasLocked then
		self.LockChangedAt = now
	end
	self.WasLocked = locked
end

function ENT:DrawScreenMessage(background, title, subtitle, color)
	surface.SetDrawColor(background)
	surface.DrawRect(0, 0, SCREEN_WIDTH, SCREEN_HEIGHT)
	draw.SimpleText(title, "dank_ui.medium", SCREEN_WIDTH / 2, SCREEN_HEIGHT / 2 - (subtitle and 24 or 0), color or DankUI.TextColor, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	if subtitle then
		draw.SimpleText(subtitle, "dank_ui.30", SCREEN_WIDTH / 2, SCREEN_HEIGHT / 2 + 28, color or DankUI.TextColor, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end
end

function ENT:DrawHacking(now)
	surface.SetDrawColor(DankUI.Background)
	surface.DrawRect(0, 0, SCREEN_WIDTH, SCREEN_HEIGHT)
	local duration = math.max(self:GetHackUntil() - self:GetHackFrom(), 1)
	local progress = math.Clamp((now - self:GetHackFrom()) / duration, 0, 1)
	draw.SimpleText("INTRUSION", "dank_ui.medium", SCREEN_WIDTH / 2, 70, DankUI.Red, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	draw.SimpleText(math.floor(progress * 100) .. "%", "dank_ui.30", SCREEN_WIDTH / 2, 120, DankUI.TextColor, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	surface.SetDrawColor(DankUI.Panel)
	surface.DrawRect(24, 160, SCREEN_WIDTH - 48, 28)
	surface.SetDrawColor(DankUI.Red)
	surface.DrawRect(24, 160, (SCREEN_WIDTH - 48) * progress, 28)
	surface.SetDrawColor(DankUI.Outline)
	surface.DrawOutlinedRect(24, 160, SCREEN_WIDTH - 48, 28)
	local seed = math.floor(now * 10)
	local code = {}
	for index = 1, 4 do
		code[index] = string.format("%04X", (seed * (index * 7919 + 13)) % 65536)
	end
	draw.SimpleText(table.concat(code, " "), "dank_ui.small", SCREEN_WIDTH / 2, 230, DankUI.TextColor, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

function ENT:DrawCounts(now)
	surface.SetDrawColor(DankUI.Background)
	surface.DrawRect(0, 0, SCREEN_WIDTH, SCREEN_HEIGHT)
	draw.SimpleText("DRUG VAULT", "dank_ui.medium", 14, 12, DankUI.TextColor)
	local lockPulse = self.LockChangedAt and now - self.LockChangedAt < 0.4
	if lockPulse then
		surface.SetDrawColor(ColorAlpha(DankUI.TextColor, 40))
		surface.DrawRect(SCREEN_WIDTH - 104, 14, 92, 30)
	end
	draw.SimpleText(self:GetLocked() and "LOCKED" or "OPEN", "dank_ui.small", SCREEN_WIDTH - 14, 20, self:GetLocked() and DankUI.Red or DankUI.CloudBlue, TEXT_ALIGN_RIGHT)
	surface.SetDrawColor(DankUI.Outline)
	surface.DrawRect(14, 54, SCREEN_WIDTH - 28, 2)
	local row = 0
	for _, group in ipairs(DrugVault.Groups) do
		local value = self:ScreenValue(group, now)
		local pulse = self.ScreenPulses[group.index]
		local pulseAge = pulse and now - pulse.at or 99
		if value > 0 or pulseAge < 0.8 then
			local y = 64 + row * 42
			row = row + 1
			if pulseAge < 0.6 then
				surface.SetDrawColor(ColorAlpha(DankUI.TextColor, 40 * (1 - pulseAge / 0.6)))
				surface.DrawRect(8, y, SCREEN_WIDTH - 16, 38)
			end
			draw.SimpleText(group.name, "dank_ui.20", 18, y + 19, DankUI.TextColor, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			draw.SimpleText(value .. group.unit, "dank_ui.20", SCREEN_WIDTH - 18, y + 19, DankUI.TextColor, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
			if pulseAge < 0.8 then
				local fade = 1 - pulseAge / 0.8
				draw.SimpleText(pulse.text, "dank_ui.small", SCREEN_WIDTH - 90, y + 8 - pulseAge * 30, ColorAlpha(DankUI.TextColor, 255 * fade), TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
			end
		end
	end
	if row == 0 then
		draw.SimpleText("INSERT PRODUCT", "dank_ui.20", SCREEN_WIDTH / 2 + 14, 180, DankUI.TextColor, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		draw.SimpleText("<", "dank_ui.30", 30 + math.sin(now * 4) * 4, 180, DankUI.TextColor, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end
end

function ENT:DrawScreen()
	local now = CurTime()
	self:TrackScreenState(now)
	local ang = self:GetAngles()
	ang:RotateAroundAxis(ang:Up(), 90)
	ang:RotateAroundAxis(ang:Forward(), 90)
	cam.Start3D2D(self:LocalToWorld(SCREEN_CORNER), ang, SCREEN_SCALE)
		if self.DeniedAt and now - self.DeniedAt < 1.5 then
			self:DrawScreenMessage(DankUI.Background, "ACCESS DENIED", nil, DankUI.Red)
		elseif self:GetHackUntil() > 0 then
			self:DrawHacking(now)
		elseif self:GetHacked() then
			local left = math.max(0, math.ceil(self:GetAccessUntil() - now))
			self:DrawScreenMessage(DankUI.Background, "ACCESS GRANTED", string.format("REBOOT %d:%02d", math.floor(left / 60), left % 60), DankUI.Red)
		elseif self.BlockedAt and now - self.BlockedAt < 2 then
			self:DrawScreenMessage(DankUI.Background, "INTRUSION BLOCKED", nil, DankUI.Red)
		elseif self.SecureAt and now - self.SecureAt < 2 then
			self:DrawScreenMessage(DankUI.Background, "SECURE", nil, DankUI.CloudBlue)
		else
			self:DrawCounts(now)
		end
	cam.End3D2D()
end

function ENT:DrawFunnelHint()
	local ply = LocalPlayer()
	local intake = self:AttachmentLocal("intake")
	if not intake then return end
	local mouth = self:LocalToWorld(intake)
	if ply:GetPos():DistToSqr(mouth) > 120 * 120 or not self:CanAccess(ply) then return end
	local trace = ply:GetEyeTrace()
	if trace.Entity ~= self or trace.HitPos:DistToSqr(mouth) > DrugVault.IntakeRange ^ 2 then return end
	local ang = Angle(0, (ply:EyePos() - mouth):Angle().y + 90, 90)
	cam.Start3D2D(mouth + Vector(0, 0, 12), ang, 0.05)
		draw.SimpleText("E to deposit", "dank_ui.medium", 0, 0, DankUI.TextColor, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	cam.End3D2D()
end

function ENT:DrawTranslucent()
	self:DrawModel()
	if LocalPlayer():GetPos():DistToSqr(self:GetPos()) > SCREEN_DISTANCE then return end
	self:DrawScreen()
	self:DrawFunnelHint()
end

function ENT:UpdateComposition(kind, entries)
	if not self.Composition then return end
	for _, entry in ipairs(entries) do
		local parts = self.Composition[entry.group] or {}
		self.Composition[entry.group] = parts
		local found
		for _, part in ipairs(parts) do
			if part.class == entry.class then
				found = part
				break
			end
		end
		if kind == EVENT_DEPOSIT then
			if found then
				found.amount = found.amount + entry.amount
			else
				parts[#parts + 1] = {class = entry.class, amount = entry.amount}
			end
		elseif kind == EVENT_WITHDRAW and found then
			found.amount = math.max(0, found.amount - entry.amount)
		end
	end
end

function ENT:QueueFlights(kind, actor, origin, entries)
	local outward = kind == EVENT_WITHDRAW
	local start = math.max(CurTime(), self.NextLaunch or 0)
	local originLocal = IsValid(actor) and self:WorldToLocal(actor:GetShootPos() + actor:GetAimVector() * 16 - Vector(0, 0, 10)) or self:WorldToLocal(origin)
	local units = 0
	for _, entry in ipairs(entries) do
		units = units + entry.amount
	end
	local per = math.max(1, math.ceil(units / MAX_FLIGHTS_PER_EVENT))
	local spacing = math.Clamp(BATCH_TIME / math.max(1, math.ceil(units / per)), MIN_SPACING, LAUNCH_SPACING)
	for _, entry in ipairs(entries) do
		if not outward then
			local before = entry.total - entry.amount
			self.Shown[entry.group] = math.min(self.Shown[entry.group] or before, before)
			self.Flights[#self.Flights + 1] = {group = entry.group, class = entry.class, intake = true, origin = originLocal, start = start, spin = math.Rand(0, 360), spinDirection = 1}
			start = start + PULL_TIME
		end
		local sent = 0
		while sent < entry.amount do
			local amount = math.min(per, entry.amount - sent)
			sent = sent + amount
			self.Pending[entry.group] = (self.Pending[entry.group] or 0) + 1
			self.Flights[#self.Flights + 1] = {
				group = entry.group,
				class = entry.class,
				amount = amount,
				outward = outward,
				actor = actor,
				origin = originLocal,
				start = start,
				offset = outward and 0 or PULL_TIME,
				total = outward and (entry.total + entry.amount - sent) or (entry.total - entry.amount + sent),
				spin = math.Rand(0, 360),
				spinDirection = math.random(0, 1) == 0 and -1 or 1
			}
			start = start + spacing
		end
	end
	self.NextLaunch = start
end

function ENT:OnVaultEvent(kind, actor, origin, entries)
	self:UpdateComposition(kind, entries)
	if kind == EVENT_DENIED then
		self.DeniedAt = CurTime()
		sound.Play("buttons/button10.wav", self:LocalToWorld(Vector(14, 49, 62)), 65, 100, 0.6)
		return
	end
	if kind == EVENT_FULL then
		local intake = self:AttachmentLocal("intake")
		if intake then
			self:Particles(self:LocalToWorld(intake + Vector(0, 0, 4)), 8, 4, false)
			sound.Play("buttons/button10.wav", self:LocalToWorld(intake), 65, 100, 0.6)
		end
		return
	end
	if LocalPlayer():GetPos():DistToSqr(self:GetPos()) > ANIMATE_DISTANCE then return end
	self:QueueFlights(kind, actor, origin, entries)
end

function ENT:OnRemove()
	for _, model in pairs(self.ItemModels or {}) do
		if IsValid(model) then
			model:Remove()
		end
	end
	if self.Emitter then
		self.Emitter:Finish()
		self.Emitter = nil
	end
end

local menu

local function sendWithdraw(vault, index, itemClass, amount)
	net.Start("DrugVault.Withdraw")
		net.WriteEntity(vault)
		net.WriteUInt(index, 6)
		net.WriteString(itemClass)
		net.WriteUInt(math.min(amount, 255), 8)
	net.SendToServer()
end

local function fillMenu(frame, entries)
	if IsValid(frame.List) then
		frame.List:Remove()
	end
	local list = vgui.Create("dank_ui.scroll", frame)
	frame.List = list
	list:SetPos(10, 40)
	list:SetSize(frame:GetWide() - 20, frame.IsOwner and 310 or 360)
	local shown = 0
	for index, entry in ipairs(entries) do
		local group = DrugVault.Groups[entry.group]
		if group and entry.amount > 0 then
			shown = shown + 1
			local row = vgui.Create("DPanel", list)
			row:SetText("")
			row:SetSize(list:GetWide(), 46)
			row.Paint = function(_, w, h)
				draw.RoundedBox(0, 0, 0, w, h, DankUI.Panel)
				surface.SetDrawColor(DankUI.Outline)
				surface.DrawOutlinedRect(0, 0, w, h)
			end
			local label = DankUI.CreateLabel(row, entryName(group, entry.class) .. "  x" .. entry.amount .. group.unit, "dank_ui.small")
			label:SetPos(10, 13)
			local takeAll = vgui.Create("DButton", row)
			takeAll:SetText("Take all")
			takeAll:SetSize(70, 30)
			takeAll:SetPos(row:GetWide() - 80, 8)
			takeAll.DoClick = function()
				sendWithdraw(frame.Vault, index, entry.class, entry.amount)
			end
			local takeOne = vgui.Create("DButton", row)
			takeOne:SetText("Take 1")
			takeOne:SetSize(60, 30)
			takeOne:SetPos(row:GetWide() - 146, 8)
			takeOne.DoClick = function()
				sendWithdraw(frame.Vault, index, entry.class, 1)
			end
			list:AddItem(row)
		end
	end
	if shown == 0 then
		local row = vgui.Create("DPanel", list)
		row:SetText("")
		row:SetSize(list:GetWide(), 46)
		row.Paint = function(_, w, h)
			draw.RoundedBox(0, 0, 0, w, h, DankUI.Panel)
			surface.SetDrawColor(DankUI.Outline)
			surface.DrawOutlinedRect(0, 0, w, h)
		end
		local label = DankUI.CreateLabel(row, "Nothing you can take.", "dank_ui.small")
		label:SetPos(10, 13)
		list:AddItem(row)
	end
end

local function openMenu(vault, isOwner)
	if IsValid(menu) then
		menu:Remove()
	end
	local frame = vgui.Create("dank_ui.frame")
	menu = frame
	frame.Vault = vault
	frame.IsOwner = isOwner
	frame:SetSize(380, 420)
	frame:Center()
	frame:SetTitle("Drug Vault")
	local frameThink = frame.Think
	frame.Think = function(self)
		if frameThink then
			frameThink(self)
		end
		if not IsValid(self.Vault) or LocalPlayer():GetPos():DistToSqr(self.Vault:GetPos()) > DrugVault.UseRange ^ 2 then
			self:Close()
		end
	end
	if isOwner then
		local third = (frame:GetWide() - 40) / 3
		local lock = vgui.Create("DButton", frame)
		lock:SetSize(third, 50)
		lock:SetPos(10, frame:GetTall() - 60)
		lock.Think = function(button)
			if IsValid(frame.Vault) then
				button:SetText(frame.Vault:GetLocked() and "Unlock vault" or "Lock vault")
			end
		end
		lock.DoClick = function()
			net.Start("DrugVault.Lock")
				net.WriteEntity(frame.Vault)
			net.SendToServer()
		end
		local access = vgui.Create("DButton", frame)
		access:SetSize(third, 50)
		access:SetPos(20 + third, frame:GetTall() - 60)
		access:SetText("Access")
		access.DoClick = function()
			RackAccess.OpenMenu(frame.Vault)
		end
		local upgrades = vgui.Create("DButton", frame)
		upgrades:SetSize(third, 50)
		upgrades:SetPos(30 + third * 2, frame:GetTall() - 60)
		upgrades:SetText("Upgrades")
		upgrades.DoClick = function()
			RackUpgrades.OpenMenu(frame.Vault)
		end
	end
	return frame
end

net.Receive("DrugVault.Menu", function()
	local vault = net.ReadEntity()
	local isOwner = net.ReadBool()
	local count = net.ReadUInt(6)
	local entries = {}
	for index = 1, count do
		entries[index] = {group = net.ReadUInt(3), class = net.ReadString(), amount = net.ReadUInt(8)}
	end
	if not IsValid(vault) then return end
	local frame = menu
	if not IsValid(frame) or frame.Vault ~= vault or frame.IsOwner ~= isOwner then
		frame = openMenu(vault, isOwner)
	end
	fillMenu(frame, entries)
end)

net.Receive("DrugVault.Event", function()
	local vault = net.ReadEntity()
	local kind = net.ReadUInt(2)
	local actor = net.ReadEntity()
	local origin = net.ReadVector()
	local count = net.ReadUInt(6)
	local entries = {}
	for index = 1, count do
		entries[index] = {group = net.ReadUInt(3), class = net.ReadString(), amount = net.ReadUInt(8), total = net.ReadUInt(8)}
	end
	if IsValid(vault) and vault.OnVaultEvent then
		vault:OnVaultEvent(kind, actor, origin, entries)
	end
end)

net.Receive("DrugVault.Sync", function()
	local vault = net.ReadEntity()
	local count = net.ReadUInt(6)
	local composition = {}
	for _ = 1, count do
		local group, itemClass, amount = net.ReadUInt(3), net.ReadString(), net.ReadUInt(8)
		composition[group] = composition[group] or {}
		table.insert(composition[group], {class = itemClass, amount = amount})
	end
	if IsValid(vault) and vault:GetClass() == "drug_vault" then
		vault.Composition = composition
	end
end)

