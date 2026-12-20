-- oink.industries
-- lua source: addons/roasts-tokens/lua/roasts-tokens/plugins/weapon_skins/cl_verify.lua
local patterns = {'\\', '/'}
local function RemoveSlashes(str)
	for k, v in pairs(patterns) do
		str = string.Replace(str, v, '')
	end
	return str:lower()
end

net.Receive('Skins.Verify', function()
	local wep = net.ReadEntity()
	local vm = net.ReadEntity()
	local tbl = net.ReadTable()
	local textures = net.ReadTable()

	local mats = SH_EASYSKINS.GetModelMaterials(vm)

	for k, v in pairs(mats) do
		local vtf_path = 'materials/' .. v .. '.vtf'
		local vmt_path = 'materials/' .. v .. '.vmt'

		if tbl[vtf_path] then
			local x = file.Read(vtf_path, 'GAME')
			if x then
				if util.CRC(x) != tbl[vtf_path] then
					LocalPlayer().CLSkinsDetected = true
					wep.__skinSet = false

					net.Start('Skins.Verify')
					net.SendToServer()
				end
			end
		end

		local material = Material(v):GetString('$baseTexture')

		if !material then continue end

		local cl_mat = RemoveSlashes(material) 
		local sv_mat = textures[v] && RemoveSlashes(textures[v])
		if !textures[v] || cl_mat != sv_mat then
			print(sv_mat, cl_mat)
			LocalPlayer().CLSkinsDetected = true
			wep.__skinSet = false

			net.Start('Skins.Verify')
			net.SendToServer()
		end
	end
end)
