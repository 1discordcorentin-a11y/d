-- oink.industries
-- lua source: addons/pp_equipment/lua/pp/equipment/modules/police/restraints/entries/projet_patate_police.lua
return function(...)
ProjetPatatePolice = ProjetPatatePolice or {}
local PP = ProjetPatatePolice

PP.CuffedBones = {
    ["ValveBiped.Bip01_R_UpperArm"] = Angle(-28, 18, -21),
    ["ValveBiped.Bip01_L_Hand"] = Angle(0, 0, 119),
    ["ValveBiped.Bip01_L_Forearm"] = Angle(22.5, 20, 40),
    ["ValveBiped.Bip01_L_UpperArm"] = Angle(15, 26, 0),
    ["ValveBiped.Bip01_R_Forearm"] = Angle(0, 47.5, 0),
    ["ValveBiped.Bip01_R_Hand"] = Angle(45, 34, -15),
    ["ValveBiped.Bip01_L_Finger01"] = Angle(0, 50, 0),
    ["ValveBiped.Bip01_R_Finger0"] = Angle(10, 2, 0),
    ["ValveBiped.Bip01_R_Finger1"] = Angle(-10, 0, 0),
    ["ValveBiped.Bip01_R_Finger11"] = Angle(0, -40, 0),
    ["ValveBiped.Bip01_R_Finger12"] = Angle(0, -30, 0)
}

function PP.Notify(ply, msg)
    if not IsValid(ply) or not ply:IsPlayer() then return end

    if DarkRP and DarkRP.notify then
        DarkRP.notify(ply, 0, 4, msg)
    elseif SERVER then
        ply:ChatPrint(msg)
    end
end

function PP.IsCuffed(ply)
    if not IsValid(ply) or not ply:IsPlayer() then return false end
    if SERVER and PP.Cuffs and PP.Cuffs[ply] then return true end
    return ply:GetNW2Bool("pp_police_cuffed", false)
end

-- Même visée pour l’action serveur et l’aide au retrait côté client.
-- Entre deux hitboxes du modèle, la coque du joueur reste utilisable. Ne
-- jamais prolonger la seconde trace au-delà du premier obstacle rencontré.
local blindExtent = Vector(.5, .5, .5)
local blindMins = -blindExtent
function PP.BlindfoldTarget(ply)
    local origin = ply:GetShootPos()
    local query = {start = origin, endpos = origin + ply:GetAimVector() * 112, filter = ply, mask = MASK_SHOT}
    local hit = util.TraceLine(query)
    if hit.StartSolid then return end
    local ply, contact = PP.Subject(hit.Entity)
    if ply then return ply, contact end
    if hit.Hit then query.endpos = hit.HitPos end
    query.mask, query.mins, query.maxs = MASK_SHOT_HULL, blindMins, blindExtent
    hit = util.TraceHull(query)
    if not hit.StartSolid then return PP.Subject(hit.Entity) end
end

function PP.IsStunned(ply)
    return IsValid(ply) and ply:IsPlayer() and ply:GetNW2Bool("pp_police_stunned", false)
end

function PP.IsImmobilized(ply)
    if SERVER then return PP.Holds[ply] ~= nil and IsValid(ply) and ply:IsPlayer() end
    return IsValid(ply) and ply:IsPlayer() and ply:GetNW2Bool("pp_police_immobilized", false)
end

local function currentActor(ply)
    if not IsValid(ply) or not ply:IsPlayer() then return end
    local critical = PP_Core and PP_Core.Critical
    local actor = critical and critical.Actor(ply)
    local id = Aden_DC and Aden_DC.GetCharacterUniqueID and tonumber(Aden_DC:GetCharacterUniqueID(ply)) or ply:GetNWInt("PPChar_CharacterID", 0)
    if not actor or not critical.ValidActor(actor) or actor.user_id ~= ply:UserID() or actor.steam_id ~= ply:SteamID64()
        or actor.character_id ~= id then return end
    return actor
end

function PP.CaptureActor(ply)
    local actor = currentActor(ply)
    return actor and table.Copy(actor)
end

function PP.SameActor(ply, actor)
    local current = currentActor(ply)
    return current and actor and PP_Core.Critical.SameActor(actor, current) or false
end

