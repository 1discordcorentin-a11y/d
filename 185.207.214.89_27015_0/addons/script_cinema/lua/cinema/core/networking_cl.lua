-- oink.industries
-- lua source: addons/script_cinema/lua/cinema/core/networking_cl.lua
local lists = {}

local function readList()
    local count = net.ReadUInt(8)

    local data = {}
    for i = 1, count do
        data[i] = {
            id = net.ReadString(),
            title = net.ReadString(),
            dur = net.ReadUInt(20),
            name = net.ReadString(),
        }
    end
    
    return data
end

net.Receive('cinema.lists', function()
    local screen = net.ReadEntity()
    if not IsValid(screen) then return end

    local suggestions = readList()
    local queue = readList()

    local entIndex = screen:EntIndex()
    local prev = lists[entIndex]

    lists[entIndex] = {
        suggestions = suggestions,
        queue = queue,
        rev = (prev and prev.rev or 0) + 1
    }
end)

function CINEMA.getLists(screen)
    return lists[screen:EntIndex()]
end

net.Receive('cinema.openMenu', function()
    local screen = net.ReadEntity()
    if not IsValid(screen) then return end

    CINEMA.openMenu(screen)
end)
