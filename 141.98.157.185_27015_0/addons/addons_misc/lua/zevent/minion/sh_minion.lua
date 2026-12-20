-- oink.industries
-- lua source: addons/addons_misc/lua/zevent/minion/sh_minion.lua
/*
    Addon id: 5d8b797b-05d3-45b1-9efb-d4bfab61cce1
    Version: v3.4.5 (stable)
*/

zpn = zpn or {}
zpn.Minion = zpn.Minion or {}

if SERVER then

	// Displays all the Minion spawns to the user
	util.AddNetworkString("ZPN.Minion.ShowSpawns")
	function zpn.Minion.ShowSpawnHints(ply)
	    if not IsValid(ply) then return end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561198089950198

		local positions = {}

		for k,v in pairs(zpn.MinionPositions) do
			if v and v.pos then
				table.insert(positions,v.pos)
			end
		end

	    local dataString = util.TableToJSON(positions)
	    local dataCompressed = util.Compress(dataString)

	    net.Start("ZPN.Minion.ShowSpawns")
	    net.WriteUInt(#dataCompressed, 16)
	    net.WriteData(dataCompressed, #dataCompressed)
	    net.Send(ply)
	end
else

	local zpn_MinionSpawn_Hints = {}

	net.Receive("ZPN.Minion.ShowSpawns", function(len)
		zclib.Debug("ZPN.Minion.ShowSpawns Len: " .. len)
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561198089950191

		local dataLength = net.ReadUInt(16)
		local d_Decompressed = util.Decompress(net.ReadData(dataLength))
		local positions = util.JSONToTable(d_Decompressed)

		zpn_MinionSpawn_Hints = {}

		for k,v in pairs(positions) do
			table.insert(zpn_MinionSpawn_Hints,{time = CurTime(),pos = v})
		end
	end)

	function zpn.Minion.DrawSpawnHints()
		if zpn_MinionSpawn_Hints and table.Count(zpn_MinionSpawn_Hints) > 0 then
			for k, v in pairs(zpn_MinionSpawn_Hints) do
				if v then

					if (v.time + 10) < CurTime() then
						table.remove(zpn_MinionSpawn_Hints,k)
						continue
					end

					local pos = v.pos:ToScreen()
					local size = 25
					surface.SetDrawColor(zpn.Theme.Design.color02)
					surface.DrawRect(pos.x - (size * zclib.wM) / 2, pos.y - (size * zclib.hM) / 2, size * zclib.wM, size * zclib.hM)
				end
			end
		end
	end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561198089950198
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561198089950198

	zclib.Hook.Add("HUDPaint", "zpn_MinionSpawnHints", zpn.Minion.DrawSpawnHints)
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- a0eb78232a70c2762ed04f9aac58879b454c8050f6df267f63af5a46e0d0a9b5

