-- oink.industries
-- lua source: addons/ulib/lua/ulib/client/commands.lua













function ULib.redirect(ply,command,argv)
local totalArgv=table.Add(ULib.explode(" ",command),argv)
RunConsoleCommand("_u",unpack(totalArgv))
end
