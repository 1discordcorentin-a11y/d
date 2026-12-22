-- oink.industries
-- lua source: addons/pp_arsenal/lua/pp/arsenal/modules/progression/cl_progression.lua
PP_ARC9 = PP_ARC9 or {}
PP_ARC9.ClientUnlocks = PP_ARC9.ClientUnlocks or {}

local purchaseFrame
local P=PP_ARC9
hook.Add("ARC9_AttachmentOwned", "PP_ARC9.PurchaseOrder", function(weapon, id, address)
    local state = P.GetAttachmentAccess(LocalPlayer(), weapon, id, address)
    return state == "unlocked" or state == "factory"
end)

local function actor()
    return PP_Core and PP_Core.Critical and PP_Core.Critical.Actor(LocalPlayer())
end

function P.ClientUnlocksReady()
    local c=PP_Core and PP_Core.Critical
    return c and c.SameActor(P.ClientUnlockActor,actor()) or false
end

function P.RequestUnlockSnapshot()
    if P.ClientUnlocksReady() or not actor() then return end
    local key=PP_Core.Critical.ActorKey(actor())
    if P.UnlockRequestActor~=key then P.UnlockRequestActor=key P.UnlockRequests=0 end
    if (P.UnlockRequests or 0)>=4 or (P.UnlockRequestDue or 0)>RealTime() then return end
    P.UnlockRequests=(P.UnlockRequests or 0)+1 P.UnlockRequestDue=RealTime()+1
    net.Start("PP_ARC9.RequestSync") net.SendToServer()
    timer.Create("PP_ARC9.UnlockRetry",1,1,function()
        local ply=LocalPlayer()
        local weapon=IsValid(ply) and ply:GetActiveWeapon()
        if IsValid(weapon) and weapon.GetCustomize and weapon:GetCustomize() then P.RequestUnlockSnapshot() end
    end)
end

local function notify(message, isError)
    message = tostring(message or "")
    if message == "" then return end
    if PP and PP.HUD and PP.HUD.AddNotification then
        PP.HUD.AddNotification(message, isError and 1 or 3, 5)
    elseif notification and notification.AddLegacy then
        notification.AddLegacy(message, isError and NOTIFY_ERROR or NOTIFY_HINT, 5)
    else
        chat.AddText(PP.UI.Color(isError and "danger" or "secondary"), "[ARC9] ", PP.UI.Color("text"), message)
    end
end

local function getAttachmentName(att)
    if ARC9 and ARC9.GetPhraseForAtt then
        return ARC9:GetPhraseForAtt(att, "PrintName")
            or ARC9:GetPhraseForAtt(att, "CompactName")
            or ARC9:GetPhraseForAtt(att, "ShortName")
            or att
    end
    return att
end

local restrictionMessages = {
    global_blacklist = "Cet accessoire est interdit sur le serveur.",
    specialization_blacklist = "Cet accessoire est interdit à votre spécialisation.",
    specialization_only = "Cet accessoire est réservé à une autre spécialisation."
}

function PP_ARC9.OpenPurchase(weapon, address, att)
    if not IsValid(weapon) or weapon:GetOwner() ~= LocalPlayer() then return end
    address = math.floor(tonumber(address) or 0)
    att = string.Trim(tostring(att or ""))
    if address <= 0 or att == "" then return end

    local state, reason = PP_ARC9.GetAttachmentAccess(LocalPlayer(), weapon, att,address)
    if state=="loading" then P.RequestUnlockSnapshot() return end
    if state == "restricted" then
        notify(restrictionMessages[reason] or "Cet accessoire est interdit.", true)
        return
    end
    if state ~= "locked" then return end

    if IsValid(purchaseFrame) then purchaseFrame:Remove() end

    local price = PP_ARC9.GetAttachmentPrice(att)
    local captured=actor() and table.Copy(actor())
    local function currentBalance()
        local hud=PP.HUD
        if hud and hud.GetSpendableRequisitionPoints then return hud.GetSpendableRequisitionPoints() end
        local ply = LocalPlayer()
        return IsValid(ply) and ply:GetNWInt("PP_PR", 0) or 0
    end
    local frame=PP.UI.LicenseWindow({name=getAttachmentName(att),price=price,balance=currentBalance},function(window, bonusOnly)
        if not IsValid(weapon) or weapon:GetOwner()~=LocalPlayer()
            or not PP_Core.Critical.SameActor(captured,actor()) then window:Remove() return end
        net.Start("PP_ARC9.Buy")
            P.WriteActorToken(captured)
            net.WriteString(att)
            net.WriteEntity(weapon)
            net.WriteUInt(math.Clamp(address, 0, 65535), 16)
        net.WriteBool(bonusOnly == true)
        net.SendToServer()
        window:Remove()
    end)
    purchaseFrame=frame
    frame.OnRemove=function() if purchaseFrame==frame then purchaseFrame=nil end end
