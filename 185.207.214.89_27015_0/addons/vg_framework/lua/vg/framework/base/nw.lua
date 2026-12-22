-- oink.industries
-- lua source: addons/vg_framework/lua/vg/framework/base/nw.lua
---@class vg.nw
vg.nw = {}

---@class vg.nw
local nw = vg.nw

---@type {[integer] : {}}
local stored = {}
local globals = {}

---@param ent Entity
---@param key string
---@return any
function nw.getNetVar(ent, key)
    local entIndex = ent:EntIndex()

    return stored[entIndex] and stored[entIndex][key]
end

if SERVER then
    util.AddNetworkString("vg.framework.sendVar")
    util.AddNetworkString("vg.framework.sendVars")
    util.AddNetworkString("vg.framework.sendGlobalVar")
    util.AddNetworkString("vg.framework.resetVars")

    ---@param ent Entity
    ---@param key string
    ---@param localVar? boolean
    local sendVar = function(ent, key, localVar)
        local entIndex = ent:EntIndex()

        net.Start("vg.framework.sendVar")

        vg.net.writeTable({
            entIndex = entIndex,
            key = key,
            value = stored[entIndex][key]
        })

        local func = localVar and 'Send' or 'Broadcast'
        net[func](ent)
    end

    ---@param key string
    local sendGlobalVar = function(key)
        net.Start("vg.framework.sendGlobalVar")
            vg.net.writeTable({
                key = key,
                value = globals[key]
            })
        net.Broadcast()
    end

    ---@param ent Entity
    ---@param key string
    ---@param val any
    ---@param localVar? boolean
    function nw.setNetVar(ent, key, val, localVar)
        local entIndex = ent:EntIndex()

        stored[entIndex] = stored[entIndex] or {}
        stored[entIndex][key] = val

        sendVar(ent, key, localVar)
    end

    ---@param key string
    ---@param val any
    function nw.setGlobalVar(key, val)
        globals[key] = val
        
        sendGlobalVar(key)
    end

    ---@param pl Player
    hook.Add("vg.PlayerInitialized", "vg.nw.sendVars", function(pl)
        net.Start("vg.framework.sendVars")
            net.WriteBool(false)
            vg.net.writeTable(stored)
        net.Send(pl)

        net.Start("vg.framework.sendVars")
            net.WriteBool(true)
            vg.net.writeTable(globals)
        net.Send(pl)
    end)

    hook.Add("PlayerDisconnected", "vg.nw.resetVars", function(pl)
        local entIndex = pl:EntIndex()
        stored[entIndex] = nil
    
        net.Start("vg.framework.resetVars")
            net.WriteUInt(entIndex, 32)
        net.Broadcast()
    end)

    return
end

net.Receive("vg.framework.sendVar", function()
    local res = vg.net.readTable()
    if not res then return end

    stored[res.entIndex] = stored[res.entIndex] or {}
    stored[res.entIndex][res.key] = res.value
end)

net.Receive("vg.framework.sendGlobalVar", function()
    local res = vg.net.readTable()
    if not res then return end

    globals[res.key] = res.value
end)

net.Receive("vg.framework.sendVars", function()
    local isGlobal = net.ReadBool()
    local res = vg.net.readTable()
    if not res then return end

    if isGlobal then
        globals = res
        return
    end

    stored = res
end)

net.Receive("vg.framework.resetVars", function()
    local entIndex = net.ReadUInt(32)
    stored[entIndex] = nil
end)
