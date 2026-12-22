-- oink.industries
-- lua source: addons/vg_addons/lua/vg/addons/gangs/core/tasks/tasks_cl.lua
local gangs = vg.addons.gangs

net.Receive('vg.gangs.taskProgress', function()
    local gang = gangs.list[net.ReadUInt(11)]
    local count = net.ReadUInt(4)

    for i = 1, count do
        local id = net.ReadUInt(8)
        local progress = net.ReadUInt(24)
        local done = net.ReadBool()

        if not gang then continue end

        gang.tasks.progress[id] = progress
        gang.tasks.done[id] = done or nil
    end

    if not gang then return end

    hook.Run('vg.gangs.refresh')
end)

