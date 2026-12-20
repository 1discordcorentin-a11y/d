-- oink.industries
-- lua source: addons/cga/lua/d3a/client/cl_incidents.lua
if !CGA.Incidents then
	CGA.Incidents = {}
	for k, v in pairs(Incidents.Types) do
		CGA.Incidents[k] = {}
	end
end

local function RemoveOldIncidents()
	for k, v in pairs(CGA.Incidents) do
		for i, x in ipairs(v) do
			local time_since = CurTime() - x.time
			if time_since > 900 then
				CGA.Incidents[k][i] = nil
			end
		end
	end
end

net.Receive("CGA.Incident", function()
	local typ = net.ReadUInt(4)
	local ply = Incidents.Types[typ].read()
	local name, steamid = "Unknown", "Unknown" 
	if IsValid(ply) then
		name, steamid = ply:Nick(), ply:SteamID()
	end
	table.insert(CGA.Incidents[typ], {name=name, steamid=steamid, time=CurTime()})
	RemoveOldIncidents()
end)
