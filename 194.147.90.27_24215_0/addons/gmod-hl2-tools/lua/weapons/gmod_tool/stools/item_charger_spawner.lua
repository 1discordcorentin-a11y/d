-- oink.industries
-- lua source: addons/gmod-hl2-tools/lua/weapons/gmod_tool/stools/item_charger_spawner.lua

TOOL.Category="Half-Life 2"
TOOL.Name="#tool.item_charger_spawner"

TOOL.ClientConVar[ "type"]="0"


list.Set("ChargerTypes","#item_suitcharger",{item_charger_spawner_type=0,model="models/props_combine/suit_charger001.mdl",classname="item_suitcharger"})
list.Set("ChargerTypes","#item_healthcharger",{item_charger_spawner_type=1,model="models/props_combine/health_charger001.mdl",classname="item_healthcharger"})














































function TOOL:LeftClick(trace)

if trace.HitSky||!trace.HitPos then return false end
 if IsValid(trace.Entity)&&(trace.Entity:IsPlayer()||trace.Entity:IsNPC())then return false end

 local entry=self:GetSelectedEntry()
if!entry then return false end

 if IsValid(trace.Entity)&&trace.Entity:GetClass()==entry.classname then return false end
 do return true end









end

function TOOL:GetSelectedEntry()

local t=self:GetClientNumber("type")

local options=list.Get("ChargerTypes")
for label,tab in pairs(options)do
 if tab.item_charger_spawner_type==t then return tab end
 end

end

function TOOL:Think()

local entry=self:GetSelectedEntry()
if!entry then
 if IsValid(self.GhostEntity)then self.GhostEntity:SetNoDraw(true)end
 return
 end

 if!IsValid(self.GhostEntity)||self.GhostEntity:GetModel()!=entry.model then
 self:MakeGhostEntity(entry.model,Vector(0,0,0),Angle(0,0,0))
end

 self:UpdateGhostEntity(self.GhostEntity,self:GetOwner(),entry)

end

function TOOL:UpdateGhostEntity(ent,ply,entry)

if!IsValid(ent)then return end

 local trace=ply:GetEyeTrace()

if!trace.Hit||!entry then ent:SetNoDraw(true)return end
 if IsValid(trace.Entity)&&(trace.Entity:GetClass()==entry.classname||trace.Entity:IsPlayer()||trace.Entity:IsNPC())then ent:SetNoDraw(true)return end

 ent:SetPos(trace.HitPos)

local ang=trace.HitNormal:Angle()
ent:SetAngles(ang)

ent:SetNoDraw(false)

end




TOOL.Information={{name="left"}}

language.Add("tool.item_charger_spawner","Charger Spawner")
language.Add("tool.item_charger_spawner.name","Charger Spawner")
language.Add("tool.item_charger_spawner.desc","Allows precision spawning of the suit & health chargers.")
language.Add("tool.item_charger_spawner.left","Spawn a charger")

language.Add("tool.item_charger_spawner.type","Charger Spawner Type")


function TOOL.BuildCPanel(panel)
panel:AddControl("ListBox",{Label="#tool.item_charger_spawner.type",Options=list.Get("ChargerTypes"),Height=128})



end
