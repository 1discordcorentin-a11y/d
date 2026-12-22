-- oink.industries
-- lua source: addons/pp_clinic/lua/pp/clinic/modules/augmentations/sh_bodies.lua
local A=PP_Augmentations
if SERVER then
    function A.AttachBody(ply,body)
        if not IsValid(ply) or not ply:IsPlayer() or not IsValid(body)
            or body:GetClass()~="prop_ragdoll" or body.PP_AugBodySnapshot then return end
        if not ply.PP_AugData or ply.PP_AugCharacter~=A.CharacterID(ply) then return end
        local data={slots={}}
        for slot=1,4 do
            local value=ply.PP_AugData.slots[tostring(slot)]

            if value and value.id==ply:GetNW2Int("PP_Aug_Limb"..slot,0) and A.GetDefinition(slot,value.id) then
                data.slots[tostring(slot)]=table.Copy(value)
                body:SetNW2Int("PP_Aug_Limb"..slot,value.id)
                body:SetNW2Int("PP_Aug_Limb"..slot.."Hide",value.hide or 0)
            end
        end
        body.PP_AugBodySnapshot=data
        if not next(data.slots) then return end
        body:SetNW2Bool("PP_Aug_Body",true)
        A.SyncVisuals(body,data)

        body:CallOnRemove("PPAug.Body",function(ent) A.RemoveVisuals(ent) end)
    end
    hook.Add("PP.Augmentations.BodyCreated","PP.Augmentations.Body",A.AttachBody)
    hook.Add("CreateEntityRagdoll","PP.Augmentations.Body",A.AttachBody)
    return
end

local function drawBody(body,flags)
    A.RestoreLimbBones(body)
    if A.ShouldPrepareCulling and not A.ShouldPrepareCulling(body,flags) then
        body.PPAugPreparedWorldLimbs=nil
        local original=body.PPAugBodyPreviousDraw
        if original then return original(body,flags) end
        return body:DrawModel(flags)
    end
    local plan=A.PrepareWorldLimbs(body)
    body.PPAugPreparedWorldLimbs=plan
    if plan then A.HideLimbBones(body,plan.slots) end
    local original=body.PPAugBodyPreviousDraw
    local ok,err=xpcall(function()
        if original then original(body, flags) else body:DrawModel(flags) end
    end,debug.traceback)
    A.RestoreLimbBones(body)
    if not ok and (A.NextBodyError or 0)<RealTime() then
        A.NextBodyError=RealTime()+5 ErrorNoHalt("[PP Implants corps] "..tostring(err).."\n")
    end
end
function A.InstallBodyRenderer(body)
    if not A.IsLimbBody(body) or body.PPAugBodyRenderer or body.PPUncoveredOutfit then return end
    body.PPAugBodyRenderer=true
    body.PPAugBodyPreviousDraw=body.RenderOverride
    body.RenderOverride=drawBody
end

local function changed(body, _, _, enabled)
    if enabled then timer.Simple(0, function() A.InstallBodyRenderer(body) end) end
end

local function watch(body)
    if body:GetClass() ~= "prop_ragdoll" then return end
    -- Le marqueur du corps peut arriver après sa première entrée dans la PVS.
    body:SetNW2VarProxy("PP_Aug_Body", changed)
    A.InstallBodyRenderer(body)
end
timer.Remove("PP.Augmentations.Bodies")
hook.Remove("EntityNetworkedVarChanged", "PP.Augmentations.Body")
hook.Add("NetworkEntityCreated", "PP.Augmentations.Body", watch)
hook.Add("NotifyShouldTransmit", "PP.Augmentations.Body", function(ent, present)
    if present then watch(ent) end
end)
for _, body in ipairs(ents.FindByClass("prop_ragdoll")) do watch(body) end

