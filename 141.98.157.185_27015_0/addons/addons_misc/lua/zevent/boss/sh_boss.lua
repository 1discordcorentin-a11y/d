-- oink.industries
-- lua source: addons/addons_misc/lua/zevent/boss/sh_boss.lua
/*
    Addon id: 5d8b797b-05d3-45b1-9efb-d4bfab61cce1
    Version: v3.4.5 (stable)
*/

zpn = zpn or {}
zpn.Boss = zpn.Boss or {}

if SERVER then

	// Displays all the boss spawns to the user
	util.AddNetworkString("ZPN.Boss.ShowSpawns")
	function zpn.Boss.ShowSpawnHints(ply)
	    if not IsValid(ply) then return end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- a0eb78232a70c2762ed04f9aac58879b454c8050f6df267f63af5a46e0d0a9b5
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- ae2092e42d0f8cc7b57977412630d61495d5a70609f1d357a937c0156cd2b2f1

		local positions = {}

		for k,v in pairs(zpn.BossPositions) do
			if v and v.pos then
				table.insert(positions,v.pos)
			end
		end

	    local dataString = util.TableToJSON(positions)
	    local dataCompressed = util.Compress(dataString)

	    net.Start("ZPN.Boss.ShowSpawns")
	    net.WriteUInt(#dataCompressed, 16)
	    net.WriteData(dataCompressed, #dataCompressed)
	    net.Send(ply)
	end
else
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- d61290e2cd6734404bebf3af2023735226936a7566023fdd6b3707dfa77f2f88

	local zpn_BossSpawn_Hints = {}

	net.Receive("ZPN.Boss.ShowSpawns", function(len)
		zclib.Debug("ZPN.Boss.ShowSpawns Len: " .. len)
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 0cc19f78859fd6e5f660b9c6cd03822e699b4191cf02a9c6f92ad3f8398e5a45

		local dataLength = net.ReadUInt(16)
		local d_Decompressed = util.Decompress(net.ReadData(dataLength))
		local positions = util.JSONToTable(d_Decompressed)

		zpn_BossSpawn_Hints = {}

		for k,v in pairs(positions) do
			table.insert(zpn_BossSpawn_Hints,{time = CurTime(),pos = v})
		end
	end)

	function zpn.Boss.DrawSpawnHints()
		if zpn_BossSpawn_Hints and table.Count(zpn_BossSpawn_Hints) > 0 then
			for k, v in pairs(zpn_BossSpawn_Hints) do
				if v then

					if (v.time + 10) < CurTime() then
						table.remove(zpn_BossSpawn_Hints,k)
						continue
					end

					local pos = v.pos:ToScreen()
					local size = 100
					surface.SetDrawColor(zpn.Theme.Design.color01)
					surface.DrawRect(pos.x - (size * zclib.wM) / 2, pos.y - (size * zclib.hM) / 2, size * zclib.wM, size * zclib.hM)
				end
			end
		end
	end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561198089950198

	zclib.Hook.Add("HUDPaint", "zpn_BossSpawnHints", zpn.Boss.DrawSpawnHints)
end

