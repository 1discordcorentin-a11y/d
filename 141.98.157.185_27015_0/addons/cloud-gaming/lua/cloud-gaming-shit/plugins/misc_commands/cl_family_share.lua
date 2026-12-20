-- oink.industries
-- lua source: addons/cloud-gaming/lua/cloud-gaming-shit/plugins/misc_commands/cl_family_share.lua
local function IsFamilySharing(sid, cback)
    local url = "http://cloud-gaming.co.uk/family_share.php?steamid=" .. sid
    http.Fetch(url, function(lender)
        cback(lender)
    end)
end

local function CheckFamilyShare(admin, sid, name)
	admin:ChatPrint("Checking " .. (name and name or "Unknown") .. " (" .. sid .. ")")
	IsFamilySharing(sid, function(lender)
		if lender == "0" or lender == "false" then
			admin:ChatPrint("No lender found.")
		else
			admin:ChatPrint("Lending steamid: " .. lender)
		end
	end)
end

-- concommand.Add("family_share", function(ply, cmd, args)
-- 	if ply:IsAdmin() then
-- 		CheckFamilyShare(ply, args[1], args[1])
-- 	end
-- end)

-- concommand.Add("family_share_all", function(ply, cmd, args)
-- 	if ply:IsSeniorAdmin() then
-- 		for k, v in ipairs(player.GetAll()) do
-- 			CheckFamilyShare(ply, v:SteamID64(), v:Nick())
-- 		end
-- 	end
-- end)

-- THIS METHOD NO LONGER WORKS. URL DISCONTINUED.
