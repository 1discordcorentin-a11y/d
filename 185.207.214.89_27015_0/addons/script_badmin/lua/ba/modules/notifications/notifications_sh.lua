-- oink.industries
-- lua source: addons/script_badmin/lua/ba/modules/notifications/notifications_sh.lua
if (SERVER) then
	resource.AddDir 'materials/icons/'
end
NOTIFY_GENERIC	= 0
NOTIFY_ERROR 	= 1
NOTIFY_UNDO 	= 2
NOTIFY_SUCCESS 	= 3
NOTIFY_HINT 	= 4
NOTIFY_CLEANUP 	= NOTIFY_UNDO
