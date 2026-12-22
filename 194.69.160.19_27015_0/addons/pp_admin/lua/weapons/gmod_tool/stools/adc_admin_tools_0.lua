-- oink.industries
-- lua source: addons/pp_admin/lua/weapons/gmod_tool/stools/adc_admin_tools.lua
TOOL.AddToMenu = false
TOOL.Category = "Configuration"
TOOL.Name = "Administration Aden"

if CLIENT then
    language.Add("tool.adc_admin_tools.name", "Administration des personnages Aden")
    language.Add("tool.adc_admin_tools.desc", "Gérer les personnages des joueurs et les PNJ Aden")
    language.Add("tool.adc_admin_tools.0", "Gauche pour ouvrir la fiche du joueur ou placer le PNJ · R annule le placement")

    local function canAdmin(ply)
        return Aden_DC and isfunction(Aden_DC.isAdmin) and IsValid(ply) and Aden_DC:isAdmin(ply)
    end

    function TOOL:LeftClick(tr)
        if canAdmin(self:GetOwner()) then
            if IsValid(Aden_DC.adminRagdoll) then
                net.Start("ADC::AdminNetworking")
                net.WriteUInt(4, 8)
                net.WriteUInt(1, 2)
                net.SendToServer()
                Aden_DC.adminRagdoll:Remove()
            elseif IsValid(tr.Entity) and tr.Entity:IsPlayer() then
                Aden_DC:OpenMenuAdmin()
                Aden_DC:RequestAdminInfo(tr.Entity)
            end
            return true
        end
    end

    function TOOL:Holster()
        if Aden_DC and IsValid(Aden_DC.adminRagdoll) then
            Aden_DC.adminRagdoll:Remove()
        end
    end

    function TOOL:Reload()
        if not Aden_DC then return end
        if IsValid(Aden_DC.adminRagdoll) then
            Aden_DC.adminRagdoll:Remove()
        end
        return true
    end

    hook.Add("PostDrawOpaqueRenderables","ADC:PostDrawOpaqueRenderables:DrawRagdoll",function()
        if not Aden_DC or not IsValid(Aden_DC.adminRagdoll) then return end
        local player = LocalPlayer()
        if not IsValid(player) then return end
        local npcAng = player:GetAngles()
        npcAng:RotateAroundAxis(npcAng:Up(), 180)
        npcAng.x = 0
        Aden_DC.adminRagdoll:SetPos(player:GetEyeTrace().HitPos)
        Aden_DC.adminRagdoll:SetAngles(npcAng)
        Aden_DC.adminRagdoll:DrawModel()
    end)

    function TOOL.BuildCPanel(panel)
        if not PP or not PP.UI or not PP.UI.Loaded then include("darkrp/gamemode/core/bootstrap.lua").RequirePhase("ui") end
        local UI=PP.UI
        if not Aden_DC or not isfunction(Aden_DC.GetPhrase) then
            panel:AddPanel(UI.FormSection(nil, "Personnages", "L'administration Aden est indisponible."))
            return
        end
        local base=UI.FormSection(nil,"Personnages","Ouvrir une fiche ou placer le PNJ de sélection.")
        panel:AddPanel(base)
        local function action(label,icon,callback)
            local button=UI.ActionRow(base,label,"",icon,callback)
            return button
        end
        action(Aden_DC:GetPhrase("adminmenu"),"staff",function()
            if not canAdmin(LocalPlayer()) then return end
            Aden_DC:OpenMenuAdmin()
        end)
        action(Aden_DC:GetPhrase("spawnnpc"),"person",function()
            if not canAdmin(LocalPlayer()) then return end
            local tool=LocalPlayer():GetWeapon("gmod_tool")
            if not IsValid(tool) then return end
            input.SelectWeapon(tool)
            Aden_DC.adminRagdoll=ClientsideModel("models/breen.mdl")
            if not IsValid(Aden_DC.adminRagdoll) then return end
            Aden_DC.adminRagdoll:SetPos(LocalPlayer():GetEyeTrace().HitPos)
            Aden_DC.adminRagdoll:SetNoDraw(true)
            Aden_DC.adminRagdoll:SetMaterial("models/wireframe")
        end)
        action(Aden_DC:GetPhrase("savenpc"),"check",function()
            if not canAdmin(LocalPlayer()) then return end
            net.Start("ADC::AdminNetworking")
            net.WriteUInt(4,8) net.WriteUInt(2,2) net.SendToServer()
        end)
        action(Aden_DC:GetPhrase("deletenpc"),"close",function()
            if not canAdmin(LocalPlayer()) then return end
            net.Start("ADC::AdminNetworking")
            net.WriteUInt(4,8) net.WriteUInt(3,2) net.SendToServer()
        end)
    end
end

