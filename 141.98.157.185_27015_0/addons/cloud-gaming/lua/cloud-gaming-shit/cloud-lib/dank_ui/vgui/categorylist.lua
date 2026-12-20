-- oink.industries
-- lua source: addons/cloud-gaming/lua/cloud-gaming-shit/cloud-lib/dank_ui/vgui/categorylist.lua
local PANEL = {}

function PANEL:Init()
	self.Scroll = vgui.Create("dank_ui.scroll", self)
	//self.Scroll:GetCanvas():DockPadding( 2, 2, 2, 2 )
end

function PANEL:Think(w, h)
	self:InvalidateLayout()
	self:InvalidateParent()
end

function PANEL:Add( name )

	local Category = vgui.Create( "DCollapsibleCategory", self )
	Category:SetLabel( name )
	Category:SetList( self )
	self.Scroll:AddItem(Category)
	self.Scroll:InvalidateLayout()

	return Category

end

function PANEL:PerformLayout(w, h)
	self.Scroll:SetSize(w, h)
	self.Scroll:PerformLayout()
end

function PANEL:Paint( w, h )

	derma.SkinHook( "Paint", "CategoryList", self, w, h )
	return false

end

function PANEL:UnselectAll()

	for k, v in pairs( self:GetChildren() ) do

		if ( v.UnselectAll ) then
			v:UnselectAll()
		end

	end

end
vgui.Register('dank_ui.categorylist', PANEL, 'Panel')
