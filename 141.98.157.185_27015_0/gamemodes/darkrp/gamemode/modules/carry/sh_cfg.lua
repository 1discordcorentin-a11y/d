-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/carry/sh_cfg.lua
nw.Register "carrying"
	:Write(net.WriteEntity)
	:Read(net.ReadEntity)
	:SetLocalPlayer()

Carry = {Entities={}}

function Carry.RegisterEntity(ent_class, pos, ang, drop_dist, pick_dist_sq)
	Carry.Entities[ent_class] = {pos, ang, drop_dist, pick_dist_sq}
	if CLIENT then
		Hints.Register(ent_class, "[G] To Pick Up", Carry.ShowHint)
	end
end
timer.Simple(1, function()
	Carry.RegisterEntity("printr", Vector(0, -3, -3), Angle(0, 0, 110))
	Carry.RegisterEntity("printr_automated", Vector(0, -3, -3), Angle(0, 0, 110))
	Carry.RegisterEntity("legal_printer", Vector(0, -3, -3), Angle(0, 0, 110))
	Carry.RegisterEntity("cp_locker", Vector(0, -6, -3), Angle(-10, 90, 0), 40)
	Carry.RegisterEntity("gang_credit_printer", Vector(-34, -24.6, 0), Angle(0, -90, -90), 40)
	Carry.RegisterEntity("gang_package", Vector(6, -8, -12), Angle(-12, 0, 95), 40, 96 * 96)
end)

function Carry.CanPickUp(ply, ent) -- assuming its illegal ent
	return IsValid(ent) && !ply:GetNetVar("carrying") && ent:CanCarry(ply) && !DarkRP.IsStaffJob(ply:Team()) && ply:Alive()
end
