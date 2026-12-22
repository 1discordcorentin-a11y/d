-- oink.industries
-- lua source: addons/pp_arsenal/lua/weapons/arc9_base/sh_net.lua
function SWEP:SendWeapon(rec)
    net.Start("ARC9_networkweapon")
    net.WriteEntity(self)

    for i, k in ipairs(self.Attachments or {}) do
        self:SendAttachmentTree(self.Attachments[i])
    end

    if SERVER then
        if rec then
            -- send to just this one person
            net.Send(rec)
        else
            net.Broadcast()
        end
    else
        net.SendToServer()
    end
end

function SWEP:SendAttachmentTree(tree)
    if tree and tree.Installed then
        local atttbl = ARC9.GetAttTable(tree.Installed) or {}
        local id = atttbl.ID or 0

        if !atttbl then
            net.WriteUInt(0, ARC9.Attachments_Bits)
            return
        end

        net.WriteUInt(id, ARC9.Attachments_Bits)

        tree.SubAttachments = tree.SubAttachments or {}

        if atttbl.ToggleStats then
            net.WriteUInt((tree.ToggleNum or 1) - 1, 8)
        end

        if atttbl.Attachments then
            for i, k in ipairs(atttbl.Attachments) do
                self:SendAttachmentTree(tree.SubAttachments[i])
            end
        end
    else
        net.WriteUInt(0, ARC9.Attachments_Bits)
    end
end

local arc9_atts_nocustomize = GetConVar("arc9_atts_nocustomize")

local function sameAttachmentTree(current, incoming)
    current, incoming = current or {}, incoming or {}
    if #current ~= #incoming then return false end
    for i, node in ipairs(incoming) do
        local prior = current[i]
        if not prior or prior.Installed ~= node.Installed or (prior.ToggleNum or 1) ~= (node.ToggleNum or 1)
            or not sameAttachmentTree(prior.SubAttachments, node.SubAttachments) then return false end
    end
    return true
end

function SWEP:ReceiveWeapon()
    if SERVER and arc9_atts_nocustomize:GetBool() then return end

    local tbl = {}

    for i, k in ipairs(self.Attachments or {}) do
        tbl[i] = self:ReceiveAttachmentTree()
    end

    if CLIENT and self.AttachmentTreeReceived and sameAttachmentTree(self.Attachments, tbl) then return end

    self:BuildSubAttachments(tbl)

    if CLIENT then
        self.AttachmentTreeReceived = true
        self:DoInvalidateCache()
        self:PruneAttachments()
        self:KillModel()
        self:SetupModel(true)
        self:SetupModel(false)
        self:RefreshCustomizeMenu()
        
        if !self.HasSightsPoseparam then -- fuck you
            if self:LookupPoseParameter("sights") != -1 then self.HasSightsPoseparam = true end
            if self:LookupPoseParameter("firemode") != -1 then self.HasFiremodePoseparam = true end
        end
    else
        self:DoInvalidateCache()
        self:PruneAttachments()
        self:FillIntegralSlots()
        self:SendWeapon()
        self:PostModify()

    end

    -- self:SetBaseSettings()
end

function SWEP:ReceiveAttachmentTree()
    local id = net.ReadUInt(ARC9.Attachments_Bits)
    local att = ARC9.Attachments_Index[id]

    local tree = {
        Installed = att,
        SubAttachments = {}
    }

    if !att then return tree end

    local atttbl = ARC9.GetAttTable(att)

    if !atttbl then return {} end

    if atttbl.ToggleStats then
        tree.ToggleNum = net.ReadUInt(8) + 1
    end

    if atttbl.Attachments then
        for i, k in ipairs(atttbl.Attachments) do
            tree.SubAttachments[i] = self:ReceiveAttachmentTree()
        end
    end

    return tree
end

