-- oink.industries
-- lua source: gamemodes/darkrp/entities/entities/baseburner.lua
if SERVER then AddCSLuaFile() end

ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Baseburner"
ENT.Spawnable = false

function ENT:SetupDataTables()
	self:NetworkVar("Float", 0, "CountdownEnd")
end

if CLIENT then
	function ENT:Draw()
		self:DrawModel()
		local seconds = math.ceil(self:GetCountdownEnd() - CurTime())
		if seconds <= 0 or EyePos():DistToSqr(self:GetPos()) > 400 * 400 then return end

		local pos = self:WorldSpaceCenter() + Vector(0, 0, 20)
		cam.Start3D2D(pos, Angle(0, (EyePos() - pos):Angle().y + 90, 90), .15)
			draw.SimpleTextOutlined(seconds, "DermaLarge", 0, 0, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 2, color_black)
		cam.End3D2D()
	end
	return
end

local function isTarget(ent, root)
	return IsValid(ent) and ent:GetClass() == "prop_physics" and ent.propd
		and ent.matchDupeOwner == root.matchDupeOwner and ent.matchDupeDestructible ~= false
		and not ent.territoryStorage and ent:GetPropHealth() > 0
end

local function collectTargets(root)
	local origin = root:WorldSpaceCenter()
	local distances, targets, supports, queued = {}, {}, {}, {}
	local function add(ent, expand)
		if not isTarget(ent, root) then return end
		if not distances[ent] then
			distances[ent] = ent == root and -1 or ent:WorldSpaceCenter():DistToSqr(origin)
			table.insert(targets, ent)
		end
		if expand and not queued[ent] then
			queued[ent] = true
			table.insert(supports, ent)
		end
	end

	add(root, true)
	if root.Contraption then
		for _, member in ipairs(root.Contraption.props) do add(member, true) end
	end

	-- Include immediate neighbours, but only follow the wave further down a stability gradient.
	for _, support in ipairs(supports) do
		local state = support.propd
		for neighbour, other in pairs(state.others) do
			local dependent = state.last_solid and state.stab_spread and not other.is_grounded
				and other.stability > 0 and other.stability < state.stability
			add(neighbour, dependent)
		end
	end

	-- Pop from the far end in O(1); the mounting prop has the lowest key even for coincident centers.
	table.sort(targets, function(a, b)
		if distances[a] == distances[b] then return a:EntIndex() < b:EntIndex() end
		return distances[a] < distances[b]
	end)
	return targets
end

function ENT:Initialize()
	self:SetModel("models/Combine_Helicopter/helicopter_bomb01.mdl")
	self:SetMoveType(MOVETYPE_NONE)
	self:SetSolid(SOLID_NONE)
	self:SetCountdownEnd(CurTime() + 10)
	self.seekSound = CreateSound(self, "npc/attack_helicopter/aheli_mine_seek_loop1.wav")
	if self.seekSound then self.seekSound:Play() end
	self:NextThink(self:GetCountdownEnd())
end

function ENT:Think()
	local root = self.mountProp
	if not IsValid(root) then self:Remove() return end
	if CurTime() < self:GetCountdownEnd() then
		self:NextThink(self:GetCountdownEnd())
		return true
	end

	if not self.targets then
		if self.seekSound then self.seekSound:Stop() end
		self.targets = collectTargets(root)
	end

	local target = table.remove(self.targets)
	while target and not isTarget(target, root) do target = table.remove(self.targets) end
	if not target then self:Remove() return end

	local dmg = DamageInfo()
	local pl = self:GetCreator()
	dmg:SetAttacker(IsValid(pl) and pl or self)
	dmg:SetInflictor(self)
	dmg:SetDamageType(DMG_ENERGYBEAM)
	dmg:SetDamage(target:GetPropHealth())
	dmg:SetDamagePosition(target:WorldSpaceCenter())
	target:TakeDamageInfo(dmg)

	if #self.targets == 0 then self:Remove() return end
	self:NextThink(CurTime() + .25)
	return true
end

function ENT:OnRemove()
	if self.seekSound then self.seekSound:Stop() end
end