end

local refreshActiveWeaponMenu
refreshActiveWeaponMenu = function(attempt)
    attempt = math.max(0, math.floor(tonumber(attempt) or 0))

    local ply = LocalPlayer()
    if not IsValid(ply) or not ply:IsPlayer() or not isfunction(ply.GetActiveWeapon) then
        if attempt < 10 then
            timer.Simple(0.2, function()
                refreshActiveWeaponMenu(attempt + 1)
            end)
        end
        return
    end

    local weapon = ply:GetActiveWeapon()
    if not IsValid(weapon) or not weapon.ARC9 then return end
    local captured = actor()

    timer.Simple(0, function()
        if not IsValid(ply) or not IsValid(weapon) or weapon:GetOwner() ~= ply or ply:GetActiveWeapon() ~= weapon
            or not PP_Core.Critical.SameActor(captured, actor()) then return end
        if isfunction(weapon.GetCustomize) and weapon:GetCustomize() and IsValid(weapon.CustomizeHUD)
            and IsValid(weapon.CustomizeHUD.lowerpanel) and isfunction(weapon.CreateHUD_Bottom) then
            weapon:CreateHUD_Bottom()
        elseif isfunction(weapon.RefreshCustomizeMenu) then
            weapon:RefreshCustomizeMenu()
        end
    end)
end

local accessActor, accessSpecialization
local function refreshIdentityAccess(ply)
    if ply ~= LocalPlayer() then return end
    local current = actor()
    local specialization = P.GetAccessKey(ply)
    if PP_Core.Critical.SameActor(accessActor, current) and accessSpecialization == specialization then return end
    accessActor = current and table.Copy(current) or nil
    accessSpecialization = specialization
    if IsValid(purchaseFrame) then purchaseFrame:Remove() end
    refreshActiveWeaponMenu(0)
end

hook.Add("PPChar_IdentityUpdated", "PP_ARC9.ClientIdentity", refreshIdentityAccess)

local function applySnapshot(snapshot)
    if not snapshot or snapshot.expires<RealTime() or not P.ActorTokenMatches(snapshot.token,actor()) then return false end
    P.ClientUnlockActor=table.Copy(actor())
    P.ClientCharacterID=snapshot.token.character_id P.ClientUnlocks=snapshot.unlocks
    P.ClientLicenses = snapshot.licenses
    P.PendingUnlockSnapshot=nil P.UnlockRequests=0
    timer.Remove("PP_ARC9.UnlockRetry")
    hook.Run("PPARC9.LicensesChanged", LocalPlayer())
    refreshActiveWeaponMenu(0)
    return true
end

net.Receive("PP_ARC9.Sync", function(bits)
    if bits>49152*8 then return end
    local token=P.ReadActorToken()
    if not token then return end
    local snapshot={token=token,unlocks={},licenses={},expires=RealTime()+30}
    local count = net.ReadUInt(16)
    for _ = 1, count do
        local att = string.Trim(net.ReadString())
        if att ~= "" and #att <= 192 then
            snapshot.licenses[att] = true
            if not (ARC9 and ARC9.IsAttachmentRetired and ARC9.IsAttachmentRetired(att)) then snapshot.unlocks[att] = true end
        end
    end
    if applySnapshot(snapshot) then return end
    local current=actor()
    if not current or (token.epoch==current.epoch and token.selection>current.selection) then
        P.PendingUnlockSnapshot=snapshot
        timer.Create("PP_ARC9.PendingUnlockExpiry",30,1,function() P.PendingUnlockSnapshot=nil end)
    end
end)

