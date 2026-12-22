-- oink.industries
-- lua source: addons/battlepass/lua/battlepass/utilities/sh_mcrafts.lua
function BATTLEPASS.GetMCraftsItem(name)
	for id, data in ipairs(MCrafts.lists) do
		if data.name == name then
			return data.uid, data
		end
	end

	return nil
end
