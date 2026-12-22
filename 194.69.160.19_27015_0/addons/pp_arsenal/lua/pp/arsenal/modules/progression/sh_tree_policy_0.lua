-- oink.industries
-- lua source: addons/pp_arsenal/lua/pp/arsenal/modules/progression/sh_tree_policy.lua
local P = PP_ARC9
P.TreePolicy = P.TreePolicy or {}
local T = P.TreePolicy
local nodeFields = {Installed=true, ToggleNum=true, SubAttachments=true}
local cacheFields = {GetSubSlotListCache=true, ElementTablesCache=true, ElementsCache=true,
    AffectorsCache=true, AttachmentMenuCache=true, MultiSightTable=true}
local getters = {GetOwner=true, GetClass=true, GetPos=true, GetAngles=true, EntIndex=true,
    GetFiremode=true, GetMultiSight=true, GetInSights=true, GetSightAmount=true,
    GetCustomize=true, GetUBGL=true, GetSprintAmount=true, GetReloading=true}
local overruns = {"Overrun", "ModifyElementsOverrun", "OverrunSights", "OverrunFiremodes", "OverrunAttElements"}

local function dense(value, strict)
    if not istable(value) then return nil end
    local count = 0
    for key, item in pairs(value) do
        if key ~= "BaseClass" or strict or not istable(item) then
            if not isnumber(key) or key < 1 or key % 1 ~= 0 or key > 256 then return nil end
            count = count + 1
        end
    end
    for i = 1, count do if value[i] == nil then return nil end end
    return count
end

