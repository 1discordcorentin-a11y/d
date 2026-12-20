-- oink.industries
-- lua source: addons/addons_misc/lua/zevent/util/sh_debug.lua
/*
    Addon id: 5d8b797b-05d3-45b1-9efb-d4bfab61cce1
    Version: v3.4.5 (stable)
*/

zpn = zpn or {}

if SERVER then
	concommand.Add("zpn_candyadd", function(ply, cmd, args)
	    if not Cloud.RootAccess(ply) and not ply:IsManager() then return end

	    local steamid = args[1]
	    local amount = math.floor(tonumber(args[2]) or 0)
	    if steamid == nil or amount ~= amount or amount <= 0 or amount > 2147483647 then
	        ply:ChatPrint("Usage: zpn_candyadd <SteamID> <amount>")
	        return
	    end
	    if string.match(steamid, "^STEAM_%d:%d:%d+$") then steamid = util.SteamIDTo64(steamid) end
	    if #steamid ~= 17 or not string.match(steamid, "^765%d+$") then
	        ply:ChatPrint("Enter a valid SteamID64 or SteamID.")
	        return
	    end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 03c78d3f69b10b5977526611a49a348ef2457a417cd5bb6708e294318ffc3cfc

	    local target = player.GetBySteamID64(steamid)
	    if IsValid(target) and not target.zpn_DataLoaded then
	        ply:ChatPrint("That player's candy is still loading. Try again shortly.")
	        return
	    end

	    local giver = IsValid(ply) and ply:SteamID64() or "CONSOLE"
	    local function GiveDone()
	        Cloud.MySQL.Q("INSERT INTO zpn_candy_give_logs (giver_steamid, target_steamid, amount) VALUES (?, ?, ?)", giver, steamid, amount, false)
	        ply:ChatPrint("Gave " .. amount .. " candy to " .. (IsValid(target) and target:Nick() or "offline player") .. " " .. steamid)
	    end

	    if IsValid(target) then
	        zpn.Candy.AddPoints(target, amount)
	        GiftR.AddChatText(target, "You received " .. amount .. " Candypoints!")
	        GiveDone()
	    else
	        zpn.data.GiveOfflineCandy(steamid, amount, GiveDone)
	    end
	end)



	concommand.Add( "zpn_data_reset", function( ply, cmd, args )

	    if IsValid(ply) and (Cloud.RootAccess(ply) or ply:IsManager()) then

	        zpn.Candy.SetPoints(ply, 0)
	        zpn.Score.SetPoints(ply, 0)

	        zpn.data.Save(ply)
	    end
	end )

	QA.Command("zpn_candy", function(ply)
		zpn.Candy.AddPoints(ply, 1000)
	end, "Give yourself 1,000 PumpkinNight candy.", {
		category = "Seasonal",
	})
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- ae2092e42d0f8cc7b57977412630d61495d5a70609f1d357a937c0156cd2b2f1

	QA.Command("zpn_pumpkin", function(ply)
		zpn.PumpkinSpawner.Spawn()
	end, "Spawn a PumpkinNight pumpkin on a random spawn point.", {
		category = "Seasonal",
	})
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561198089950198



	concommand.Add( "zpn_ghost_removeall", function( ply, cmd, args )
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- a0eb78232a70c2762ed04f9aac58879b454c8050f6df267f63af5a46e0d0a9b5

	    if IsValid(ply) and (Cloud.RootAccess(ply) or ply:IsManager()) then

	        for k, v in pairs(zpn.Ghost.List) do
	            if IsValid(v) then
	                v:Remove()
	            end
	        end

	        zpn.Ghost.List = {}
	    end
	end )


	concommand.Add("zpn_debug_spawncandy", function(ply, cmd, args)
		if IsValid(ply) and (Cloud.RootAccess(ply) or ply:IsManager()) then
			local tr = ply:GetEyeTrace()
			if tr.Hit and tr.HitPos then
				local ent = ents.Create("zpn_candy")
				ent:SetPos(tr.HitPos)
				ent:Spawn()
				ent:Activate()
			end
		end
	end)
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- ae2092e42d0f8cc7b57977412630d61495d5a70609f1d357a937c0156cd2b2f1

