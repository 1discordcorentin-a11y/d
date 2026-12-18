-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/core/smallscripts/test_cl.lua
-- [fastrp] убраны таймер cl_interp и выставление графических/многопоточных квар игроку при заходе (оригинал в /root/fastrp-orig)

hook.Add( "ChatText", "asdqwe", function( index, name, text, typ )
    if  typ == "joinleave" then return true end
    if  typ == "namechange" then return true end
end )

properties.Add( "copyid", {
	MenuLabel = "Скопировать STEAMID",
	Order = 1101,
	MenuIcon = "icon16/page_copy.png",

	Filter = function( self, ent, ply )
		if (ent:IsPlayer()) then return true end
		return false
	end,
	Action = function( self, ent )
		SetClipboardText(ent:SteamID())
	end
})




--[[

local frame = vgui.Create("DFrame")
frame:SetSize(ScrW(), ScrH() )
frame:SetTitle("HTML Example!")
frame:Center()
frame:MakePopup()
function frame:Paint( w, h )
    --draw.RoundedBox( 8, 0, 0, w, h, Color( 0, 0, 0 ) )
end 
local html = vgui.Create("DHTML", frame)
html:Dock(FILL)
html:OpenURL("")
]]
