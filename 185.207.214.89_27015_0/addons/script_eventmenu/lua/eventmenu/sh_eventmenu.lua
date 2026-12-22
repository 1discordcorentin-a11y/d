-- oink.industries
-- lua source: addons/script_eventmenu/lua/eventmenu/sh_eventmenu.lua
require 'nw'

eventmenu = eventmenu or {}
eventmenu.Access = eventmenu.Access or {}

eventmenu.ROLE_NONE 	= 0
eventmenu.ROLE_EVENTER 	= 1
eventmenu.ROLE_MASTER 	= 2

eventmenu.RoleNames = {
	[eventmenu.ROLE_NONE] 		= 'Нет доступа',
	[eventmenu.ROLE_EVENTER] 	= 'Ивентер',
	[eventmenu.ROLE_MASTER] 	= 'Ивент-мастер'
}

eventmenu.RoleColors = {
	[eventmenu.ROLE_NONE] 		= Color(150, 150, 150),
	[eventmenu.ROLE_EVENTER] 	= Color(73, 243, 150),
	[eventmenu.ROLE_MASTER] 	= Color(73, 127, 243)
}

nw.Register 'EventRole'
	:Write(net.WriteUInt, 2)
	:Read(net.ReadUInt, 2)
	:SetHook 'EventRoleChanged'
	:SetPlayer()

function eventmenu.NormalizeID(input)
	if not isstring(input) then return end

	input = string.upper(string.Trim(input))

	if string.match(input, '^STEAM_%d:%d:%d+$') then
		input = util.SteamIDTo64(input)
	end

	if string.match(input, '^7656119%d%d%d%d%d%d%d%d%d%d$') then
		return input
	end
end

function eventmenu.GetRole(pl)
	if not IsValid(pl) then return eventmenu.ROLE_NONE end

	if SERVER then
		local entry = eventmenu.Access[pl:SteamID64() or '']

		return (entry and entry.role) or eventmenu.ROLE_NONE
	end

	return pl:GetNetVar('EventRole') or eventmenu.ROLE_NONE
end

function eventmenu.IsEventer(pl)
	return eventmenu.GetRole(pl) ~= eventmenu.ROLE_NONE
end

function eventmenu.IsMaster(pl)
	return eventmenu.GetRole(pl) == eventmenu.ROLE_MASTER
end

function eventmenu.IsStaff(pl)
	return IsValid(pl) and isfunction(pl.IsServerStaff) and pl:IsServerStaff()
end

function eventmenu.CanOpen(pl)
	return eventmenu.IsStaff(pl) or eventmenu.IsMaster(pl)
end

function eventmenu.CanOrganize(pl)
	return eventmenu.CanOpen(pl) or eventmenu.IsEventer(pl)
end

function eventmenu.EffectsDisabled(pl)
	return IsValid(pl) and pl:IsPlayer() and pl:GetNW2Bool('eventmenu.effectsDisabled')
end

function eventmenu.SkinDisabled(pl)
	return IsValid(pl) and pl:GetNW2Bool('eventmenu.skinDisabled')
end

eventmenu.Hands = 'weapon_fists'
eventmenu.WeaponLimit = 16
eventmenu.SpawnLimit = 32
eventmenu.NameLimit = 96
eventmenu.NativeWeapons = {
	weapon_crowbar = 'Монтировка',
	weapon_stunstick = 'Электродубинка',
	weapon_pistol = 'Пистолет',
	weapon_357 = 'Револьвер',
	weapon_smg1 = 'Пистолет-пулемёт',
	weapon_ar2 = 'Импульсная винтовка',
	weapon_shotgun = 'Дробовик',
	weapon_crossbow = 'Арбалет',
	weapon_frag = 'Граната',
	weapon_rpg = 'Гранатомёт',
	weapon_slam = 'Мина'
}

function eventmenu.IsEventWeapon(class, stored)
	if eventmenu.NativeWeapons[class] then return true end
	stored = stored or weapons.GetStored(class)
	return stored and stored.Spawnable == true and not stored.AdminOnly and stored.PlayerUse ~= false
end

function eventmenu.GetModels()
	local models = {}
	for name, path in pairs(player_manager.AllValidModels()) do models[path:lower()] = name end
	for _, job in ipairs(rp.teams) do
		for _, path in ipairs(istable(job.model) and job.model or {job.model}) do
			if isstring(path) then models[path:lower()] = models[path:lower()] or job.name end
		end
	end
	for _, model in pairs(MCrafts and MCrafts.Models or {}) do
		if isstring(model.model) then models[model.model:lower()] = model.name or model.model end
	end
	return models
end

