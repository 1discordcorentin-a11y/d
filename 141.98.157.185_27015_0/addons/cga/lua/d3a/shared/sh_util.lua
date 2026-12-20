-- oink.industries
-- lua source: addons/cga/lua/d3a/shared/sh_util.lua
function CGA.GetOnlineStaff()
    return table.Filter(player.GetAll(), function(ent)
        return ent:HasAccess(D3A.Config.StaffChat)
    end)
end

function CGA.GetOnlineStaffAtOrAbove(weight)
    return table.Filter(CGA.GetOnlineStaff(), function(ent)
        return ent:GetGroupWeight() >= weight
    end)
end

function CGA.GetOnlineAdmins()
    return table.Filter(player.GetAll(), function(ent)
        return ent:HasAccess("a")
    end)
end

function CGA.GetOnlineSeniorStaff()
    return table.Filter(player.GetAll(), function(ent)
        return ent:HasAccess('+')
    end)
end
