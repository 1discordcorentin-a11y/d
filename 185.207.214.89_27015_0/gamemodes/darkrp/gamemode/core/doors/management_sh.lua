-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/core/doors/management_sh.lua
nw.Register('DoorBlocked'):Write(net.WriteBool):Read(net.ReadBool)

function rp.doors.GetCategories()
	local categories = {
		{ID = 'private', Name = 'Обычная недвижимость', Teams = false},
		{ID = 'blocked', Name = 'Запрет владения', Teams = false, Blocked = true},
		{ID = 'hotel', Name = 'Отель', Teams = false, Hotel = true},
	}
	local government
	for _, data in ipairs(rp.doors.BaseConfig or {}) do
		if data.Police and not government then
			government = {ID = 'government', Name = 'Гос', Teams = table.Copy(data.Teams or {}), Police = true, Color = data.Color}
			table.insert(categories, government)
		elseif data.Teams and #data.Teams > 0 and not data.Police then
			table.insert(categories, {ID = 'group:' .. data.Name, Name = 'Доступ: ' .. data.Name, Teams = table.Copy(data.Teams), Color = data.Color})
		end
	end
	return categories
end

function rp.doors.FindCategory(id)
	if id == 'config' then return {ID = 'config'} end
	for _, category in ipairs(rp.doors.GetCategories()) do
		if category.ID == id then return category end
	end
end

function rp.doors.GetBaseGroup(name)
	for _, data in ipairs(rp.doors.BaseConfig or {}) do
		if data.Name == name then return data end
	end
end

function rp.doors.GetCategoryID(data)
	if not data then return end
	if data.Blocked then return 'blocked' end
	if data.Hotel then return 'hotel' end
	if data.Police then return 'government' end
	if data.Teams then
		if #data.Teams == 0 then return 'blocked' end
		for _, category in ipairs(rp.doors.GetCategories()) do
			if category.Teams and #category.Teams == #data.Teams and not category.Police then
				local matches = true
				for _, id in ipairs(data.Teams) do
					if not table.HasValue(category.Teams, id) then matches = false break end
				end
				if matches then return category.ID end
			end
		end
	end
	return 'private'
end

function rp.doors.GetDoorStatus(ent)
	local data = ent:GetPropertyInfo()
	local ownership = ent:GetNetVar('DoorData')
	if ent:GetNetVar('DoorBlocked') or ownership == false then return 'Покупка запрещена: индивидуальный запрет двери' end
	if not data then return 'Покупка запрещена: дверь не входит в группу' end
	local category = rp.doors.FindCategory(rp.doors.GetCategoryID(data))
	if category and category.ID ~= 'private' then return 'Покупка запрещена: категория «' .. category.Name .. '»' end
	if istable(ownership) and (ownership.Team or ownership.Group) then return 'Покупка запрещена: дверь закреплена за профессией или группой доступа' end
	local owner = ent:DoorGetOwner()
	if IsValid(owner) then return 'Уже арендована: ' .. owner:Name() end
	return 'Доступна для покупки'
end

