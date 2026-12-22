-- oink.industries
-- lua source: addons/pp_equipment/lua/pp/equipment/modules/compat/runtime/cl_outfit_visibility.lua
-- Le rig inclut plusieurs ajustements sous la cagoule. Chaque os de commutation
-- est identifié une fois par modèle. Seules les variations de tenue déclenchent un changement.
local previous=PPRuntimeFixes.OutfitVisibility
if previous and previous.Reset then previous.Reset() end
local V={}
PPRuntimeFixes.OutfitVisibility=V
local cached={}
local states=setmetatable({},{__mode="k"})
local zero,one=Vector(0,0,0),Vector(1,1,1)
-- Le support suit la hauteur du front en X et la profondeur en Y.
-- Garder la paroi devant la cagoule jusqu'au bord de la coiffe.
local capFit=Vector(.94,1.10,1.012)
local softFit=Vector(.97,1.09,1.012)
local cowlFit=Vector(1,1.07,1.012)
local function rule(name)
    if name:StartWith("FIM.CowlSwitch.") then return name:StartWith("FIM.CowlSwitch.Full.") and "Full" or "uncovered" end
    local shape=name:match("%.CowlFit%.(%a+)$")
    if shape then return shape end
    if name=="FIM.Mask.PilotVisibility" or name=="FIM.NRBC.Visibility" then return "mask" end
    if name=="FIM.Infiltration.Visibility" or name=="FIM.BallisticMask.Visibility" then return "helmet" end
    if name=="FIM.Helmet.ChinStrap" then return "strap" end
    if name:StartWith("FIM.Ghillie.OLEDClearance") then return "free" end
    if name:StartWith("FIM.Kevlar.Accessory.") or name:StartWith("FIM.Backpack.Kevlar.") then return "gear" end
    if name:StartWith("FIM.Oxygen.Visibility.") then return "oxygen" end
end
local function slots(ent,model)
    local n=ent:GetBoneCount()
    if not n or n<1 then return end
    local cache=cached[model]
    if cache and cache.count==n then return cache end
    -- Le moteur peut déjà annoncer le nombre d'os sans disposer
    -- de leur nom. Attendre la mise en place effective du squelette.
    local first = ent:GetBoneName(0)
    if not first or first == "" or first == "__INVALIDBONE__" then return end
    local out, missing = {count = n}, nil
    for id = 0, n - 1 do
        local name = id == 0 and first or ent:GetBoneName(id) or ""
        if name == "__INVALIDBONE__" then
            missing = missing or {}
            missing[id] = true
        elseif name:StartWith("FIM.") then
            local key = rule(name)
            if key then out[#out + 1] = {index = id, rule = key, name = name} end
        end
    end
    -- Certaines variantes de cagoule sont écartées du dessin courant
    -- par le moteur. Leur nom reste résoluble à partir du support principal.
    if missing then
        local function complete(name, key)
            local id = ent:LookupBone(name)
            if not id or not missing[id] then return end
            missing[id] = nil
            out[#out + 1] = {index = id, rule = key, name = name}
        end
        for i = 1, #out do
            local name = out[i].name
            if not name:StartWith("FIM.CowlSwitch.") then
                complete("FIM.CowlSwitch.Bare." .. name, "uncovered")
                complete("FIM.CowlSwitch.Full." .. name, "Full")
                if not next(missing) then break end
            end
        end
    end
    if #out==0 then return end
    cached[model]=out
    return out
end
local function release(ent,state)
    if not state or not IsValid(ent) then return end
    for _,entry in ipairs(state.bones) do
        local n=entry.index
        if state.owned[n] and n<ent:GetBoneCount() and ent:GetManipulateBoneScale(n)==state.owned[n] then
            ent:ManipulateBoneScale(n,one)
        end
    end
    states[ent]=nil
end
function V.Reset()
    for ent,state in pairs(states) do release(ent,state) end
    cached={}
end
function V.Update(ent)
    if not IsValid(ent) then return end
    local model=ent:GetModel()
    local state=states[ent]
    if state and state.model~=model then release(ent,state) state=nil end
    local equipment=PPChar and PPChar.OutfitEquipment
    if not equipment or not equipment.UnifiedModels[model] then return end
    if not state then
        local bones=slots(ent,model)
        if not bones then return end
        state={model=model,bones=bones,owned={}}
        states[ent]=state
    end
    local hat,cowl,mask,vest=ent:GetBodygroup(1),ent:GetBodygroup(2),ent:GetBodygroup(3),ent:GetBodygroup(6)
    if state.hat==hat and state.cowl==cowl and state.mask==mask and state.vest==vest then return end
    state.hat,state.cowl,state.mask,state.vest=hat,cowl,mask,vest
    local helmet=hat>=6 and hat<=11
    local show={
        Full=cowl==1,Half=cowl==2,Bare=cowl==0,uncovered=cowl~=1,
        mask=hat~=12,helmet=helmet,strap=not (mask==7 and helmet),
        free=vest==0,gear=vest>0,oxygen=vest>0 and mask==4 and hat~=12
    }
    local changed=false
    for _,entry in ipairs(state.bones) do
        local id=entry.index
        local hide=show[entry.rule]==false
        local fit
        if entry.name=="FIM.Mask.PilotVisibility" and mask==7 and not hide then
            if hat==2 or hat==5 then fit=capFit
            elseif hat>=1 and hat<=4 then fit=softFit
            elseif cowl~=0 then fit=cowlFit end
        end
        if hide or fit or state.owned[id] then
            local scale=hide and zero or fit or one
            local current=ent:GetManipulateBoneScale(id)
            if current~=scale and (hide or fit or current==state.owned[id]) then
                ent:ManipulateBoneScale(id,scale)
                changed=true
            end
            state.owned[id]=hide and zero or fit
        end
    end
    if changed and ent.InvalidateBoneCache then ent:InvalidateBoneCache() end
end
hook.Add("PrePlayerDraw", "PP.Outfit.Visibility", function(ply, flags)
    -- Les deux passes du modèle partagent la même géométrie. Les appels
    -- directs aux aperçus continuent de vérifier tous les groupes.
    local state = states[ply]
    local frame = FrameNumber()
    if state and state.frame == frame and state.model == ply:GetModel()
        and flags and bit.band(flags, STUDIO_TRANSPARENCY or 0x80000000) ~= 0 then return end
    V.Update(ply)
    state = states[ply]
    if state then state.frame = frame end
end)
hook.Add("NotifyShouldTransmit", "PP.Outfit.Visibility", function(ent, visible)
    local state = visible and states[ent]
    if state then state.hat, state.frame = nil, nil end
end)
hook.Add("OnReloaded","PP.Outfit.Visibility",V.Reset)
return true

