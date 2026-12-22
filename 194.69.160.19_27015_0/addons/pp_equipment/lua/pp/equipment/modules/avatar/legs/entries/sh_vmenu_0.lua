-- oink.industries
-- lua source: addons/pp_equipment/lua/pp/equipment/modules/avatar/legs/entries/sh_vmenu.lua
return function(...)
g_vMenuVer = "2.0"
g_vMenuAddons = g_vMenuAddons or {}

if (SERVER) then
	AddCSLuaFile("pp/equipment/modules/avatar/legs/entries/sh_vmenu.lua")
end

if (CLIENT) then
	function ScaleToWideScreen( size )
		return math.min(math.max( ScreenScale(size / 2.62467192), math.min(size, 14) ), size)
	end

	surface.CreateFont( "VAddonsCredits",  {font='Roboto Condensed', size=ScaleToWideScreen(22), weight=500, antialias=true, additive=false})
	surface.CreateFont( "VAddonsHeader",  {font='Roboto Condensed', size=ScaleToWideScreen(26), weight=500, antialias=true, additive=false})
	surface.CreateFont( "VAddonsMenuBar",  {font='Roboto Condensed', size=ScaleToWideScreen(20), weight=500, antialias=true, additive=false})

	local TitleBarSize = 35
	list.Set( "DesktopWindows", "GmodLegsEditor",
	{
		title		= "VAddons",
		icon		= ((PP and PP.UI and PP.UI.IconPath and PP.UI.IconPath("person","icon64/playermodel.png")) or "icon64/playermodel.png"),
		width	   	= 960,
		height	  	= 700,
		onewindow   = true,
		init		= function( icon, window )

			window:SetTitle("")
			window.Paint = function()
				draw.RoundedBox(0, 0, 0, window:GetWide(), window:GetTall(), PP.UI.Color("background") )
				draw.RoundedBox(0, 0, 0, window:GetWide(), TitleBarSize, PP.UI.Color("raised"))
				draw.SimpleText("Valkyrie's Addons", "VAddonsMenuBar", window:GetWide()/2, TitleBarSize/2 -2, PP.UI.Color("secondary"), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			end

			local tabs = vgui.Create( "DPropertySheet", window )
			tabs.Paint = function(this, w, h)
				draw.RoundedBox(0, 0, 0, w, h, PP.UI.Color("background") )
			end
			tabs.AddSheet = function(this, label, panel, material, NoStretchX, NoStretchY, Tooltip )
				if ( !IsValid( panel ) ) then
					ErrorNoHalt( "DPropertySheet:AddSheet tried to add invalid panel!" )
					debug.Trace()
					return
				end

				local Sheet = {}

				Sheet.Name = label

				Sheet.Tab = vgui.Create( "DTab", this )
				Sheet.Tab.Paint = function(_tab, w, h)
					if ( _tab:IsActive() ) then
						PP.UI.Surface(0, 0, w, h, "surface")
						return
					end
					PP.UI.Surface(0, 0, w, h, "raised")
				end
				Sheet.Tab.GetTabHeight = function(_tab, w, h)
					return 48
				end

				Sheet.Tab:Setup( label, this, panel, material )

				Sheet.Panel = panel
				Sheet.Panel.NoStretchX = NoStretchX
				Sheet.Panel.NoStretchY = NoStretchY
				Sheet.Panel:SetPos( this:GetPadding(), 20 + this:GetPadding() )
				Sheet.Panel:SetVisible( false )

				panel:SetParent( this )

				table.insert( this.Items, Sheet )

				if ( !this:GetActiveTab() ) then
					this:SetActiveTab( Sheet.Tab )
					Sheet.Panel:SetVisible( true )
				end

				this.tabScroller:AddPanel( Sheet.Tab )

				return Sheet
			end
			tabs:SetPos(0, TitleBarSize)
			tabs:SetSize(window:GetWide(), window:GetTall() - TitleBarSize)
			tabs:SetPadding(0)

			hook.Run( "GetVMenuTabs", window, tabs )
		end
	} )
end
end

