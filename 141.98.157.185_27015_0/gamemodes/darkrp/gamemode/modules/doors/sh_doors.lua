-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/doors/sh_doors.lua
local istable = istable

local doorClasses = {
	['func_door'] = true,
	['func_door_rotating'] = true,
	['prop_door_rotating'] = true
	--['prop_dynamic'] = true,
}

function ENTITY:IsDoor()
	return doorClasses[self:GetClass()]
end
ENTITY.isDoor = ENTITY.IsDoor

function ENTITY:DoorIsOwnable()
	return (self:GetNetVar('DoorData') == nil) and (self:GetNetVar('DoorData') ~= false)
end

function ENTITY:DoorIsBlocked()
	return self:GetNetVar('DoorData') == false
end

function ENTITY:DoorOwnedBy(pl)
	return (istable(self:GetNetVar('DoorData')) and (self:GetNetVar('DoorData').Owner == pl) or false)
end

function ENTITY:DoorGangOwned()
	return (istable(self:GetNetVar('DoorData')) and self:GetNetVar('DoorData').GangOwn or false)
end

function ENTITY:DoorGetExtraGang()
	return (istable(self:GetNetVar('DoorData')) and self:GetNetVar('DoorData').ExtraGang or nil)
end

function ENTITY:DoorCoOwnedBy(pl)
	return (istable(self:GetNetVar('DoorData')) and table.HasValue(self:GetNetVar('DoorData').CoOwners or {}, pl) or false)
end

function ENTITY:DoorGetOwner()
	return (istable(self:GetNetVar('DoorData')) and (self:GetNetVar('DoorData').Owner) or nil)
end

function ENTITY:DoorGetCoOwners()
	return (istable(self:GetNetVar('DoorData')) and (self:GetNetVar('DoorData').CoOwners) or nil)
end

function ENTITY:DoorGetTeam()
	return (istable(self:GetNetVar('DoorData')) and (self:GetNetVar('DoorData').Team) or nil)
end

function ENTITY:DoorGetGroup()
	return (istable(self:GetNetVar('DoorData')) and (self:GetNetVar('DoorData').Group) or nil)
end

function net.ReadDoor()
	local data = {}
	if net.ReadBit() == 1 then
		if net.ReadBit() == 1 then
			data.Owner = net.ReadPlayer()
		end
		if net.ReadBit() == 1 then
			data.CoOwners = net.ReadPlayerTable()
		end
		if net.ReadBit() == 1 then
			data.Team = net.ReadUInt(7)
		end
		if net.ReadBit() == 1 then
			data.Group = net.ReadUInt(3)
		end
		if net.ReadBit() == 1 then
			data.GangOwn = true
		end
		if net.ReadBit() == 1 then
			data.ExtraGang = net.ReadUInt(13)
		end
	else
		data = false
	end
	return data
end

function net.WriteDoor(door_data)
	if istable(door_data) then
		net.WriteBit(1)
		if IsValid(door_data.Owner) then
			net.WriteBit(1)
			net.WritePlayer(door_data.Owner)
		else
			net.WriteBit(0)
		end
		if door_data.CoOwners && istable(door_data.CoOwners) && #door_data.CoOwners > 0 then
			net.WriteBit(1)
			net.WritePlayerTable(door_data.CoOwners)
		else
			net.WriteBit(0)
		end
		if door_data.Team then
			net.WriteBit(1)
			net.WriteUInt(door_data.Team, 7)
		else
			net.WriteBit(0)
		end
		if door_data.Group then
			net.WriteBit(1)
			net.WriteUInt(door_data.Group, 3)
		else
			net.WriteBit(0)
		end
		if door_data.GangOwn then
			net.WriteBit(1)
		else
			net.WriteBit(0)
		end
		if door_data.ExtraGang then
			net.WriteBit(1)
			net.WriteUInt(door_data.ExtraGang, 13)
		else
			net.WriteBit(0)
		end
	else
		net.WriteBit(0)
	end
end

nw.Register('DoorData'):Write(net.WriteDoor):Read(net.ReadDoor)
