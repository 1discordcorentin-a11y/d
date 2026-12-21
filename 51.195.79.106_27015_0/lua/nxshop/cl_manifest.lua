-- oink.industries
-- lua source: lua/nxshop/cl_manifest.lua
nxshop.priceManifest = nxshop.priceManifest or {}

local received = false
net.Receive("NxShopManifest", function(len)
	print("Downloaded manifest!")
	nxshop.priceManifest = net.ReadTable()

	received = true
end)

if hook.GetTable().InitPostEntity.NxShopManifest then
	net.Start("NxShopManifest")
	net.SendToServer()
end

hook.Add("InitPostEntity", "NxShopManifest", function()
	net.Start("NxShopManifest")
	net.SendToServer()
end)

timer.Simple(30, function()
	if not received then
		print("Requesting manifest again")

		net.Start("NxShopManifest")
		net.SendToServer()
	end
end)

