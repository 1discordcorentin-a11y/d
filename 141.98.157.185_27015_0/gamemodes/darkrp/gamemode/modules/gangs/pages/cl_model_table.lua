-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/gangs/pages/cl_model_table.lua
local PANEL = {}

function PANEL:Init()
	self:SetSkin("material_dark")
	self.table = vgui.Create("dank_ui.item_table", self)
	self.models = {}
	self.hoverTip = vgui.Create("DPanel")
	self.hoverTip:SetVisible(false)
	self.hoverTip.Paint = function(s, w, h)
		draw.RoundedBox(0, 0, 0, w, h, DankUI.Panel)
		surface.SetDrawColor(DankUI.Outline)
		surface.DrawOutlinedRect(0, 0, w, h)
	end
end

function PANEL:OnRemove()
	if IsValid(self.hoverTip) then
		self.hoverTip:Remove()
	end
end

local function bindHoverTip(panel, tip, desc, onEnter, onExit)
	if !desc or desc == "" then
		if onEnter then
			panel.OnCursorEntered = onEnter
		end
		if onExit then
			panel.OnCursorExited = onExit
		end
		return
	end

	panel.OnCursorEntered = function()
		if onEnter then onEnter() end
		if !IsValid(tip) then return end
		tip:SetVisible(true)
		local wrap = DankUI.WordWrap("dank_ui.small", desc, 200)
		if IsValid(tip.desc) then
			tip.desc:Remove()
		end
		tip.desc = DankUI.CreateLabel(tip, table.concat(wrap, "\n"), "dank_ui.small")
		tip:SetSkin("material_dark")
		tip:MakePopup()
		tip:SetSize(tip.desc:GetWide() + 10, tip.desc:GetTall() + 10)
		tip.desc:SetPos(5, 5)
		local x, y = gui.MousePos()
		tip:SetPos(x, y - tip:GetTall())
	end
	panel.OnCursorMoved = function()
		if !IsValid(tip) then return end
		local x, y = gui.MousePos()
		tip:SetPos(x, y - tip:GetTall())
	end
	panel.OnCursorExited = function()
		if onExit then onExit() end
		if IsValid(tip) then
			tip:SetVisible(false)
		end
	end
end

function PANEL:SetRowHeight(height)
	self.table:SetRowHeight(height)
	self:PerformLayout()
end

function PANEL:SetItemsPerRow(num)
	self.table:SetItemsPerRow(num)
end

function PANEL:Finish()
	self.table:AddItems(self.models)
end

function PANEL:AddModel(mdl, do_click, text, desc)
	local bg = vgui.Create("DPanel", self.table)
	bg:SetSize(self:GetWide() / self.table.items_per_row, self.table.height)
	bg:SetCursor("hand")
	if do_click then
		bg.OnMousePressed = do_click
	end
	if text then
		local txt = DankUI.CreateLabel(bg, text, "dank_ui.20")
		txt:SetPos(5, bg:GetTall() - txt:GetTall())
		txt:SetMouseInputEnabled(false)
	end
	local item = vgui.Create("DModelPanel", bg)
	item:SetSize(bg:GetSize())
	item:SetModel(mdl)
	item:SetMouseInputEnabled(false)
	local shouldRoate = false
	local function newLayoutFunc(s, ent)
		if shouldRoate then
			local z = ent:GetAngles().z + 0.35
			ent:SetAngles(Angle( 0, 0, z ))
		end
	end
	bindHoverTip(bg, self.hoverTip, desc, function()
		shouldRoate = true
	end, function()
		shouldRoate = false
	end)
	
	local min, max = item.Entity:GetRenderBounds()

	item:SetCamPos( Vector( 0.55, 0.55, 0.55 ) * min:Distance( max ) )
	item:SetLookAt( ( min + max ) / 2 )

	item.LayoutEntity = newLayoutFunc
	table.insert(self.models, bg)
	return item, bg
end

function PANEL:PerformLayout(w, h)
	self.table:SetSize(w, h)
end
vgui.Register("dank_ui.model_table", PANEL, "DPanel")
