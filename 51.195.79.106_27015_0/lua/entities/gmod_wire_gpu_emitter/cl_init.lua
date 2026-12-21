-- oink.industries
-- lua source: lua/entities/gmod_wire_gpu_emitter/cl_init.lua
include("shared.lua")

function ENT:Initialize()
	self.BaseClass.Initialize(self)

	self.translucent = true
	self.TType = "emitter"

	self.GPU.GetInfo = function()
		local ent = self.Entity
		if not ent:IsValid() then ent = self.actualEntity end
		if not ent then return end
		local model = ent:GetModel()
		local monitor = WireGPU_Monitors[model]
		-- The 1024-unit drawing surface must retain the emitter's 128-unit projection.
		monitor.RS = 0.125
		monitor.translucent = true
		
		monitor.offset = Vector(0,0,65)
		local oldPos = ent:LocalToWorld(monitor.offset)
		local pos = oldPos

		monitor.rot = Angle(self.VM:ReadCell(65460),self.VM:ReadCell(65459),self.VM:ReadCell(65458)) + Angle(0,0,90)
		local ang = ent:LocalToWorldAngles(monitor.rot)

		
		if(self.VM:ReadCell(65457) ~= 0 and self.VM:ReadCell(65456) ~= 0 and self.VM:ReadCell(65455) ~= 0 ) then
			pos = Vector(self.VM:ReadCell(65457),self.VM:ReadCell(65456),self.VM:ReadCell(65455))
		end
		if self.VM:ReadCell(65454) ~= 0 then monitor.RS = math.Clamp(self.VM:ReadCell(65454) * 0.125, 0.005, 0.25) end

		return monitor, pos, ang
	end
end

function ENT:RenderGPU()
	self.VM.VertexMode = 0
	self:SetRendertarget(0)

	if self.VM:ReadCell(65531) == 0 then -- Halt register
		if self.VM:ReadCell(65533) == 1 then -- Hardware clear
			render.Clear(0,0,0,0,true)
		end
		if self.VM:ReadCell(65535) == 1 then -- Clk
			self:Run(false)
		end
	end

	-- Restore screen rendertarget
	self:SetRendertarget()
end

function ENT:Think()
	local dist = Vector(1,0,1)*0
	self:SetRenderBounds(Vector(-64,0,0)-dist,Vector(64,0,135)+dist)

	for address, value in pairs(self.VM.MemBusBuffer) do
		RunConsoleCommand("wgm", self:EntIndex(), address, value)
	end

	self.VM.MemBusBuffer = {}
	self.VM.MemBusCount = 0
end

