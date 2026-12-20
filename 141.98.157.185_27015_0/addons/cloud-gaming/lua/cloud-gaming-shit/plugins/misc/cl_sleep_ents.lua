-- oink.industries
-- lua source: addons/cloud-gaming/lua/cloud-gaming-shit/plugins/misc/cl_sleep_ents.lua
hook.Add('NotifyShouldTransmit', 'Cloud.Ents', function(ent, should_transmit)
	if !should_transmit && !ent.IsAsleep && ent.Sleep then
		ent:Sleep()
	end

	if should_transmit && ent.IsAsleep && ent.WakeUp then
		ent:WakeUp()
	end
end)
