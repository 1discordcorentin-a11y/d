-- oink.industries
-- lua source: addons/pp_equipment/lua/pp/equipment/modules/rappel/entries/client/rappel_eon_client.lua
return function(...)
concommand.Add("rappel_helirappel", function(ply, cmd, args)
    if not ( IsValid(ply) ) then
        return
    end

    if not ( ply:Alive() ) then
        return
    end

    if not ( ply:InVehicle() ) then
        return
    end

    local vehicleBase = ply:GetVehicle()
    if not ( IsValid(vehicleBase) ) then
        return
    end

    local vehicle = ply:GetVehicle():GetParent()
    if not ( IsValid(vehicle) ) then
        return
    end

    if not ( vehicle.Base ) then
        return
    end

    if not ( eonRappelWhitelistedBases[vehicle.Base] or vehicle.Base:find("lvs") or vehicle.Base:find("lfs") or vehicle.Base:find("luna") ) then
        return
    end

    if ( ply:GetNWBool("IsRappeling", false) ) then
        return
    end

    net.Start("Rappel.RappelCommand")
    net.SendToServer()
end)

local function sendSettingNow(ply,channel,value)
    local R=PPRappelSettingsRPC
    local actor=R and R.Actor(ply)
    if not actor or not R.IsActor(ply,actor) then return end
    local nonce=(R.ClientNonce or 0)+1
    if nonce>4294967295 then return end
    if not R.WriteRequest(channel,{actor=actor,nonce=nonce},value) then return end
    R.ClientNonce=nonce
    net.SendToServer()
    return true
end

local R=PPRappelSettingsRPC
if R.AccessClient then R.AccessClient.Cancel() end
local Access=include("pp/equipment/modules/rappel/cl_settings_access.lua")({
    actor=function(ply) local actor=R.Actor(ply) if actor and R.IsActor(ply,actor) then return actor end end,
    same=function(ply,actor) return IsValid(ply) and R.IsActor(ply,actor) end,
    nonce=function() local nonce=(R.ClientNonce or 0)+1 if nonce>4294967295 then return end R.ClientNonce=nonce return nonce end,
    now=RealTime,
    request=function(ctx) if not R.WriteAccessRequest(ctx) then return false end net.SendToServer() return true end,
    apply=sendSettingNow,
    arm=function(delay,callback) local id="PPRappel.Access."..R.ClientNonce timer.Create(id,delay,1,callback) return id end,
    disarm=function(id) timer.Remove(id) end
})
R.AccessClient=Access
local function sendSetting(ply,channel,value) return Access.Request(ply,channel,value) end
hook.Add("PP_Critical_ActorChanged","PPRappel.SettingsActor",Access.Cancel)
hook.Add("PPGM.PermissionsCapabilitiesChanged","PPRappel.SettingsRights",Access.Cancel)
hook.Add("ShutDown","PPRappel.SettingsShutdown",Access.Cancel)

concommand.Add("rappel_setropecutsound", function(ply, cmd, args)

    if ( args[1] == nil ) then
        MsgN("[Rappel] Missing Argument.")
        MsgN("[Rappel] Default Value is \"physics/surfaces/tile_impact_bullet1.wav\"")

        return
    end

    sendSetting(ply,"Rappel.SetRopeCutSound",args[1])
end)

concommand.Add("rappel_maxrappeldistance", function(ply, cmd, args)

    if ( args[1] == "" or args[1] == " " or args[1] == nil ) then
        MsgN("[Rappel] Missing argument.")
        MsgN("[Rappel] Default Value is '300'")

        return
    end

    args[1] = tonumber(args[1])

    if not ( isnumber(args[1]) ) then
        MsgN("[Rappel] Argument must be a number.")

        return
    end

    if ( args[1] > 65535 ) then
        MsgN("[Rappel] Max Value surpassed, overriding to 65535.")
    end

    args[1] = math.Clamp(args[1], 0, 65535)

    sendSetting(ply,"Rappel.MaxDistanceChange",math.floor(args[1]))
end)

