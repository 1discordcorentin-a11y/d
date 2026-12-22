-- oink.industries
-- lua source: addons/pp_events/lua/weapons/gmod_tool/stools/pp_minievent_gas_points.lua
TOOL.Category="Projet Patate"
TOOL.Name="Zones de fuite de gaz"
TOOL.Command=nil TOOL.ConfigName=""
TOOL.ClientConVar={zone="zone1"}
if CLIENT then
    language.Add("tool.pp_minievent_gas_points.name","Zones de fuite de gaz")
    language.Add("tool.pp_minievent_gas_points.desc","Configurer les sources de fuite par zone sur cette carte")
    language.Add("tool.pp_minievent_gas_points.0","Gauche pour ajouter · Droite pour retirer la source proche · R ouvre la confirmation")
end
function TOOL:LeftClick(tr)
    if CLIENT then return true end
    if not tr.Hit then return false end
    local p=self:GetOwner() local ok,message=PPMiniEvents.AddGasPoint(p,tr.HitPos+tr.HitNormal*4,self:GetClientInfo("zone"))
    PPMiniEvents.Notify(p,ok and "Point de gaz ajouté." or message) return ok
end
function TOOL:RightClick(tr)
    if CLIENT then return true end
    if not tr.Hit then return false end
    local p=self:GetOwner() local ok,message=PPMiniEvents.RemoveGasPoint(p,tr.HitPos)
    PPMiniEvents.Notify(p,ok and "Point de gaz retiré." or message) return ok
end
function TOOL:Reload()
    if CLIENT then return true end
    return PPMiniEvents.RequestPointClear(self:GetOwner(),"gas")
end
function TOOL:Think()
    if CLIENT or (self.NextGasSync or 0)>CurTime() then return end
    self.NextGasSync=CurTime()+1
    if PPMiniEvents.CanEditPoints(self:GetOwner(),"gas") then PPMiniEvents.SendGasPoints(self:GetOwner()) end
end
if SERVER then
    hook.Add("CanTool","PPME.GasTool",function(p,_,mode)
        if mode=="pp_minievent_gas_points" and not PPMiniEvents.CanEditPoints(p,"gas") then return false end
    end)
end
function TOOL.BuildCPanel(p)
    p:AddItem(PP.UI.Tools.Form("Sources de gaz",
        "L’événement choisit une zone au hasard et active ses sources, dans la limite de seize.",{
        {id="zone",label="Identifiant de zone",
            read=function() return GetConVar("pp_minievent_gas_points_zone"):GetString() end,
            changed=function(value) RunConsoleCommand("pp_minievent_gas_points_zone",value) end}
    },{
        "Gauche : ajouter. Droit : retirer le point le plus proche. R : effacer après confirmation.",
        "Les joueurs doivent interagir avec la bombe chimique pour la sceller."
    }))
end
if CLIENT then
    local points={}
    net.Receive("PPME.GasPoints",function()
        points={} for i=1,net.ReadUInt(12) do points[i]={pos=net.ReadVector(),zone=net.ReadString()} end
    end)
    hook.Add("PostDrawTranslucentRenderables","PPME.GasPoints",function(depth,sky)
        if depth or sky then return end
        local p=LocalPlayer() if not IsValid(p) then return end
        local w=p:GetActiveWeapon()
        if not IsValid(w) or w:GetClass()~="gmod_tool" or w:GetMode()~="pp_minievent_gas_points" then return end
        for _,point in ipairs(points) do
            PP.UI.Tools.Point(point.pos,PPMiniEvents.Config.GasLeak.Radius,"amber")
        end
    end)
    hook.Add("HUDPaint","PPME.GasPointLabels",function()
        local p=LocalPlayer() if not IsValid(p) then return end
        local w=p:GetActiveWeapon()
        if not IsValid(w) or w:GetClass()~="gmod_tool" or w:GetMode()~="pp_minievent_gas_points" then return end
        for _,point in ipairs(points) do
            PP.UI.Tools.Marker(point.pos,"Source de gaz",point.zone,"amber","oxygen")
        end
    end)
end

