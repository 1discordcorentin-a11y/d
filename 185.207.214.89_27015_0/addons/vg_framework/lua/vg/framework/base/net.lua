-- oink.industries
-- lua source: addons/vg_framework/lua/vg/framework/base/net.lua
local nets = {}
local pon = vg.pon

function nets.writeTable(data)
    local encoded = pon.encode(data)
    local int = #encoded

    net.WriteUInt(int, 32)
    net.WriteData(encoded, int)
end

function nets.readTable()
    local int = net.ReadUInt(32)
    local data = net.ReadData(int)

    local decoded = pon.decode(data)

    return decoded or {}
end

vg.net = nets
