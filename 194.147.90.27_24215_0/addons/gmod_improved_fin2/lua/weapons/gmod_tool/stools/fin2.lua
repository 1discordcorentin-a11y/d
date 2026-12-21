-- oink.industries
-- lua source: addons/gmod_improved_fin2/lua/weapons/gmod_tool/stools/fin2.lua
TOOL.Category="Construction"
TOOL.Name="#Tool.fin2.name"
TOOL.Command=nil
TOOL.ConfigName=""

TOOL.ClientConVar={
eff=70,
pln=1,
lift="lift_none",
wind=0,
cline=0,
pos_ang_opt="0"
}

cleanup.Register("fin_2")


do
 language.Add("Tool.fin2.name","Fin-tool II")
language.Add("Tool.fin2.desc","Make a Fin out of a physics-prop.")
language.Add("Tool.fin2.0","Left-Click to apply settings; Right-Click to copy")
language.Add("Tool.fin2.eff","Efficency of Fin:")
language.Add("Undone_fin_2","Undone Fin")
language.Add("Cleanup_fin_2","Fin")
language.Add("Cleaned_fin_2","Cleaned up all Fins")
language.Add("sboxlimit_fin_2","You've reached the Fin-limit!")
end






CreateClientConVar("show_HUD_always",0,true,false,"Show the HUD always or not (Fin II)")


function networked(Entity,Data)
Entity:SetNWBool("Active",true)
Entity:SetNWFloat("efficency",Data.efficiency)
if Data.pos_ang_opt!=nil then Entity:SetNWString("pos_ang_opt",Data.pos_ang_opt)end
 Entity:SetNWString("lift",Data.lift)
Entity:SetNWFloat("pln",Data.pln)
Entity:SetNWFloat("wind",Data.wind)
Entity:SetNWFloat("cline",Data.cline)
end
function networked_remove_partially(Entity)
Entity:SetNWBool("Active",true)
Entity:SetNWFloat("efficency",-99)
Entity:GetNWString("pos_ang_opt","-nil")
Entity:SetNWString("lift","nil")
Entity:SetNWFloat("pln",-99)
Entity:SetNWFloat("wind",-99)
Entity:SetNWFloat("cline",-99)
end
function networked_remove(Entity)
Entity:SetNWBool("Active",false)
Entity:SetNWFloat("efficency",-99999999)
Entity:SetNWString("pos_ang_opt","-nil")
Entity:SetNWString("lift","-nil")
Entity:SetNWFloat("pln",-99999999)
Entity:SetNWFloat("wind",-99999999)
Entity:SetNWFloat("cline",-99999999)
end

 do

 function showValuesFinHUD()
local Player=LocalPlayer()
local Entity=Player:GetEyeTrace().Entity
 local Weapon=Player:GetActiveWeapon()
if!Player:IsValid()||!Entity:IsValid()||!Weapon:IsValid()then return end

 local position=(Entity:LocalToWorld(Entity:OBBCenter())):ToScreen()



local show_HUD_always=GetConVar("show_HUD_always",0):GetInt()

if show_HUD_always==0 then
 if Weapon:GetClass()!="gmod_tool"||Player:GetInfo("gmod_toolmode")!="fin2"then return end
 end





 local Active=Entity:GetNWBool("Active",false)
local efficency=Entity:GetNWFloat("efficency",-99999999)
local pos_ang_opt=Entity:GetNWString("pos_ang_opt","-nil")
local lift=Entity:GetNWString("lift","-nil")
local pln=Entity:GetNWFloat("pln",-99999999)
local wind=Entity:GetNWFloat("wind",-99999999)
local cline=Entity:GetNWFloat("cline",-99999999)

if Active then

 if Entity:IsValid()then
 local on="On"
local off="Off"


if lift=="lift_normal"then lift="L.B.P Normal"end
 if lift=="lift_none"then lift="No Lift"end

 if pos_ang_opt=="1"then pos_ang_opt=on end
 if pos_ang_opt=="0"then pos_ang_opt=off end
 if pos_ang_opt=="-nil"then pos_ang_opt="-"end

 if pln==1 then pln=on end
 if pln==0 then pln=off end

 if wind==1 then wind=on end
 if wind==0 then wind=off end

 if cline==1 then cline=on end
 if cline==0 then cline=off end


 if(lift=="nil")&&(efficency==-99)&&(pos_ang_opt=="-nil")&&(pln==-99)&&(wind==-99)&&(cline==-99)then
 efficency="nil"
pos_ang_opt=pos_ang_opt
 lift=lift
 pln="nil"
wind="nil"
cline="nil"
end

 if(lift=="nil")&&(efficency==-99)&&(pos_ang_opt=="-")&&(pln==-99)&&(wind==-99)&&(cline==-99)then
 efficency="nil"
pos_ang_opt="-"
lift=lift
 pln="nil"
wind="nil"
cline="nil"
end

 if(lift=="nil")&&(efficency==-99)&&(pos_ang_opt==off)&&(pln==-99)&&(wind==-99)&&(cline==-99)then
 efficency="nil"
pos_ang_opt="nil"
lift=lift
 pln="nil"
wind="nil"
cline="nil"
end


 local text0="Effic.: "..efficency
 local text1="Lift: "..lift
 local text2="F.S.D: "..pln
 local text3="Wind: "..wind
 local text4="Th. Cline: "..cline
 local text5="Pos. & Ang. r. to Prop: "..pos_ang_opt
 local text6_a="F"
local text6_b="i"
local text6_c="n"
local text6_d="II"
local text6_e="::"


