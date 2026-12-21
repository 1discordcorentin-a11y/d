-- oink.industries
-- lua source: lua/ray/sh_override.lua
-- Ray SH Override Module

ray.overrides = ray.overrides or {}

function ray.ReOverride(name)
	if ray.overrides[name] then
		ray.overriding = ray.overrides[name][1]

		if ray.overrides[name][2] then
			for k, v in next, ray.overrides[name][2] do
				local old = ray.overriding
				function ray.overriding(...)
					return v(old, ...)
				end
			end
		end
		if ray.plugins then
			for k, v in pairs(ray.plugins) do
				if v.overrides and v.overrides[name] and v.overrides[name][1] then
					v = v.overrides[name][1]
					local old = ray.overriding
					function ray.overriding(...)
						return v(old, ...)
					end
				end
			end
		end

		if ray.overrides[name][3] then
			for k, v in next, ray.overrides[name][3] do
				local old = ray.overriding
				function ray.overriding(...)
					local a = v(...)
					if a ~= nil then
						return a
					else
						return old(...)
					end
				end
			end
		end
		if ray.plugins then
			for k, v in pairs(ray.plugins) do
				if v.overrides and v.overrides[name] and v.overrides[name][2] then
					v = v.overrides[name][2]
					local old = ray.overriding
					function ray.overriding(...)
						local a = v(...)
						if a ~= nil then
							return a
						else
							return old(...)
						end
					end
				end
			end
		end

		RunString(name .. " = ray.overriding")
		ray.overriding = nil
	end
end

function ray.AddOverride(name, n, func)
	if not ray.overrides[name] then
		RunString("ray.overriding = " .. name)
		if not ray.overriding then return end
		ray.overrides[name] = {ray.overriding}
		ray.overriding = nil
	end

	if func and n then
		ray.overrides[name][n] = ray.overrides[name][n] or {}
		table.insert(ray.overrides[name][n], func)
	end

	ray.ReOverride(name)
end

function ray.Override(name, func)
	ray.AddOverride(name, 2, func)
end

-- funchooks are called before original. return anything except nil to stop original from running and return that from function.
function ray.FuncHook(name, func)
	ray.AddOverride(name, 3, func)
end
