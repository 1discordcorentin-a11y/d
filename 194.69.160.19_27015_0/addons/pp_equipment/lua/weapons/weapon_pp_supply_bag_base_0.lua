-- oink.industries
-- lua source: addons/pp_equipment/lua/weapons/weapon_pp_supply_bag_base.lua
if SERVER then AddCSLuaFile() end

SWEP.Base = "weapon_base"
SWEP.Author = "Projet Patate"
SWEP.Category = "Projet Patate"
SWEP.Spawnable = false
SWEP.AdminOnly = true
SWEP.Instructions = ""
SWEP.ViewModel = ""
SWEP.WorldModel = ""
SWEP.Slot = 5
SWEP.DrawAmmo = false
SWEP.AutoSwitchTo = false
SWEP.AutoSwitchFrom = false
SWEP.Primary = {ClipSize = -1, DefaultClip = -1, Automatic = false, Ammo = "none"}
SWEP.Secondary = {ClipSize = -1, DefaultClip = -1, Automatic = false, Ammo = "none"}

local CAPACITY = 500
local REFILL_RATE = 5
local PASSIVE_TIMER = "PP.SupplyBags.Passive"
local THROW_DELAY = 0.5
local THROW_OFFSET = 36
local THROW_SPEED = 360
local THROW_LIFT = Vector(0, 0, 75)
local THROW_MINS = Vector(-18, -18, -11)
local THROW_MAXS = Vector(18, 18, 11)

function SWEP:SetupDataTables()
	self:NetworkVar("Int", 0, "SupplyReserve")
	self:NetworkVar("Bool", 0, "SupplyDeployed")
end

function SWEP:Initialize()
	self:SetHoldType("slam")
end

