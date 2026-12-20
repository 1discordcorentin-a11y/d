-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/gangs/sh_color.lua
local gang_colors = {}

Gangs.DefaultRed = Color(200, 100, 100, 255)

function Gangs.GetUIColor(gang)
	local gang_id = Gangs.Cache.IDFromName(gang)
    return gang_colors[gang_id] && table.Copy(gang_colors[gang_id]) or table.Copy(Gangs.DefaultRed)
end

function Gangs.GetColor(gang)
	local gang_id = Gangs.Cache.IDFromName(gang)
    return gang_colors[gang_id] or Color(255, 255, 255, 255)
end

function Gangs.StringToColor(str)
    local x = string.Explode(",", str)
    return Color(x[1], x[2], x[3])
end

function Gangs.ColorToString(color)
    return color.r .. "," .. color.g .. "," .. color.b
end

if CLIENT then
    net.Receive("Gangs.Color", function()
        local col = net.ReadColor()
        col.a = 255
        gang_colors[net.ReadUInt(13)] = col
    end)

    net.Receive("Gangs.AllColors", function()
        gang_colors = net.ReadTable()
        for k, v in pairs(gang_colors) do
            v.a = 255
        end
    end)
end

    concommand.Add("_gc", function(ply)
		if ply:IsSuperAdmin() then
			for k, v in pairs(Gangs.Cache.GetNames()) do
				print(k .. ": " .. v)
			end
			for k, v in pairs(gang_colors) do
				print("Gang name: " .. (Gangs.Cache.GetName(k) or "NIL"))
				print(k .. ": " .. Gangs.ColorToString(v))
			end
		end
    end)

if SERVER then
    function Gangs.ColorIsSynced(gang_id)
        return gang_colors[gang_id] != nil
    end

    util.AddNetworkString("Gangs.Color")
    function Gangs.SyncColor(gang_id, color)
        gang_colors[gang_id] = color

        net.Start("Gangs.Color")
            net.WriteColor(color)
            net.WriteUInt(gang_id, 13)
        net.Broadcast()
    end

    util.AddNetworkString("Gangs.AllColors")
    function Gangs.SyncAllColors(ply)
        net.Start("Gangs.AllColors")
            net.WriteTable(gang_colors)
        net.Send(ply)
    end
end