local moveOrigins = setmetatable({}, {__mode="k"})
local applyCuffedMove
local movementHook = "ProjetPatatePolice_Immobilization"
local function immobilizeCommand(ply, cmd)
    if not PP.IsImmobilized(ply) then return end
    cmd:ClearButtons()
    cmd:ClearMovement()
    cmd:SetViewAngles(ply:GetNWAngle("pp_police_hold_angles", ply:EyeAngles()))
end
local function setupRestrainedMove(ply, mv)
    moveOrigins[ply] = nil
    if not PP.IsImmobilized(ply) then
        if applyCuffedMove then applyCuffedMove(ply, mv) end
        return
    end
    local origin = mv:GetOrigin()
    moveOrigins[ply] = Vector(origin.x, origin.y, origin.z)
    mv:SetMaxClientSpeed(0)
    mv:SetMaxSpeed(0)
    mv:SetForwardSpeed(0)
    mv:SetSideSpeed(0)
    mv:SetUpSpeed(0)
    mv:SetButtons(0)
    mv:SetVelocity(vector_origin)
end
local function finishRestrainedMove(ply, mv)
    local origin = moveOrigins[ply]
    moveOrigins[ply] = nil
    if not origin or not PP.IsImmobilized(ply) then return end
    mv:SetOrigin(origin)
    mv:SetVelocity(vector_origin)
end

if SERVER then
    hook.Remove("SetupMove", "ProjetPatatePolice_CuffedMove")
else
    hook.Add("StartCommand", movementHook, immobilizeCommand)
    hook.Add("SetupMove", movementHook, setupRestrainedMove)
    hook.Add("FinishMove", movementHook, finishRestrainedMove)
end

function PP.ApplyCuffedBones(ply)
    if not IsValid(ply) then return end

    for boneName, ang in pairs(PP.CuffedBones) do
        local bone = ply:LookupBone(boneName)
        if bone then
            ply:ManipulateBoneAngles(bone, ang)
        end
    end
end

function PP.ResetCuffedBones(ply)
    if not IsValid(ply) then return end

    for boneName in pairs(PP.CuffedBones) do
        local bone = ply:LookupBone(boneName)
        if bone then
            ply:ManipulateBoneAngles(bone, angle_zero)
        end
    end
end

