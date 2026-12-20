-- oink.industries
-- lua source: addons/cloud-gaming/lua/cloud-gaming-shit/plugins/rewards/cl_steamgroup.lua
local url = "https://hub.cloud-gaming.co.uk/api/darkrp/steamgroup/"

local function IsInGroup(cback)
    local url = url .. LocalPlayer():SteamID64()
    http.Fetch(url, function(inGroup)
        cback(inGroup == "true")
    end, function() 
		cback(false)
	end)
end

local inGroup = false

local function CreateFrame()
	local w, h = 450, 75

	local frame = vgui.Create("dank_ui.frame")
	frame:SetSize(w, h)
	frame:Center()
	frame:SetTitle("Steam Group")
	return frame
end

function Cloud.Rewards.SteamMenu(fr, not_in_steam_group)
	if !not_in_steam_group then
		inGroup = true
	end
    fr:SetVisible(false)
    if inGroup then chat.AddText(Color(176,224,230), "Cloud | ", color_white, "You are already in the group!") return end
    local frame  = CreateFrame()
    frame.OnClose = function()
        fr:SetVisible(true)
    end

    local joined = vgui.Create("DButton", frame)
    joined:SetText("Claim tokens")
    joined:SetSize(frame:GetWide() - 10, 35)
    joined:SetPos(5, frame:GetTall() - joined:GetTall() - 5)
    joined.DoClick = function()
        IsInGroup(function(yes)
            if yes then
                inGroup = true
                RunConsoleCommand("cloud_steamgroup_join")
                if IsValid(frame) then
                    frame:Close()
                    fr:SetVisible(true)
                end
			else
				frame:Close()
				fr:SetVisible(true)
			end
        end)
    end
    timer.Simple(0.4, function()
        gui.OpenURL("http://steamcommunity.com/groups/cloudgamingeu")
    end)
end
