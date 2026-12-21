-- oink.industries
-- lua source: lua/fishing_mod/catch/stove.lua
fishingmod.AddCatch{
	friendly = "Stove",
	type = "fishing_mod_catch_stove",
	rareness = 2500,
	yank = 1000,
	force = 0,
	mindepth = 0,
	value = 600,
	maxdepth = 20000,
	expgain = 150,
	levelrequired = 5,
	bait = {"models/props_c17/metalPot002a.mdl"},
	keep = true
}

local ENT = {}

ENT.Type = "anim"
ENT.Base = "fishing_mod_base"

ENT.FryingSpeed = 0.4
ENT.HeatChangeSpeed = 0.3

ENT.Positions = {
	[1] = Vector(3, 11, 20),
	[2] = Vector(3, -11, 20),
	[3] = Vector(-10, 11, 20),
	[4] = Vector(-10, -11, 20),
}

function ENT:SetupDataTables()
	self:NetworkVar("Float", 0, "Heat")
end

if CLIENT then

	function ENT:Initialize()
		self.emitter = ParticleEmitter(self:GetPos())

		self.sound = CreateSound(self, "ambient/fire/fire_small_loop2.wav")
		self.sound:SetSoundLevel(70)
		self.sound:ChangeVolume(0)
		self.sound:Play()
	end

	function ENT:OnRemove()
		self.sound:Stop()
	end

	local heat = CreateClientConVar("fishingmod_stove_heat", 50, true, true)

	local smoke = {
		"particle/smokesprites_0001",
		"particle/smokesprites_0002",
		"particle/smokesprites_0003",
		"particle/smokesprites_0004",
		"particle/smokesprites_0005",
		"particle/smokesprites_0006",
		"particle/smokesprites_0007",
		"particle/smokesprites_0008",
		"particle/smokesprites_0009",
		"particle/smokesprites_0010",
		"particle/smokesprites_0012",
		"particle/smokesprites_0013",
		"particle/smokesprites_0014",
		"particle/smokesprites_0015",
		"particle/smokesprites_0016"
	}

	local function RandomSphere()
		return Angle(math.Rand(-180, 180), math.Rand(-180, 180), math.Rand(-180, 180)):Forward()
	end

	function ENT:Draw()
		self:DrawModel()

		for _, position in ipairs(self.Positions) do
			local smoke = self.emitter:Add(table.iRandom(smoke), self:LocalToWorld(position))
			if smoke then
				local color = (1 - self:GetHeat()) * 255
				smoke:SetVelocity(RandomSphere() * 2)
				smoke:SetDieTime(math.random() * 5)
				smoke:SetAngles(Angle(math.random(360), math.random(360), math.random(360)))
				smoke:SetStartSize(0)
				-- smoke:SetStartAlpha(math.max((self:GetHeat() - 0.2) * 0.35 * 255, 0))
				smoke:SetStartAlpha(math.max(self:GetHeat() * 255 - 100, 0))
				smoke:SetColor(color, color, color)
				smoke:SetEndSize(math.Rand(10, 20))
				smoke:SetRoll(math.Rand(-0.5, 0.5))
				smoke:SetRollDelta(math.Rand(-0.5, 0.5))
				smoke:SetGravity(Vector(math.Rand(-10, 10), math.Rand(-10, 10), 20))
				smoke:SetCollide(true)
				smoke:SetBounce(0.2)
			end
		end
	end

	function ENT:Think()
		self.sound:ChangeVolume(self:GetHeat())
	end

	function ENT:ShowHeatAdjuster()
		local frame = fishingmod.StoveMenu

		if not IsValid(frame) then
			frame = vgui.Create("Fishingmod:StoveMenu")
			fishingmod.StoveMenu = frame
		end

		frame:SetStove(self)
		frame:SetVisible(true)
		frame:MakePopup()
		frame:SetKeyboardInputEnabled(false)
		return frame
	end

	-- net.Receive("FishingMod:Stove", function()
	-- 	local entity = net.ReadEntity()
	-- 	if not entity:IsValid() then return end
	-- 	entity:ShowHeatAdjuster()
	-- end)

	function ENT:UseClientside()
		self:ShowHeatAdjuster()
	end

