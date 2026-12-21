-- oink.industries
-- lua source: lua/postinit/async_sh.lua
local function resume(thread, ...)
	local success, text = coroutine.resume(thread, ...)
	if not success then
		error(debug.traceback(thread, text))
	end
end

function asyncSimple(func)
	return function(...)
		local thread = coroutine.create(func)
		resume(thread, ...)
	end
end

function async(func)
	local func2 = function(resolve, ...) resolve(func(...)) end
	return function(...)
		return Promise(function(resolve, reject, ...)
			local thread = coroutine.create(func2)
			resume(thread, resolve, ...)
		end, ...)
	end
end

function asyncRun(func)
	return Promise(function(resolve, reject)
		local thread = coroutine.create(function(resolve) resolve(func()) end)
		resume(thread, resolve)
	end)
end

function await(promise)
	if getmetatable(promise) ~= Promise.meta then
		return promise
	end

	local result
	local state = false
	local thread = coroutine.running()

	promise(function(...)
		result = {...}
		if state then
			resume(thread)
		else
			state = true
		end
	end)

	if not state then
		state = true
		coroutine.yield()
	end

	return unpack(result)
end

function pawait(promise)
	if getmetatable(promise) ~= Promise.meta then
		return promise
	end

	local result
	local state = false
	local thread = coroutine.running()

	promise(function(...)
		result = {true, ...}
		if state then
			resume(thread)
		else
			state = true
		end
	end, function(...)
		result = {false, ...}
		if state then
			resume(thread)
		else
			state = true
		end
	end)

	if not state then
		state = true
		coroutine.yield()
	end

	return unpack(result)
end


Promise = class()

function Promise:constructor(func, ...)
	if func then
		func(
			function(...) self:resolve(...) end,
			function(...) self:reject(...) end,
			...
		)
	end
end

function Promise:resolve(...)
	self:settle(true, ...)
end
function Promise:reject(...)
	self:settle(false, ...)
end
function Promise:settle(ok, ...)
	if self.done then return end

	self.result = {...}
	self.done = true
	self.ok = ok
	if self.onResolve then
		self:finish()
	end
end

function Promise:finish()
	if getmetatable(self.result[1]) == getmetatable(self) then
		self.result[1]:Then(self.onResolve, self.onReject)
	else
		(self.ok and self.onResolve or self.onReject)(unpack(self.result))
	end
end

function Promise:Then(onResolve, onReject)
	return Promise(function(resolve, reject)
		self.onResolve = onResolve and function(...) resolve(onResolve(...)) end or resolve
		self.onReject = onReject and function(...) resolve(onReject(...)) end or reject
		if self.done then
			self:finish()
		end
	end)
end

function Promise:Catch(onReject)
	return self:Then(nil, onReject)
end

function Promise:__call(...)
	return self:Then(...)
end

function Promise.meta.__tostring(self)
	return ("Promise <%s, %p>"):format(not self.done and "pending" or self.ok and "fulfilled" or "rejected", self)
end

function Promise.static.all(tasks)
	return Promise(function(resolve)
		local results = {}
		if not next(tasks) then
			resolve(results)
			return
		end
		for key, value in pairs(tasks) do
			if getmetatable(value) == Promise.meta then
				value(function(result)
					results[key] = result
					tasks[key] = nil
					if not next(tasks) then
						resolve(results)
					end
				end)
			else
				results[key] = value
				tasks[key] = nil
				if not next(tasks) then
					resolve(results)
				end
			end
		end
	end)
end

function Promise.static.any(tasks)
	return Promise(function(resolve)
		if not next(tasks) then
			resolve()
			return
		end
		local done = false
		for key, value in pairs(tasks) do
			if getmetatable(value) == Promise.meta then
				value(function(...)
					if done then return end
					done = true
					resolve(...)
				end)
			else
				if done then return end
				done = true
				resolve(value)
			end
		end
	end)
end

function Promise.static.resolve(...)
	local promise = Promise()
	promise:resolve(...)
	return promise
end
function Promise.static.reject(...)
	local promise = Promise()
	promise:reject(...)
	return promise
end


function timer.Promise(delay)
	return Promise(function(resolve)
		timer.Simple(delay, resolve)
	end)
end

function hook.Promise(name, fn)
	return Promise(function(resolve)
		local id = util.UUID()

		hook.Add(name, id, function(...)
			if fn and fn(...) ~= true then
				return
			end

			hook.Remove(name, id)
			resolve(...)
		end)
	end)
end