if SERVER then
	PPSupplyBags = PPSupplyBags or {
		reserves = {}, bots = setmetatable({}, {__mode = "k"}), deployed = setmetatable({}, {__mode = "k"}),
		recharging = {},
	}
	local reserves, bots = PPSupplyBags.reserves, PPSupplyBags.bots
	local deployed, recharging = PPSupplyBags.deployed, PPSupplyBags.recharging
	local stations = {ammo = "pp_ammo_crate", health = "item_healthcharger", armor = "item_suitcharger"}

	local function actorFor(owner)
		if not IsValid(owner) or not owner:IsPlayer() then return end
		local critical = PP_Core and PP_Core.Critical
		local actor = critical and critical.Actor(owner)
		if not actor or not critical.ValidActor(actor) or actor.character_id <= 0 then return end
		if actor.user_id ~= owner:UserID() or actor.steam_id ~= owner:SteamID64() then return end
		local id = Aden_DC and Aden_DC.GetCharacterUniqueID and Aden_DC:GetCharacterUniqueID(owner)
		if tonumber(id) ~= actor.character_id then return end
		return actor
	end

	local function actorMatches(owner, actor)
		local current = actorFor(owner)
		return current and PP_Core.Critical.SameActor(actor, current)
	end

	local function carried(record)
		local weapon, owner = record.weapon, record.owner
		return IsValid(weapon) and not weapon:IsMarkedForDeletion() and weapon:GetOwner() == owner
			and IsValid(owner) and owner:Alive() and actorMatches(owner, record.actor)
	end

	local function publish(record)
		if not IsValid(record.weapon) then return end
		record.weapon:SetSupplyReserve(record.stock)
		record.weapon:SetSupplyDeployed(record.deployment ~= nil)
	end

	local function rechargeHeldBags()
		local now = CurTime()
		for record, updated in pairs(recharging) do
			if record.deployment or not carried(record) then
				recharging[record] = nil
			else
				local elapsed = math.floor(now - updated)
				if elapsed > 0 then
					record.stock = math.min(CAPACITY, record.stock + elapsed * REFILL_RATE)
					recharging[record] = record.stock < CAPACITY and updated + elapsed or nil
					publish(record)
				end
			end
		end
		if not next(recharging) then timer.Remove(PASSIVE_TIMER) end
	end

	local function trackRecharge(record)
		if record.deployment or record.stock >= CAPACITY or not carried(record) then
			recharging[record] = nil
			return
		end
		recharging[record] = recharging[record] or CurTime()
		if not timer.Exists(PASSIVE_TIMER) then timer.Create(PASSIVE_TIMER, 1, 0, rechargeHeldBags) end
	end

	local function returnBag(lease)
		local record = lease.record
		if record.deployment ~= lease then return end
		if lease.refilling then
			lease.returnPending = true
			return
		end
		record.deployment = nil
		if deployed[lease.owner] == lease then deployed[lease.owner] = nil end
		record.stock = lease.stock
		local bag = lease.bag
		if IsValid(bag) and not bag:IsMarkedForDeletion() then bag:Remove() end
		publish(record)
		trackRecharge(record)
	end

	local function detach(weapon)
		local record = weapon.PPSupplyRecord
		if not record or record.weapon ~= weapon then return end
		recharging[record] = nil
		record.weapon, record.owner, record.actor = nil, nil, nil
		weapon.PPSupplyRecord = nil
		if record.deployment then returnBag(record.deployment) end
	end

	local function bind(weapon, owner)
		if weapon:GetOwner() ~= owner or not stations[weapon.SupplyKind] or weapon:IsMarkedForDeletion() then return end
		local actor = actorFor(owner)
		if not actor or not owner:Alive() then return end
		local previous = weapon.PPSupplyRecord
		if previous and previous.weapon == weapon and previous.owner == owner
			and PP_Core.Critical.SameActor(previous.actor, actor) then
			return previous
		end
		detach(weapon)
		local identity = owner:IsBot() and owner or actor.steam_id
		local catalog = owner:IsBot() and bots or reserves
		local store = catalog[identity] or {}
		catalog[identity] = store
		local id = actor.character_id .. ":" .. weapon.SupplyKind
		local record = store[id] or {stock = CAPACITY}
		if carried(record) and record.weapon ~= weapon then return end
		if record.deployment then returnBag(record.deployment) end
		if record.deployment then return end
		recharging[record] = nil
		store[id] = record
		record.weapon, record.owner, record.actor = weapon, owner, actor
		weapon.PPSupplyRecord = record
		publish(record)
		trackRecharge(record)
		return record
	end

	function SWEP:Equip(owner)
		timer.Simple(0, function() if IsValid(self) then bind(self, owner) end end)
	end

	function SWEP:Deploy()
		bind(self, self:GetOwner())
		return true
	end

	function SWEP:OwnerChanged()
		detach(self)
		bind(self, self:GetOwner())
	end

	SWEP.OnDrop = detach
	SWEP.OnRemove = detach

	local function releasePlayer(owner)
		if deployed[owner] then returnBag(deployed[owner]) end
		if not IsValid(owner) then return end
		for _, weapon in ipairs(owner:GetWeapons()) do
			if weapon.PPSupplyRecord then detach(weapon) end
		end
	end

	local function rebindPlayer(owner)
		timer.Simple(0, function()
			if not IsValid(owner) or not owner:Alive() then return end
			for _, weapon in ipairs(owner:GetWeapons()) do
				if stations[weapon.SupplyKind] and weapon.RechargeFromSupplyStation then bind(weapon, owner) end
			end
		end)
	end

	hook.Add("PlayerDeath", "PP.SupplyBags.Death", releasePlayer)
	hook.Add("PlayerDisconnected", "PP.SupplyBags.Disconnect", releasePlayer)
	hook.Add("Aden_DC_BeforeCharacterSelected", "PP.SupplyBags.Selection", releasePlayer)
	hook.Add("Aden_DC_CharacterSelected", "PP.SupplyBags.Selected", rebindPlayer)
	hook.Add("PP_Critical_ActorChanged", "PP.SupplyBags.ActorChanged", function(owner)
		releasePlayer(owner)
		rebindPlayer(owner)
	end)
	hook.Add("PlayerSpawn", "PP.SupplyBags.Spawn", rebindPlayer)
	hook.Add("PreCleanupMap", "PP.SupplyBags.Cleanup", function()
		for _, lease in pairs(deployed) do returnBag(lease) end
	end)

	function SWEP:RechargeFromSupplyStation(station, available)
		if not IsValid(station) or stations[self.SupplyKind] ~= station:GetClass() then return 0 end
		local owner = self:GetOwner()
		if not IsValid(owner) or owner:GetActiveWeapon() ~= self then return 0 end
		if PPLimbo and not PPLimbo.CanInteract(owner, station) then return 0 end
		local record = bind(self, owner)
		if not record or record.deployment or record.stock >= CAPACITY then return 0 end
		local amount = math.min(REFILL_RATE, CAPACITY - record.stock, math.floor(available or REFILL_RATE))
		if amount <= 0 then return 0 end
		local now = CurTime()
		if now < (record.nextStationRefill or 0) then return 0, true end
		record.nextStationRefill = now + 1
		record.stock = record.stock + amount
		publish(record)
		trackRecharge(record)
		return amount, true
	end

	function SWEP:TryRetrieveSupplyBag(owner)
		local lease = deployed[owner]
		if not lease then return false end

		local bag = lease.bag
		local record = self.PPSupplyRecord
		if lease.owner == owner and lease.record == record and record.weapon == self and IsValid(bag)
			and bag.CanInteractWithSupply and bag:CanInteractWithSupply(owner, lease) then
			returnBag(lease)
		end

		return true
	end

	function SWEP:ThrowSupplyBag(owner, target, aim)
		local record = bind(self, owner)
		if not record or record.stock <= 0 or deployed[owner] or not util.IsValidModel(self.WorldModel) then return end
		local lease = {
			record = record,
			owner = owner,
			actor = record.actor,
			stock = record.stock,
			model = self.WorldModel,
		}
		function lease:Current()
			return record.deployment == self and IsValid(owner) and owner:Alive() and actorMatches(owner, self.actor)
		end
		lease.Return = returnBag
		record.deployment, record.stock, deployed[owner] = lease, 0, lease
		recharging[record] = nil
		local bag = ents.Create("pp_supply_bag")
		if not IsValid(bag) or not lease:Current() then
			if IsValid(bag) then bag:Remove() end
			returnBag(lease)
			return
		end
		lease.bag = bag
		bag.PPSupplyLease = lease
		bag:SetSupplyKind(self.SupplyKind)
		bag:SetSupplyOwner(owner)
		bag:SetPos(target)
		bag:SetAngles(Angle(0, owner:EyeAngles().y, 0))
		bag:Spawn()
		local physics = IsValid(bag) and not bag:IsMarkedForDeletion() and bag:GetPhysicsObject()
		if not IsValid(physics) or not lease:Current() then
			returnBag(lease)
			return
		end
		physics:Wake()
		physics:SetVelocity(aim * THROW_SPEED + owner:GetVelocity() + THROW_LIFT)
		publish(record)
		bag:EmitSound("npc/combine_soldier/gear1.wav")
	end
