-- oink.industries
-- lua source: addons/pp_admin/lua/weapons/gmod_tool/stools/pp_admin_rooms.lua
TOOL.Category="Projet Patate"
TOOL.Name="Salles de tickets"
TOOL.Command=nil
TOOL.ConfigName=""
if CLIENT then
    language.Add("tool.pp_admin_rooms.name",TOOL.Name)
    language.Add("tool.pp_admin_rooms.desc","Points réservés aux tickets. La flèche de visée définit l'orientation.")
    language.Add("tool.pp_admin_rooms.0","Gauche : ajouter ; droite : retirer le point proche. Prévoir 80 unités devant le point.")
end
function TOOL:LeftClick(tr)
    local p=self:GetOwner()
    if not PPAdminRooms.CanManage(p) then return false end
    if CLIENT then return true end
    if not tr.Hit or tr.HitNormal.z<0.65 or #PPAdminRooms.Points>=128 then return false end
    local pos=PPAdminRooms.FreePosition(tr.HitPos+Vector(0,0,2),p)
    if not pos then return false end
    local ang=Angle(0,p:EyeAngles().y,0)
    if not PPAdminRooms.FreePosition(pos+ang:Forward()*80,p) then p:ChatPrint("Espace insuffisant pour les deux joueurs.") return false end
    for _,v in ipairs(PPAdminRooms.Points) do if pos:DistToSqr(v.pos)<160^2 then p:ChatPrint("Point trop proche d'une autre salle.") return false end end
    if not PPAdminRooms.CanManage(p) then return false end
    local draft=table.Copy(PPAdminRooms.Points)
    table.insert(draft,{pos=pos,ang=ang})
    return PPAdminRooms.Save(draft)==true
end
function TOOL:RightClick(tr)
    local p=self:GetOwner()
    if not PPAdminRooms.CanManage(p) then return false end
    if CLIENT then return true end
    local best,dist=nil,100^2
    for id,v in ipairs(PPAdminRooms.Points) do
        local d=tr.HitPos:DistToSqr(v.pos)
        if d<dist then best,dist=id,d end
    end
    if not best then return false end
    if next(PPAdminRooms.Reserved) then p:ChatPrint("Fermez les tickets utilisant les salles avant de modifier leur liste.") return false end
    if not PPAdminRooms.CanManage(p) then return false end
    local draft=table.Copy(PPAdminRooms.Points)
    table.remove(draft,best)
    return PPAdminRooms.Save(draft)==true
end
function TOOL:Deploy()
    if SERVER and PPAdminRooms.CanManage(self:GetOwner()) then PPAdminRooms.Send(self:GetOwner()) end
end
function TOOL.BuildCPanel(panel)
    panel:AddItem(PP.UI.Tools.Form(TOOL.Name,
        "Un point au sol par salle, orienté vers l’emplacement du joueur.",nil,{
        "Gauche : ajouter. Droit : retirer le point proche. Prévoyez 80 unités devant le point.",
        "Les deux emplacements sont contrôlés avant la téléportation. Une salle occupée reste réservée au ticket.",
        "Repères visibles en mode staff, outil en main."
    }))
end

