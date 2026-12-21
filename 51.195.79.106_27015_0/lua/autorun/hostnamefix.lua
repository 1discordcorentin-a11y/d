-- oink.industries
-- lua source: lua/autorun/hostnamefix.lua
if CLIENT then
	_GetHostName = _GetHostName or GetHostName
	function GetHostName()
		return GetGlobalString("ServerName")
	end
else
	timer.Create("HostnameThink", 4, 0, function()
		SetGlobalString("ServerName", GetHostName())
	end)
end