net.Receive("PP_ARC9.PurchaseResult", function()
    local token=P.ReadActorToken()
    if not P.ActorTokenMatches(token,actor()) then return end
    local success = net.ReadBool()
    local message = net.ReadString()
    local att = net.ReadString()
    local weapon = net.ReadEntity()
    local address = net.ReadUInt(16)
    notify(message, not success)

    if not success then return end
    local canonical = PP_ARC9.GetCanonicalAttachment(att)
    if canonical ~= "" then PP_ARC9.ClientUnlocks[canonical] = true end

    timer.Simple(0, function()
        local ply = LocalPlayer()
        if not P.ActorTokenMatches(token,actor()) then return end
        if not IsValid(ply) or not ply:IsPlayer() or not isfunction(ply.GetActiveWeapon) then return end
        if not IsValid(weapon) or weapon:GetOwner() ~= ply or ply:GetActiveWeapon() ~= weapon then return end
        local state = PP_ARC9.GetAccessState(ply, att)
        if state == "unlocked" and isfunction(weapon.Attach) then
            weapon:Attach(address, att)
            if isfunction(weapon.RefreshCustomizeMenu) then weapon:RefreshCustomizeMenu() end
        end
    end)
end)

local function installAttachmentButtonOverlay()
    if not vgui.GetControlTable then return false end
    local control = vgui.GetControlTable("ARC9AttButton")
    if not istable(control) or not isfunction(control.Paint) then return false end
    if control.PPARC9PaintWrapped then return true end

    control.PPARC9PaintWrapped = true
    control.PPARC9OriginalPaint = control.Paint
    control.Paint = function(self, w, h)
        control.PPARC9OriginalPaint(self, w, h)
        if not self.att then return end

        local state = PP_ARC9.GetAttachmentAccess(LocalPlayer(),self.Weapon,self.att,self.attslot or self.address)
        if state == "unlocked" or state=="factory" then return end

        local label = state == "restricted" and "Interdit" or state=="loading" and "Chargement" or (string.Comma(PP_ARC9.GetAttachmentPrice(self.att)) .. " PR")
        PP.UI.AttachmentBadge(label,state=="restricted",w,h)
    end
    return true
end

local guardedToggleTables = setmetatable({}, {__mode = "k"})
local missingToggle = {PrintName = "Toggle"}
local function installToggleStatsGuards()
    if not ARC9 or not istable(ARC9.Attachments) then return false end
    for _, attachment in pairs(ARC9.Attachments) do
        local toggles = istable(attachment) and attachment.ToggleStats or nil
        if not istable(toggles) or guardedToggleTables[toggles] then continue end

        local oldMeta = getmetatable(toggles)
        if oldMeta ~= false then
            local meta = table.Copy(oldMeta or {})
            local oldIndex = meta.__index
            meta.__index = function(tbl, key)
                local value
                if isfunction(oldIndex) then
                    value = oldIndex(tbl, key)
                elseif istable(oldIndex) then
                    value = oldIndex[key]
                end
                if value ~= nil then return value end
                if key == nil or isnumber(key) then return missingToggle end
            end
            if pcall(setmetatable, toggles, meta) then guardedToggleTables[toggles] = true end
        end
    end
    return true
end