local function compact(slots, strict)
    local seen, count = {}, 0
    local function walk(list, depth)
        local n = dense(list, strict)
        if not n or (depth > 16 and n > 0) or seen[list] then error("tree_shape", 0) end
        seen[list] = true
        local result = {}
        for i = 1, n do
            local node = list[i]
            count = count + 1
            if count > 256 or not istable(node) or seen[node] then error("tree_limit", 0) end
            seen[node] = true
            if strict then
                for key in pairs(node) do if not nodeFields[key] then error("node_field", 0) end end
            end
            local id = node.Installed
            if id == false then id = nil end
            if id ~= nil and (not isstring(id) or #id == 0 or #id > 192) then error("attachment_id", 0) end
            local toggle = node.ToggleNum or 1
            if not isnumber(toggle) or toggle ~= toggle or toggle < 1 or toggle % 1 ~= 0 or toggle > 256 then
                error("toggle_number", 0)
            end
            result[i] = {Installed=id, ToggleNum=toggle, SubAttachments=walk(node.SubAttachments or {}, depth+1)}
        end
        return result
    end
    local ok, result = pcall(walk, slots, 1)
    if not ok then return nil, tostring(result) end
    return result
end

function T.Snapshot(weapon, slots)
    if not IsValid(weapon) then return nil, "invalid_weapon" end
    return compact(slots or weapon.Attachments or {}, false)
end

function T.Defaults(weapon)
    if not IsValid(weapon) then return nil, "invalid_weapon" end
    local class = weapon:GetClass()
    local definition = weapons.Get and weapons.Get(class) or weapons.GetStored(class)
    if not istable(definition) or not istable(definition.Attachments) then return nil, "missing_schema" end
    return {class=class, slots=table.Copy(definition.Attachments)}
end

local function firstIntegral(weapon, slot)
    if isstring(slot.Integral) then return slot.Integral end
    if slot.Installed then return slot.Installed end
    if slot.Integral and isfunction(weapon.FirstAttForSlot) then return weapon:FirstAttForSlot(slot) end
end

local function categoriesFit(slot, att, id)
    local rejected = slot.RejectAttachments or {}
    if rejected[id] then return false end
    local wanted = istable(slot.Category) and slot.Category or {slot.Category}
    local supplied = istable(att.Category) and att.Category or {att.Category}
    if att.Category == "*" then return true end
    for _, category in ipairs(supplied) do
        if rejected[category] then return false end
        for _, allowed in ipairs(wanted) do if category == allowed then return true end end
    end
    return false
end
T.CategoriesFit = categoriesFit

local function blockedByElements(data, elements)
    for _, group in ipairs(data.ExcludeElements or {}) do
        group = istable(group) and group or {group}
        local all = true
        for _, id in ipairs(group) do if not elements[id] then all = false end end
        if all then return true end
    end
    for _, group in ipairs(data.RequireElements or {}) do
        group = istable(group) and group or {group}
        local any = false
        for _, id in ipairs(group) do if elements[id] then any = true end end
        if not any then return true end
    end
    return false
end

local function validationView(weapon, slots)
    local view = {Attachments=slots, StatCache={}, PV_Cache={}, PV_CacheLong={},
        AttTableCache={}, HookCache={}, HasNoAffectors={}, AttachmentAddresses={},MultiSightTable={}}
    view.GetTable = function() return view end
    local firemode=weapon:GetFiremode()
    view.GetFiremode=function() return firemode end
    view.SetFiremode=function(_,value) firemode=value end
    local entityMeta = FindMetaTable("Entity") or {}
    local weaponMeta = FindMetaTable("Weapon") or {}
    setmetatable(view, {__index=function(self, key)
        if cacheFields[key] then return nil end
        if isstring(key) and (key:sub(1,3)=="Set" or key:sub(1,4)=="Send" or key:sub(1,4)=="Emit"
            or key=="Remove" or key=="CallOnClient" or key:sub(1,4)=="Play") then
            return function() error("validation_side_effect:"..key, 0) end
        end
        local value = weapon[key]
        if isfunction(value) and (getters[key] or entityMeta[key]==value or weaponMeta[key]==value) then
            if not getters[key] and key:sub(1,3)~="Get" and key~="IsValid" then
                return function() error("validation_engine_call:"..key, 0) end
            end
            value = function(_, ...) return weapon[key](weapon, ...) end
        elseif istable(value) then
            value = table.Copy(value)
        end
        rawset(self, key, value)
        return value
    end})
    return view
end

function T.Validate(ply, weapon, candidate, origin)
    if not IsValid(ply) or not ply:IsPlayer() or not IsValid(weapon) or weapon:GetOwner()~=ply then
        return false, "invalid_owner"
    end
    local tree, reason = compact(candidate, true)
    if not tree then return false, reason end
    origin = origin or T.Defaults(weapon)
    if not origin or origin.class~=weapon:GetClass() then return false, "missing_schema" end
    local rows, counts = {}, {}
    local function expand(list, schema, depth)
        if (depth > 16 and #list > 0) or #list~=#schema then error("schema_shape", 0) end
        local result = {}
        for i, node in ipairs(list) do
            local source = schema[i]
            if not istable(source) then error("missing_slot", 0) end
            local slot = table.Copy(source)
            slot.Installed, slot.ToggleNum, slot.SubAttachments = node.Installed, node.ToggleNum, {}
            local id = node.Installed
            if source.ARC9RemovedSlot then
                if id or #node.SubAttachments>0 then error("removed_slot", 0) end
            elseif id then
                local att = ARC9.GetAttTable(id)
                if not istable(att) or ARC9.IsAttachmentRetired(id) then error("retired_or_unknown", 0) end
                if P.GetRestriction(ply,id) then error("restricted", 0) end
                if not P.IsUnlocked(ply,id) and id~=source.Installed and id~=firstIntegral(weapon,source) then
                    error("locked", 0)
                end
                if att.AdminOnly and not ply:IsAdmin() then error("admin_only", 0) end
                if not categoriesFit(source,att,id) then error("category", 0) end
                local toggles = istable(att.ToggleStats) and #att.ToggleStats or 1
                if node.ToggleNum > toggles then error("toggle_range", 0) end
                slot.SubAttachments = expand(node.SubAttachments, att.Attachments or {}, depth+1)
                counts[id] = (counts[id] or 0)+1
                rows[#rows+1] = {slot=slot,att=att,id=id}
            elseif source.Integral or #node.SubAttachments>0 then
                error("missing_integral_or_parent", 0)
            end
            result[i] = slot
        end
        return result
    end
    local flags = {}
    for _, key in ipairs(overruns) do flags[key] = ARC9[key] end
    local ok, err = pcall(function()
        local expanded = expand(tree, origin.slots, 1)
        local view = validationView(weapon, expanded)
        view:BuildAttachmentAddresses()
        view:BuildMergeSlots(expanded)
        local elements = view:GetElements()
        for _, row in ipairs(rows) do
            local slot, att = row.slot, view:GetFinalAttTable(row.slot)
            if blockedByElements(slot,elements) or blockedByElements(att,elements) then error("elements", 0) end
            if att.Max and counts[row.id]>att.Max then error("max_count", 0) end
            if view:SlotInvalid(slot) then error("native_slot", 0) end
            for _, address in ipairs(slot.MergeSlotAddresses or {}) do
                local other = view:LocateSlotFromAddress(address)
                if other and other.Installed then error("merge_conflict", 0) end
            end
        end
    end)
    for _, key in ipairs(overruns) do ARC9[key] = flags[key] end
    if not ok then return false, tostring(err) end
    return true
end

