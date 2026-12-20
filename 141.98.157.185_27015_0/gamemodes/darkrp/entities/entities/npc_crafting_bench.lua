-- oink.industries
-- lua source: gamemodes/darkrp/entities/entities/npc_crafting_bench.lua
AddCSLuaFile()
ENT.Type = "anim"
ENT.PrintName = "Crafting Bench"
ENT.Author = "roast"
ENT.Base = "base_useable_ent"
ENT.Spawnable = true
ENT.Category = "Roast"
ENT.Freeze = true

ENT.Model = "models/cg/crafting_bench/crafting_bench.mdl"
ENT.ModelScale = 1
ENT.Name = "Crafting"
ENT.TitleOffset = -320
ENT.RenderGroup = RENDERGROUP_OPAQUE

function ENT:SetupDataTables()
	self:NetworkVar("Float", 0, "CraftStart")
	self:NetworkVar("String", 0, "CraftRecipe")
	self:NetworkVar("Entity", 0, "Crafter")
	self:NetworkVar("Int", 0, "CraftAmount")
end

if SERVER then
	util.AddNetworkString("Crafting.Menu")
	function ENT:Initialize()
		self.BaseClass.Initialize(self)
		self:SetCollisionGroup(COLLISION_GROUP_NONE)
	end
	function ENT:AcceptInput(name, activator, caller, data)
		if caller.TokensSpam && caller.TokensSpam > CurTime() then
			return
		end
		caller.TokensSpam = CurTime() + 1
		caller.CraftingBench = self
		net.Start("Crafting.Menu")
		net.Send(caller)
	end
	function ENT:StartCraft(ply, recipe_id, amount)
		self:SetCraftRecipe(recipe_id)
		self:SetCrafter(ply)
		self:SetCraftAmount(amount)
		self:SetCraftStart(CurTime())
		self:EmitSound("cg/crafting_bench/craft.wav", 70, 100, 0.8)
	end
	function ENT:StopCraft()
		self:SetCraftStart(0)
		self:StopSound("cg/crafting_bench/craft.wav")
	end
	hook.Add("Crafting.Started", "CraftingBench.Animate", function(ply, recipe_data, amount, recipe_id)
		if !IsValid(ply) || !Crafting.AtBench(ply, ply.CraftingBench) then return end
		ply.CraftingBench:StartCraft(ply, recipe_id, amount)
	end)
	hook.Add("Crafting.Cancelled", "CraftingBench.Stop", function(ply)
		local bench = ply.CraftingBench
		if !IsValid(bench) || bench:GetCrafter() != ply then return end
		bench:StopCraft()
	end)
	local SPOTS = {
		[Cloud.MapName] = {Vector(1850, -1318, -195.63), Angle(0, 180, 0)},
	}
	local spot = SPOTS[game.GetMap()]
	if spot then
		Cloud.NPC.Register("crafting_bench", spot[1], spot[2])
	end
end

