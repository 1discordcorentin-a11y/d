-- oink.industries
-- lua source: addons/script_dev/lua/autorun/cl_getinfo.lua
concommand.Add('get_info', function(pl)
    local prop = pl:GetEyeTrace().Entity
    if IsValid(prop) then
        pl:PrintMessage(HUD_PRINTCONSOLE, prop:GetClass())
        pl:PrintMessage(HUD_PRINTCONSOLE, 'mdl = \''..prop:GetModel()..'\',')
        pl:PrintMessage(HUD_PRINTCONSOLE, 'pos = Vector('..string.gsub(tostring(prop:GetPos()), ' ', ', ')..'),')
        pl:PrintMessage(HUD_PRINTCONSOLE, 'ang = Angle('..string.gsub(tostring(prop:GetAngles()), ' ', ', ')..'),')
        pl:PrintMessage(HUD_PRINTCONSOLE, 'mat = \'' .. prop:GetMaterial() .. '\',')
    end
end)
