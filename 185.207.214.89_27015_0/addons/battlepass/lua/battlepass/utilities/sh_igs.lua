-- oink.industries
-- lua source: addons/battlepass/lua/battlepass/utilities/sh_igs.lua
function BATTLEPASS.GetIGSItem(name)
	for id, data in ipairs(IGS.GetItems()) do
		if data.uid == name then
			return id, data
		end
	end

	return nil
end
