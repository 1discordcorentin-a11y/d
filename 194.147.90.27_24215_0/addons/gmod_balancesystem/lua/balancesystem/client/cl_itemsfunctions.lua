-- oink.industries
-- lua source: addons/gmod_balancesystem/lua/balancesystem/client/cl_itemsfunctions.lua
function balancesystem.BuyItem(item)
net.Start("pointshop_action")
net.WriteString(item)
net.WriteBool(true)
net.SendToServer()
end

function balancesystem.SellItem(item)
net.Start("pointshop_action")
net.WriteString(item)
net.WriteBool(false)
net.SendToServer()
end
