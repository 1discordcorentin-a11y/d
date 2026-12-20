-- oink.industries
-- lua source: addons/addons_misc/lua/zevent/loot/cl_loot.lua
/*
    Addon id: 5d8b797b-05d3-45b1-9efb-d4bfab61cce1
    Version: v3.4.5 (stable)
*/

zpn = zpn or {}
zpn.Loot = zpn.Loot or {}
zpn.Loot.List = zpn.Loot.List or {}
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- d61290e2cd6734404bebf3af2023735226936a7566023fdd6b3707dfa77f2f88

function zpn.Loot.Initialize(Loot)
    zclib.Debug("zpn.Loot.Initialize")
end

function zpn.Loot.OnDraw(Loot)
	Loot:DrawModel()

	if not zpn.Loot.List[Loot] then zpn.Loot.List[Loot] = true end

	if not Loot.Smashed and zclib.util.InDistance(Loot:GetPos(), LocalPlayer():GetPos(), 2000) then
		if not IsValid(Loot.HullModel) then
			local ent = zclib.ClientModel.AddProp()
			if IsValid(ent) then
				ent:SetPos(Loot:GetPos())
				ent:SetModel(Loot:GetModel())
				ent:SetAngles(Loot:GetAngles())
				ent:Spawn()
				ent:SetRenderMode(RENDERMODE_TRANSCOLOR)
				ent:SetNoDraw(true)
				Loot.HullModel = ent
			end
		end
	else
		if IsValid(Loot.HullModel) then
			zclib.ClientModel.Remove(Loot.HullModel)
		end
	end
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 0cc19f78859fd6e5f660b9c6cd03822e699b4191cf02a9c6f92ad3f8398e5a45
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 03c78d3f69b10b5977526611a49a348ef2457a417cd5bb6708e294318ffc3cfc

function zpn.Loot.OnRemove(Loot)
	zpn.Loot.List[Loot] = nil
	if IsValid(Loot.HullModel) then
		zclib.ClientModel.Remove(Loot.HullModel)
	end
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- a0eb78232a70c2762ed04f9aac58879b454c8050f6df267f63af5a46e0d0a9b5

local CrackMaterial = Material("zerochain/props_christmas/present_cracks")
zclib.Hook.Remove("PostDrawTranslucentRenderables", "zpn.Loot.OnDraw")
zclib.Hook.Add("PostDrawTranslucentRenderables", "zpn.Loot.OnDraw", function(depth, bDrawingSkybox, isDraw3DSkybox)
	if not isDraw3DSkybox then
		for ent, _ in pairs(zpn.Loot.List) do
			if not IsValid(ent) then continue end
			if not IsValid(ent.HullModel) then continue end

			ent.RndColorTick = (ent.RndColorTick or 0) + 1

			local col = HSVToColor(ent.RndColorTick,1,1)
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561198089950198

			render.MaterialOverride(CrackMaterial)
			render.SetColorModulation((1/255) * col.r, (1/255) * col.g,(1/255) * col.b)
			ent.HullModel:SetPos(ent:GetPos())
			ent.HullModel:SetAngles(ent:GetAngles())
			ent.HullModel:DrawModel()
			render.MaterialOverride()
			render.SetColorModulation(1, 1, 1)
		end
	end
end)

