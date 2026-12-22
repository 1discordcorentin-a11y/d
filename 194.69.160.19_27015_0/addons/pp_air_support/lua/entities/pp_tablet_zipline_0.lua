-- oink.industries
-- lua source: addons/pp_air_support/lua/entities/pp_tablet_zipline.lua
if SERVER then AddCSLuaFile() end
local D = PPTabletDevices or include("pp/air_support/devices/sh_devices.lua") or PPTabletDevices
local M = include("pp/air_support/devices/sh_multidevice.lua")
local MIN, MAX = Vector(-9, -9, 0), Vector(13, 9, 110.1)
local START_SOUND_HEIGHT = Vector(0, 0, 10)
local ARM_TIME = 0.6
D.FixedDefinition(ENT, "Tyrolienne")
ENT.Model = M.Model.zip
ENT.PPLVSLiveries = true

function ENT.CanPPPrint()
	return M.Printable(M.Model.zip)
end

function ENT:SetupDataTables()
	self:NetworkVar("Vector", 0, "ZipLineA")
	self:NetworkVar("Vector", 1, "ZipLineB")
	self:NetworkVar("Float", 0, "ZipSpawnedAt")
	self:NetworkVar("Bool", 0, "ZipPrimary")
end

if SERVER then
	local function initPole(ent, isMain)
		if not D.InitFixed(ent, M.Model.zip, 0, 500, MIN, MAX) then return false end
		ent:SetUseType(SIMPLE_USE)
		ent:SetCollisionGroup(COLLISION_GROUP_PASSABLE_DOOR)
		ent:DrawShadow(false)
		ent:SetZipPrimary(isMain)
		ent:SetZipSpawnedAt(CurTime())
		return true
	end

	function ENT:Initialize()
		if not self.CanPPPrint() then self:Remove() return end
		if self.PPZipChild then
			initPole(self, false)
			return
		end
		local owner = self:GetCreator()
		local ok, _, placement = D.CanPlaceZip(owner, self.PPZipStart, self:GetPos(), self.PPZipNormal)
		if not ok or not placement then self:Remove() return end
		self:SetPos(placement.finish.pos)
		self:SetAngles(placement.finish.ang)
		if not initPole(self, true) then return end

		local peer = ents.Create("pp_tablet_zipline")
		if not IsValid(peer) then self:Remove() return end
		peer.PPZipChild = true
		peer:SetCreator(owner)
		peer:SetPos(placement.start.pos)
		peer:SetAngles(placement.start.ang)
		peer:Spawn()
		if not IsValid(peer) or peer:IsMarkedForDeletion() then self:Remove() return end
		peer:Activate()
		self.PPZipPeer, peer.PPZipPeer = peer, self
		self:SetZipLineA(placement.start.head)
		self:SetZipLineB(placement.finish.head)
		self:DeleteOnRemove(peer)
		if not D.Track(self) then return end
		D.RegisterZip(self)
		self:NextThink(CurTime() + ARM_TIME)
		local at = placement.start.foot + START_SOUND_HEIGHT
		M.PlayAt(at, "zipSpawn", 75)
		M.PlayAt(at, "zipExtend", 75)
	end

	-- La tablette appelle ce rappel après avoir appliqué la livrée à l’ancrage principal.
	function ENT:ST_SyncCamo()
		local peer = self.PPZipPeer
		if IsValid(peer) and peer:SkinCount() == 3 then peer:SetSkin(self:GetSkin()) end
	end

	function ENT:Use(ply)
		D.BeginZip(self:GetZipPrimary() and self or self.PPZipPeer, ply)
	end

	function ENT:UpdateTransmitState()
		-- A rider mid-cable must see it even if neither pole is in the local PVS.
		if self.PPZipChild then return TRANSMIT_PVS end
		return TRANSMIT_ALWAYS
	end

	function ENT:Think()
		if not self:GetZipPrimary() then return end
		if not IsValid(self.PPZipPeer) then self:Remove() return end
		local link = util.TraceLine({
			start = self:GetZipLineA(), endpos = self:GetZipLineB(), mask = MASK_SOLID_BRUSHONLY,
			filter = {self, self.PPZipPeer},
		})
		if link.Hit then self:Remove() return end
		self:NextThink(CurTime() + 0.4)
		return true
	end

	function ENT:OnTakeDamage(info)
		local damage = info:GetDamage()
		if damage <= 0 or self:IsMarkedForDeletion() then return end
		local peer = self.PPZipPeer
		local remaining = math.max(0, self:Health() - math.ceil(damage))
		self:SetHealth(remaining)
		if IsValid(peer) then peer:SetHealth(remaining) end
		if remaining > 0 then return end
		D.BreakFixed(self)
		if IsValid(peer) then D.BreakFixed(peer) end
		self:Remove()
	end

	function ENT:OnRemove()
		D.StopPole(self)
		local peer = self.PPZipPeer
		self.PPZipPeer = nil
		if IsValid(peer) and not peer:IsMarkedForDeletion() then
			peer.PPZipPeer = nil
			peer:Remove()
		end
	end
else
	local cable = Material("finals_zipline/zipline_rope")
	local WIDTH = 1.5
	local TILE = WIDTH * math.pi
	local cableColor = Color(255, 255, 255)

	function ENT:Think()
		if not self:GetZipPrimary() then return end
		local a, b = self:GetZipLineA(), self:GetZipLineB()
		if a == self.PPA and b == self.PPB then return end
		self.PPA, self.PPB = a, b
		local pos = self:GetPos()
		local low = Vector(math.min(a.x, b.x, pos.x), math.min(a.y, b.y, pos.y), math.min(a.z, b.z, pos.z))
		local high = Vector(math.max(a.x, b.x, pos.x), math.max(a.y, b.y, pos.y), math.max(a.z, b.z, pos.z))
		self:SetRenderBoundsWS(low - Vector(35, 35, 12), high + Vector(35, 35, 34))
	end

	function ENT:Draw()
		M.DrawGrowing(self, self:GetZipSpawnedAt(), 0.3)
		if not self:GetZipPrimary() or cable:IsError() then return end
		local a, b = self:GetZipLineA(), self:GetZipLineB()
		local extension = math.Clamp((CurTime() - self:GetZipSpawnedAt() - 0.2) / 0.3, 0, 1)
		if extension == 0 or a:DistToSqr(b) < 1 then return end
		local head = LerpVector(extension, a, b)
		render.SetMaterial(cable)
		render.DrawBeam(a, head, WIDTH, 0, a:Distance(head) / TILE, cableColor)
	end
end

