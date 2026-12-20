-- oink.industries
-- lua source: addons/cloud-gaming/lua/cloud-gaming-shit/plugins/billboard/sh_load.lua
Billboards = Billboards or {}

Billboards.Images = {
	"https://cloud-files.co.uk/billboards/tgt-billboard.png",
	"https://cloud-files.co.uk/billboards/africa-billboard.png",
}

Billboards.Locations = {
	{Vector(-2659.625, -2430.09375, 114.53125), Angle(0, 90, 0), Billboards.Images},
	{Vector(2667.056396, -528.03125, 98.683136), Angle(0, 270, 0), Billboards.Images},
}

if SERVER then
	local spawned = {}

	function Billboards.GetSpawned()
		return spawned
	end

	local function SpawnBillboard(pos, ang, images)
		local ent = ents.Create("cg_billboard")
		if not IsValid(ent) then return end

		ent:SetPos(pos)
		ent:SetAngles(ang)
		ent:SetImage(table.concat(images, "|"))
		ent:Spawn()
		ent:Activate()

		table.insert(spawned, ent)
	end

	hook.Add("InitPostEntity", "Cloud.Billboards.Spawn", function()
		for _, location in ipairs(Billboards.Locations) do
			SpawnBillboard(location[1], location[2], location[3])
		end
	end)
end

