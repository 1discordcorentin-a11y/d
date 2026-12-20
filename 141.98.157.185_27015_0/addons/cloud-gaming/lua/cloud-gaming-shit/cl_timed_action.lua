-- oink.industries
-- lua source: addons/cloud-gaming/lua/cloud-gaming-shit/cl_timed_action.lua
net.Receive("TimedAction", function()
    local state = net.ReadBit()
    if state == 0 then
        DankUI.RemoveLoardingCircle()
    else
		local speed = net.ReadUInt(7)
        DankUI.LoadingCircle(speed)
    end
end)
