-- oink.industries
-- lua source: addons/pp_clinic/lua/pp/clinic/modules/augmentations/sh_core.lua
local A = PP_Augmentations
A.Items[6][5] = {
    Name = "Pathfinder / reconnaissance",
    Icon = ((PP and PP.UI and PP.UI.IconMaterial and PP.UI.IconMaterial("implant_pathfinder","geralts_augmentations/ui/eye.png")) or Material("geralts_augmentations/ui/eye.png")),
    Parameters = {Pathfinder = true},
    Money = 0,
    Description = "Implant de service. Sonar, thermographie et balises. Réservé aux spécialisations de reconnaissance autorisées."
}
A.Items[6][6] = {
    Name="Relais visuel d'escouade", Money=24000,
    EyeMaterial="geralts_augmentations/eyes/blue_robot_eye",
    Icon=((PP and PP.UI and PP.UI.IconMaterial and PP.UI.IconMaterial("squad_view","geralts_augmentations/ui/eye.png")) or Material("geralts_augmentations/ui/eye.png")),
    Parameters={SquadView=true},
    Description="Permet de voir à travers les yeux d'un équipier, y compris à terre. Touche Zoom : équipier suivant (1 seconde entre deux appuis)."
}
A.Items[6][7] = {
    Name="Optique à grossissement", Money=54000,
    Icon=((PP and PP.UI and PP.UI.IconMaterial and PP.UI.IconMaterial("eye_zoom","geralts_augmentations/ui/eye.png")) or Material("geralts_augmentations/ui/eye.png")),
    Parameters={OpticalZoom=true},
    Description="Touche Zoom : activer/couper le grossissement optique x3. Utilise la batterie des implants oculaires."
}
A.EyeModes = {{"Nightvision", "NOCTURNE"}, {"Thermalvision", "THERMIQUE"}, {"Echolocation", "ÉCHOLOCATION"}, {"OpticalZoom", "GROSSISSEMENT"}}
A.Items[6][8] = {
    Name="Vision nocturne", Money=67500,
    Icon=((PP and PP.UI and PP.UI.IconMaterial and PP.UI.IconMaterial("implant_nightvision","geralts_augmentations/ui/eye.png")) or Material("geralts_augmentations/ui/eye.png")),
    EyeMaterial="geralts_augmentations/eyes/green_robot_eye",
    Parameters={Nightvision=true},
    Description="Touche Zoom : vision nocturne sans casque. Consomme la batterie des implants oculaires."
}
A.StateFields = {
    {"PP_Aug_Eyes","Int",0}, {"PP_Aug_EyeVariant","Int",1},
    {"PP_Aug_EyeMode","Int",0,private=true}, {"PP_Aug_EyeBattery","Float",100,private=true},
    {"PP_Aug_EyeCooldown","Bool",false,private=true}, {"PP_Aug_Energy","Float",100,private=true},
    {"PP_Aug_Run","Float",0,private=true}, {"PP_Aug_Jump","Float",0,private=true},
    {"PP_Aug_ActiveCount","Int",0}, {"PP_Aug_Cloak","Bool",false},
    {"PP_Aug_Installing","Float",0,private=true}
}
for slot=1,4 do
    for _,suffix in ipairs({"","Hide","Skin"}) do
        A.StateFields[#A.StateFields+1]={"PP_Aug_Limb"..slot..suffix,"Int",0}
    end
end
local fields = {}
for _, field in ipairs(A.StateFields) do
    fields[field[1]] = field
    if not field.private then field.getter = "GetNW2" .. field[2] end
end
if SERVER then
    -- Le composant privé d'exécution est la seule projection de l'énergie,
    -- des multiplicateurs et du temps de pose. Aucun champ sur les autres joueurs.
    function A.SetPrivateState(ply, key, value)
        local field = fields[key]
        if not field or not field.private then return end
        local state = ply.PP_AugPrivate
        if not state then state = {} ply.PP_AugPrivate = state end
        if state[key] == value then return end
        state[key] = value
        ply.PP_AugRuntimeDirty = true
    end
end

function A.CharacterID(ply)
    if not IsValid(ply) or not ply:IsPlayer() then return 0 end
    if SERVER then
        local char = Aden_DC and Aden_DC:GetActiveCharacter(ply)
        return math.max(0, math.floor(tonumber(char and char.index) or 0))
    end
    local id=PPChar and PPChar.ReadPlayerState and PPChar.ReadPlayerState(ply,"PPChar_CharacterID",0)
        or ply:GetNWInt("PPChar_CharacterID",0)
    return math.max(0,math.floor(tonumber(id) or 0))
end
function A.ReadState(ply,key,kind,fallback)
    if not IsValid(ply) then return fallback end
    if PPChar and PPChar.ReadPlayerState and key:sub(1,7)=="PPChar_" then
        return PPChar.ReadPlayerState(ply,key,fallback)
    end
    local state=CLIENT and key:sub(1,7)=="PP_Aug_" and ply==LocalPlayer() and A.Client
    if state then
        local critical=PP_Core and PP_Core.Critical
        if critical and (not critical.OwnActor or state.actor~=critical.ActorKey(critical.OwnActor)) then return fallback end
        if not state.ready or state.character~=A.CharacterID(ply) then return fallback end
        if state.runtime then
            local value=state.runtime[key]
            if value~=nil then return value end
        end
    end
    local field = fields[key]
    if field and field.private then
        local stored = SERVER and ply.PP_AugPrivate
        if stored and stored[key] ~= nil then return stored[key] end
        return fallback
    end
    return ply[field and field.getter or "GetNW" .. kind](ply, key, fallback)
end
function A.NormalizeRuntime(raw)
    local values={}
    if not istable(raw) then return values end
    for _,field in ipairs(A.StateFields) do
        local key,kind,fallback=field[1],field[2],field[3]
        if raw[key]~=nil then
            local value=raw[key]
            if kind=="Bool" then value=value==true
            else value=A.Finite(value,fallback) if kind=="Int" then value=math.floor(value) end end
            values[key]=value
        end
    end
    return values
end
function A.CanOperate(ply)
    return IsValid(ply) and ply:IsPlayer() and ply:Alive() and A.CharacterID(ply) > 0
        and not A.ReadState(ply,"PPChar_NoActiveCharacter","Bool",false)
        and not ply:GetNWBool("WZM_IsSleeping", false)
        and not ply:GetNWBool("PP_Medic_Downed", false)
        and not ply:GetNW2Bool("CH_AdvMedic_IsUnconscious", false)
        and not ply.WakeTime and not IsValid(ply.TranqRagdoll)
        and not (PPReprint and PPReprint.IsPrinting(ply))
end
-- Une IEM coupe les effets, jamais les pièces, leur capacité ni leur représentation.
function A.Powered(ply)
    return not (PPGM and PPGM.EMP and PPGM.EMP.Active(ply)) and A.CanOperate(ply)
end

function A.PathfinderAccess(ply)
    local pf = PPPathfinder
    return pf and pf.HasSpecializationAccess and pf.HasSpecializationAccess(ply) == true or false
end
local pathfinderAccess = A.PathfinderAccess
local function activeEye(ply, id)
    if id == 0 and A.Config.AutoPathfinder then
        return A.PathfinderAccess(ply) and 5 or 0
    end
    if id == 5 and not A.PathfinderAccess(ply) then return 0 end
    return id
end
A.ResolveEye = activeEye
local function eyeID(ply)
    return activeEye(ply, A.ReadState(ply,"PP_Aug_Eyes","Int",0))
end
A.EyeID = eyeID
local function hasPathfinder(ply)
    -- Le cas 5 passe toujours par un contrôle de spécialisation, y compris
    -- quand le dispositif oculaire est attribué automatiquement.
    if A.EyeID == eyeID and A.PathfinderAccess == pathfinderAccess then return eyeID(ply) == 5 end
    return A.PathfinderAccess(ply) and A.EyeID(ply) == 5
end
A.HasPathfinder = hasPathfinder
function A.UsesPathfinderPolicy(policy)
    return policy == PPPathfinder and A.PathfinderAccess == pathfinderAccess
        and A.EyeID == eyeID and A.HasPathfinder == hasPathfinder
end
function A.OwnsZoom(ply)
    local id = A.EyeID(ply)
    return id > 0 and id ~= 5 and id ~= 6
end

function A.WeaponOwnsZoom(ply)
    if not IsValid(ply) then return false end
    local weapon=ply:GetActiveWeapon()
    if not IsValid(weapon) or not weapon.ARC9 then return false end
    if ply:KeyDown(IN_USE) then return true end
    return CLIENT and (input.IsKeyDown(KEY_LALT) or input.IsKeyDown(KEY_RALT)) or false
end
function A.Finite(value, fallback)
    value = tonumber(value)
    if not value or value ~= value or math.abs(value) == math.huge then return fallback or 0 end
    return value
end

function A.PurchaseKey(slot, id)
    if slot == 5 then return "chip:" .. id end
    if slot == 6 then return "eye:" .. id end
    return "limb:" .. slot .. ":" .. id
end

function A.SaleValue(definition, data, slot, id)
    local receipts = data and data.purchases
    local receipt = receipts and receipts[A.PurchaseKey(slot, id)]
    local price = receipt and receipt.paid or math.max(0, math.floor(A.Finite(definition.Money)))
    local now = os.time() + (CLIENT and A.ClinicClockOffset or 0)
    if receipt and PP_Core.IsRecentPurchase(receipt.at, now) then return price, true end
    return math.floor(price * math.Clamp(A.Config.SellMultiplier, 0, 1)), false
end

local function retainPurchase(data, raw, slot, id)
    local key = A.PurchaseKey(slot, id)
    local item = raw.purchases[key]
    if not istable(item) then return end
    local paid, at = A.Finite(item.paid, -1), A.Finite(item.at)
    if paid < 0 or paid > 2147483647 or paid % 1 ~= 0 or at < 1 or at % 1 ~= 0 then return end
    data.purchases[key] = {paid = paid, at = at}
end

local function readLimb(slots, slot, key)
    local limb = slots and (slots[key] or slots[slot])
    local id = istable(limb) and math.floor(A.Finite(limb.id))
    local definition = id and A.Items[slot][id]
    if definition then return limb, id, definition end
end

local function hasChip(chips, id, key)
    return chips and (chips[key] == true or chips[id] == true)
end

local function readEye(raw)
    local id = math.floor(A.Finite(raw.eyes))
    return A.Items[6][id] and id or 0
end

function A.Normalize(raw)
    raw = istable(raw) and raw or {}
    local data = {slots = {}, chips = {}, eyes = 0, eyeVariant = 1}
    local slots = istable(raw.slots) and raw.slots
    local chips = istable(raw.chips) and raw.chips
    for slot = 1, 4 do
        local key = tostring(slot)
        local limb, id = readLimb(slots, slot, key)
        if limb then
            local col = istable(limb.color) and limb.color or {}
            data.slots[key] = {
                id = id, health = 100,
                skin = math.Clamp(math.floor(A.Finite(limb.skin)), 0, 15),
                hide = math.Clamp(math.floor(A.Finite(limb.hide)), 0, 3),
                color = {r = math.Clamp(math.floor(A.Finite(col.r, 255)), 0, 255),
                    g = math.Clamp(math.floor(A.Finite(col.g, 255)), 0, 255),
                    b = math.Clamp(math.floor(A.Finite(col.b, 255)), 0, 255)}
            }
        end
    end
    for id = 1, #A.Items[5] do
        local key = tostring(id)
        if hasChip(chips, id, key) then data.chips[key] = true end
    end
    data.eyes = readEye(raw)
    if istable(raw.purchases) then
        data.purchases = {}
        for slot, item in pairs(data.slots) do retainPurchase(data, raw, tonumber(slot), item.id) end
        for id in pairs(data.chips) do retainPurchase(data, raw, 5, id) end
        if data.eyes > 0 then retainPurchase(data, raw, 6, data.eyes) end
    end
    local definition = A.Items[6][data.eyes]
    local variants = definition and definition.EyeMaterial
    data.eyeVariant = istable(variants) and math.Clamp(math.floor(A.Finite(raw.eyeVariant, 1)), 1, #variants) or 1
    return data
end
function A.GetDefinition(slot, id)
    return A.Items[slot] and A.Items[slot][id]
end
function A.IsK9(ent)
    if not IsValid(ent) then return false end
    if ent.IsPlayer and ent:IsPlayer() then
        if PPChar and PPChar.PlayerIsK9 then return PPChar.PlayerIsK9(ent) end
        return ent:GetNWBool("PPChar_IsK9",false)
    end
    local model=string.lower(ent.GetModel and ent:GetModel() or ""):gsub("\\","/")
    return model=="models/pp/fim/k9/fim_k9_germanshepherd.mdl" or model=="models/pp/fim/k9/fim_k9_greatdane.mdl"
        or model=="models/fozer/k9_dog_germanshepherd.mdl" or model=="models/fozer/k9_dog_greatdane.mdl"
end
function A.ImplantAllowed(ply,slot,id)
    return not A.IsK9(ply) or slot==6 or slot==5 and id==2
end
local canonicalImplantAllowed = A.ImplantAllowed
local canonicalIsK9 = A.IsK9
function A.AllowedData(data,ply)
    local allowed=A.Normalize(data)
    if A.IsK9(ply) then
        allowed.slots={}
        for id in pairs(allowed.chips) do
            local allowedChip
            if A.ImplantAllowed==canonicalImplantAllowed and A.IsK9==canonicalIsK9 then
                allowedChip=tonumber(id)==2
            else
                allowedChip=A.ImplantAllowed(ply,5,tonumber(id))
            end
            if not allowedChip then allowed.chips[id]=nil end
        end
    end
    return allowed
end
function A.Working(limb)
    return limb ~= nil
end

function A.Count(data,ply)
    return table.Count(data.slots)+table.Count(data.chips)
        + ((data.eyes>0 or A.Config.AutoPathfinder and A.PathfinderAccess(ply)) and 1 or 0)
end
function A.AllowedCount(data,ply)
    return A.Count(A.AllowedData(data,ply),ply)
end
function A.HasCyberPsychosis(ply)
    return PP and PP.PassiveSkills and PP.PassiveSkills.HasSkill(ply,"cyber_psychosis") or false
end
function A.GetImplantLimit(ply)
    return A.HasCyberPsychosis(ply) and math.huge or A.Config.MaxImplants
end
function A.GetChipLimit(ply)
    return A.HasCyberPsychosis(ply) and math.huge or A.Config.MaxChips
end

-- Un œil fourni par la spécialisation n’est pas un article acheté.
function A.ReplacementChoices(data, ply, slot)
	local offered = {}
	if slot == 5 then
		local allowed = A.AllowedData(data, ply)
		for index = 1, #A.Items[5] do
			if allowed.chips[tostring(index)] then offered[#offered + 1] = index end
		end
		local required = #offered >= A.GetChipLimit(ply) or A.Count(allowed, ply) >= A.GetImplantLimit(ply)

		return offered, required
	end
	local limb = data.slots[tostring(slot)]
	local installed = slot == 6 and data.eyes or (limb and limb.id)
	if installed and installed > 0 then offered[1] = installed end

	return offered, offered[1] ~= nil
end

local defaultImplantLimit, defaultChipLimit = A.GetImplantLimit, A.GetChipLimit
local defaultCyber = A.HasCyberPsychosis
local function effectiveLimits(ply)
	if A.GetImplantLimit ~= defaultImplantLimit or A.GetChipLimit ~= defaultChipLimit
		or A.HasCyberPsychosis ~= defaultCyber then
		return A.GetImplantLimit(ply), A.GetChipLimit(ply)
	end
	if A.HasCyberPsychosis(ply) then return math.huge, math.huge end

	return A.Config.MaxImplants, A.Config.MaxChips
end

function A.Effective(data,ply)
    local active=A.AllowedData(data,ply)
    active.eyes = activeEye(ply, active.eyes)
    local used=active.eyes>0 and 1 or 0
	local limit, chipLimit = effectiveLimits(ply)
    for i=1,4 do
        local key=tostring(i)
        if active.slots[key] then
            used=used+1
            if used>limit then active.slots[key]=nil end
        end
    end
    local chips=0
    for i=1,#A.Items[5] do
        local key=tostring(i)
        if active.chips[key] then
            used=used+1
            chips=chips+1
            if used>limit or chips>chipLimit then active.chips[key]=nil end
        end
    end
    return active
end
function A.Bonuses(data)
    local run, jump, regen, armorRegen = 0, 0, 0, 0
    for slot = 3, 4 do
        local limb = data.slots[tostring(slot)]
        local def = A.Working(limb) and A.GetDefinition(slot, limb.id)
        if def then
            run = run + (def.Parameters.RunSpeed or 0)
            jump = jump + (def.Parameters.JumpPower or 0)
        end
    end
    for id in pairs(data.chips) do
        local params=A.Items[5][tonumber(id)].Parameters
        regen = regen + (params.Regen or 0)
        armorRegen = armorRegen + (params.ArmorRegen or 0)
    end
    return run, jump, regen, armorRegen
end
local hitSlots = {[HITGROUP_RIGHTARM] = 1, [HITGROUP_LEFTARM] = 2, [HITGROUP_RIGHTLEG] = 3, [HITGROUP_LEFTLEG] = 4}

local function protectionValue(params, damageType)
    local resistance = params.Protection
    if not resistance then return 0 end
    local best = 0
    for kind, amount in pairs(resistance) do
        if kind == DMG_GENERIC or bit.band(damageType, kind) ~= 0 then best = math.max(best, amount) end
    end
    return best
end

function A.Protection(data, damageType, hitgroup)
    local protection, worn = 0, {}
    for id in pairs(data.chips) do
        protection = protection + protectionValue(A.Items[5][tonumber(id)].Parameters, damageType)
    end
    local fall = bit.band(damageType, DMG_FALL) ~= 0
    for slot = 1, 4 do
        if (fall and slot >= 3) or (not fall and hitSlots[hitgroup] == slot) then
            local limb = data.slots[tostring(slot)]
            if A.Working(limb) then
                protection = protection + protectionValue(A.Items[slot][limb.id].Parameters, damageType)
                worn[#worn + 1] = limb
            end
        end
    end
    return math.Clamp(protection, 0, A.Config.MaxProtection), worn
end

if SERVER then
    local canonicalNormalize, canonicalAllowedData = A.Normalize, A.AllowedData
    local canonicalEffective, canonicalProtection = A.Effective, A.Protection
	local canonicalWorking = A.Working
	local defaultBonuses, defaultDefinition = A.Bonuses, A.GetDefinition
	local function plain(t)
		return istable(t) and getmetatable(t) == nil
	end

	function A.NoLimbSlots(data)
		return A.Effective == canonicalEffective and A.AllowedData == canonicalAllowedData
			and A.Normalize == canonicalNormalize and plain(data) and plain(data.slots) and not next(data.slots)
	end

	-- Le cycle d'énergie ne lit ni la peinture ni les modèles. Respecter l'ordre
	-- de priorité de Effective : yeux, membres, puis puces par identifiant.
	function A.ReadRuntimeEffects(data, ply)
		if A.Effective ~= canonicalEffective or A.AllowedData ~= canonicalAllowedData
			or A.Normalize ~= canonicalNormalize or A.Bonuses ~= defaultBonuses
			or A.IsK9 ~= canonicalIsK9 or A.ImplantAllowed ~= canonicalImplantAllowed
			or A.GetImplantLimit ~= defaultImplantLimit or A.GetChipLimit ~= defaultChipLimit
			or A.HasCyberPsychosis ~= defaultCyber
			or A.Working ~= canonicalWorking or A.GetDefinition ~= defaultDefinition
			or not plain(data) or not plain(data.slots) or not plain(data.chips) then return end

		local slots, chips = data.slots, data.chips
		if not next(slots) and not next(chips) then return false, false, 0, 0 end
		local canine = A.IsK9(ply)
		local used = activeEye(ply, readEye(data)) > 0 and 1 or 0
		local limit, chipLimit = effectiveLimits(ply)
		local legs, cloak = false, false
		if not canine and next(slots) then
			for slot = 1, 4 do
				if readLimb(slots, slot, tostring(slot)) then
					used = used + 1
					if slot >= 3 and used <= limit then legs = true end
				end
			end
		end
		local count, regen, armor = 0, 0, 0
		if not next(chips) then return legs, false, regen, armor end
		for id = 1, #A.Items[5] do
			if (not canine or id == 2) and hasChip(chips, id, tostring(id)) then
				count = count + 1
				if count > chipLimit or used + count > limit then break end
				local params = A.Items[5][id].Parameters
				if id == 3 then cloak = true end
				regen = regen + (params.Regen or 0)
				armor = armor + (params.ArmorRegen or 0)
			end
		end

		return legs, cloak, regen, armor
	end

    local function countProtection(slots, chips, canine, damageType, hitgroup, limit, chipLimit)
        local used, chipCount, limbsValue, chipsValue = 0, 0, 0, 0
        if not canine and slots and next(slots) then
            local fall = bit.band(damageType, DMG_FALL) ~= 0
            for slot = 1, 4 do
                local _, _, definition = readLimb(slots, slot, tostring(slot))
                if not definition then continue end
                used = used + 1
                if used > limit then continue end
                if (fall and slot >= 3) or (not fall and hitSlots[hitgroup] == slot) then
                    limbsValue = limbsValue + protectionValue(definition.Parameters, damageType)
                end
            end
        end
        if chips and next(chips) then
            for id = 1, #A.Items[5] do
                if (canine and id ~= 2) or not hasChip(chips, id, tostring(id)) then continue end
                chipCount = chipCount + 1
                if used + chipCount <= limit and chipCount <= chipLimit then
                    chipsValue = chipsValue + protectionValue(A.Items[5][id].Parameters, damageType)
                end
            end
        end

        return chipsValue + limbsValue, used + chipCount, chipCount
    end

    function A.ReadDamageProtection(data, ply, damageType, hitgroup)
        if A.Normalize ~= canonicalNormalize or A.AllowedData ~= canonicalAllowedData
            or A.Effective ~= canonicalEffective or A.Protection ~= canonicalProtection
			or A.GetImplantLimit ~= defaultImplantLimit or A.GetChipLimit ~= defaultChipLimit
			or A.HasCyberPsychosis ~= defaultCyber or A.Working ~= canonicalWorking
            or A.ImplantAllowed ~= canonicalImplantAllowed or A.IsK9 ~= canonicalIsK9
            or not istable(data) or getmetatable(data) ~= nil then return end

        local slots = istable(data.slots) and data.slots
        local chips = istable(data.chips) and data.chips
        if (slots and getmetatable(slots) ~= nil) or (chips and getmetatable(chips) ~= nil) then return end
        local canine = A.IsK9(ply)
        local protection, used, chipCount = countProtection(slots, chips, canine, damageType, hitgroup, math.huge, math.huge)
        local limit, chipLimit = A.Config.MaxImplants, A.Config.MaxChips
        if used + 1 > limit and activeEye(ply, readEye(data)) > 0 then limit = limit - 1 end
        if (used > limit or chipCount > chipLimit) and not A.HasCyberPsychosis(ply) then
            protection = countProtection(slots, chips, canine, damageType, hitgroup, limit, chipLimit)
        end

        return math.Clamp(protection, 0, A.Config.MaxProtection)
    end
end

function A.ActiveRunBonus(ply, move)
    if not move or not move:KeyDown(IN_SPEED) then return 0 end
    local run = A.Finite(A.ReadState(ply,"PP_Aug_Run","Float",0),0)
    if run == 0 or move:GetMaxSpeed() <= 0 or move:GetMaxClientSpeed() <= 0 then return 0 end
    if not A.Powered(ply) or A.IsK9(ply) or ply:InVehicle() or ply:IsFrozen() or ply:GetMoveType() ~= MOVETYPE_WALK then return 0 end
    if ply:GetNW2Bool("pp_police_cuffed",false) or ply:GetNW2Bool("pp_police_stunned",false)
        or ply:GetNW2Bool("pp_police_immobilized",false) then return 0 end
    if A.ReadState(ply,"PP_Aug_Energy","Float",100) <= 0 then return 0 end
    return run
end
function A.RunSpeedMultiplier(ply, move)
    local run = A.ActiveRunBonus(ply,move)
    if run == 0 then return 1 end
    return math.max(0.1, 1 + run / math.max(1, ply:GetRunSpeed()))
end
hook.Add("Move", "PP.Augmentations.Run", function(ply, move)
    if not move:KeyDown(IN_SPEED) then return end
    local factor = A.RunSpeedMultiplier(ply,move)
    if factor == 1 then return end
    move:SetMaxSpeed(move:GetMaxSpeed() * factor)
    move:SetMaxClientSpeed(move:GetMaxClientSpeed() * factor)
end)
local jumpPending = setmetatable({}, {__mode = "k"})
hook.Add("SetupMove", "PP.Augmentations.Movement", function(ply, move)
	if jumpPending[ply] then jumpPending[ply] = nil end
    if not move:KeyDown(IN_JUMP) or bit.band(move:GetOldButtons(), IN_JUMP) ~= 0 then return end
    local extra = A.ReadState(ply,"PP_Aug_Jump","Float",0)
    if extra == 0 then return end
    if not A.Powered(ply) or A.IsK9(ply) or ply:InVehicle() or ply:GetMoveType() ~= MOVETYPE_WALK then return end
    if A.ReadState(ply,"PP_Aug_Energy","Float",100) <= 0 then return end
    if ply:OnGround() and ply:WaterLevel() < 2 then
        jumpPending[ply] = extra
    end
end)
hook.Add("FinishMove", "PP.Augmentations.Jump", function(ply, move)
	local extra = jumpPending[ply]
	if not extra then return end
	jumpPending[ply] = nil
    if PPGM and PPGM.EMP and PPGM.EMP.Active(ply) then return end
    local velocity = move:GetVelocity()
    if velocity.z > 0 then velocity.z = math.max(1, velocity.z + extra) move:SetVelocity(velocity) end
end)

