-- oink.industries
-- lua source: addons/vg_addons/lua/vg/addons/gangs/core/gangs/logs_cl.lua
local gangs = vg.addons.gangs
local config = gangs.config

gangs.logs = gangs.logs or {}

net.Receive('vg.gangs.logs', function()
    gangs.logs = vg.net.readTable()

    hook.Run('vg.gangs.logsRefresh')
end)

net.Receive('vg.gangs.log', function()
    table.insert(gangs.logs, 1, vg.net.readTable())

    while #gangs.logs > config.logLimit do
        table.remove(gangs.logs)
    end

    hook.Run('vg.gangs.logsRefresh')
end)

