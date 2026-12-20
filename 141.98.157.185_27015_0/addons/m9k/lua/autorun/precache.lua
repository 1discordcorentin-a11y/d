-- oink.industries
-- lua source: addons/m9k/lua/autorun/precache.lua
hook.Add("InitPostEntity", "Precache.Weapons", function()
	for k, v in pairs(weapons.GetList()) do
		if v.WorldModel && v.WorldModel != "" then
			util.PrecacheModel(v.WorldModel)
		end
		if v.ViewModel && v.ViewModel != "" then
			util.PrecacheModel(v.ViewModel)
		end
		if v.Primary && v.Primary.Sound && v.Primary.Sound != "" then
			util.PrecacheSound(v.Primary.Sound)
		end
	end
end)