concommand.Add("rappel_slowdescendspeed", function(ply, cmd, args)

    if ( args[1] == "" or args[1] == " " or args[1] == nil ) then
        MsgN("[Rappel] Missing argument.")
        MsgN("[Rappel] Default Value is '160'")

        return
    end

    args[1] = tonumber(args[1])

    if not ( isnumber(args[1]) ) then
        MsgN("Argument must be a number.")

        return
    end

    if ( args[1] < 0 ) then
        MsgN("Value must be positive")
        return
    end

    if ( args[1] > 65535 ) then
        MsgN("[Rappel] Max Value surpassed, overriding to 65535.")
    end

    args[1] = math.Clamp(args[1], 0, 65535)

    sendSetting(ply,"Rappel.SetSlowDescendSpeed",math.floor(args[1]))
end)

concommand.Add("rappel_fastdescendspeed", function(ply, cmd, args)

    if ( args[1] == "" or args[1] == " " or args[1] == nil ) then
        MsgN("[Rappel] Missing argument.")
        MsgN("[Rappel] Default Value is '236'")

        return
    end

    args[1] = tonumber(args[1])
    if not ( isnumber(args[1]) ) then
        return MsgN("[Rappel] Argument must be a number.")
    end

    if ( args[1] < 0 ) then
        return MsgN("Value must be positive")
    end

    if ( args[1] > 65535 ) then
        MsgN("[Rappel] Max Value surpassed, overriding to 65535.")
    end

    args[1] = math.Clamp(args[1], 0, 65535)

    sendSetting(ply,"Rappel.SetFastDescendSpeed",math.floor(args[1]))
end)

concommand.Add("rappel_shouldsnapondistance", function(ply, cmd, args)

    if ( args[1] == "" or args[1] == " " or args[1] == nil ) then
        MsgN("[Rappel] Missing argument.")
        MsgN("[Rappel] Default Value is '1'")

        return
    end

    if not ( args[1] == "1" or args[1] == "0" ) then
        return Msg("[Rappel] Argument must be 1 or 0")
    end

    local num = tonumber(args[1])

    if not ( isnumber(num) ) then
        return
    end

    local should = tobool(num)

    sendSetting(ply,"Rappel.ChangeSnapOnDistance",should or false)
end)

concommand.Add("rappel_ascendspeed", function(ply, cmd, args)

    if ( args[1] == "" or args[1] == " " or args[1] == nil ) then
        MsgN("[Rappel] Missing argument.")
        MsgN("[Rappel] Default Value is '236'")

        return
    end

    args[1] = tonumber(args[1])

    if not ( isnumber(args[1]) ) then
        return MsgN("[Rappel] Argument must be a number.")
    end

    if ( args[1] < 0 ) then
        return MsgN("Value must be positive")
    end

    if ( args[1] > 65535 ) then
        MsgN("[Rappel] Max Value surpassed, overriding to 65535.")
    end

    args[1] = math.Clamp(args[1], 0, 65535)

    sendSetting(ply,"Rappel.SetAscendSpeed",math.floor(args[1]))
end)

concommand.Add("rappel_sethelioffset", function(ply, cmd, args)

    if ( args[1] == "" or args[1] == " " or args[1] == nil ) then
        return MsgN("[Rappel] Missing argument Helicopter Class.")
    elseif ( args[2] == "" or args[2] == " " or args[2] == nil ) then
        return MsgN("[Rappel] Missing argument offset.")
    end

    local num = tonumber(args[2])

    if not ( isnumber(num) ) then
        return MsgN("[Rappel] Offset argument must be a number.")
    end

    if ( num > 65535 ) then
        MsgN("[Rappel] Max Value surpassed, overriding to 65535.")
    end

    num = math.Clamp(num, 0, 65535)

    sendSetting(ply,"Rappel.ChangeHelicopterDropOffset",{class=args[1],height=math.floor(num)})
end)

net.Receive("Rappel.NetworkData",function()
    local settings=net.ReadTable()
    if not istable(settings) then Access.Cancel() return end
    eonRappelSettings=settings
    if not net.ReadBool() then return end
    local ctx,allowed=R.ReadAccessResponse()
    Access.Receive(ctx,allowed)
end)

end

