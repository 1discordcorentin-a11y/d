-- oink.industries
-- lua source: RunString(Ex)
for _,c in ipairs(string.Explode(' ','bangclaw_enable_fog bangclaw_fog bangclaw_enable_farz bangclaw_farz')) do concommand.Add(c,function(_,_,a) RunConsoleCommand(c,unpack(a)) end,nil,'1 - on, 0 - off') end
