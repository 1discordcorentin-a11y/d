-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/editor/layers/lua.lua
local layer = {exportLabel = "Export Lua"}

local function callbackSource(callback)
	local info = debug.getinfo(callback, "S")
	if not info or info.what ~= "Lua" then return nil, "Lua source is unavailable" end
	local path = info.source:gsub("^@", "")
	local contents = file.Read(path, "GAME") or file.Read(path, "LUA")
	if not contents then return nil, "Cannot read source: " .. path end
	local lines = string.Explode("\n", contents)
	local source = table.concat(lines, "\n", info.linedefined, info.lastlinedefined)
	source = source:match("(function%s*%b().*end)")
	if not source then return nil, "Cannot extract function from " .. path end
	return source
end

local function callbackFactory(source, original)
	local names, values, arguments = {}, {}, {}
	if original then
		for index = 1, math.huge do
			local name, value = debug.getupvalue(original, index)
			if not name then break end
			if not name:match("^[%a_][%w_]*$") then return nil, "Unsupported upvalue: " .. name end
			table.insert(names, name)
			values[index] = value
			table.insert(arguments, index)
		end
	end
	if not source:match("^%s*function%s*%(") then return nil, "Enter a function(...) expression" end
	local compiled = CompileString("return function(" .. table.concat(names, ", ") .. ")\nreturn " .. source .. "\nend", "SceneEditor callback", false)
	if not isfunction(compiled) then return nil, compiled end
	if original then setfenv(compiled, getfenv(original)) end
	return compiled, values, names, arguments
end

local function toLua(value, callbacks, depth, codeCallbacks)
	if isvector(value) then return string.format("Vector(%.9g, %.9g, %.9g)", value.x, value.y, value.z) end
	if isangle(value) then return string.format("Angle(%.9g, %.9g, %.9g)", value.p, value.y, value.r) end
	if IsColor(value) then return string.format("Color(%d, %d, %d, %d)", value.r, value.g, value.b, value.a) end
	if isfunction(value) then
		local edited = codeCallbacks and codeCallbacks[value]
		if not edited then return assert(callbacks[value], "Callback export requires baseExpression") end
		local original = edited.base and codeCallbacks.originals[edited.base]
		if original then assert(callbacks[original], "Callback export requires baseExpression") end
		local compiled, message, names, indices = callbackFactory(edited.source, original)
		assert(compiled, message)
		local arguments = {}
		for _, index in ipairs(indices) do
			table.insert(arguments, "select(2, debug.getupvalue(" .. edited.base .. ", " .. index .. "))")
		end
		return "(function(" .. table.concat(names, ", ") .. ")\nreturn " .. edited.source .. "\nend)(" .. table.concat(arguments, ", ") .. ")"
	end
	if isstring(value) then return string.format("%q", value) end
	if not istable(value) then return tostring(value) end

	local lines = {"{"}
	for key, child in SortedPairs(value) do
		table.insert(lines, string.rep("\t", depth + 1) .. "[" .. toLua(key, callbacks, 0) .. "] = " .. toLua(child, callbacks, depth + 1, codeCallbacks) .. ",")
	end
	table.insert(lines, string.rep("\t", depth) .. "}")
	return table.concat(lines, "\n")
end

function layer:Create(editor, source, options)
	options = options or {}
	local session = setmetatable({}, {__index = self})
	session.editor = editor
	session.callbacks = {}
	session.callbackValues = {}
	session.codeCallbacks = {originals = session.callbackValues}
	session.baseExpression = options.baseExpression

	local function collect(value, path)
		for key, child in pairs(value) do
			local childPath = path .. "[" .. toLua(key, {}, 0) .. "]"
			if isfunction(child) then
				session.callbacks[child] = childPath
				session.callbackValues[childPath] = child
			elseif istable(child) and not IsColor(child) and not isvector(child) and not isangle(child) then
				collect(child, childPath)
			end
		end
	end
	collect(source, "base")
	surface.CreateFont("SceneEditorCode", {font = "Consolas", size = yscale(16), weight = 400})
	return session
end

function layer:Encode(value)
	assert(isfunction(value), "Invalid value type")
	local edited = self.codeCallbacks[value]
	if edited then return {kind = "code", value = edited.source, base = edited.base} end
	return {kind = "callback", value = assert(self.callbacks[value], "Unknown scene callback")}
end

