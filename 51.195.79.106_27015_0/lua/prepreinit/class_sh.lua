-- oink.industries
-- lua source: lua/prepreinit/class_sh.lua
local function class_call(self, ...)
	local object = setmetatable({}, self.meta)
	object:constructor(...)
	-- if object:constructor(...) == false then return end
	return object
end

local function add_method(class, key, value)
	if class.parent and type(value) == "function" then
		local super = class.parent.methods[key]
		if super then
			local value1 = value
			value = function(self, ...)
				self.super = super
				return value1(self, ...)
			end
		end

		-- local parent = class.parent.methods
		-- local value1 = value
		-- value = function(self, ...)
		-- 	self.super = parent[key]
		-- 	return value1(self, ...)
		-- end
	end

	class.methods[key] = value

	if key == "__call" then
		class.meta.__call = value
	end
end

local methods_base = {__index = {constructor = function() end}}
function class(parent, methods)
	local class = {
		parent = parent,
		methods = {},
		static = {},
	}
	class.meta = {
		__index = class.methods
	}

	if parent then
		setmetatable(class.methods, {__index = parent.methods})
		setmetatable(class.static, {__index = parent.static})
	else
		setmetatable(class.methods, methods_base)
	end

	setmetatable(class, {
		__call = class_call,
		__index = class.static,
		__newindex = add_method,
	})

	if methods then
		for key, value in pairs(methods) do
			add_method(class, key, value)
		end
	end

	return class
end

