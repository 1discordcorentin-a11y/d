-- oink.industries
-- lua source: gamemodes/darkrp/entities/entities/rp_minigame_fbsp/shared.lua
ENT.Base = "base_anim"
ENT.Type = "anim"
ENT.PrintName = "FBSP arena collision"
ENT.Spawnable = false
ENT.PhysgunDisabled = true
ENT.DisableDuplicator = true
ENT.CanUse = false

function ENT:SetupDataTables()
	self:NetworkVar("Int", 0, "PieceId")
	self:NetworkVar("String", 0, "ArchiveHash")
	self:NetworkVar("String", 1, "BspPath")
end

function ENT:CanTool()
	return false
end

function ENT:BuildPiece(chunk)
	self:SetSolid(SOLID_VPHYSICS)
	local ok
	if chunk.kind == "mesh" then
		ok = self:PhysicsFromMesh(chunk.geometry)
	else
		ok = self:PhysicsInitMultiConvex(chunk.geometry)
	end
	local phys = self:GetPhysicsObject()
	if not ok or not IsValid(phys) then
		self:SetSolid(SOLID_NONE)
		return false
	end
	self:SetMoveType(MOVETYPE_NONE)
	self:SetNotSolid(false)
	self:SetCollisionGroup(COLLISION_GROUP_NONE)
	self:EnableCustomCollisions()
	self:SetCollisionBounds(chunk.mins, chunk.maxs)
	phys:SetPos(self:GetPos())
	phys:SetAngles(self:GetAngles())
	phys:EnableMotion(false)
	phys:EnableCollisions(true)
	phys:SetContents(chunk.kind == "clip" and CONTENTS_PLAYERCLIP or CONTENTS_SOLID)
	self:CollisionRulesChanged()
	return true
end

