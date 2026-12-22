-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/core/smallscripts/paid_cl.lua
rp.paid = rp.paid or {}

function rp.paid.Request(id)
	local item = rp.paid.Items[id]
	if not item or rp.paid.Has(LocalPlayer(), id) then return end

	local hint = item.hint and (' (' .. item.hint .. ')') or ''

	local frame = ui.BoolRequest(item.name, string.format('Вы действительно хотите купить %s%s за %i рублей?', item.buyName, hint, item.price), function(bool)
		if not bool then return end

		net.Start('rp.paid.Buy')
			net.WriteString(id)
			net.WriteString(cookie.GetString('tinkoff_email', 'example@gmail.com'))
		net.SendToServer()
	end)

	if IsValid(frame) then
		frame:SetKeyboardInputEnabled(false)
	end
end

