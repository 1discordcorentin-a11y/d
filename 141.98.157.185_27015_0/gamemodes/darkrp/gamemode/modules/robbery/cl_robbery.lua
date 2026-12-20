-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/robbery/cl_robbery.lua
local function Notify(msg)
	chat.AddText(Color(60, 30, 120), "Robberies | ", Color(240, 240, 240), msg)
end

local sayings = {
	"Got any gold?",
	"Wadu hek",
	"No gold?",
	"Stop pissing about and get me some gold."
}

net.Receive("Robbery.Notify", function()
	local id = net.ReadUInt(5)
	local message = id == 0 and sayings[math.random(#sayings)] or Cloud.Robbery.Sayings[id]
	Notify(message)
end)

net.Receive("Robbery.RewardCP", function()
	local amount = net.ReadString()
	Notify("Good job on that stop. Here is " .. amount .. ".")
end)

net.Receive("Robbery.Stop", function()
    local state = net.ReadBit()
    if state == 0 then
        DankUI.RemoveLoardingCircle()
    else
		local speed = net.ReadUInt(4)
        DankUI.LoadingCircle(speed)
    end
end)
