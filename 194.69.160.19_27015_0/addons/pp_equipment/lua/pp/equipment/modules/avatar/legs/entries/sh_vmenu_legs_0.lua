-- oink.industries
-- lua source: addons/pp_equipment/lua/pp/equipment/modules/avatar/legs/entries/sh_vmenu_legs.lua
return function(...)
if (SERVER) then
	AddCSLuaFile("pp/equipment/modules/avatar/legs/entries/sh_vmenu_legs.lua")
end

if (CLIENT) then
	local function AddText(font, color, text)
		local label = vgui.Create("DLabel", g_GMLOptions)
		label:Dock( TOP )
		label:SetFont(font)
		label:SetText(text)
		label:SetTextColor(color)
		label:SizeToContents()

		return label
	end

	local function AddOptions( text, cvar )
		local option = vgui.Create("DCheckBoxLabel", g_GMLOptions)
		option:SetText(text)
		option:SetTextColor(PP.UI.Color("text"))
		option:SetConVar( cvar )
		option:Dock( TOP )
		option:DockMargin(30, 0, 0, 0)
		option:SizeToContents()

		return label
	end

	local function AddHeader( text )
		AddText("VAddonsHeader", PP.UI.Color("text"), text):DockMargin(12, 0, 0, 0)
	end

	hook.Add( "GetVMenuTabs", "GMLTabs", function(parent, tabs)
		g_GMLOptions = vgui.Create( "DScrollPanel", parent )
		g_GMLOptions.Paint = function(this, w, h)
			PP.UI.Surface(0, 0, w, h, "surface")
		end

		AddHeader(string.format("\nNouveautés de Gmod Legs %s", g_LegsVer))
		AddText("VAddonsCredits", PP.UI.Color("text"), g_LegsLog):DockMargin(30, 0, 0, 0)

		AddHeader("Affichage")
		AddOptions( "Afficher mes jambes en première personne", "cl_legs" )
		AddOptions( "Afficher mes jambes dans les véhicules", "cl_vehlegs" )

		AddHeader("\nCrédits")
		AddText("VAddonsCredits", PP.UI.Color("text"), "Valkyrie\n\tblackops7799"):DockMargin(30, 0, 0, 0)

		local ppSheet=tabs:AddSheet(string.format("Gmod Legs %s", g_LegsVer), g_GMLOptions, "icon16/user.png")
        if ppSheet and IsValid(ppSheet.Tab) and IsValid(ppSheet.Tab.Image) then PP.UI.SetControlIcon(ppSheet.Tab.Image,"person","icon16/user.png",ppSheet.Tab:GetTextColor()) end
	end)
end
end

