-- oink.industries
-- lua source: lua/ray/sh_plugins.lua
ray.plugins = ray.plugins or {}

local plugin = class()
ray.Plugin = ray.Plugin or plugin
ray._Plugin = plugin

function plugin.static.NameToID(name)
	return name:gsub("[%c%p%s]", ""):lower()
end

local hook_mt = {
	__newindex = function(self, name, func)
		self.plugin:Hook(name, func)
	end,
}
local hookrun_mt = {
	__newindex = function(self, name, func)
		self.plugin:HookRun(name, func)
	end,
}

function plugin:constructor(name)
	self.name = name
	self.id = plugin.NameToID(self.name)

	self.hook = setmetatable({plugin = self}, hook_mt)
	self.hookrun = setmetatable({plugin = self}, hookrun_mt)

	local running = ray.plugins[self.id]
	if running then
		running:_Stop()
	end

	ray.plugins[self.id] = self
end

--[[
	1/name - command itself
	args - list of argument types
	help - help text
	group - group (shown in help and menu, required to be shown)
	menu - name of menu button and list of menu arguments (types from .args are used)
	raw - dont parse arguments, pass raw text to function
	prefix - prefix for quick use from chat
	noconsole - console can't use this command
	access - check access to this flag instead of command name
	rank - which rank has access to this by default
	icon - will be shown in menu
	2/func - function(ply, ...)
]]
function plugin:Command(cmd)
	cmd.name = cmd.name or cmd[1]
	cmd[1] = nil
	cmd.func = cmd.func or cmd[2]
	cmd[2] = nil

	cmd.cmd = cmd.name:ucasefold()

	self.commands = self.commands or {}
	self.commands[cmd.cmd] = cmd
end

function plugin:_Override(name, func, n)
	self.overrides = self.overrides or {}
	self.overrides[name] = self.overrides[name] or {}
	self.overrides[name][n] = func
	ray.AddOverride(name)
end
function plugin:Override(name, func)
	return self:_Override(name, func, 1)
end
function plugin:FuncHook(name, func)
	return self:_Override(name, func, 2)
end

function plugin:Timer(interval, repeats, func)
	self.timers = (self.timers or 0) + 1
	timer.Create("ray." .. self.id .. "." .. self.timers, interval, repeats, func)
end

function plugin:ConfigHook(name, func)
	self.confighooks = self.confighooks or {}
	self.confighooks[name] = func
end

function plugin:_Hook(name, func, hookAdd)
	self.hooks = self.hooks or {}
	hookAdd(name, "ray." .. self.id .. (self.hooks[name] and "." .. self.hooks[name] + 1 or ""), func)
	self.hooks[name] = (self.hooks[name] or 0) + 1
end
function plugin:Hook(name, func)
	return self:_Hook(name, func, hook.Add)
end
function plugin:HookRun(name, func)
	return self:_Hook(name, func, hook.AddRun)
end

function plugin:_Stop()
	if self.timers then
		for i = 1, self.timers do
			timer.Remove("ray." .. self.id .. "." .. i)
		end
	end
	if self.hooks then
		for k, v in pairs(self.hooks) do
			for i = 1, v do
				hook.Remove(k, "ray." .. self.id .. (i == 1 and "" or "." .. i))
			end
		end
	end
	if self.overrides then
		for k, v in pairs(self.overrides) do
			self.overrides[k] = nil
			ray.ReOverride(k)
		end
	end

	if self.Stop then
		self:Stop()
	end

	ray.plugins[self.id] = nil
end

