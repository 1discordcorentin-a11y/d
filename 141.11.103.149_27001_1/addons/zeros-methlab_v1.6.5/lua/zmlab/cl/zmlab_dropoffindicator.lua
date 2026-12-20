-- oink.industries
-- lua source: addons/zeros-methlab_v1.6.5/lua/zmlab/cl/zmlab_dropoffindicator.lua
/*
    Addon id: be62fefd-7d41-4d1b-93e3-68f56df7d547
    Version: v1.6.5 (stable)
*/

if not CLIENT then return end
zmlab = zmlab or {}
zmlab.f = zmlab.f or {}

zmlab.DropOffIndicators = zmlab.DropOffIndicators or {}

net.Receive("zmlab_AddDropOffHint", function()
	local dropoffPos = net.ReadVector()
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 7d0e679eb416257b201fd5716db621a352e314e9d80199ccad980b86e54397c6

	table.insert(zmlab.DropOffIndicators, {
		pos = dropoffPos,
		created = CurTime()
	})

	timer.Simple(zmlab.config.DropOffPoint.DeliverTime, function()
		if zmlab.DropOffIndicators[1] then
			table.remove(zmlab.DropOffIndicators, 1)
		end
	end)
end)
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 628f78fcb4e5dec381ddaf6b2260e358ff7d1f5d3493db30db7a8bb66ae5dd7e

net.Receive("zmlab_RemoveDropOffHint", function()
	if zmlab.DropOffIndicators[1] then
		table.remove(zmlab.DropOffIndicators, 1)
	end
end)

function zmlab.f.methdropoff_indicator2d()
	local ply = LocalPlayer()
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561199210590857

	if IsValid(ply) and ply:Alive() then
		for k, v in pairs(zmlab.DropOffIndicators) do
			local pos = v.pos:ToScreen()
			local time = math.Round((v.created + zmlab.config.DropOffPoint.DeliverTime) - CurTime())
			local text = zmlab.language.dropoffpoint_title
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561199210590864

			if zmlab.f.InDistance(ply:GetPos(), v.pos, 100) then return end

			surface.SetDrawColor(zmlab.default_colors["CircleColor"])
			draw.NoTexture()
			zmlab.f.draw_Circle( pos.x, pos.y, 45, 25)
			draw.DrawText("Time: " .. time, "zmlab_font5", pos.x, pos.y + 5, zmlab.default_colors["TextColor"], TEXT_ALIGN_CENTER)
			draw.DrawText(text, "zmlab_font5", pos.x, pos.y - 10, zmlab.default_colors["TextColor"], TEXT_ALIGN_CENTER)
		end
	end
end

hook.Add("HUDPaint", "a_zmlab_methdropoff_indicator2d", zmlab.f.methdropoff_indicator2d)
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- f6244d299fb5b9238406aecb708c65decf8a9547f8074bf76fd4ec2ecf678467

