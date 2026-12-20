-- oink.industries
-- lua source: addons/addons_misc/lua/zevent/util/sh_animation.lua
/*
    Addon id: 5d8b797b-05d3-45b1-9efb-d4bfab61cce1
    Version: v3.4.5 (stable)
*/

zpn = zpn or {}
zpn.Animation = zpn.Animation or {}
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- d61290e2cd6734404bebf3af2023735226936a7566023fdd6b3707dfa77f2f88
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561198089950191

if SERVER then
    util.AddNetworkString("ZPN.Animation.Play")
    function zpn.Animation.Play(ent, anim, speed,force)

        zclib.Animation.Play(ent,anim, speed)

        net.Start("ZPN.Animation.Play")
        net.WriteUInt(ent:LookupSequence(anim),16)
        net.WriteUInt(speed,6)
        net.WriteEntity(ent)
		net.WriteBool(force == true)
        net.Broadcast()
    end
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 03c78d3f69b10b5977526611a49a348ef2457a417cd5bb6708e294318ffc3cfc

if CLIENT then
    net.Receive("ZPN.Animation.Play", function(len)
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- ae2092e42d0f8cc7b57977412630d61495d5a70609f1d357a937c0156cd2b2f1

        local anim = net.ReadUInt(16)
        local speed = net.ReadUInt(6)
        local ent = net.ReadEntity()
		local force = net.ReadBool()

        if not IsValid(ent) then return end
        if anim == nil then return end
        if speed == nil then return end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561198089950198

        // If this animation is currently playing then stop
        local index = ent:GetSequence()
        if not force and index == anim then
            return
        end

        zclib.Animation.Play(ent,ent:GetSequenceName(anim), speed)
    end)
end

