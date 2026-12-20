-- oink.industries
-- lua source: addons/cloud-gaming/lua/cloud-gaming-shit/plugins/achievements/sh_hooks.lua
local function AddHook(k, v, hookName)
	hook.Add(hookName, "Achievements." .. k, function(...)
		local args = {...}
		local ply = args[v.plyIndex or 1]

		if IsValid(ply) and ply:IsPlayer() then 
			if v.func then
				local res = v.func(...)

				if res && isnumber(res) && res > 0 then 
					Achievements.Progress(ply, k, res)
				end
			else
				Achievements.Progress(ply, k, 1)
			end
		end
	end)
end

for k, v in pairs(Achievements.All) do
	if v.hook then
		if istable(v.hook) then
			for _, hookName in ipairs(v.hook) do
				AddHook(k, v, hookName)
			end
		else
			AddHook(k, v, v.hook)
		end
	end
end
