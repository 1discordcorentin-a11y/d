-- oink.industries
-- lua source: addons/pp_air_support/lua/pp/air_support/devices/sh_devices.lua
-- Shared small utilities for the tablet's non-weapon deployables.
PPTabletDevices = PPTabletDevices or {}
local D = PPTabletDevices
local up = Vector(0, 0, 1)

function D.IsAvailablePlayer(ply, allowSeated)
    return IsValid(ply) and ply:IsPlayer() and ply:Alive() and (allowSeated == true or not ply:InVehicle())
        and ply:GetObserverMode() == OBS_MODE_NONE
        and not ply:GetNWBool("PPChar_NoActiveCharacter", false)
        and not (ply.GetDreamID and ply:GetDreamID() ~= 0)
        and not ply:GetNW2Bool("CH_AdvMedic_IsUnconscious", false)
        and not ply.MRSCharacterDataLoading
        and not (PPReprint and PPReprint.IsPrinting and PPReprint.IsPrinting(ply))
end

function D.FixedDefinition(ent, label)
    ent.Type = "anim"
    ent.Base = "base_anim"
    ent.PrintName = label
    ent.Category = "Projet Patate"
    ent.Spawnable = false
    ent.AdminOnly = false
    ent.DisableDuplicator = true
    ent.DoNotDuplicate = true
    ent.PhysgunDisabled = true
    ent.RenderGroup = RENDERGROUP_OPAQUE
end

