-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/core/doors/init_sh.lua
rp.doors 			= rp.doors or {}
rp.doors.Map 		= {}
rp.doors.EntMap		= {}
rp.doors.NetworkMap = {}

local function writeDoorData(data)
	net.WriteUInt(data.Owner:EntIndex(), 8)
	net.WriteString(data.Title)

	net.WriteUInt(#data.CoOwners, 8)
	for k, v in ipairs(data.CoOwners) do
		net.WriteUInt(v:EntIndex(), 8)
	end
end

local function readDoorData()
	local data = {
		OwnerID		= net.ReadUInt(8),
		Title		= net.ReadString(),
		CoOwners	= {},
		CoOwnersIDs	= {},
	}

	for i = 1, net.ReadUInt(8) do
		data.CoOwnersIDs[i] = net.ReadUInt(8)
	end

	return data
end

if SERVER then
	hook.Add("InitPostEntity", "CLOSE_DOOOOOR", function()
		for k, v in ipairs(ents.GetAll()) do
			if v:IsDoor() then
				v:Fire"Close"
			end
		end
	end)
end

local getMapIDFromCords = function()
	for id, data in ipairs(rp.cfg.Doors) do
		local temp_door_tbl = {}
		local found = {}
		for _, mapID in ipairs(data.MapIDs or {}) do
			local door = ents.GetMapCreatedEntity(mapID)
			if IsValid(door) and door:IsDoor() and not found[mapID] then
				found[mapID] = true
				table.insert(temp_door_tbl, mapID)
			end
		end
		for l, poss in ipairs(data.Pos or {}) do
			for k, v in ipairs(ents.FindInSphere(poss, 15)) do
				local mapID = v:MapCreationID()
				if v:IsDoor() and not found[mapID] then
					found[mapID] = true
					table.insert(temp_door_tbl, mapID)
				end
			end
		end
		rp.cfg.Doors[id].MapIDs = temp_door_tbl
	end
end

local function setupDoors()
	if (not rp.cfg.Doors) then
		print 'No doors set!'
		return
	end

	rp.doors.BaseConfig = rp.doors.BaseConfig or table.Copy(rp.cfg.Doors)
	rp.cfg.Doors = table.Copy(rp.doors.BaseConfig)
	if CLIENT and rp.doors.ServerConfig then
		rp.cfg.Doors = table.Copy(rp.doors.ServerConfig)
	else
		getMapIDFromCords()
		if SERVER then rp.doors.BaseConfig = table.Copy(rp.cfg.Doors) end
		if SERVER and rp.doors.ApplyOverrides then rp.doors.ApplyOverrides() end
	end
	rp.doors.Map = {}
	rp.doors.EntMap = {}
	rp.doors.NetworkMap = {}
	rp.doors.Registered = rp.doors.Registered or {}
	if SERVER then
		for _, ent in ipairs(ents.GetAll()) do
			if ent:IsDoor() then
				ent:SetNetVar('DoorID', ent:MapCreationID())
				ent:SetNWInt('PriceMultiplier', 0)
			end
		end
	end

	for id, data in ipairs(rp.cfg.Doors) do
		if (not data.Name) then
			data.Name = 'Property #' .. id
		end

		data.NetworkID = (data.Manual and 'DoorData.Manual.' or 'DoorData.') .. id
		if SERVER then
			data.DoorCount = 0
			for _, mapID in ipairs(data.MapIDs) do
				local ent = ents.GetMapCreatedEntity(mapID)
				if IsValid(ent) and not ent:GetNetVar('DoorBlocked') then data.DoorCount = data.DoorCount + 1 end
			end
		else
			data.DoorCount = data.DoorCount or #data.MapIDs
		end
		data.SellPrice = math.floor(rp.cfg.DoorCostMin * data.DoorCount)

		if not data.Manual and not rp.doors.Registered[data.NetworkID] then
			nw.Register(data.NetworkID)
				:Write(writeDoorData)
				:Read(readDoorData)
				:SetGlobal()
			rp.doors.Registered[data.NetworkID] = true
		end

		if data.Teams and (#data.Teams > 0) then
			data.Color = team.GetColor(data.Teams[1])
		end
		
		if (SERVER) then
			if data.Teams then
				data.AllowedTeams = {}

				for k, v in ipairs(data.Teams) do
					data.AllowedTeams[v] = true
				end
			end

			rp.doors.EntMap[data.NetworkID] = {}
		end
		rp.doors.NetworkMap[data.NetworkID] = data
		for k, v in ipairs(data.MapIDs) do
			rp.doors.Map[v] = data

			if (SERVER) then
				local ent = ents.GetMapCreatedEntity(v)
				if IsValid(ent) and ent:IsDoor() then
					rp.doors.EntMap[data.NetworkID][#rp.doors.EntMap[data.NetworkID] + 1] = ent
					if not rp.doors.HasSetup then ent:DoorLock(data.Locked == true) end
					ent:SetNWInt('PriceMultiplier', data.DoorCount)
				end
			end
		end
	end
	
	rp.doors.HasSetup = true
	if SERVER and rp.doors.SyncConfig then rp.doors.SyncConfig() end
end
rp.doors.Setup = setupDoors
hook.Add('InitPostEntity', 'rp.doors.Setup', function()
	setupDoors()
end)
if rp.doors.HasSetup then setupDoors() end
hook.Add('PostCleanupMap', 'rp.doors.Setup', function()
	rp.doors.HasSetup = false
	setupDoors()
end)

timer.Simple(10, setupDoors)

-- individual
local doorClasses = {
	['func_door'] = true,
	['func_door_rotating'] = true,
	['prop_door_rotating'] = true,
	--['prop_dynamic'] = true,
}

function ENTITY:IsDoor()
	return (doorClasses[self:GetClass()] == true)
end

function ENTITY:GetDoorID()
	return self:MapCreationID()
end

-- static
function rp.doors.GetPropertyInfo(networkId)
	return rp.doors.NetworkMap[networkId]
end

function ENTITY:GetPropertyInfo()
	return rp.doors.Map[self:GetDoorID()]
end

function ENTITY:IsDoorLocked()
	return (self:GetNetVar('DoorLocked') == true)
end

function ENTITY:IsPropertyOwnable()
	return self:GetPropertyInfo() ~= nil and self:DoorIsOwnable()
end

function ENTITY:IsPropertyOwned()
	return (self:GetPropertyInfo() ~= nil) and IsValid(self:GetPropertyOwner())
end

function ENTITY:IsPropertyTeamOwned()
	return (self:GetPropertyInfo() ~= nil) and (self:GetPropertyInfo().Teams ~= nil)
end

function ENTITY:IsPropertyHotelOwned()
	return (self:GetPropertyInfo() ~= nil) and (self:GetPropertyInfo().Hotel == true)
end

function ENTITY:GetPropertyName()
	local data = self:GetPropertyData()
	return (data and data.Title and (data.Title ~= '')) and data.Title or (self:GetPropertyInfo() and self:GetPropertyInfo().Name or '')
end

function ENTITY:GetPropertyPrice(pl)

	--Ищем сигнатуры дверей и записываем в локальную ячейку
	local coast = 1
	for k, v in pairs(rp.cfg.Doors) do
		if table.HasValue(v.MapIDs,self:GetDoorID()) then
			coast = coast * v.DoorCount
		end
	end
	return pl:Wealth(rp.cfg.DoorCostMin, rp.cfg.DoorCostMax) * self:GetPropertyInfo().DoorCount * coast
end

function ENTITY:GetPropertySellPrice()
	return self:GetPropertyInfo().SellPrice
end
function ENTITY:GetPropertyColor()
	return self:GetPropertyInfo().Color
end

function ENTITY:GetPropertyNetworkID()
	local data = self:GetPropertyInfo()
	return data and data.NetworkID
end

-- networked
function rp.doors.GetPropertyData(networkId)
	return nw.GetGlobal(networkId)
end

function ENTITY:GetPropertyData()
	local networkId = self:GetPropertyNetworkID()
	return networkId and nw.GetGlobal(networkId)
end

if (SERVER) then
	function ENTITY:GetPropertyOwner()
		local data = self:GetPropertyData()
		return data and data.Owner
	end

	function ENTITY:GetPropertyCoOwners()
		local data = self:GetPropertyData()
		return data and data.CoOwners
	end
else
	function ENTITY:GetPropertyOwner()
		local data = self:GetPropertyData()

		if (not data) then return end

		if IsValid(data.Owner) then
			return data.Owner
		end

		if data.OwnerID then
			data.Owner = Entity(data.OwnerID)
		end

		return data.Owner
	end

	function ENTITY:GetPropertyCoOwners()
		local data = self:GetPropertyData()

		if (not data) then return end

		if data.HasAddedCoOwners then
			return data.CoOwners
		end

		if data.CoOwnersIDs then
			data.CoOwners = {}

			for k, v in ipairs(data.CoOwnersIDs) do
				local co = Entity(v)
				if IsValid(co) then
					data.CoOwners[#data.CoOwners + 1] = co
				end
			end

			data.HasAddedCoOwners = true
			data.CoOwnersIDs = nil
		end

		return data.CoOwners
	end
end

function ENTITY:IsPropertyCoOwner(pl)
	local coOwners = self:GetPropertyCoOwners()

	if (not coOwners) then return false end

	for k, v in ipairs(coOwners) do
		if (v == pl) then
			return true
		end
	end
end

function ENTITY:DoorIsOwnable()
	local property = self:GetPropertyInfo()
	local data = self:GetNetVar('DoorData')
	return not self:GetNetVar('DoorBlocked') and not (property and (property.Blocked or property.Teams or property.Hotel)) and data ~= false and not (istable(data) and (IsValid(self:DoorGetOwner()) or (CLIENT and (data.OwnerID or 0) > 0) or data.Team or data.Group))
end
function ENTITY:DoorOwnedBy(pl)
	return IsValid(pl) and self:DoorGetOwner() == pl
end

function ENTITY:DoorCoOwnedBy(pl)
	if (self:DoorGetGroup() ~= nil) then
		return (rp.teamDoors[self:DoorGetGroup()].Teams[pl:Team()] or false)
	end

	if (self:DoorGetTeam() ~= nil and self:DoorGetTeam() == pl:Team()) then
		return true
	end

	return table.HasValue(self:DoorGetCoOwners() or {}, pl)
end

function ENTITY:DoorGetTitle()
	return (istable(self:GetNetVar('DoorData')) and (self:GetNetVar('DoorData').Title) or nil)
end

function ENTITY:DoorGetOwner()
	local data = self:GetNetVar('DoorData')
	if not istable(data) then return end
	if IsValid(data.Owner) then return data.Owner end
	if CLIENT and (data.OwnerID or 0) > 0 then return Entity(data.OwnerID) end
end

function ENTITY:DoorGetCoOwners()
	local data = self:GetNetVar('DoorData')
	if not istable(data) then return end
	if CLIENT and data.CoOwnersIDs then
		local owners = {}
		for _, id in ipairs(data.CoOwnersIDs) do
			local owner = Entity(id)
			if IsValid(owner) then owners[#owners + 1] = owner end
		end
		return owners
	end
	return data.CoOwners
end

function ENTITY:DoorGetTeam()
	return (istable(self:GetNetVar('DoorData')) and (self:GetNetVar('DoorData').Team) or nil)
end

function ENTITY:DoorGetGroup()
	return (istable(self:GetNetVar('DoorData')) and (self:GetNetVar('DoorData').Group) or nil)
end

nw.Register('DoorData'):Write(function(data)
	net.WriteBool(data ~= false)
	if data == false then return end
	net.WriteUInt(IsValid(data.Owner) and data.Owner:EntIndex() or 0, 16)
	net.WriteString(data.Title or '')
	net.WriteUInt(data.Team or 0, 16)
	net.WriteString(data.Group or '')
	net.WriteUInt(#(data.CoOwners or {}), 8)
	for _, owner in ipairs(data.CoOwners or {}) do
		net.WriteUInt(IsValid(owner) and owner:EntIndex() or 0, 16)
	end
end):Read(function()
	if not net.ReadBool() then return false end
	local data = {OwnerID = net.ReadUInt(16), Title = net.ReadString(), Team = net.ReadUInt(16), Group = net.ReadString(), CoOwnersIDs = {}}
	if data.Title == '' then data.Title = nil end
	if data.Team == 0 then data.Team = nil end
	if data.Group == '' then data.Group = nil end
	for i = 1, net.ReadUInt(8) do data.CoOwnersIDs[i] = net.ReadUInt(16) end
	return data
end)