function layer:Decode(data)
	local kind, value = data.kind, data.value
	if kind == "callback" then return assert(self.callbackValues[value], "Unknown scene callback") end
	assert(kind == "code", "Invalid value type")
	local original = data.base and assert(self.callbackValues[data.base], "Unknown scene callback")
	local compiled, values, names = callbackFactory(value, original)
	assert(compiled, values)
	local callback = compiled()(unpack(values, 1, #names))
	assert(isfunction(callback), "Invalid callback")
	self.codeCallbacks[callback] = {source = value, base = data.base}
	return callback
end

function layer:Export()
	local prefix = self.baseExpression and "local base = assert(" .. self.baseExpression .. ")\n" or ""
	return prefix .. "return " .. toLua(self.editor.draft, self.baseExpression and self.callbacks or {}, 0, self.codeCallbacks) .. "\n"
end

function layer:CanInspect(target, key, value, descriptor)
	return isfunction(value) or descriptor ~= nil and not not descriptor.callback
end

function layer:GetCallbackSource(callback)
	if not isfunction(callback) then return end
	local edited = self.codeCallbacks[callback]
	if edited then return edited.source end
	return callbackSource(callback)
end

function layer:ApplyCallback(target, key, source)
	local editor = self.editor
	local old = target[key]
	local previous = self.codeCallbacks[old]
	local base = previous and previous.base or self.callbacks[old]
	local original = base and self.callbackValues[base]
	local compiled, values, names = callbackFactory(source, original)
	if not compiled then return false, values end
	local ok, callback = pcall(function() return compiled()(unpack(values, 1, #names)) end)
	if not ok or not isfunction(callback) then return false, tostring(callback) end
	self.codeCallbacks[callback] = {source = source, base = base}
	local accepted, previewOK = editor:Commit(target, key, callback, true)
	if not accepted then
		self.codeCallbacks[callback] = nil
		return false, previewOK
	end

	if not previewOK then
		local message = editor.status:GetText()
		target[key] = old
		table.remove(editor.history)
		self.codeCallbacks[callback] = nil
		editor:Rebuild()
		return false, message
	end
	return true, "Applied"
end

function layer:AddField(parent, target, key, source, fill)
	local editor = self.editor
	local container = parent:Add("EditablePanel")
	container.sceneTarget, container.sceneKey = target, key
	container:Dock(fill and FILL or TOP)
	if not fill then container:SetTall(yscale(260)) end
	container:DockMargin(SmallMargin, 0, SmallMargin, SmallMargin)

	local actions = container:Add("EditablePanel")
	actions:Dock(BOTTOM)
	actions:SetTall(yscale(32))
	local status = container:Add("NxLabel")
	status:Dock(BOTTOM)
	status:SetTall(yscale(42))
	status:SetWrap(true)
	status:SetText("Changes run clientside only after Apply.")
	local field = container:Add("NxTextEntry")
	field:Dock(FILL)
	field.Input:SetMultiline(true)
	field.Input:SetFont("SceneEditorCode")
	local code, message = source, nil
	if not code then code, message = self:GetCallbackSource(target[key]) end
	field.Input:SetText(code or "function(...)\n\t\nend")
	if message then status:SetText(message) end
	container.CodeInput = field.Input

	for _, action in ipairs(fill and {"Check", "Apply"} or {"Check", "Apply", "Expand"}) do
		local button = actions:Add("NxButton")
		button:Dock(LEFT)
		button:SetText(action)
		button:SizeToContentsX(yscale(16))
		button.DoClick = function()
			local text = field.Input:GetValue()
			if action == "Expand" then
				self:CloseEditor()
				local window = vgui.Create("NxGenericFrame", editor)
				self.codeWindow = window
				window:AddTitle("Lua: " .. tostring(key))
				window:SetSizeClamped(yscale(1000), yscale(700))
				local expanded = self:AddField(window, target, key, text, true)
				expanded.CodeInput.OnChange = function(input)
					if IsValid(field.Input) then field.Input:SetText(input:GetValue()) end
				end
				return
			end

			local ok, result
			if action == "Apply" then
				ok, result = self:ApplyCallback(target, key, text)
			else
				local old = target[key]
				local edited = self.codeCallbacks[old]
				local base = edited and edited.base or self.callbacks[old]
				ok, result = callbackFactory(text, base and self.callbackValues[base])
				if ok then result = "Syntax OK (not executed)" end
			end
			status:SetText(tostring(result))
			status:SetTextColor(ok and Color(110, 210, 150) or Color(255, 110, 110))
		end
	end
	return container
end

function layer:CloseEditor()
	if IsValid(self.codeWindow) then self.codeWindow:Remove() end
	self.codeWindow = nil
end

function layer:Remove()
	self:CloseEditor()
	self.editor = nil
end

return layer

