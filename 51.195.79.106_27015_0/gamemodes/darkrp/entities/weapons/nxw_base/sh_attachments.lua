-- oink.industries
-- lua source: gamemodes/darkrp/entities/weapons/nxw_base/sh_attachments.lua
local setters = {
	suppressor = function(self, state) return self:SetSuppressed(state) end,
	compm4 = function(self, state) return self:SetSights(state and 1 or 0) end,
	tritiumsights = function(self, state) return self:SetSights(state and 2 or 0) end,
	eotech = function(self, state) return self:SetSights(state and 3 or 0) end,
	--harrisbipod = function(self) end,
	--slugrounds = function(self) end,
	c79 = function(self, state) return self:SetSights(state and 4 or 0) end,
	foregrip = function(self, state) end,
	leupold = function(self, state) return self:SetSights(state and 5 or 0) end,
	sg55x30mag = function(self, state) return self:SetMags(state and 1 or 0) end,
	pso1 = function(self, state) return self:SetSights(state and 6 or 0) end,
	sks20mag = function(self, state) return self:SetMags(state and 2 or 0) end,
	sks30mag = function(self, state) return self:SetMags(state and 3 or 0) end,
}

local getters = {
	suppressor = function(self) return self:GetSuppressed() end,
	compm4 = function(self) return self:GetSights() == 1 end,
	tritiumsights = function(self) return self:GetSights() == 2 end,
	eotech = function(self) return self:GetSights() == 3 end,
	--harrisbipod = function(self) return false end,
	--slugrounds = function(self) return false end,
	c79 = function(self) return self:GetSights() == 4 end,
	foregrip = function(self) return false end,
	leupold = function(self) return self:GetSights() == 5 end,
	sg55x30mag = function(self) return self:GetMags() == 1 end,
	pso1 = function(self) return self:GetSights() == 6 end,
	sks20mag = function(self) return self:GetMags() == 2 end,
	sks30mag = function(self) return self:GetMags() == 3 end,
}

--[[
local types = {
	suppressor = TYPE_BOOL,
	compm4 = TYPE_BOOL,
	tritiumsights = TYPE_BOOL,
	eotech = TYPE_BOOL,
	--harrisbipod = TYPE_BOOL,
	--slugrounds = TYPE_BOOL,
	c79 = TYPE_BOOL,
	foregrip = TYPE_BOOL,
	leupold = TYPE_BOOL,
	sg55x30mag = TYPE_BOOL,
	pso1 = TYPE_BOOL,
	sks20mag = TYPE_BOOL,
	sks30mag = TYPE_BOOL,
}

self.__types = types
]]

function SWEP:SwitchAttachment(name, state)
	if CLIENT and self:GetNWBool("nxw_attachments_locked") then return end

	if CLIENT then
		net.Start("NXW_SwitchAttachment")
			net.WriteEntity(self)
			net.WriteString(name)
			--[[
			if types[name] == TYPE_BOOL then
				net.WriteBool(state)
			else types[name] == TYPE_NUMBER then
				net.WriteInt(state, 8)
			end
			]]
			net.WriteBool(state)
		net.SendToServer()
	end

	if setters[name] then
		setters[name](self, state)
	end

	self:ApplyBGs()
	self:ApplyClipSize()
	self:GetOwner():SetFOV(self:GetIronsights() and self:GetIronFOV() or 0, 0)
end

function SWEP:GetAttachmentState(name)
	return getters[name] and getters[name](self) or nil
end



if CLIENT then
	net.Receive("NXW_FixAttachment", function() 
		local wep = net.ReadEntity()
		local vec = net.ReadVector()
		wep:SetNetworkOrigin(vec)
	end)
end



function SWEP:NullBGs()
	local vm = self:GetOwner():GetViewModel()
	if not IsValid(vm) then return end

	for i = 0, 8 do
		vm:SetBodygroup(i, 0)
	end
end

function SWEP:ApplyBGs()
	self:NullBGs()
	
	if not self.AttachmentBGs then return end
	local vm = self:GetOwner():GetViewModel()
	if not IsValid(vm) then return end

	
	for att, part in pairs(self.AttachmentBGs) do
		if self:GetAttachmentState(att) then
			vm:SetBodygroup(part.bg, part.sbg)
		end
	end
end

function SWEP:ApplyClipSize()
	local old = self.Primary.ClipSize
	self._ClipSize = self._ClipSize or self.Primary.ClipSize

	if self:GetMags() == 1 or self:GetMags() == 3 then
		self.Primary.ClipSize = 30
	elseif self:GetMags() == 2 then
		self.Primary.ClipSize = 20
	else
		self.Primary.ClipSize = self._ClipSize
	end

	if old ~= self.Primary.ClipSize then
		self:SetClip1(0)
	end
end

