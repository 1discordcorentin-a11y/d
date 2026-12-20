-- oink.industries
-- lua source: gamemodes/darkrp/entities/entities/mission_entity.lua
AddCSLuaFile()
ENT.Type = "anim"
ENT.PrintName = "Mission Entity"
ENT.Author = "roast"
ENT.Base = "base_useable_ent"
ENT.Spawnable = true
ENT.Category = "Roast"
ENT.Freeze = true
ENT.Name = "Mission Entity"
ENT.TitleOffset = 350

ENT.Model = "models/items/ammocrate_ar2.mdl"

if SERVER then
	local locations = {
		["farm"] = {
			Vector(5762.937500, 1510.281250, -187.437500),
			Vector(5405.125000, 2103.062500, -192.468750),
		},
		["beach"] = {
			Vector(3948.875000, -6868.718750, -303.062500),
			Vector(6916.093750, -2728.531250, -298.218750),
			Vector(4184.687500, -1564.625000, -301.906250),
		},
		["suburban"] = {
			Vector(1173.406250, -10151.375000, -156.812500),
			Vector(461.625000, -10168.906250, -161.218750),
			Vector(-3835.687500, -9037.312500, -161.843750),
		},
		["underground garage"] = {
			Vector(-5410.250000, -1293.562500, -420.687500),
		}
	}
	local used_positions = {}
	function ENT:AcceptInput(name, activator, caller, data)
		if caller.TokensSpam && caller.TokensSpam > CurTime() then
			return
		end
		caller.TokensSpam = CurTime() + 1
		if self.InProgress then return end
		local block_use = hook.Run("MissionEntity.BlockUse", caller, self)
		if block_use then return end
		if self.TimeToUse then
			self.InProgress = true
			TimedAction.Start(caller, self.TimeToUse, "MissionEntity", self:GetPos(), function()
				hook.Run("MissionEntity.Used", caller, self)
				self.InProgress = false
			end, function()
				self.InProgress = false
			end)
			hook.Run("MissionEntity.StartUse", caller, self)
		else
			hook.Run("MissionEntity.Used", caller, self)
		end
	end

	local function RandomPosition()
		for area, positions in RandomPairs(locations) do
			for _, pos in RandomPairs(positions) do
				if !used_positions[pos] then
					return area, pos
				end
			end
		end
	end

	function ENT:SpawnInRandomLocation()
		local area_name, location = RandomPosition()
		if !area_name || !location then
			return
		end
		self:SetPos(location)
		used_positions[location] = true
		self.Location = location
		return area_name
	end

	function ENT:OnRemove()
		if self.Location then
			used_positions[self.Location] = nil
		end
	end
end