end

if CLIENT then
	local HAND_BONE = "ValveBiped.Bip01_R_Hand"
	local HAND_ATTACHMENT = "anim_attachment_RH"

	local function removeHeldModel(_, model)
		if IsValid(model) then model:Remove() end
	end

	local function handTransform(owner)
		local index = owner:LookupBone(HAND_BONE)
		local matrix = index and owner:GetBoneMatrix(index)
		if matrix then return matrix:GetTranslation(), matrix:GetAngles() end
		local attachment = owner:LookupAttachment(HAND_ATTACHMENT)
		local transform = attachment > 0 and owner:GetAttachment(attachment)
		if transform then return transform.Pos, transform.Ang end
	end

	local function heldModel(weapon, scale)
		local model = weapon.PPSupplyHeldModel
		if IsValid(model) then return model end

		model = ClientsideModel(weapon.WorldModel, RENDERGROUP_OTHER)
		if not IsValid(model) then return end
		model:SetNoDraw(true)
		model:SetModelScale(scale, 0)
		weapon.PPSupplyHeldModel = model
		weapon:CallOnRemove("projetpatate/supply-bags/held-model", removeHeldModel, model)

		return model
	end

	function SWEP:DrawWorldModel(flags)
		local owner, pose = self:GetOwner(), self.SupplyPose
		if not IsValid(owner) or not pose then
			self:DrawModel(flags)
			return
		end
		if self:GetSupplyDeployed() then return end

		local handPos, handAng = handTransform(owner)
		if not handPos then return end
		local model = heldModel(self, pose.scale)
		if not IsValid(model) then return end

		local grip = LocalToWorld(pose.hand, angle_zero, handPos, handAng)
		-- A standing player can twist their upper body without rotating their feet or collision hull.
		-- Eye angles in seats may be local; GetAimVector gives their world direction.
		local facing = owner:IsPlayer() and owner:InVehicle() and owner:GetAimVector():Angle() or owner:EyeAngles()
		local angles = Angle(0, facing.y + pose.yaw, 0)
		local position = LocalToWorld(pose.toOrigin, angle_zero, grip, angles)
		model:SetPos(position)
		model:SetAngles(angles)
		model:SetupBones()
		model:DrawModel(flags)
	end

	SWEP.DrawWorldModelTranslucent = SWEP.DrawWorldModel
end

local function supplyAttack(weapon, canThrow)
	local now = CurTime()
	if weapon:GetNextPrimaryFire() > now or weapon:GetNextSecondaryFire() > now then return end
	weapon:SetNextPrimaryFire(now + THROW_DELAY)
	weapon:SetNextSecondaryFire(now + THROW_DELAY)
	if CLIENT or not weapon.SupplyKind or weapon:IsMarkedForDeletion() then return end

	local owner = weapon:GetOwner()
	if not IsValid(owner) or not owner:IsPlayer() or not owner:Alive() then return end
	if owner:GetActiveWeapon() ~= weapon or owner:GetObserverMode() ~= OBS_MODE_NONE or owner:InVehicle() then return end
	if weapon:TryRetrieveSupplyBag(owner) or not canThrow then return end

	local origin = owner:GetShootPos()
	local aim = owner:GetAimVector()
	local target = origin + aim * THROW_OFFSET
	local trace = util.TraceHull({
		start = origin,
		endpos = target,
		mins = THROW_MINS,
		maxs = THROW_MAXS,
		filter = {owner, weapon},
		mask = MASK_SOLID,
	})
	if trace.Hit or trace.StartSolid then return end

	weapon:ThrowSupplyBag(owner, target, aim)
end

function SWEP:PrimaryAttack()
	supplyAttack(self, true)
end

function SWEP:SecondaryAttack()
	supplyAttack(self, false)
end

