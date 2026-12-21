-- oink.industries
-- lua source: gamemodes/darkrp/entities/entities/nx_drug.lua
AddCSLuaFile()

ENT.Base = "nx_item"
ENT.RenderGroup = RENDERGROUP_TRANSLUCENT
local drugs = {}
local packedWeedModel = "models/nxrp/weedbag_packed.mdl"
local maxWeedStack = 20
drugs.weed = {
	model = "models/grinchfox/rp/weedbag.mdl"
}

drugs.lsd = {
	model = "models/smile/smile.mdl"
}

drugs.cigarettes = {
	model = "models/boxopencigshib.mdl"
}

drugs.beer = {
	model = "models/drug_mod/alcohol_can.mdl"
}

function ENT:SetupDataTables()
	self:NetworkVar( "String", 0, "DrugType" )
	self:NetworkVar("Int", 0, "count")
end

if SERVER then

	function ENT:PreInitialize()
		self:Setcount(math.max(1, self:Getcount()))
		self:SetDrug( self:GetDrugType() ) -- handled in pocket through NV
	end

	function ENT:PostInitialize()
		self:SetCollisionGroup(COLLISION_GROUP_WEAPON)
	end

	function ENT:UpdateWeedModel()
		self.Model = self:Getcount() > 1 and packedWeedModel or drugs.weed.model
		if self:GetModel() == self.Model then return end

		local velocity = self:GetVelocity()
		self:SetModel(self.Model)
		self:PhysicsInit(SOLID_VPHYSICS)
		local phys = self:GetPhysicsObject()

		if IsValid(phys) then
			phys:SetVelocity(velocity)
			phys:Wake()
		end
	end

	function ENT:SetDrug( drug )
		local cd = drugs[ drug ]
		if cd then
			self.current_drug = cd
			self.Model = cd.model
			if drug == "weed" and self:Getcount() > 1 then self.Model = packedWeedModel end
			self:SetDrugType( drug )
		end
	end

	function ENT:Use( activator, caller )
		if self.territoryStorage or activator ~= caller then return end
		local cd = self.current_drug
		if not cd then error("No drug set",self) end
		if not self.USED and activator:IsPlayer() then
			if self:GetDrugType() == "weed" and self:Getcount() > 1 then
				local packet = ents.Create("nx_drug")
				if not IsValid(packet) then return end

				packet:SetDrug("weed")
				packet:SetPos(self:GetPos() + Vector(0, 0, 12))
				packet:SetAngles(self:GetAngles())
				packet.weedMergeAfter = CurTime() + 2
				packet:Spawn()
				gamestate.AddEntity(packet)

				self:Setcount(self:Getcount() - 1)
				self:UpdateWeedModel()
			else
				self.USED = true
				cd.Apply( activator )
				self:Remove()
			end
		end
	end

	function ENT:StartTouch(ent)
		if self.territoryStorage or ent.territoryStorage then return end
		if self:GetDrugType() ~= "weed" or ent:GetClass() ~= "nx_drug" then return end
		if ent:GetDrugType() ~= "weed" then return end

		-- Model and physics changes must run outside the collision callback.
		timer.Simple(0, function()
			if not IsValid(self) or not IsValid(ent) or self.USED or ent.USED then return end
			if self.territoryStorage or ent.territoryStorage then return end
			if (self.weedMergeAfter or 0) > CurTime() or (ent.weedMergeAfter or 0) > CurTime() then return end

			local count = self:Getcount()
			local otherCount = ent:Getcount()
			if count >= maxWeedStack or otherCount >= maxWeedStack then return end

			local transferred = math.min(maxWeedStack - count, otherCount)
			self:Setcount(count + transferred)
			otherCount = otherCount - transferred

			if otherCount > 0 then
				ent:Setcount(otherCount)
				ent:UpdateWeedModel()
				gamestate.AddEntity(ent)
			else
				ent.USED = true
				gamestate.ents[ent] = nil
				ent:Remove()
			end

			self:UpdateWeedModel()
			gamestate.AddEntity(self)
		end)
	end

-- Drugs features
	drugs.weed.Apply = function( ply )
		ply:GetStat"energy":Add(-30)
		ply:GetStat"stamina":Add(80)
		ply:GetStat"painkiller":Add(30)
		ply:GetStat"weed":Add(30)
	end

	drugs.lsd.Apply = function( ply )
		ply:GetStat"energy":Add(-60)
		--ply:GetStat"stamina":Add(80)
		--ply:GetStat"painkiller":Add(30)
		ply:GetStat"lsd":Add(60)
	end

	drugs.cigarettes.Apply = function( ply )
		ply:GetStat"energy":Add(-20)
		ply:GetStat"nicotine":Add(60)
	end

	drugs.beer.Apply = function( ply )
		ply:GetStat"energy":Add(-30)
		ply:GetStat"alcohol":Add(60)
	end
else
	local counters = {
		{pos = Vector(0, 0, 2.6), ang = Angle(0, 0, 0)},
		{pos = Vector(0, 0, -2.6), ang = Angle(0, 180, 180)},
	}

	function ENT:DrawTranslucent()
		self:DrawModel()
		if self:GetDrugType() ~= "weed" or self:Getcount() <= 1 then return end
		if self:GetModel() ~= packedWeedModel then return end

		local text = "x" .. self:Getcount()

		for _, counter in ipairs(counters) do
			cam.Start3D2D(self:LocalToWorld(counter.pos), self:LocalToWorldAngles(counter.ang), .09)
				draw.SimpleTextOutlined(text, "DermaLarge", 0, 0, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, color_black)
			cam.End3D2D()
		end
	end
end