surface.SetFont("Trebuchet18")
surface.SetTextColor(255,255,255,0)
surface.SetTextPos(position.x,position.y)
surface.DrawText(text0)
local width_text,height_text=surface.GetTextSize(text0)


local positionX_text=(position.x -(width_text/ 2)- 30)
local positionY_text=(position.y -(height_text/ 2))


local width_box=width_text*3
 local height_box=height_text*2
 local positionX_box=position.x -(width_box/ 2)
local positionY_box=position.y -(height_box/ 2)


draw.RoundedBox(3,(positionX_box*0.994),(positionY_box*0.99),((width_box*1.22)*1.09),((height_box*4.5)*1.065),Color(000,000,000,197))
draw.RoundedBox(3,positionX_box,positionY_box,(width_box*1.22),(height_box*4.5),Color(29,167,209,197))

surface.SetFont("Trebuchet18")
surface.SetTextColor(255,255,255,255)

surface.SetTextPos(positionX_text,positionY_text)
surface.DrawText(text0)

surface.SetTextPos(positionX_text,(positionY_text+height_text+3))
surface.DrawText(text1)

surface.SetTextPos(positionX_text,(positionY_text+(height_text*2+6)))
surface.DrawText(text2)

surface.SetTextPos(positionX_text,(positionY_text+(height_text*3+9)))
surface.DrawText(text3)

surface.SetTextPos(positionX_text,(positionY_text+(height_text*4+12)))
surface.DrawText(text4)

surface.SetTextPos(positionX_text,(positionY_text+(height_text*5+15)))
surface.DrawText(text5)

surface.SetFont("Trebuchet24")

surface.SetTextPos(positionX_text+(width_text*3)+12,(positionY_text+height_text)- 31)
surface.DrawText(text6_a)

surface.SetTextPos(positionX_text+(width_text*3)+12,(positionY_text+height_text)- 13)
surface.DrawText(text6_b)

surface.SetTextPos(positionX_text+(width_text*3)+12,(positionY_text+height_text)+2)
surface.DrawText(text6_c)

surface.SetTextPos(positionX_text+(width_text*3)+11,(positionY_text+height_text)+28)
surface.DrawText(text6_d)

surface.SetTextPos(positionX_text+(width_text*3)+12,(positionY_text+height_text)+45)
surface.DrawText(text6_e)
end
 else return end
 end

 hook.Add("HUDPaint","showValuesFinHUD",showValuesFinHUD)
end

function TOOL:LeftClick(trace)
if!trace.Hit||!trace.Entity:IsValid()||trace.Entity:GetClass()!="prop_physics"then return false end

 do return true end




































































end


function TOOL:RightClick(trace)
if trace.Entity.Fin2_Ent!=nil then
 local fin=trace.Entity.Fin2_Ent
 local ply=self:GetOwner()
ply:ConCommand("fin2_lift "..fin.lift)
ply:ConCommand("fin2_pln "..fin.pln)
ply:ConCommand("fin2_wind "..fin.wind)
ply:ConCommand("fin2_cline "..fin.cline)
ply:ConCommand("fin2_eff "..fin.efficiency)
if fin.pos_ang_opt!=nil then ply:ConCommand("fin2_pos_ang_opt "..fin.pos_ang_opt)end
 return true
 end
end

function TOOL:Reload(trace)
if trace.Entity.Fin2_Ent!=nil then
 trace.Entity.Fin2_Ent:Remove()
trace.Entity.Fin2_Ent=nil

 networked_remove_partially(trace.Entity)

return true
 end
end







































function TOOL.BuildCPanel(CPanel)

CPanel:AddControl("Header",{Text="#Tool.fin2.name"})

local left=vgui.Create("DLabel",CPanel)
left:SetText("Lift-type:")
left:SetDark(true)

local ctrl=vgui.Create("CtrlListBox",CPanel)
ctrl:AddOption("No lift",{fin2_lift="lift_none"})
ctrl:AddOption("Lift by Plane (normal)",{fin2_lift="lift_normal"})
ctrl:SetSize(165,25)
ctrl:Dock(RIGHT)

CPanel:AddItem(left,ctrl)

local left2=vgui.Create("DLabel",CPanel)
left2:SetText("Pos. and angle:")
left2:SetDark(true)

local ctrl2=vgui.Create("CtrlListBox",CPanel)
ctrl2:AddOption("Relative to player (default)",{fin2_pos_ang_opt="0"})
ctrl2:AddOption("Relative to prop",{fin2_pos_ang_opt="1"})
ctrl2:SetSize(165,25)
ctrl2:Dock(RIGHT)

CPanel:AddItem(left2,ctrl2)

CPanel:NumSlider("#Tool.fin2.eff","fin2_eff",0,250,0)

CPanel:CheckBox("Use Flat Surface Dynamics","fin2_pln")
CPanel:CheckBox("Use Wind","fin2_wind")
CPanel:CheckBox("Use Thermal Cline","fin2_cline")

CPanel:ControlHelp("")
CPanel:ControlHelp("Reload to remove Fin-properties.")

CPanel:ControlHelp("")
CPanel:ControlHelp("Efficency. > 100 = less realistic physics than on Earth.")

CPanel:CheckBox("Always show the HUD","show_HUD_always")
CPanel:ControlHelp("This option applies to everything.")

CPanel:CheckBox("Delete dup.-settings on remove","fin2_delete_dup_onremove")
CPanel:ControlHelp("This option is On by default. This option only has an effect when using the built-in duplication tool. This applies to everything.")
end
