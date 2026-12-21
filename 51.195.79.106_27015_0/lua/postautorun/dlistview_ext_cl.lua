-- oink.industries
-- lua source: lua/postautorun/dlistview_ext_cl.lua
local DListView = vgui.GetControlTable("DListView")

function DListView:CalcWidth(add)
	add = add or 0
	surface.SetFont("DermaDefault")
	local sizes = {}
	local sum = 0
	for k, col in ipairs(self.Columns) do
		sizes[k] = surface.GetTextSize(col.Header:GetText()) + 8 + add
		for _, line in ipairs(self.Sorted) do
			local text = line.Columns[k]:GetText()
			local size = surface.GetTextSize(text) + line.Columns[k]:GetTextInset() * 2 + 1 + add
			sizes[k] = math.max(sizes[k], size)
		end
		sum = sum + sizes[k]
	end
	return sum, sizes
end

function DListView:AutoSize1() -- стратегия: уменьшать все колонки + ограничение что никакая колонка не может быть x10 больше чем другая колонка
	local sum, sizes = self:CalcWidth()

	local target = self.pnlCanvas:GetWide()

	local min = math.huge
	for k, v in ipairs(sizes) do
		min = math.min(min, v)
	end
	for k, v in ipairs(sizes) do
		sizes[k] = math.min(v, min * 9)
	end

	local sum = 0
	for k, v in ipairs(sizes) do
		sum = sum + v
	end

	local mul = target / sum
	if limit then
		mul = math.min(mul, 1)
	end

	for k, col in ipairs(self.Columns) do
		col:SetWidth(sizes[k] * mul)
	end

	return sum
end

function DListView:AutoSize() -- стратегия: уменьшать колонку которая сейчас наибольшая
	local sum, sizes = self:CalcWidth()
	if #sizes == 0 then return 0 end

	local target = self.pnlCanvas:GetWide()

	while sum > target do
		local max1 = 0
		for k, v in ipairs(sizes) do
			max1 = math.max(max1, v)
		end

		local n = 0
		for k, v in ipairs(sizes) do
			if v == max1 then
				n = n + 1
			end
		end

		local max2 = 0
		for k, v in ipairs(sizes) do
			if v ~= max1 then
				max2 = math.max(max2, v)
			end
		end

		local newsize = math.max(math.floor(max1 - (sum - target) / n), max2)

		for k, v in ipairs(sizes) do
			if v == max1 then
				sizes[k] = newsize
			end
		end

		sum = 0
		for k, v in ipairs(sizes) do
			sum = sum + v
		end
	end

	if sum < target then
		local mul = target / sum
		sum = 0
		for k, v in ipairs(sizes) do
			sizes[k] = math.floor(v * mul)
			sum = sum + sizes[k]
		end

		-- local add = math.floor((target - sum) / #sizes)
		-- sum = 0
		-- for k, v in ipairs(sizes) do
		-- 	sizes[k] = v + add
		-- 	sum = sum + sizes[k]
		-- end

		while sum < target do
			local v, k = table.iRandom(sizes)
			sizes[k] = v + 1
			sum = sum + 1
		end
	end

	for k, col in ipairs(self.Columns) do
		col:SetWidth(sizes[k])
	end

	return sum
end

function DListView:SetAutoSize(state)
	self._PerformLayout = self._PerformLayout or self.PerformLayout
	if state then
		local cursize
		function self:PerformLayout()
			self:_PerformLayout()

			local w = self.pnlCanvas:GetWide()
			if w ~= cursize then
				cursize = w
				self:AutoSize()
			end
		end
	else
		self.PerformLayout = self._PerformLayout
	end
end

function DListView:AddLineSmart(data)
	local line = {}
	local lineValues = {}
	for k, col in ipairs(self.Columns) do
		line[k] = data[col.Header:GetText()]
		if istable(line[k]) then
			lineValues[k] = line[k][2]
			line[k] = line[k][1]
		end
		line[k] = line[k] or ""
	end
	line = self:AddLine(unpack(line))
	for k, v in pairs(lineValues) do
		line.Columns[k].Value = v
	end
	return line
end


local DListView_Line = vgui.GetControlTable("DListView_Line")

function DListView_Line:SetValueSmart(name, value)
	for n, col in ipairs(self:GetListView().Columns) do
		if col.Header:GetText() == name then
			self:SetValue(n, value)
			break
		end
	end
end

function DListView_Line:GetValueSmart(name)
	for n, col in ipairs(self:GetListView().Columns) do
		if col.Header:GetText() == name then
			return self:GetValue(n)
		end
	end
end

