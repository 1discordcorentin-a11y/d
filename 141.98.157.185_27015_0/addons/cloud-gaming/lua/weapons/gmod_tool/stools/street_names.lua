-- oink.industries
-- lua source: addons/cloud-gaming/lua/weapons/gmod_tool/stools/street_names.lua
StreetNames = StreetNames or {}
StreetNames.Streets = StreetNames.Streets or {}
StreetNames.StreetColors = StreetNames.StreetColors or {}

TOOL.Category = "Cloud"
TOOL.Name = "#tool.street_names.name"
TOOL.Command = nil
TOOL.Information = {
    { name = "left" },
    { name = "right" },
    { name = "reload" },
    { name = "use" },
}

TOOL.BoxInformations = {}
TOOL.BoxInformations.Vectors = {}
TOOL.FirstInit = false

if CLIENT then
    language.Add( "tool.street_names.name", "Street Names" )
    language.Add( "Tool.street_names.desc", "Tool to define and edit street names" )
    language.Add( "Tool.street_names.left", "Set the positions of the box" )
    language.Add( "Tool.street_names.right", "Reset selection" )
    language.Add( "Tool.street_names.reload", "See current streets" )
    language.Add( "Tool.street_names.reload_right", "" )
    language.Add( "Tool.street_names.use", "Set positions of the box to your location" )
end

function TOOL:LeftClick( trace )
    if not IsFirstTimePredicted() then return end
    local ply = self.Owner
    if not IsValid(ply) then return end
	if CLIENT then
        if not ply:IsSuperAdmin() then return end

        if not trace.Hit then return end
        if #self.BoxInformations.Vectors == 2 then self.BoxInformations.Vectors = {} end
        self.BoxInformations.Vectors[#self.BoxInformations.Vectors + 1] = trace.HitPos


        if #self.BoxInformations.Vectors == 2 then
            StreetNames.CreateStreet(self.BoxInformations)
            StreetNames.IsAdding = false
            self.BoxInformations.Vectors = {}
        end
    end

    return false
end

if CLIENT then
    hook.Add("KeyPress", "Cloud.StreetNames.KeyPress", function(ply,key)
        if not IsFirstTimePredicted() then return end
        if key ~= IN_USE then return end
        local plywep = ply:GetActiveWeapon()
        if not IsValid(plywep) then return end
        if plywep:GetClass() ~= "gmod_tool" then return end
        local tool = ply:GetTool()
        if tool.Mode ~= "street_names" then return end
        if not ply:IsSuperAdmin() then return end

        local trace = { Hit = true, HitPos = ply:GetPos() }
        tool:LeftClick(trace)
        
    end)
end

function TOOL:RightClick()
    if CLIENT then
        if not IsFirstTimePredicted() then return end
        local ply = self.Owner
        if not IsValid(ply) then return end
        if CLIENT then
            if not ply:IsSuperAdmin() then return end

            self.BoxInformations.Vectors = {}
        end
    end

    return false
end

function TOOL:Deploy()
    if CLIENT then
        self.holster = false
        StreetNames.IsAdding = false
        local ply = self.Owner
        self.FirstInit = true
        if not ply:IsSuperAdmin() then return end

        hook.Add( "PostDrawTranslucentRenderables", "Cloud.StreetNames.PDTR", function()

            if self.ShowStreets then
                for i,street in pairs(StreetNames.Streets) do
                    for _,streetBox in pairs(street.Boxes) do
                        render.SetColorMaterial()
                        cam.IgnoreZ(true)
                        render.DrawWireframeBox( streetBox.vector_1, angle_zero, Vector(0,0,0), streetBox.vector_2 - streetBox.vector_1, color_white )
                        render.DrawBox( streetBox.vector_1, angle_zero, Vector(0,0,0), streetBox.vector_2 - streetBox.vector_1, ColorAlpha(street.Color, 50), true )
                        cam.IgnoreZ(false)
                    end
                end
            end

            if not self.BoxInformations.Vectors[1] then return end
            local tr = ply:GetEyeTrace()
            local orVec = Vector(0,0,0)
            if tr.Hit then orVec = tr.HitPos end
            local vec1 = self.BoxInformations.Vectors[1]
            local vec2 = self.BoxInformations.Vectors[2] and self.BoxInformations.Vectors[2] or orVec

            render.SetColorMaterial()
            cam.IgnoreZ(true)
            render.DrawWireframeBox( vec1, angle_zero, Vector(0,0,0), vec2 - vec1, color_white )
            render.DrawBox( vec1, angle_zero, Vector(0,0,0), vec2 - vec1, Color(0,100,0,100), true )
            cam.IgnoreZ(false)

        end )
    end
end

function TOOL:Reload()
    if CLIENT then
        local ply = self.Owner

        if not IsFirstTimePredicted() then return end
        if not ply:IsSuperAdmin() then return end
        self.ShowStreets = not self.ShowStreets
        StreetNames.ShowStreets = self.ShowStreets

        if not self.ShowStreets then return end
    end
end

function TOOL:Think()
    if CLIENT then
        local ply = self.Owner
        if not ply:IsSuperAdmin() then return end
        if not self.FirstInit or self.holster then self:Deploy() end
    end
end

function TOOL:Holster()
    if CLIENT then
        local ply = self.Owner
        if not ply:IsSuperAdmin() then return end
        self.holster = true
        self.ShowStreets = false
        StreetNames.ShowStreets = false
        self.BoxInformations.Vectors = {}
        hook.Remove("PostDrawTranslucentRenderables", "Cloud.StreetNames.PDTR")
        StreetNames.IsAdding = false
    end
end

function TOOL.BuildCPanel( panel )
    local adminButton = vgui.Create("DButton", panel)
    adminButton:SetText("Street admin panel")

    adminButton.DoClick = function()
        net.Start("Cloud.StreetNames.Admin")
        net.SendToServer()
    end
    panel:AddItem(adminButton)
end
