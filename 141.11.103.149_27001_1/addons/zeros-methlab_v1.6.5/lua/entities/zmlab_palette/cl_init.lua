-- oink.industries
-- lua source: addons/zeros-methlab_v1.6.5/lua/entities/zmlab_palette/cl_init.lua
/*
    Addon id: be62fefd-7d41-4d1b-93e3-68f56df7d547
    Version: v1.6.5 (stable)
*/

include("shared.lua")

function ENT:Draw()
	self:DrawModel()
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561199210590857

	if zmlab.f.InDistance(LocalPlayer():GetPos(), self:GetPos(), 200) then
		self:DrawInfo()
	end
end

function ENT:DrawTranslucent()
	self:Draw()
end

function ENT:DrawInfo()
	local mAmount = self:GetMethAmount()

	if mAmount > 0 then
		local Ang = Angle(0, LocalPlayer():EyeAngles().y - 90, 90)
		cam.Start3D2D(self:LocalToWorld(Vector(0, 0, 10 + 3 * self.LastCrateCount)), Ang, 0.1)
		draw.DrawText(math.Round(mAmount) .. zmlab.config.UoW, "zmlab_font4", 0, 5, zmlab.default_colors["white01"], TEXT_ALIGN_CENTER)
		cam.End3D2D()
	end
end

function ENT:Initialize()
	self.Count_Y = 0
	self.Count_X = 0
	self.Count_Z = 0

	self.LastCrateCount = 0
end

function ENT:CrateChangeUpdater()
	local crateCount = self:GetCrateCount()

	if self.LastCrateCount ~= crateCount then
		self.LastCrateCount = crateCount

		self:UpdateClientProps()
	end
end


function ENT:Think()
	if zmlab.f.InDistance(LocalPlayer():GetPos(), self:GetPos(), 1000) then
		self:CrateChangeUpdater()
	else
		self:RemoveClientModels()
		self.ClientProps = {}
		self.LastCrateCount = -1
	end
end

function ENT:UpdateClientProps()
	self:RemoveClientModels()

	self.ClientProps = {}

	if self.LastCrateCount > 0 then
		for i = 1, self.LastCrateCount do
			self:CreateClientCrate(i)
		end
	end
end

function ENT:OnRemove()
	self:RemoveClientModels()
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 7d0e679eb416257b201fd5716db621a352e314e9d80199ccad980b86e54397c6
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561199210590857

function ENT:CreateClientCrate(cratecount)

	local pos = self:GetPos() - self:GetRight() * 25 - self:GetForward() * 50 + self:GetUp() * 3
	local ang = self:GetAngles()
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561199210590864

	if self.Count_X >= 2 then
		self.Count_X = 1
		self.Count_Y = self.Count_Y + 1
	else
		self.Count_X = self.Count_X + 1
	end

	if self.Count_Y >= 3 then
		self.Count_Y = 0
		self.Count_Z = self.Count_Z + 1
	end

	pos = pos + self:GetForward() * 33 * self.Count_X
	pos = pos + self:GetRight() * 25 * self.Count_Y
	pos = pos + self:GetUp() * 13.5 * self.Count_Z


	local crate = ents.CreateClientProp()
	if not IsValid(crate) then return end
	crate:SetAngles(ang)
	crate:SetModel("models/zerochain/zmlab/zmlab_transportcrate_full.mdl")
	crate:SetPos(pos)

	crate:Spawn()
	crate:Activate()

	crate:SetRenderMode(RENDERMODE_NORMAL)
	crate:SetParent(self)

	table.insert(self.ClientProps, crate)
end

function ENT:RemoveClientModels()
	self.Count_Y = 0
	self.Count_X = 0
	self.Count_Z = 0

	if self.ClientProps and table.Count(self.ClientProps) > 0 then
		for k, v in pairs(self.ClientProps) do
			if IsValid(v) then
				v:Remove()
			end
		end
	end
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 1bbec087da02709c8c9af9e10051a2d4e355eb3eb70aad1a918c94ae3e872bc0

