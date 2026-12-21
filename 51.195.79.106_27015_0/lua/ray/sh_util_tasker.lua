-- oink.industries
-- lua source: lua/ray/sh_util_tasker.lua
-- Ray SH Util Module

local Task = class(nil, {
	constructor = function(self, tasker)
		self.tasker = tasker
	end,
	Done = function(self)
		self.tasker:Done()
	end,
	Fail = function(self, err)
		self.tasker:Fail(err)
	end
})

ray.Tasker = class(nil, {
	constructor = function(self)
		self.tasks = {}
		self.done = 0
	end,
	Add = function(self)
		local task = Task(self)
		table.insert(self.tasks, task)
		return task
	end,
	Done = function(self)
		self.done = self.done + 1
		if self.done == #self.tasks then
			if self.callback then
				self:callback()
			end
		end
	end,
	Fail = function(self, err)
		if self.fail then return end
		self.fail = true
		for _, task in ipairs(self.tasks) do
			if task.Stop then
				task:Stop()
			end
		end
		if self.callback then
			self:callback(true, err)
		else
			self.failreason = err
		end
	end,
	Run = function(self, callback)
		if self.fail then
			callback(self, true, self.failreason)
		elseif self.done == #self.tasks then
			callback(self)
		else
			self.callback = callback
		end
	end
})