local function installAttachInterceptor()
    if not weapons or not weapons.GetStored then return false end
    local base = weapons.GetStored("arc9_base")
    if not istable(base) or not isfunction(base.Attach) then return false end

    local baseOriginal = base.PPARC9OriginalAttach or base.Attach
    local function wrapDefinition(definition, original)
        if not istable(definition) or definition.PPARC9AttachWrapped or not isfunction(original) then return end
        definition.PPARC9AttachWrapped = true
        definition.PPARC9OriginalAttach = original
        definition.Attach = function(self, address, att, silent)
            local owner = self:GetOwner()
            if IsValid(owner) and owner == LocalPlayer() then
                local slot = isfunction(self.LocateSlotFromAddress) and self:LocateSlotFromAddress(address) or nil
                local state, reason = PP_ARC9.GetAttachmentAccess(owner,self,att,address)
                if state=="loading" then P.RequestUnlockSnapshot() return false end
                if state == "restricted" then
                    notify(restrictionMessages[reason] or "Cet accessoire est interdit.", true)
                    return false
                end
                if state == "locked" then
                    local alreadyInstalled = slot and slot.Installed == att
                    if alreadyInstalled or (isfunction(self.CanAttach) and self:CanAttach(address, att, slot, true) == true) then
                        PP_ARC9.OpenPurchase(self, address, att)
                    end
                    return false
                end
                if slot and slot.Installed == att then
                    return original(self, address, att, silent)
                end
            end
            return original(self, address, att, silent)
        end
    end

    local targets = {{ definition = base, original = baseOriginal }}
    for _, listed in ipairs(weapons.GetList() or {}) do
        local class = tostring(listed.ClassName or "")
        if class ~= "" and class ~= "arc9_base" and weapons.IsBasedOn and weapons.IsBasedOn(class, "arc9_base") then
            local stored = weapons.GetStored(class)
            if istable(stored) and not stored.PPARC9AttachWrapped then
                local inherited = weapons.Get and weapons.Get(class) or nil
                local original = isfunction(stored.Attach) and stored.Attach
                    or (istable(inherited) and isfunction(inherited.Attach) and inherited.Attach)
                    or baseOriginal
                targets[#targets + 1] = { definition = stored, original = original }
            end
        end
    end
    for _, target in ipairs(targets) do wrapDefinition(target.definition, target.original) end
    return true
end

local function ensureARC9Ready()
    local attached = installAttachInterceptor()
    local painted = installAttachmentButtonOverlay()
    local togglesGuarded = installToggleStatsGuards()
    local base=weapons and weapons.GetStored and weapons.GetStored("arc9_base")
    if base and base.CreateCustomizeHUD and not base.PPARC9DemandHUD then
        local original=base.CreateCustomizeHUD
        base.PPARC9DemandHUD=true
        base.CreateCustomizeHUD=function(self,...)
            P.RequestUnlockSnapshot()
            return original(self,...)
        end
    end

    if attached and painted and togglesGuarded then
        timer.Remove("PP_ARC9.WaitForBase.Client")
        return
    end

    timer.Create("PP_ARC9.WaitForBase.Client", 1, 30, function()
        if not attached then
            attached = installAttachInterceptor()
        end
        if not painted then
            painted = installAttachmentButtonOverlay()
        end
        if not togglesGuarded then
            togglesGuarded = installToggleStatsGuards()
        end

        if attached and painted and togglesGuarded then
            timer.Remove("PP_ARC9.WaitForBase.Client")
        end
    end)
end

hook.Add("InitPostEntity", "PP_ARC9.ClientInitialize", function()
    timer.Simple(0, ensureARC9Ready)
end)

hook.Add("PP_Critical_ActorChanged","PP_ARC9.ClientActor",function(ply)
    if ply~=LocalPlayer() then return end
    if not P.ClientUnlocksReady() then P.ClientUnlocks={} P.ClientLicenses=nil P.ClientUnlockActor=nil end
    applySnapshot(P.PendingUnlockSnapshot)
    refreshIdentityAccess(ply)
    local weapon = IsValid(ply) and ply:GetActiveWeapon()
    if IsValid(weapon) and weapon.GetCustomize and weapon:GetCustomize() then P.RequestUnlockSnapshot() end
    if IsValid(purchaseFrame) then purchaseFrame:Remove() end
end)

hook.Add("OnReloaded", "PP_ARC9.ClientReload", function()
    timer.Simple(0, ensureARC9Ready)
end)