else

	StoveStorage = class()
	function StoveStorage:constructor(stove, position)
		self.stove = stove
		self.position = position
	end
	function StoveStorage:IsValid()
		return self.stove:IsValid()
	end
	function StoveStorage:Take(item)
		DropEntityIfHeld(item)

		item.stove_storage = self

		self.item = item

		item = item:GetNWEntity("FMRedirect"):IsValid() and item:GetNWEntity("FMRedirect") or item

		local phys = item:GetPhysicsObject()
		if phys:IsValid() then
			phys:SetAngles(self.stove:GetAngles())
			phys:SetPos(self.stove:LocalToWorld(self.position + Vector(0, 0, -item:OBBMins().z)))
		end

		self.weld = constraint.Weld(self.stove, item, 0, 0, 2500, true)
	end
	function StoveStorage:Release()
		local item = self.item

		if self.weld:IsValid() then
			self.weld:Remove()
			item:IsConstrained() -- apparently we need to call this after removing a constraint to update something
		end

		self.item = nil
		self.weld = nil

		item.stove_storage = nil

		item.stove_nextpickup = CurTime() + 1
	end
	function StoveStorage:Think(delta)
		local item = self.item
		if item and item:IsValid() then
			if not self.weld:IsValid() then
				self:Release()
			elseif self.stove:GetHeat() > 0 then
				item = item:GetNWEntity("FMRedirect"):IsValid() and item:GetNWEntity("FMRedirect") or item

				if item:IsOnFire() then item.FishingCatch.fried = 1000 end

				item.FishingCatch.fried = item.FishingCatch.fried or 0
				item.FishingCatch.fried = math.Clamp(item.FishingCatch.fried + (item.FishingCatch.fried * self.stove:GetHeat() * delta * self.stove.FryingSpeed), 1, 1000)

				-- item.FishingCatch.fried_start = item.FishingCatch.fried_start or CurTime()
				-- if CurTime() >= (self.stove.next_print or 0) then
				-- 	print(CurTime() - item.FishingCatch.fried_start, item.FishingCatch.fried)
				-- 	self.stove.next_print = CurTime() + 0.2
				-- end

				if item.FishingCatch.fried >= 1000 and not item:IsOnFire() then item:Ignite(1000) end

				item:SetColor(fishingmod.FriedToColor(item.FishingCatch.fried))

				if CurTime() >= (item.stove_nextupdate or 0) then
					item.FishingCatch.originalvalue = item.FishingCatch.originalvalue or item.FishingCatch.value or 0
					item.FishingCatch.value = math.max(item.FishingCatch.originalvalue * fishingmod.FriedToMultiplier(item.FishingCatch.fried), 1)

					fishingmod.SetCatchInfo(item)

					item.stove_nextupdate = CurTime() + 0.3
				end
			end
		end
	end

	function ENT:SetupStorage()
		self.storage = {}
		for n, position in ipairs(self.Positions) do
			self.storage[n] = StoveStorage(self, position)
		end
	end

	util.AddNetworkString("FishingMod:Stove")

	function ENT:Initialize()
		self:SetModel("models/props_c17/furnitureStove001a.mdl")
		self:PhysicsInit(SOLID_VPHYSICS)
		self:SetMoveType(MOVETYPE_VPHYSICS)
		self:SetSolid(SOLID_VPHYSICS)
		self:SetUseType(SIMPLE_USE)
		self:PhysWake()

		self:SetupStorage()

		self.cvarheat = 0
	end

	-- function ENT:Use(ply)
	-- 	if ply ~= self.FishingCatch.owner then return end

	-- 	net.Start("FishingMod:Stove")
	-- 	net.WriteEntity(self)
	-- 	net.Send(ply)
	-- end

	function ENT:Think()
		local delta = ThinkDelta(self)

		local owner = self.FishingCatch.owner
		if owner:IsValid() then
			self.cvarheat = math.Clamp(owner:GetInfoNum("fishingmod_stove_heat", 0) / 100, 0, 1)
		end
		self.smoothheat = self.smoothheat or self.cvarheat
		self.smoothheat = self.smoothheat + (self.cvarheat - self.smoothheat) * delta * self.HeatChangeSpeed
		self:SetHeat(self.smoothheat)

		for _, storage in ipairs(self.storage) do
			storage:Think(delta)
		end

		if CurTime() >= (self.next_search or 0) then
			for _, ent in ipairs(ents.FindInBox(self:GetPos() + self:OBBMins(), self:GetPos() + self:OBBMaxs())) do
				if ent ~= self and ent.FishingCatch and ent:GetClass() ~= "fishing_mod_catch_stove" and not ent.stove_storage and CurTime() >= (ent.stove_nextpickup or 0) then
					self:AddItem(ent)
				end
			end

			self.next_search = CurTime() + 1
		end
	end

	function ENT:AddItem(ent)
		local closest = {distance = math.huge}

		for _, storage in ipairs(self.storage) do
			if not IsValid(storage.item) then
				local distance = ent:GetPos():DistToSqr(self:LocalToWorld(storage.position))
				if distance < closest.distance then
					closest.distance = distance
					closest.storage = storage
				end
			end
		end

		if closest.storage then
			closest.storage:Take(ent)
		end
	end

	local function BreakWeld(ply, ent)
		if IsValid(ent.stove_storage) then
			ent.stove_storage:Release()
		end
	end
	hook.Add("GravGunOnPickedUp", "Fishingmod:Stove", BreakWeld)
	hook.Add("OnPhysgunPickup", "Fishingmod:Stove", BreakWeld)

end

scripted_ents.Register(ENT, "fishing_mod_catch_stove", true)