if SERVER then
    PP.Holds = PP.Holds or setmetatable({}, {__mode="k"})
    PP.Actions = PP.Actions or setmetatable({}, {__mode="k"})
    PP.Stuns = PP.Stuns or setmetatable({}, {__mode="k"})
    PP.Cuffs = PP.Cuffs or setmetatable({}, {__mode="k"})
    PP.Drags = PP.Drags or setmetatable({}, {__mode="k"})
    PP.Lives = PP.Lives or setmetatable({}, {__mode="k"})
    local holdHooks, setupHook
    local function syncMovementHooks()
        local hasHolds = next(PP.Holds) ~= nil
        local hasRestraints = hasHolds or next(PP.Cuffs) ~= nil
        if hasHolds ~= holdHooks then
            holdHooks = hasHolds
            if hasHolds then
                hook.Add("StartCommand", movementHook, immobilizeCommand)
                hook.Add("FinishMove", movementHook, finishRestrainedMove)
            else
                hook.Remove("StartCommand", movementHook)
                hook.Remove("FinishMove", movementHook)
            end
        end
        if hasRestraints ~= setupHook then
            setupHook = hasRestraints
            if hasRestraints then
                hook.Add("SetupMove", movementHook, setupRestrainedMove)
            else
                hook.Remove("SetupMove", movementHook)
            end
        end
    end
    local function context(ply)
        local actor = PP.CaptureActor(ply)
        return actor and {actor=actor, life=PP.Lives[ply] or 0}
    end
    local function sameContext(ply, ctx)
        return ctx and (PP.Lives[ply] or 0) == ctx.life and PP.SameActor(ply, ctx.actor)
    end
    local function acquireHold(ply, token, ctx)
        local hold = PP.Holds[ply]
        if not hold or not sameContext(ply, hold.context) then
            hold = {context=ctx, tokens={}}
            PP.Holds[ply] = hold
            syncMovementHooks()
            ply:SetNWAngle("pp_police_hold_angles", ply:EyeAngles())
            ply:SetNW2Bool("pp_police_immobilized", true)
        end
        hold.tokens[token] = true
    end
    local function releaseHold(ply, token)
        local hold = PP.Holds[ply]
        if not hold or not hold.tokens[token] then return end
        hold.tokens[token] = nil
        if next(hold.tokens) then return end
        PP.Holds[ply] = nil
        moveOrigins[ply] = nil
        if IsValid(ply) then ply:SetNW2Bool("pp_police_immobilized", false) end
        syncMovementHooks()
    end
    function PP.CancelCuffAction(weapon, expected)
        local action = PP.Actions[weapon]
        if not action or expected and action ~= expected then return false end
        PP.Actions[weapon] = nil
        releaseHold(action.owner, action)
        releaseHold(action.target, action)
        return true
    end
    function PP.BeginCuffAction(owner, target, weapon, duration, cuffing, contact)
        contact = contact or target
        if not IsValid(owner) or not owner:IsPlayer() or not owner:Alive() or not IsValid(target) or not target:IsPlayer()
            or owner == target or not IsValid(weapon) or weapon:GetOwner() ~= owner
            or owner:GetActiveWeapon() ~= weapon or weapon:GetClass() ~= "weapon_rpt_handcuff" or PP.Actions[weapon]
            or PP.IsImmobilized(owner) or PP.IsCuffed(owner) then return false end
        local distance = tonumber(weapon.HitDistance) or 125
        if distance ~= distance or distance <= 0 or distance == math.huge then return false end
        if not PP.InReach(owner, target, contact, distance) then return false end
        local source, destination = context(owner), context(target)
        if not source or not destination then return false end
        local action = {owner=owner, target=target, weapon=weapon, source=source, destination=destination, cuffing=cuffing}
        PP.Actions[weapon] = action
        acquireHold(owner, action, source)
        if contact == target then acquireHold(target, action, destination) end
        timer.Simple(math.Clamp(duration, 0.5, 3), function()
            if PP.Actions[weapon] ~= action then return end
            local currentRange = IsValid(weapon) and tonumber(weapon.HitDistance) or 125
            currentRange = currentRange or 125
            local valid = sameContext(owner, source) and sameContext(target, destination) and owner:Alive() and not PP.IsCuffed(owner) and not PP.IsStunned(owner)
                and IsValid(weapon) and weapon:GetOwner() == owner and owner:GetActiveWeapon() == weapon
                and currentRange == currentRange and currentRange > 0 and currentRange < math.huge
                and PP.InReach(owner, target, contact, currentRange + 15)
            PP.CancelCuffAction(weapon, action)
            if not valid then return end
            if cuffing then PP.Cuff(target, owner) else PP.UnCuff(target, owner) end
        end)
        return true
    end
    local function clearDrag(ply)
        local drag = PP.Drags[ply]
        if drag then
            if IsValid(drag.officer) and drag.officer.PPPoliceDragging == ply then drag.officer.PPPoliceDragging = nil end
            PP.Drags[ply] = nil
        end
        if not IsValid(ply) then return end

        if IsValid(ply.PPPoliceDraggedBy) then
            if ply.PPPoliceDraggedBy.PPPoliceDragging == ply then ply.PPPoliceDraggedBy.PPPoliceDragging = nil end
        end
        ply.PPPoliceDraggedBy = nil
        PP.Drags[ply] = nil

        if IsValid(ply.PPPoliceDragging) then
            local target = ply.PPPoliceDragging
            if target.PPPoliceDraggedBy == ply then target.PPPoliceDraggedBy = nil PP.Drags[target] = nil end
        end
        ply.PPPoliceDragging = nil
    end

    local function externalPresentation(ply)
        return ply:GetNWBool("PPChar_NoActiveCharacter", false) or ply.PPChar_NoCharacterState
            or ply:GetNWBool("sam_cloaked", false) or ply:GetNWBool("PP_CoreStaffNoClipActive", false) or ply.PP_CoreStaffNoClipActive
            or ply:GetNWBool("WZM_IsSleeping", false) or ply:GetNW2Bool("CH_AdvMedic_IsUnconscious", false)
            or ply:GetNWBool("PP_VJ_Possessing", false) or ply.VJ_IsControllingNPC == true
            or IsValid(ply.TranqRagdoll) or (PPReprint and PPReprint.IsPrinting and PPReprint.IsPrinting(ply))
    end
    local function equipCuffs(ply, state)
        if not state or PP.Cuffs[ply] ~= state or not sameContext(ply, state.context)
            or not ply:Alive() or ply:InVehicle() or PP.IsStunned(ply) or ply:GetObserverMode() ~= OBS_MODE_NONE then return end
        if not ply:HasWeapon("weapon_rpt_cuffed") then ply:Give("weapon_rpt_cuffed") end
        if PP.Cuffs[ply] ~= state or not sameContext(ply, state.context) then return end
        ply:SelectWeapon("weapon_rpt_cuffed")
        if PP.Cuffs[ply] == state and sameContext(ply, state.context) then PP.ApplyCuffedBones(ply) end
    end

    function PP.EndStun(ply, expected, restore)
        local state = PP.Stuns[ply]
        if not state or expected and state ~= expected then return false end
        PP.Stuns[ply] = nil
        timer.Remove(state.timer)
        releaseHold(ply, state)
        local rag = state.rag
        if IsValid(ply) then
            local current = sameContext(ply, state.context)
            local view = ply:GetViewEntity()
            local ownedView = view == rag or not IsValid(rag) and view == ply and ply.PPPoliceStunRagdoll == rag
            ply:SetNW2Bool("pp_police_stunned", false)
            if ownedView then
                local view = current and IsValid(state.view) and state.view or ply
                ply:SetViewEntity(view)
            end
            -- Une caméra peut avoir repris la vue pendant les cinq secondes du taser.
            -- La visibilité et la solidité restent à restituer indépendamment de la caméra.
            if not externalPresentation(ply) then
                if IsValid(state.visibleWeapon) and state.visibleWeapon == ply:GetActiveWeapon() then
                    ply:DrawWorldModel(true)
                end
                if ply:GetNoDraw() then ply:SetNoDraw(current and state.noDraw or false) end
                if bit.band(ply:GetSolidFlags(), FSOLID_NOT_SOLID) ~= 0 and not (current and state.notSolid)
                    and not (PPSpawnGuard and PPSpawnGuard.Active(ply)) then
                    ply:SetNotSolid(false)
                    ply:CollisionRulesChanged()
                end
                if ownedView and current and restore ~= false and ply:Alive() and not ply:IsFrozen() then
                    local position = IsValid(rag) and rag:GetPos() or ply:GetPos()
                    ply:SetPos(position + Vector(0, 0, 8))
                    ply:SetEyeAngles(state.eye)
                end
            end
            if ply.PPPoliceStunRagdoll == rag then ply.PPPoliceStunRagdoll = nil ply.PPPoliceStunEyeAngles = nil end
            if ply:GetNW2Entity("PP.Police.Body") == rag then ply:SetNW2Entity("PP.Police.Body", NULL) end
            if current and restore ~= false then equipCuffs(ply, PP.Cuffs[ply]) end
        end
        if IsValid(rag) then rag:Remove() end
        return true
    end

    function PP.Stun(ply, officer)
        if not IsValid(ply) or not ply:IsPlayer() or not ply:Alive() then return false end
		if PPStaffSafety and PPStaffSafety.HasStatusImmunity(ply) then return false end
        if IsValid(officer) and PPLimbo and not PPLimbo.CanInteract(officer,ply) then return false end
        if isfunction(ply.HasGodMode) and ply:HasGodMode() then return false end
        if PP.IsStunned(ply) then return false end
        local ctx = context(ply)
        if not ctx then return false end

        clearDrag(ply)

        local rag = ents.Create("prop_ragdoll")
        if not IsValid(rag) then return false end

        local disguise = PPChar and PPChar.Disguise
        local cover = disguise and disguise.BodyAppearance and disguise.BodyAppearance(ply)
        rag:SetModel(cover and cover.model or ply:GetModel())
        rag:SetPos(ply:GetPos())
        rag:SetAngles(Angle(0, ply:EyeAngles().y, 0))
        rag:SetSkin(ply:GetSkin() or 0)
        rag:Spawn()
        rag:Activate()

        if cover and CH_AdvMedic and CH_AdvMedic.ApplyBodyAppearance then
            CH_AdvMedic.ApplyBodyAppearance(rag, cover)
        else
            for i = 0, ply:GetNumBodyGroups() - 1 do
                rag:SetBodygroup(i, ply:GetBodygroup(i))
            end
            rag:SetModelScale(ply:GetModelScale(),0)
            rag:SetColor(ply:GetColor()) rag:SetMaterial(ply:GetMaterial())
            for i=0,#ply:GetMaterials()-1 do rag:SetSubMaterial(i,ply:GetSubMaterial(i) or "") end
        end
        rag:SetNW2Vector("PPPlayerColor", cover and cover.player_color or ply:GetPlayerColor())

        local velocity = ply:GetVelocity()
        for i = 0, rag:GetPhysicsObjectCount() - 1 do
            local phys = rag:GetPhysicsObjectNum(i)
            if IsValid(phys) then
                phys:SetVelocity(velocity)
            end
        end

        PP.StunSerial = (PP.StunSerial or 0) + 1
        local state = {context=ctx, allied=PP.AlliedAction(ply,officer), rag=rag, eye=ply:EyeAngles(), view=ply:GetViewEntity(), noDraw=ply:GetNoDraw(), notSolid=bit.band(ply:GetSolidFlags(), FSOLID_NOT_SOLID) ~= 0,
            timer="pp_police_stun_" .. ply:EntIndex() .. "_" .. PP.StunSerial}
        PP.Stuns[ply] = state
        acquireHold(ply, state, ctx)
        ply.PPPoliceStunRagdoll = rag
        ply.PPPoliceStunEyeAngles = ply:EyeAngles()
        ply:SetNW2Bool("pp_police_stunned", true)
        ply:SetViewEntity(rag)
        local weapon = ply:GetActiveWeapon()
        if IsValid(weapon) and not weapon:GetNoDraw() then
            state.visibleWeapon = weapon
            ply:DrawWorldModel(false)
        end
        ply:SetNoDraw(true)
        ply:SetNotSolid(true)
        timer.Create(state.timer, 5, 1, function()
            PP.EndStun(ply, state)
        end)
        local notified = pcall(hook.Run, "PP.Augmentations.BodyCreated", ply, rag, cover and cover.uniform)
        if not notified then ErrorNoHalt("[PP Police] Un observateur du corps de stun a échoué.\n") end
        if PP.Stuns[ply] ~= state or not sameContext(ply, ctx) then return false end
        ply:EmitSound("rptstungunmain.mp3", 65, 100, 0.65)

        return true
    end

    local releaseCuffs
    function PP.Cuff(ply, officer, source)
        if IsValid(officer) and PPLimbo and not PPLimbo.CanInteract(officer,ply) then return false end
        local contact = PP.InteractionEntity(ply)
        if not contact or PP.IsCuffed(ply) then return false end
        if PPStaffSafety and PPStaffSafety.HasStatusImmunity(ply) then return false end
        local ctx = context(ply)
        if not ctx then return false end
        local active = ply:GetActiveWeapon()
        ply.PPPoliceOldWeapon = IsValid(active) and active:GetClass() or nil
        local state = {context=ctx, oldWeapon=ply.PPPoliceOldWeapon, allied=PP.AlliedAction(ply,source or officer)}
        PP.Cuffs[ply] = state
        syncMovementHooks()
        ply:SetNW2Bool("pp_police_cuffed", true)
        clearDrag(ply)
        PP.SyncRestraints(ply)
        if contact == ply then equipCuffs(ply, state) end
        if PP.Cuffs[ply] ~= state or not sameContext(ply, ctx) then
            if PP.Cuffs[ply] == state then releaseCuffs(ply, state, false) end
            return false
        end

        PP.Notify(ply, "Vous avez été menotté.")
        if IsValid(officer) then
            PP.Notify(officer, "Joueur menotté.")
        end

        hook.Run("ProjetPatatePolice:Cuffed", ply, officer)
        return true
    end

    releaseCuffs = function(ply, state, restore)
        if PP.Cuffs[ply] ~= state then return false end
        PP.Cuffs[ply] = nil
        ply:SetNW2Bool("pp_police_cuffed", false)
        PP.SyncRestraints(ply)
        syncMovementHooks()
        clearDrag(ply)
        PP.ResetCuffedBones(ply)
        ply:StripWeapon("weapon_rpt_cuffed")

        local oldWeapon = state and state.oldWeapon
        ply.PPPoliceOldWeapon = nil
        if restore and state and sameContext(ply, state.context) and isstring(oldWeapon) and ply:HasWeapon(oldWeapon) then
            ply:SelectWeapon(oldWeapon)
        end
        return true
    end
    function PP.UnCuff(ply, officer)
        if IsValid(officer) and PPLimbo and not PPLimbo.CanInteract(officer,ply) then return false end
        if not IsValid(ply) or not ply:IsPlayer() or not PP.IsCuffed(ply) then return false end
        local ctx = context(ply)
        releaseCuffs(ply, PP.Cuffs[ply], true)
        if not sameContext(ply, ctx) then return false end
        PP.Notify(ply, "Vos menottes ont été retirées.")
        if IsValid(officer) then
            PP.Notify(officer, "Menottes retirées.")
        end

        hook.Run("ProjetPatatePolice:UnCuffed", ply, officer)
        return true
    end

	hook.Add("PP.Staff.StatusImmunityEnabled", "PP.Police.Immunity", function(ply)
		PP.EndStun(ply, nil, true)
		PP.UnCuff(ply)
	end)

    function PP.ToggleDrag(ply, officer)
        if not IsValid(ply) or not IsValid(officer) then return false end
        if PPLimbo and not PPLimbo.CanInteract(officer,ply) then return false end
        if not PP.IsCuffed(ply) then return false end
        if ply:GetPos():DistToSqr(officer:GetPos()) > 16000 then return false end
        local source, destination = context(officer), context(ply)
        if not source or not destination then return false end

        if ply.PPPoliceDraggedBy == officer then
            ply.PPPoliceDraggedBy = nil
            officer.PPPoliceDragging = nil
            PP.Drags[ply] = nil
            PP.Notify(officer, "Vous relâchez la personne menottée.")
            return true
        end

        if IsValid(ply.PPPoliceDraggedBy) then
            ply.PPPoliceDraggedBy.PPPoliceDragging = nil
        end
        if IsValid(officer.PPPoliceDragging) then
            officer.PPPoliceDragging.PPPoliceDraggedBy = nil
        end

        ply.PPPoliceDraggedBy = officer
        officer.PPPoliceDragging = ply
        PP.Drags[ply] = {source=source, destination=destination, officer=officer}
        PP.Notify(officer, "Vous saisissez la personne menottée.")
        return true
    end

    local function removeMoveButtons(mv, mask)
        if not mv or not isfunction(mv.GetButtons) or not isfunction(mv.SetButtons) then return end
        mv:SetButtons(bit.band(mv:GetButtons(), bit.bnot(mask)))
    end

    applyCuffedMove = function(ply, mv)
        if not PP.IsCuffed(ply) then return end

        mv:SetMaxClientSpeed(80)
        mv:SetMaxSpeed(80)
        removeMoveButtons(mv, IN_JUMP + IN_ATTACK + IN_ATTACK2 + IN_RELOAD)

        local officer = ply.PPPoliceDraggedBy
        if IsValid(officer) then
            local drag = PP.Drags[ply]
            if not drag or drag.officer ~= officer or not sameContext(officer, drag.source) or not sameContext(ply, drag.destination)
                or PPLimbo and not PPLimbo.CanInteract(officer, ply) then clearDrag(ply) return end
            local position, officerPosition = ply:GetPos(), officer:GetPos()
            if position:DistToSqr(officerPosition) <= 40000 then
                local delta = officerPosition - position
                local horizontal = Vector(delta.x, delta.y, 0)
                local distance = horizontal:Length()
                if distance > 70 then
                    horizontal:Normalize()
                    local speed = math.Clamp((distance - 70) * 4, 80, 260)
                    local velocity = mv:GetVelocity()
                    mv:SetVelocity(Vector(horizontal.x * speed, horizontal.y * speed, velocity.z))
                end
            else
                clearDrag(ply)
            end
        end
    end

    hook.Add("PlayerSwitchWeapon", "ProjetPatatePolice_BlockWeaponSwitch", function(ply, oldWep, newWep)
        if PP.IsStunned(ply) then return true end
        if not PP.IsCuffed(ply) then return end
        if IsValid(newWep) and newWep:GetClass() == "weapon_rpt_cuffed" then return end
        return true
    end)

    hook.Add("PlayerCanPickupWeapon", "ProjetPatatePolice_BlockPickup", function(ply, wep)
        if PP.IsStunned(ply) then return false end
        if PP.IsCuffed(ply) and IsValid(wep) and wep:GetClass() ~= "weapon_rpt_cuffed"
            and not PP.Restoring(ply, wep:GetClass()) then
            return false
        end
    end)

    hook.Add("CanPlayerSuicide", "ProjetPatatePolice_BlockSuicide", function(ply)
        if PP.IsCuffed(ply) or PP.IsStunned(ply) then return false end
    end)

    hook.Add("PlayerSpawnProp", "ProjetPatatePolice_BlockProps", function(ply)
        if PP.IsCuffed(ply) or PP.IsStunned(ply) then return false end
    end)

    hook.Add("PlayerUse", "ProjetPatatePolice_BlockUse", function(ply)
        if PP.IsStunned(ply) then return false end
    end)

    local function resetActor(ply, lifetime, keep)
        if lifetime then PP.Lives[ply] = (PP.Lives[ply] or 0) + 1 end
        for weapon, action in pairs(PP.Actions) do
            if action.owner == ply or action.target == ply then
                if lifetime or not sameContext(action.owner, action.source) or not sameContext(action.target, action.destination) then
                    PP.CancelCuffAction(weapon, action)
                end
            end
        end
        local stun = PP.Stuns[ply]
        if stun and (lifetime or not sameContext(ply, stun.context)) then PP.EndStun(ply, stun, false) end
        local cuffs = PP.Cuffs[ply]
        if keep and cuffs and PP.SameActor(ply, cuffs.context.actor) then
            cuffs.context.life = PP.Lives[ply]
        elseif IsValid(ply) and cuffs and (lifetime or not sameContext(ply, cuffs.context)) then
            releaseCuffs(ply, cuffs, false)
        end
        for target, drag in pairs(PP.Drags) do
            if target == ply or drag.officer == ply then
                if lifetime or not sameContext(target, drag.destination) or not sameContext(drag.officer, drag.source) then clearDrag(target) end
            end
        end
        moveOrigins[ply] = nil
    end
    hook.Add("PP_Critical_ActorChanged", "ProjetPatatePolice_Actor", function(ply) resetActor(ply, false) end)
    hook.Add("PlayerDeath", "ProjetPatatePolice_ResetDeath", function(ply)
        resetActor(ply, true, PP.ContinuingDeath(ply))
    end)
    hook.Add("PlayerSilentDeath", "ProjetPatatePolice_ResetSilentDeath", function(ply) resetActor(ply, true) end)
    hook.Add("Aden_DC_BeforeCharacterSelected", "ProjetPatatePolice_Change", function(ply) resetActor(ply, true) end)
    hook.Add("PlayerSpawn", "ProjetPatatePolice_ResetSpawn", function(ply)
        local returning = PP.Returning(ply)
        resetActor(ply, true, returning)
        ply:SetNW2Entity("PP.Police.Body", NULL)
        local cuffs = PP.Cuffs[ply]
        if returning and cuffs then timer.Simple(0, function()
            if IsValid(ply) then equipCuffs(ply, cuffs) end
        end) end
    end)
    hook.Add("PlayerDisconnected", "ProjetPatatePolice_ResetDisconnect", function(ply)
        resetActor(ply, true)
        PP.Cuffs[ply], PP.Holds[ply], PP.Lives[ply] = nil, nil, nil
        syncMovementHooks()
        clearDrag(ply)
    end)

    hook.Add("WeaponEquip", "ProjetPatatePolice_TaserAmmo", function(weapon, ply)
        if not IsValid(weapon) or not IsValid(ply) then return end
        if weapon:GetClass() == "weapon_rpt_stungun" then
            ply:GiveAmmo(20, "Pistol", true)
        end
    end)
    syncMovementHooks()
end

end

