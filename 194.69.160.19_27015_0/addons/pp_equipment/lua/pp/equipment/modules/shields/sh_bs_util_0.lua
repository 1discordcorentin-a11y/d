-- oink.industries
-- lua source: addons/pp_equipment/lua/pp/equipment/modules/shields/sh_bs_util.lua
bshields = bshields or {}
bshields.config = bshields.config or {}

-- Même ordre que les livrées de la tablette, y compris les Libérateurs.
local liveries = {foundation = 0, gi = 1, liberateurs = 1, cmo = 2}
function bshields.PlayerLivery(ply)
    if not IsValid(ply) or not ply:IsPlayer() then return end
    local policy = PPGM and PPGM.TargetClassification
    local camp = policy and policy.PlayerCamp and policy.PlayerCamp(ply)
    if PPAirSupport and PPAirSupport.CampSkin then return PPAirSupport.CampSkin(camp) end
    return liveries[camp]
end

bshields.shields = {
	{
		[1] = {
			["angles"] = Angle(4,6,-14),
			["position"] = Vector(0,8,-1)
		},
		[2] = {
			["angles"] = Angle(6,6,-12),
			["position"] = Vector(8,10,-4)
		},
		[3] = {
			["angles"] = Angle(-3,7,-16),
			["position"] = Vector(-1,4,-3)
		}
	},
	{
		[1] = {
			["angles"] = Angle(-12,0,0),
			["position"] = Vector(6,-4,-8)
		},
		[2] = {
			["angles"] = Angle(-12,0,0),
			["position"] = Vector(16,-3,-12)
		},
		[3] = {
			["angles"] = Angle(-12,0,0),
			["position"] = Vector(6,-3,-12)
		}
	},
	{
		[1] = {
			["angles"] = Angle(70,78,-16),
			["position"] = Vector(1,-7,-13)
		},
		[2] = {
			["angles"] = Angle(70,78,-16),
			["position"] = Vector(1,-6,-22)
		},
		[3] = {
			["angles"] = Angle(70,78,-16),
			["position"] = Vector(1,-8,-12)
		}
	}
}