if CLIENT then
	local CRAFT_SECONDS = Crafting.CraftSeconds
	local BUILD_START, BUILD_END = 2.2, 4.4
	local SHOW_START, FLY_START, FLY_END = 4.95, 6.3, 6.75
	local DEFAULT_FIT = {sweep0 = -14, sweep1 = 14, work = 51}
	local PLATE_TOP = 41
	local FIT_LENGTH, FIT_LENGTH_THIN, FIT_DEPTH, FIT_HEIGHT = 24, 30, 20, 16
	local MIN_SIZE, MAX_UPSCALE = 14, 3
	local CAMERA_FOV, CAMERA_BLEND, CAMERA_RANGE = 60, 0.8, 90000
	local FAN_IDLE, FAN_WELD = 240, 1500
	local MOVE_KEYS = {IN_FORWARD, IN_BACK, IN_MOVELEFT, IN_MOVERIGHT, IN_JUMP, IN_DUCK}
	local LAMP_FLICKER = {1, 0.15, 0.9, 0.3}
	local LAMP_LIGHT = Vector(-8, 21, 69.5)
	local FURNACE_LIGHT = Vector(6, -26, 44)
	local FLUE = Vector(-9.6, -26, 61.4)
	local PLATE_CENTER = Vector(3, 0, 44)
	local NOZZLES = {Vector(7.53, 12.45, 41), Vector(-9.45, -4.53, 41), Vector(14.47, -6.63, 41)}
	local CAMERA_KEYS = {
		{1.4, Vector(66, 32, 76), Vector(0, -9, 48)},
		{2.2, Vector(63, 25, 74), Vector(-1, -8, 47)},
		{4.4, Vector(59, 12, 72), Vector(3, 4, 46)},
		{5.25, Vector(55, 13, 69), Vector(3, 0, 52)},
		{6.3, Vector(53, 10, 67.5), Vector(3, 0, 53)},
	}
	local lamp_color = Color(255, 236, 205)
	local furnace_color = Color(255, 110, 30)
	local arc_color = Color(190, 220, 255)
	local ghost_material = Material("models/props_combine/tpballglow")
	local hot_material = Material("models/debug/debugwhite")
	local glow_material = Material("sprites/light_glow02_add")
	local fits = {}

	local function progress(value, from, to)
		return math.Clamp((value - from) / (to - from), 0, 1)
	end

	local function smooth(fraction)
		return fraction * fraction * (3 - 2 * fraction)
	end

	local function lampLevel(elapsed)
		if elapsed < 0.15 || elapsed >= 6.8 then return 0 end
		return LAMP_FLICKER[math.floor((elapsed - 0.15) / 0.034) + 1] || 1
	end

	local function arcFlicker(elapsed)
		if elapsed < BUILD_START + 0.08 then return 2.2 end
		return 0.55 + 0.25 * math.sin(elapsed * 61) + 0.12 * math.sin(elapsed * 137 + 1.7) + 0.08 * math.sin(elapsed * 293 + 0.3)
	end

	local function heaviestBone(weights)
		local best
		for _, weight in ipairs(weights) do
			if !best || weight.weight > best.weight then
				best = weight
			end
		end
		return best && best.bone
	end

	local function bonePoses(item, binds)
		item:SetPos(vector_origin)
		item:SetAngles(angle_zero)
		item:SetModelScale(1, 0)
		item:InvalidateBoneCache()
		item:SetupBones()
		local poses = {}
		for bone = 0, item:GetBoneCount() - 1 do
			local matrix = item:GetBoneMatrix(bone)
			if matrix && binds[bone] then
				poses[bone] = matrix * binds[bone].matrix
			end
		end
		return poses
	end

	local function measureMesh(item)
		local meshes, binds = util.GetModelMeshes(item:GetModel())
		if !meshes || !binds then return end
		local poses = bonePoses(item, binds)
		local low, high = Vector(math.huge, math.huge, math.huge), Vector(-math.huge, -math.huge, -math.huge)
		for _, data in ipairs(meshes) do
			for _, vertex in ipairs(data.verticies || {}) do
				local pose = poses[heaviestBone(vertex.weights || {})]
				local pos = pose && pose * vertex.pos || vertex.pos
				low.x, low.y, low.z = math.min(low.x, pos.x), math.min(low.y, pos.y), math.min(low.z, pos.z)
				high.x, high.y, high.z = math.max(high.x, pos.x), math.max(high.y, pos.y), math.max(high.z, pos.z)
			end
		end
		if low.x > high.x then return end
		return low, high
	end

	local function rotatedBox(rotation, mins, maxs)
		local low, high = Vector(math.huge, math.huge, math.huge), Vector(-math.huge, -math.huge, -math.huge)
		for corner = 0, 7 do
			local point = rotation * Vector(corner % 2 == 0 && mins.x || maxs.x, corner % 4 < 2 && mins.y || maxs.y, corner < 4 && mins.z || maxs.z)
			low.x, low.y, low.z = math.min(low.x, point.x), math.min(low.y, point.y), math.min(low.z, point.z)
			high.x, high.y, high.z = math.max(high.x, point.x), math.max(high.y, point.y), math.max(high.z, point.z)
		end
		return low, high
	end

	local function fitBounds(mins, maxs)
		local size = maxs - mins
		local rotation = Matrix()
		if size.z > 2.5 * math.max(size.x, size.y) then
			rotation:Rotate(Angle(0, 0, 90))
		end
		local low, high = rotatedBox(rotation, mins, maxs)
		if high.x - low.x > high.y - low.y then
			local turn = Matrix()
			turn:Rotate(Angle(0, 90, 0))
			rotation = turn * rotation
			low, high = rotatedBox(rotation, mins, maxs)
		end
		local depth, length, height = math.max(high.x - low.x, 0.1), math.max(high.y - low.y, 0.1), math.max(high.z - low.z, 0.1)
		local longest = length > 6 * math.max(depth, height) && FIT_LENGTH_THIN || FIT_LENGTH
		local scale = math.min(longest / length, FIT_DEPTH / depth, FIT_HEIGHT / height)
		scale = math.min(scale, math.max(1, math.min(MIN_SIZE / math.max(length, depth, height), MAX_UPSCALE)))
		local half = length * scale / 2 + 1.5
		return {
			angles = rotation:GetAngles(),
			offset = Vector((low.x + high.x) / 2, (low.y + high.y) / 2, low.z) * -scale,
			scale = scale,
			length = length * scale,
			depth = depth * scale,
			height = height * scale,
			sweep0 = -half,
			sweep1 = half,
			work = math.max(DEFAULT_FIT.work, PLATE_TOP + height * scale + 1.5),
		}
	end

	local function fitFor(item)
		local model = item:GetModel()
		if !fits[model] then
			local mins, maxs = measureMesh(item)
			if !mins then
				mins, maxs = item:GetRenderBounds()
			end
			fits[model] = fitBounds(mins, maxs)
		end
		return fits[model]
	end

	local function itemInfo(recipe)
		local item = Inventory.GetItemByClass(recipe.class)
		if !item then return {} end
		return item.Variations && item.Variations[recipe.class] || weapons.GetStored(recipe.class) || item
	end

	local function itemTint(info)
		return info.Color || info.color || color_white
	end

	local function itemRarity(recipe, info)
		return info.rarity || info.Rarity || (Inventory.Rarities[recipe.class] && Loot.StringToID[Inventory.Rarities[recipe.class]]) || 1
	end

	local function itemLabel(recipe, info)
		local rarity = itemRarity(recipe, info)
		local color = Inventory.RarityColors[rarity] || color_white
		return {name = recipe.name, rarity = Loot.IDToString[rarity] || "", color = Color(color.r, color.g, color.b)}
	end

	local function cameraPath(elapsed)
		local previous = CAMERA_KEYS[1]
		if elapsed <= previous[1] then return previous[2], previous[3] end
		for _, key in ipairs(CAMERA_KEYS) do
			if elapsed <= key[1] then
				local blend = smooth((elapsed - previous[1]) / (key[1] - previous[1]))
				return LerpVector(blend, previous[2], key[2]), LerpVector(blend, previous[3], key[3])
			end
			previous = key
		end
		return previous[2], previous[3]
	end

	function ENT:Initialize()
		self:UseClientSideAnimation()
	end

	function ENT:ShownCraft()
		local own = self.OwnCraft
		if own && CurTime() < own.start + CRAFT_SECONDS then
			return own.start, own.recipe, LocalPlayer(), own.amount
		end
		return self:GetCraftStart(), self:GetCraftRecipe(), self:GetCrafter(), self:GetCraftAmount()
	end

	function ENT:CraftElapsed()
		local start, recipe_id, crafter, amount = self:ShownCraft()
		local elapsed = CurTime() - start
		if elapsed < 0 || elapsed >= CRAFT_SECONDS then return end
		return elapsed, recipe_id, crafter, amount
	end

	function ENT:RemoveItem()
		if IsValid(self.Item) then
			self.Item:Remove()
		end
		self.Item, self.ItemRecipe, self.ItemTint, self.ItemFit, self.ItemLabel = nil, nil, nil, nil, nil
	end

	function ENT:CreateItem(model, material, tint)
		local item = ClientsideModel(model)
		if !IsValid(item) then return end
		item:SetNoDraw(true)
		if material then
			item:SetMaterial(material)
		end
		item:SetColor(tint)
		return item
	end

	function ENT:ItemFor(recipe_id)
		if self.ItemRecipe == recipe_id then return self.Item end
		self:RemoveItem()
		self.ItemRecipe = recipe_id
		local recipe = Crafting.Recipes[recipe_id]
		if !recipe || !recipe.model || !file.Exists(recipe.model, "GAME") then return end
		local info = itemInfo(recipe)
		local tint = itemTint(info)
		local item = self:CreateItem(recipe.model, info.material || info.Material, tint)
		if !item then return end
		self.Item, self.ItemTint, self.ItemFit, self.ItemLabel = item, tint, fitFor(item), itemLabel(recipe, info)
		return item
	end

	function ENT:ToolOffsets(elapsed)
		if !elapsed then return 0, 0 end
		local fit = self.ItemFit || DEFAULT_FIT
		local outward = smooth(progress(elapsed, 1.3, 2.05))
		local homeward = smooth(progress(elapsed, 4.55, 5.3))
		local sweep = progress(elapsed, BUILD_START, BUILD_END)
		local slide = (fit.sweep0 - DEFAULT_FIT.sweep0) * outward + (fit.sweep1 - fit.sweep0 - (DEFAULT_FIT.sweep1 - DEFAULT_FIT.sweep0)) * sweep + (DEFAULT_FIT.sweep1 - fit.sweep1) * homeward
		local rise = (fit.work - DEFAULT_FIT.work) * (smooth(progress(elapsed, 1.95, BUILD_START)) - smooth(progress(elapsed, BUILD_END, 4.6)))
		return slide, rise
	end

	function ENT:SpinFan(elapsed)
		local now = RealTime()
		local welding = elapsed && elapsed >= BUILD_START && elapsed < BUILD_END + 0.4
		local step = math.min(now - (self.FanTime || now), 0.1)
		self.FanAngle = ((self.FanAngle || 0) + step * (welding && FAN_WELD || FAN_IDLE)) % 360
		self.FanTime = now
		return self.FanAngle
	end

	function ENT:Animate(elapsed)
		local fan = self:LookupBone("fan")
		if !fan then return end
		local sequence = self:LookupSequence(elapsed && "craft" || "idle")
		if self:GetSequence() != sequence then
			self:ResetSequence(sequence)
			self:SetPlaybackRate(0)
		end
		self:SetCycle(elapsed && elapsed / CRAFT_SECONDS || 0)
		self:SetSkin(elapsed && elapsed >= 0.15 && elapsed < 6.8 && 1 || 0)
		self:ManipulateBoneAngles(fan, Angle(0, 0, self:SpinFan(elapsed)))
		local slide, rise = self:ToolOffsets(elapsed)
		self:ManipulateBonePosition(self:LookupBone("carriage"), Vector(0, slide, 0))
		self:ManipulateBonePosition(self:LookupBone("torch"), Vector(0, slide, rise))
		self:InvalidateBoneCache()
	end

	function ENT:WeldPoint(elapsed)
		local fit = self.ItemFit || DEFAULT_FIT
		return Vector(3, fit.sweep0 + (fit.sweep1 - fit.sweep0) * progress(elapsed, BUILD_START, BUILD_END), fit.work - 1.2)
	end

	function ENT:AddLight(slot, pos, color, brightness, size)
		local light = DynamicLight(self:EntIndex() + slot * 4096)
		if !light then return end
		light.pos = self:LocalToWorld(pos)
		light.r, light.g, light.b = color.r, color.g, color.b
		light.brightness = brightness
		light.decay = 1000
		light.size = size
		light.dietime = CurTime() + 0.1
	end

	function ENT:DrawArc(elapsed)
		if elapsed < BUILD_START || elapsed >= BUILD_END then return end
		local flicker = arcFlicker(elapsed)
		local weld = self:WeldPoint(elapsed)
		self:AddLight(1, weld, arc_color, 2 * flicker, 160)
		render.SetMaterial(glow_material)
		render.DrawSprite(self:LocalToWorld(weld), 10 * flicker, 10 * flicker, arc_color)
	end

	function ENT:DrawLights(elapsed)
		local lamp = lampLevel(elapsed)
		if lamp > 0 then
			self:AddLight(0, LAMP_LIGHT, lamp_color, 1.6 * lamp, 260)
		end
		local furnace = smooth(progress(elapsed, 1.5, 1.95)) * (1 - progress(elapsed, 2.25, BUILD_END))
		if furnace > 0 then
			self:AddLight(2, FURNACE_LIGHT, furnace_color, 1.5 * furnace, 120)
		end
		self:DrawArc(elapsed)
	end

	function ENT:GetEmitter()
		self.Particles = self.Particles || ParticleEmitter(self:GetPos())
		return self.Particles
	end

	function ENT:RemoveEmitter()
		if !self.Particles then return end
		self.Particles:Finish()
		self.Particles = nil
	end

	function ENT:ParticleCount(kind, amount)
		self.ParticleDebt = self.ParticleDebt || {}
		local total = (self.ParticleDebt[kind] || 0) + amount
		local count = math.floor(total)
		self.ParticleDebt[kind] = total - count
		return count
	end

	function ENT:Spark(emitter, pos)
		local particle = emitter:Add("effects/spark", pos)
		if !particle then return end
		local direction = VectorRand()
		direction.z = math.abs(direction.z) + 0.25
		direction:Normalize()
		particle:SetVelocity(direction * math.Rand(80, 210))
		particle:SetDieTime(math.Rand(0.3, 0.9))
		particle:SetStartAlpha(255)
		particle:SetEndAlpha(0)
		particle:SetStartSize(math.Rand(0.4, 0.8))
		particle:SetEndSize(0)
		particle:SetStartLength(math.Rand(3, 6))
		particle:SetEndLength(0.5)
		particle:SetGravity(Vector(0, 0, -500))
		particle:SetCollide(true)
		particle:SetBounce(0.3)
		particle:SetColor(255, 190, 110)
	end

	function ENT:Puff(emitter, pos, velocity, size, life, shade, alpha)
		local particle = emitter:Add("particle/particle_smokegrenade", pos)
		if !particle then return end
		particle:SetVelocity(velocity)
		particle:SetDieTime(life)
		particle:SetStartAlpha(alpha)
		particle:SetEndAlpha(0)
		particle:SetStartSize(size * 0.35)
		particle:SetEndSize(size)
		particle:SetRoll(math.Rand(0, 360))
		particle:SetRollDelta(math.Rand(-1, 1))
		particle:SetColor(shade, shade, shade)
		particle:SetAirResistance(40)
	end

	function ENT:EmitWeld(elapsed, step, struck)
		if elapsed < BUILD_START || elapsed >= BUILD_END then return end
		local emitter = self:GetEmitter()
		local weld = self:LocalToWorld(self:WeldPoint(elapsed))
		local up = self:GetUp()
		for i = 1, self:ParticleCount("spark", 110 * step) + (struck && 45 || 0) do
			self:Spark(emitter, weld)
		end
		for i = 1, self:ParticleCount("smoke", 6 * step) do
			self:Puff(emitter, weld + up * 1.5, up * 10, 3, 1.2, 170, 50)
		end
	end

	function ENT:EmitFlue(elapsed, step)
		if elapsed < 1.62 || elapsed >= 3.3 then return end
		local emitter = self:GetEmitter()
		for i = 1, self:ParticleCount("flue", 8 * step) do
			self:Puff(emitter, self:LocalToWorld(FLUE), self:GetUp() * 15 + self:GetForward() * 3, 4, 1.6, 55, 120)
		end
	end

	function ENT:EmitSteam(elapsed, step)
		if elapsed < 4.45 || elapsed >= 4.8 then return end
		local emitter = self:GetEmitter()
		local center = self:LocalToWorld(PLATE_CENTER)
		for i = 1, self:ParticleCount("steam", 45 * step) do
			local nozzle = self:LocalToWorld(NOZZLES[math.random(#NOZZLES)])
			self:Puff(emitter, nozzle, self:GetUp() * 30 + (center - nozzle):GetNormalized() * 8, 4, 0.7, 205, 110)
		end
	end

	function ENT:EmitEffects(elapsed)
		local last = self.EffectTime
		self.EffectTime = elapsed
		if !last || elapsed <= last || elapsed - last > 0.25 then return end
		local step = elapsed - last
		self:EmitWeld(elapsed, step, last < BUILD_START)
		self:EmitFlue(elapsed, step)
		self:EmitSteam(elapsed, step)
	end

	function ENT:FlyTarget(crafter)
		if crafter == LocalPlayer() && self.CameraOn then
			local angles = EyeAngles()
			return EyePos() + angles:Forward() * 6 + angles:Right() * 9 - angles:Up() * 7
		end
		if IsValid(crafter) && !crafter:IsDormant() then
			return crafter:EyePos() - Vector(0, 0, 12)
		end
	end

	function ENT:ItemTransform(elapsed, crafter, plate)
		local fit = self.ItemFit
		local pos, angles = LocalToWorld(fit.offset, fit.angles, plate:GetTranslation(), plate:GetAngles())
		if elapsed < FLY_START then return pos, angles, fit.scale end
		local flight = progress(elapsed, FLY_START, FLY_END) ^ 2
		local target = self:FlyTarget(crafter)
		angles:RotateAroundAxis(angles:Up(), 70 * flight)
		if !target then return pos, angles, fit.scale * (1 - flight) end
		return LerpVector(flight, pos, target) + self:GetUp() * (4 * math.sin(math.pi * flight)), angles, fit.scale * (1 - 0.72 * flight)
	end

	function ENT:PlaceItem(elapsed, crafter, plate)
		local pos, angles, scale = self:ItemTransform(elapsed, crafter, plate)
		local item = self.Item
		item:SetPos(pos)
		item:SetAngles(angles)
		item:SetModelScale(scale, 0)
		item:InvalidateBoneCache()
	end

	function ENT:DrawBuilt(item, along, seam)
		local tint = self.ItemTint
		render.PushCustomClipPlane(-along, -along:Dot(seam))
		render.SetColorModulation(tint.r / 255, tint.g / 255, tint.b / 255)
		item:DrawModel()
		render.PopCustomClipPlane()
	end

	function ENT:DrawHot(item, along, seam, width)
		if width <= 0 then return end
		render.PushCustomClipPlane(-along, -along:Dot(seam))
		render.PushCustomClipPlane(along, along:Dot(seam - along * width))
		render.MaterialOverride(hot_material)
		render.SuppressEngineLighting(true)
		render.SetColorModulation(1, 0.45, 0.1)
		item:DrawModel()
		render.SuppressEngineLighting(false)
		render.MaterialOverride()
		render.PopCustomClipPlane()
		render.PopCustomClipPlane()
	end

	function ENT:DrawGhost(item, along, seam, fade)
		if fade <= 0 then return end
		render.PushCustomClipPlane(along, along:Dot(seam))
		render.MaterialOverride(ghost_material)
		render.SetColorModulation(0.4, 0.75, 1)
		render.SetBlend(fade)
		item:DrawModel()
		render.SetBlend(1)
		render.MaterialOverride()
		render.PopCustomClipPlane()
	end

	function ENT:DrawBuild(elapsed)
		local fit, item = self.ItemFit, self.Item
		local cut = fit.sweep0 + (fit.sweep1 - fit.sweep0) * progress(elapsed, BUILD_START, BUILD_END)
		local along = self:GetRight() * -1
		local seam = self:LocalToWorld(Vector(0, cut, 0))
		local clipping = render.EnableClipping(true)
		if elapsed >= BUILD_START then
			local width = 2 * (1 - smooth(progress(elapsed, 4.45, SHOW_START)))
			self:DrawBuilt(item, along, seam - along * width)
			self:DrawHot(item, along, seam, width)
		end
		self:DrawGhost(item, along, seam, progress(elapsed, 1.9, BUILD_START) * (1 - progress(elapsed, BUILD_END, BUILD_END + 0.25)))
		render.EnableClipping(clipping)
	end

	function ENT:DrawLabel(elapsed, plate, amount)
		local fade = progress(elapsed, 5.25, 5.55) * (1 - progress(elapsed, 6.22, 6.42))
		local label = self.ItemLabel
		if fade <= 0 || !label then return end
		local alpha = 255 * fade
		cam.Start3D2D(plate:GetTranslation() + self:GetUp() * (self.ItemFit.height + 5.5), Angle(0, EyeAngles().y - 90, 90), 0.07)
			draw.SimpleTextOutlined(amount > 1 && label.name .. " x" .. amount || label.name, "dank_ui.medium", 0, 0, ColorAlpha(color_white, alpha), TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM, 1, ColorAlpha(color_black, alpha))
			draw.SimpleTextOutlined(label.rarity, "dank_ui.small", 0, 4, ColorAlpha(label.color, alpha), TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP, 1, ColorAlpha(color_black, alpha))
		cam.End3D2D()
	end

	function ENT:DrawCraft(elapsed, crafter, amount)
		self:DrawLights(elapsed)
		self:EmitEffects(elapsed)
		local item = self.Item
		if !IsValid(item) then return end
		local plate = self:GetBoneMatrix(self:LookupBone("plate"))
		if !plate || elapsed < 1.85 || elapsed >= FLY_END then
			item:SetNoDraw(true)
			return
		end
		self:PlaceItem(elapsed, crafter, plate)
		item:SetNoDraw(elapsed < SHOW_START)
		if elapsed < SHOW_START then
			self:DrawBuild(elapsed)
		else
			self:DrawLabel(elapsed, plate, amount)
		end
		render.SetColorModulation(1, 1, 1)
	end

	function ENT:Draw()
		local elapsed, recipe_id, crafter, amount = self:CraftElapsed()
		if elapsed then
			self:ItemFor(recipe_id)
		end
		self:Animate(elapsed)
		self.BaseClass.Draw(self)
		if elapsed then
			self:DrawCraft(elapsed, crafter, amount)
		end
	end

	function ENT:CameraId()
		return "CraftingBench.Camera" .. self:EntIndex()
	end

	function ENT:CameraView(origin, angles, fov)
		local own = self.OwnCraft
		if !own then return end
		local elapsed = CurTime() - own.start
		if elapsed >= CRAFT_SECONDS then return end
		local pos, target = cameraPath(elapsed)
		pos, target = self:LocalToWorld(pos), self:LocalToWorld(target)
		local blend = smooth(math.min(progress(elapsed, 0, CAMERA_BLEND), 1 - progress(elapsed, CRAFT_SECONDS - CAMERA_BLEND, CRAFT_SECONDS)))
		local eye = LerpVector(blend, origin, pos)
		local look = LerpVector(blend, origin + angles:Forward() * 64, target)
		return {origin = eye, angles = (look - eye):Angle(), fov = Lerp(blend, fov, CAMERA_FOV), drawviewer = false}
	end

	function ENT:StartCamera()
		local id = self:CameraId()
		hook.Add("CalcView", id, function(ply, origin, angles, fov)
			return self:CameraView(origin, angles, fov)
		end)
		hook.Add("PreDrawViewModel", id, function()
			return true
		end)
		self.CameraOn = true
	end

	function ENT:StopCamera()
		if !self.CameraOn then return end
		hook.Remove("CalcView", self:CameraId())
		hook.Remove("PreDrawViewModel", self:CameraId())
		self.CameraOn = nil
	end

	function ENT:CameraShouldStop(ply)
		local own = self.OwnCraft
		if !own || CurTime() >= own.start + CRAFT_SECONDS then return true end
		if !ply:Alive() || ply:Health() < own.health then return true end
		if ply:GetPos():DistToSqr(self:GetPos()) > CAMERA_RANGE then return true end
		for _, key in ipairs(MOVE_KEYS) do
			if ply:KeyDown(key) then return true end
		end
		return false
	end

	function ENT:TrackOwnCraft()
		local start = self:GetCraftStart()
		if start == self.SeenStart then return false end
		self.SeenStart = start
		local ply = LocalPlayer()
		if self:GetCrafter() != ply || CurTime() - start >= CRAFT_SECONDS then return false end
		self.OwnCraft = {start = start, recipe = self:GetCraftRecipe(), health = ply:Health(), amount = self:GetCraftAmount()}
		return true
	end

	function ENT:DropOwnCraftWhenAway()
		if self.OwnCraft && !Crafting.AtBench(LocalPlayer(), self) then
			self.OwnCraft = nil
		end
	end

	function ENT:HaloId()
		return "CraftingBench.Halo" .. self:EntIndex()
	end

	function ENT:ShowHalo()
		if self.HaloOn then return end
		hook.Add("PreDrawHalos", self:HaloId(), function()
			if IsValid(self.Item) && self.ItemLabel then
				halo.Add({self.Item}, self.ItemLabel.color, 3, 3, 2, true, false)
			end
		end)
		self.HaloOn = true
	end

	function ENT:HideHalo()
		if !self.HaloOn then return end
		hook.Remove("PreDrawHalos", self:HaloId())
		self.HaloOn = nil
	end

	function ENT:UpdateHalo(elapsed)
		if elapsed && elapsed >= 5 && elapsed < FLY_START && IsValid(self.Item) then
			self:ShowHalo()
		else
			self:HideHalo()
		end
	end

	function ENT:Think()
		if self:TrackOwnCraft() then
			self:StartCamera()
		end
		self:DropOwnCraftWhenAway()
		if self.CameraOn && self:CameraShouldStop(LocalPlayer()) then
			self:StopCamera()
		end
		local elapsed = self:CraftElapsed()
		self:UpdateHalo(elapsed)
		if !elapsed then
			self:RemoveItem()
		end
		self:SetNextClientThink(CurTime() + 0.1)
		return true
	end

	function ENT:OnRemove()
		self:StopCamera()
		self:HideHalo()
		self:RemoveItem()
		self:RemoveEmitter()
	end
end
