-- oink.industries
-- lua source: addons/event_1200s/lua/sam/modules/pp_event_1200s.lua
local PERMISSION = "pp_event_1200s"
local DESCRIPTION = {
	owner = "event_1200s",
	label = "Piloter la faille temporelle",
	default_role = "superadmin",
}

local function register()
	local acl = PPGM and PPGM.Permissions
	if acl and acl.Register then acl.Register(PERMISSION, DESCRIPTION) end
end

local function allowed(ply)
	if ply == sam.console and sam.isconsole(ply) then return true end
	if not IsValid(ply) or not ply:IsPlayer() or ply:HasPermission(PERMISSION) ~= true then return false end
	if not PPGM then return ply:sam_get_nwvar("is_authed") == true end
	local acl = PPGM.Permissions
	if not acl or not acl.IsReady or not acl.Has or not acl.Register then return false end
	if not acl.Register(PERMISSION, DESCRIPTION) or not acl.IsReady(ply) then return false end

	return acl.Has(ply, PERMISSION) == true
end

local function execute(ply, route)
	if not allowed(ply) then
		if IsValid(ply) then ply:ChatPrint("Vous ne pouvez pas piloter la faille temporelle.") end

		return
	end
	local event = PPEvent1200
	local ok, message
	if not event or not event.Start or not event.Close then
		message = "Le module de la faille temporelle est indisponible."
	elseif route == "stop" then
		ok, message = event.Close()
	else
		ok, message = event.Start(event[route])
	end
	if sam.isconsole(ply) then
		sam.print(message)
	else
		ply:ChatPrint(message)
	end

	return ok
end

register()
hook.Add("Initialize", "pp/event-1200s/permissions", register)

local function command(name, route, help, ...)
	sam.command.new(name)
		:SetCategory("Projet Patate")
		:SetPermission(PERMISSION, "superadmin")
		:Aliases(...)
		:Help(help)
		:OnExecute(function(ply) return execute(ply, route) end)
		:End()
end

command("event1200", "OUT", "Projette tous les joueurs en 1373.", "event1373", "event_1200s")
command("retour1200", "BACK", "Ramène tous les joueurs au présent.", "retour1373")
command("stop1200", "stop", "Interrompt la faille en cours et libère les joueurs.", "stop1373")