local BREAK_EVENT="PP.Tablet.DeviceBreak"
if CLIENT then
    -- La physique des fragments reste côté client. Aucune collision avec les joueurs.
    local parts=D.BreakFragments or {}
    D.BreakFragments=parts
    local maxParts,keep,fade=36,7,1.5
    local chips={
        "models/gibs/manhack_gib01.mdl","models/gibs/manhack_gib03.mdl",
        "models/gibs/scanner_gib01.mdl","models/gibs/scanner_gib02.mdl"
    }
    local function clear()
        for i=#parts,1,-1 do
            local prop=parts[i].prop
            if IsValid(prop) then prop:Remove() end
            parts[i]=nil
        end
        hook.Remove("Think",BREAK_EVENT)
    end
    local function decay()
        local now=CurTime()
        for i=#parts,1,-1 do
            local part=parts[i]
            local prop=part.prop
            local elapsed=now-part.at
            if not IsValid(prop) or elapsed>=fade then
                if IsValid(prop) then prop:Remove() end
                table.remove(parts,i)
            elseif elapsed>0 then
                local alpha=math.floor(255*(1-elapsed/fade))
                if alpha~=part.alpha then
                    prop:SetColor(Color(255,255,255,alpha))
                    part.alpha=alpha
                end
            end
        end
        if #parts==0 then hook.Remove("Think",BREAK_EVENT) end
    end
    hook.Add("PreCleanupMap",BREAK_EVENT,clear)
    hook.Add("ShutDown",BREAK_EVENT,clear)
    if #parts>0 then hook.Add("Think",BREAK_EVENT,decay) end
    net.Receive(BREAK_EVENT,function()
        local pos=net.ReadVector()
        local kind=net.ReadUInt(2)
        local panel=kind==1
        local fx=EffectData()
        fx:SetOrigin(pos)
        fx:SetNormal(up)
        fx:SetMagnitude(panel and 1 or 2)
        fx:SetScale(1)
        fx:SetRadius(6)
        util.Effect("Sparks",fx)
        if not panel then util.Effect("StunstickImpact",fx) end
        if EyePos():DistToSqr(pos)>2400^2 then return end
        local count=math.min(maxParts-#parts,panel and 2 or kind==2 and 3 or 5)
        for i=1,count do
            local model=chips[(i-1)%#chips+1]
            local prop=ents.CreateClientProp(model)
            if not IsValid(prop) then continue end
            local yaw=math.rad(i*360/count+math.Rand(-22,22))
            local dir=Vector(math.cos(yaw),math.sin(yaw),0)
            prop:SetPos(pos+dir*6+up*4)
            prop:SetAngles(AngleRand())
            prop:SetCollisionGroup(COLLISION_GROUP_DEBRIS)
            prop:Spawn()
            prop:DrawShadow(false)
            prop:SetRenderMode(RENDERMODE_TRANSALPHA)
            local phys=prop:GetPhysicsObject()
            if not IsValid(phys) then prop:Remove() continue end
            phys:Wake()
            phys:SetVelocity(dir*math.Rand(42,105)+up*math.Rand(72,144))
            phys:AddAngleVelocity(VectorRand()*260)
            parts[#parts+1]={prop=prop,at=CurTime()+keep+math.Rand(0,.35)}
        end
        if #parts>0 then hook.Add("Think",BREAK_EVENT,decay) end
    end)
    return
end

util.AddNetworkString(BREAK_EVENT)
local kinds={pp_tablet_barricade_panel=1,pp_tablet_zipline=2,pp_tablet_heal_emitter=3,pp_tablet_kevlar_emitter=3}
function D.BreakFixed(ent)
    if not IsValid(ent) or ent.PPDeviceBroken or ent:IsMarkedForDeletion() then return end
    ent.PPDeviceBroken=true
    local pos=ent:WorldSpaceCenter()
    local kind=kinds[ent:GetClass()] or 0
    local audio=kind==3 and D.MultideviceGadgets and D.MultideviceGadgets.PlayName("healBreak")
    if not audio then
        audio=kind==1 and "physics/metal/metal_sheet_impact_hard6.wav" or "physics/metal/metal_box_break1.wav"
    end
    sound.Play(audio,pos,75,math.random(95,105),.82)
    net.Start(BREAK_EVENT)
    net.WriteVector(pos)
    net.WriteUInt(kind,2)
    net.SendPVS(pos)
end

function D.InitFixed(ent, model, zOffset, hitPoints, boxMin, boxMax)
    ent:SetModel(model)
    ent:SetPos(ent:GetPos() + up * zOffset)
    if boxMin then
        ent:PhysicsInitBox(boxMin, boxMax)
    else
        ent:PhysicsInit(SOLID_VPHYSICS)
    end
    local phys = ent:GetPhysicsObject()
    if not IsValid(phys) then
        ent:Remove()
        return false
    end
    phys:EnableMotion(false)
    phys:Sleep()
    ent:SetMoveType(MOVETYPE_NONE)
    ent:SetSolid(SOLID_VPHYSICS)
    ent.PPTabletBurnable = true
    ent:SetMaxHealth(hitPoints)
    ent:SetHealth(hitPoints)
    return true
end

-- Les appareils fixes et les compagnons gardent leurs propres points de
-- vie et effets de destruction. Les chantiers et épaves ne sont pas marqués.
function D.CanBurn(ent)
    return IsValid(ent) and ent.PPTabletBurnable == true and not ent:IsMarkedForDeletion()
        and ent:Health() > 0 and not ent:GetNoDraw()
end

function D.DamageFixed(ent, info)
    local damage = info:GetDamage()
    if damage <= 0 or ent:IsMarkedForDeletion() then return end
    ent:SetHealth(math.max(0, ent:Health() - math.ceil(damage)))
    if ent:Health() == 0 then
        D.BreakFixed(ent)
        ent:Remove()
    end
end

-- One completed item of each kind per owner, regardless of inventory restock.
-- Replacing an old one must not clear the new one's registry entry.
D.Owned = D.Owned or setmetatable({}, {__mode = "k"})
function D.Track(ent)
    local owner = ent:GetCreator()
    if not IsValid(owner) or not owner:IsPlayer() then ent:Remove() return false end
    local owned = D.Owned[owner] or {}
    D.Owned[owner] = owned
    local class = ent:GetClass()
    local previous = owned[class]
    owned[class] = ent
    ent:CallOnRemove("PP.Tablet.DeviceLedger", function(removed)
        if owned[class] == removed then owned[class] = nil end
    end)
    if IsValid(previous) and previous ~= ent then previous:Remove() end
    return true
end

hook.Add("PlayerDisconnected", "PP.Tablet.DeviceOwner", function(ply)
    local owned = D.Owned[ply]
    D.Owned[ply] = nil
    if not owned then return end
    local removed = {}
    for _, ent in pairs(owned) do removed[#removed + 1] = ent end
    for _, ent in ipairs(removed) do if IsValid(ent) then ent:Remove() end end
end)

