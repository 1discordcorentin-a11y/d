-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/core/smallscripts/paid_sh.lua
rp.paid = rp.paid or {}

rp.paid.Items = {
	emotes = { name = 'Пак развлечений', buyName = 'пак развлечений', hint = 'танцы, эмоции, жесты', price = 0, free = true },
}

function rp.paid.NetVar(id)
	return 'paid.' .. id
end

for id in pairs(rp.paid.Items) do
	nw.Register(rp.paid.NetVar(id))
		:Write(net.WriteBool)
		:Read(net.ReadBool)
		:SetPlayer()
end

function rp.paid.Has(pl, id)
	local item = rp.paid.Items[id]
	if item and item.free then return true end

	if not IsValid(pl) then return false end
	if pl:IsServerStaff() then return true end

	return pl:GetNetVar(rp.paid.NetVar(id)) == true
end

