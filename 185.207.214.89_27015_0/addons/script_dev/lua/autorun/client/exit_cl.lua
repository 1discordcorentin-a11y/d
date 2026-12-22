-- oink.industries
-- lua source: addons/script_dev/lua/autorun/client/exit_cl.lua
hook.Add('ChatText', function(plInd, plName, Text, Type)
	if (Type == 'joinleave') then return true end
	if (Type == 'namechange') then return true end
end)
