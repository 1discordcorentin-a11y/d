-- oink.industries
-- lua source: addons/oneshot_ui_skin/lua/autorun/dermaskin_oneshot.lua
if SERVER then 
    AddCSLuaFile( "skins/oneshot.lua" ) 
else
    hook.Add( "Initialize", "DermaSkin.DedJoNeon", function()
        include( "skins/oneshot.lua" )
    end )

    hook.Add( "ForceDermaSkin", "DermaSkin.DedJoNeon", function()
        return "oneshot"
    end )
end
