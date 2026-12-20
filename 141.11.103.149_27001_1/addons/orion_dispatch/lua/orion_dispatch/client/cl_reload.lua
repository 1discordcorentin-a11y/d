-- oink.industries
-- lua source: addons/orion_dispatch/lua/orion_dispatch/client/cl_reload.lua
-- Orion Dispatch - Client-side reload handler

local BASE_PATH = "orion_dispatch"

net.Receive("OrionDispatch_ClientReload", function()
	local clFiles = file.Find(BASE_PATH .. "/client/*.lua", "LUA")
	for _, f in ipairs(clFiles) do
		if f ~= "cl_reload.lua" then
			include(BASE_PATH .. "/client/" .. f)
		end
	end

	-- Reset cache icônes pour forcer le rechargement au prochain !911
	if OrionDispatch._resetIconCache then OrionDispatch._resetIconCache() end
	for _, cat in ipairs(OrionDispatch.Config.Categories) do
		if cat.icon then
			local mat = Material(cat.icon .. ".png", "noclamp smooth")
			if mat:IsError() then
				print(OrionDispatch.Prefix .. " [WARN] Icône introuvable: " .. cat.icon .. ".png")
			else
				print(OrionDispatch.Prefix .. " [OK] Icône chargée: " .. cat.icon .. ".png")
			end
		end
	end

	chat.AddText(Color(100, 200, 255), OrionDispatch.Prefix .. " Client reloaded.")
end)

