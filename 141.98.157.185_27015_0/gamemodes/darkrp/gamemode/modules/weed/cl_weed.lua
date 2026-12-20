-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/weed/cl_weed.lua
local function FindNearestCP()
	local closest = 100000000
	for k, v in pairs(Cloud.GetCPs()) do
		local dist = v:GetPos():DistToSqr(LocalPlayer():GetPos())
		if dist < closest then
			closest = dist
		end
	end
	return closest
end

net.Receive("Weed.Sell", function()
    local state = net.ReadBit()
    if state == 0 then
        DankUI.RemoveLoardingCircle()
    else
		local illegal = net.ReadBool()
		local sell_ounce_time = net.ReadFloat()
		local weed_amount = net.ReadUInt(6)
		local total_time = weed_amount * sell_ounce_time
        DankUI.LoadingCircle(total_time)
		if illegal then
			local dist = math.Round(FindNearestCP() / 10000)
			if dist < 150 then
				DarkRP.NotifyWithName("There is a CP " .. dist .. "M away!", "Weed")
			end
		end
    end
end)
