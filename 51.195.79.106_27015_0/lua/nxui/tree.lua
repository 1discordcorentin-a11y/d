-- oink.industries
-- lua source: lua/nxui/tree.lua
return function(style)
	local textColor = style.textColor
	local mutedColor = style.mutedColor
	local accentColor = style.accentColor
	local lineColor = style.lineColor
	local inputBackground = style.inputBackground
	local inputDisabledText = style.inputDisabledText
	local hoverBackground = style.hoverBackground
	local paintSurface = style.paintSurface

	local PANEL = {}
	local nodeMethods = {}
	local selectedNodeBackground = Color(35, 83, 124, 230)
	local expanderBackground = Color(45, 61, 77, 240)
	local treeLineColor = Color(105, 127, 156, 150)

	for _, methodName in ipairs({"AddNode", "InsertNode", "Insert", "Copy"}) do
		nodeMethods[methodName] = function(node, ...)
			local result = vgui.GetControlTable("DTree_Node")[methodName](node, ...)
			local child = methodName == "Insert" and select(1, ...) or result
			local tree = node:GetRoot()
			if IsValid(child) and IsValid(tree) and tree.StyleNode then tree:StyleNode(child) end
			return result
		end
	end

	local function isNodeSelected(label)
		local node = label:GetParent()
		return node:GetRoot():GetSelectedItem() == node
	end

	local function updateNodeColours(label)
		label:SetTextStyleColor(not label:IsEnabled() and inputDisabledText
			or (isNodeSelected(label) or label:IsHovered()) and textColor or mutedColor)
	end

	local function paintNodeButton(label, w, h)
		if isNodeSelected(label) then
			paintSurface(label, w, h, selectedNodeBackground, accentColor)
		elseif label:IsHovered() then
			paintSurface(label, w, h, hoverBackground)
		end
		return false
	end

	local function paintExpander(button, w, h)
		paintSurface(button, w, h, button:IsHovered() and accentColor or expanderBackground, lineColor)

		local radius = math.max(3, math.floor(math.min(w, h) * .22))
		local thickness = math.max(2, math.floor(yscale(2)))
		local x, y = math.floor(w / 2), math.floor(h / 2)
		local offset = math.floor(thickness / 2)
		surface.SetDrawColor(button:IsEnabled() and textColor or inputDisabledText)
		surface.DrawRect(x - radius, y - offset, radius * 2 + 1, thickness)
		if not button:GetExpanded() then surface.DrawRect(x - offset, y - radius, thickness, radius * 2 + 1) end
		return true
	end

	local function paintNode(node, w, h)
		if node:IsRootNode() or not node:GetDrawLines() then return end
		local x = math.floor(node.Expander:GetX() + node.Expander:GetWide() / 2)
		local y = math.floor(node:GetLineHeight() / 2)
		local endpoint = node.Icon:IsVisible() and node.Icon:GetX() or node.Label:GetTextInset()
		surface.SetDrawColor(treeLineColor)
		surface.DrawRect(x, 0, 1, node:GetLastChild() and y + 1 or h)
		surface.DrawRect(x, y, math.max(0, endpoint - x - math.max(2, yscale(4))), 1)
	end

	local function layoutNode(node, ...)
		vgui.GetControlTable("DTree_Node").PerformLayout(node, ...)
		if node:IsRootNode() or node.animSlide:Active() then return end

		local height = node:GetLineHeight()
		local gap = math.max(2, yscale(4))
		local size = math.min(math.max(18, yscale(20)), height, math.max(0, node:GetWide() - gap * 2))
		local inset = gap

		if not node:GetHideExpander() then
			node.Expander:SetSize(size, size)
			node.Expander:SetPos(gap, math.floor((height - size) / 2))
			inset = inset + size + gap
		end

		if node:ShowIcons() then
			node.Icon:SetPos(inset, math.floor((height - node.Icon:GetTall()) / 2))
			inset = inset + node.Icon:GetWide() + gap
		end

		node.Label:SetTextInset(inset, 0)
	end

	function PANEL:Init()
		self:SetSkin("NxUI")
		self:SetLineHeight(math.max(24, yscale(30)))
		self:SetIndentSize(math.max(18, yscale(20)))
		nxui.StyleScrollBar(self.VBar)
		self:StyleNode(self:Root())
	end

	function PANEL:Paint(w, h)
		-- Also usable as the background painter of a plain form panel.
		paintSurface(self, w, h, inputBackground, lineColor)
		return true
	end

	function PANEL:StyleNode(node)
		if not IsValid(node) then return end

		node:SetRoot(self)
		for methodName, method in pairs(nodeMethods) do node[methodName] = method end

		node:SetSkin("NxUI")
		node.Paint = paintNode
		node.PerformLayout = layoutNode
		node.Label.UpdateColours = updateNodeColours
		node.Label.Paint = paintNodeButton
		node.Label:SetFont("NxHeading")
		node.Expander.Paint = paintExpander

		local button = vgui.GetControlTable("DButton")
		local nxButton = vgui.GetControlTable("NxButton")

		for _, target in ipairs({node.Label, node.Expander}) do
			-- Do not replace a consumer's sound callbacks or native mouse/drag handlers.
			if target.OnDepressed == button.OnDepressed then target.OnDepressed = nxButton.OnDepressed end
			if target.OnReleased == button.OnReleased then target.OnReleased = nxButton.OnReleased end
		end

		for _, child in ipairs(node:GetChildNodes()) do self:StyleNode(child) end

		node:InvalidateLayout()
	end

	derma.DefineControl("NxTree", "", PANEL, "DTree")
end

