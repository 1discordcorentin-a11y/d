-- oink.industries
-- lua source: addons/wire/lua/wire/stools/egp.lua

WireToolSetup.setCategory("Visuals/Screens")
WireToolSetup.open("egp","EGP v3","gmod_wire_egp",nil,"EGPs")

TOOL.ClientConVar["model"]="models/kobilica/wiremonitorbig.mdl"
TOOL.ClientConVar["type"]=1
TOOL.ClientConVar["createflat"]=1
TOOL.ClientConVar["weld"]=0
TOOL.ClientConVar["weldworld"]=0
TOOL.ClientConVar["freeze"]=1
TOOL.ClientConVar["emitter_usert"]=1
TOOL.ClientConVar["translucent"]=0

WireToolSetup.BaseLang()
WireToolSetup.SetupMax(5)




































































































































do
 language.Add("Tool.wire_egp.name","E2 Graphics Processor")
language.Add("Tool.wire_egp.desc","EGP Tool")
language.Add("Tool.wire_egp.left_0","Create EGP Screen/HUD/Emitter")
language.Add("Tool.wire_egp.right_0","Link EGP HUD to vehicle")
language.Add("Tool.wire_egp.reload_0","Open the Reload Menu for several lag fixing options")
language.Add("Tool.wire_egp.1","Now right click a vehicle.")
language.Add("sboxlimit_wire_egps","You've hit the EGP limit!")
language.Add("max_wire_egps","Max Wire EGP")
language.Add("Undone_wire_egp","Undone EGP")
language.Add("Tool_wire_egp_createflat","Create flat to surface")
language.Add("Tool_wire_egp_weld","Weld")
language.Add("Tool_wire_egp_weldworld","Weld to world")
language.Add("Tool_wire_egp_freeze","Freeze")
language.Add("Tool_wire_egp_drawemitters","Draw emitters (Clientside)")
language.Add("Tool_wire_egp_emitter_drawdist","Additional emitter draw distance (Clientside)")
language.Add("Tool_wire_egp_emitter_usert","Use an RT for emitters (improves performance)")
language.Add("Tool_wire_egp_translucent","Transparent background")

WireToolSetup.setToolMenuIcon("icon16/application_xp_terminal.png")
end

WireToolSetup.SetupLinking(false,"vehicle")

function TOOL:CheckHitOwnClass(trace)
return IsValid(trace.Entity)&&trace.Entity:GetClass()=="gmod_wire_egp_hud"
end


TOOL.Reload=nil

 do
 local Menu={}
local CurEnt

 local function refreshRT(ent)
ent.GPU:FreeRT()
ent.GPU=GPULib.WireGPU(ent)
ent:EGP_Update()
end

 local function refreshObjects(ent)
if ent then
 RunConsoleCommand("EGP_Request_Reload",ent:EntIndex())
else
 RunConsoleCommand("EGP_Request_Reload")
end
 end

 local function CreateToolReloadMenu()
local pnl=vgui.Create("DFrame")
pnl:SetSize(200,114)
pnl:Center()
pnl:ShowCloseButton(true)
pnl:SetDraggable(false)
pnl:SetTitle("EGP Reload Menu")
pnl:SetDeleteOnClose(false)

local w=200/2-4
 local h=20

 local x1,x2=2,200/2

 local lbl=vgui.Create("DLabel",pnl)
lbl:SetPos(x1+2,24)
lbl:SetText("Current Screen:")
lbl:SizeToContents()

local lbl2=vgui.Create("DLabel",pnl)
lbl2:SetPos(x2,24)
lbl2:SetText("All screens on map:")
lbl2:SizeToContents()

local btn=vgui.Create("DButton",pnl)
btn:SetText("RenderTarget")
btn:SetPos(x1,40)
btn:SetSize(w,h)
function btn:DoClick()
pnl:SetVisible(false)

refreshRT(CurEnt)

LocalPlayer():ChatPrint("[EGP] RenderTarget reloaded.")
end

 local btn2=vgui.Create("DButton",pnl)
btn2:SetText("Objects")
btn2:SetPos(x1,65)
btn2:SetSize(w,h)
function btn2:DoClick()
pnl:SetVisible(false)

refreshObjects(CurEnt)

LocalPlayer():ChatPrint("[EGP] Requesting...")
end

 local btn3=vgui.Create("DButton",pnl)
btn3:SetText("Both")
btn3:SetPos(x1,90)
btn3:SetSize(w,h)
function btn3:DoClick()
pnl:SetVisible(false)
if CurEnt:GetClass()=="gmod_wire_egp_hud"&&CurEnt:GetClass()=="gmod_wire_egp_emitter"then
 LocalPlayer():ChatPrint("[EGP] Entity does not have a RenderTarget")
else
 refreshRT(CurEnt)

LocalPlayer():ChatPrint("[EGP] RenderTarget reloaded.")
end
 LocalPlayer():ChatPrint("[EGP] Requesting object reload...")
refreshObjects(CurEnt)
end

 local btn4=vgui.Create("DButton",pnl)
btn4:SetText("RenderTarget")
btn4:SetPos(x2,40)
btn4:SetSize(w,h)
function btn4:DoClick()
pnl:SetVisible(false)
local tbl=ents.FindByClass("gmod_wire_egp")
for _,v in pairs(tbl)do
 refreshRT(v)
end
 LocalPlayer():ChatPrint("[EGP] RenderTargets reloaded on all screens on the map.")
end

 local btn5=vgui.Create("DButton",pnl)
btn5:SetText("Objects")
btn5:SetPos(x2,65)
btn5:SetSize(w,h)
function btn5:DoClick()
pnl:SetVisible(false)
LocalPlayer():ChatPrint("[EGP] Requesting...")
refreshObjects()
end

 local btn6=vgui.Create("DButton",pnl)
btn6:SetText("Both")
btn6:SetPos(x2,90)
btn6:SetSize(w,h)
function btn6:DoClick()
pnl:SetVisible(false)
local tbl=ents.FindByClass("gmod_wire_egp")
for _,v in pairs(tbl)do
 refreshRT(v)
end
 LocalPlayer():ChatPrint("[EGP] RenderTargets reloaded on all screens on the map.")
LocalPlayer():ChatPrint("[EGP] Requesting object reload...")
refreshObjects()
end

 pnl:MakePopup()
pnl:SetVisible(false)
Menu={Panel=pnl,SingleRender=btn,SingleObjects=btn2,SingleBoth=btn3,AllRender=btn4,AllObjects=btn5,AllBoth=btn6}
end

 function TOOL:LeftClick(trace)return(!trace.Entity||(trace.Entity&&!trace.Entity:IsPlayer()))end
 function TOOL:Reload(trace)

if!Menu.Panel then CreateToolReloadMenu()end

 Menu.Panel:SetVisible(true)
if!EGP:ValidEGP(trace.Entity)then
 Menu.SingleRender:SetEnabled(false)
Menu.SingleObjects:SetEnabled(false)
Menu.SingleBoth:SetEnabled(false)
else
 CurEnt=trace.Entity
 if CurEnt:GetClass()=="gmod_wire_egp_hud"||CurEnt:GetClass()=="gmod_wire_egp_emitter"then
 Menu.SingleRender:SetEnabled(false)
Menu.SingleBoth:SetEnabled(false)
else
 Menu.SingleRender:SetEnabled(true)
Menu.SingleBoth:SetEnabled(true)
end
 Menu.SingleObjects:SetEnabled(true)
end
 end

 function TOOL.BuildCPanel(panel)
if!EGP then return end
 panel:SetSpacing(10)
panel:SetName("E2 Graphics Processor")

WireDermaExts.ModelSelect(panel,"wire_egp_model",list.Get("WireScreenModels"),5)

local cbox={}
cbox.Label="Screen Type"
cbox.MenuButton=0
 cbox.Options={}
cbox.Options.Screen={wire_egp_type=1}
cbox.Options.HUD={wire_egp_type=2}
cbox.Options.Emitter={wire_egp_type=3}
panel:AddControl("ComboBox",cbox)

panel:AddControl("Checkbox",{Label="#Tool_wire_egp_createflat",Command="wire_egp_createflat"})
panel:AddControl("Checkbox",{Label="#Tool_wire_egp_weld",Command="wire_egp_weld"})
panel:AddControl("Checkbox",{Label="#Tool_wire_egp_weldworld",Command="wire_egp_weldworld"})
panel:AddControl("Checkbox",{Label="#Tool_wire_egp_freeze",Command="wire_egp_freeze"})
panel:AddControl("Checkbox",{Label="#Tool_wire_egp_translucent",Command="wire_egp_translucent"})
panel:AddControl("Checkbox",{Label="#Tool_wire_egp_drawemitters",Command="wire_egp_drawemitters"})
panel:AddControl("Checkbox",{Label="#Tool_wire_egp_emitter_usert",Command="wire_egp_emitter_usert"})

local slider=vgui.Create("DNumSlider")
slider:SetText("#Tool_wire_egp_emitter_drawdist")
slider:SetConVar("wire_egp_emitter_drawdist")
slider:SetMin(0)
slider:SetMax(5000)
slider:SetDecimals(0)
panel:AddItem(slider)
end
end

function TOOL:UpdateGhost(ent,ply)
if!IsValid(ent)then return end
 local trace=ply:GetEyeTrace()

if IsValid(trace.Entity)&&trace.Entity:IsPlayer()then
 ent:SetNoDraw(true)
return
 end

 local Type=self:GetClientNumber("type")
if Type==1 then
 ent:SetAngles(self:GetAngle(trace))
self:SetPos(ent,trace)
elseif Type==2||Type==3 then
 ent:SetPos(trace.HitPos+trace.HitNormal*0.25)
ent:SetAngles(trace.HitNormal:Angle()+Angle(90,0,0))
end

 ent:SetNoDraw(false)
end

function TOOL:Think()
if self.HasLinked then
 if!self:GetOwner():KeyDown(IN_SPEED)then self:SetStage(0)end
 if self:GetStage()==0 then self.HasLinked=false end
 end

 local Type=self:GetClientNumber("type")
if!self.GhostEntity||!self.GhostEntity:IsValid()then
 local trace=self:GetOwner():GetEyeTrace()
self:MakeGhostEntity(Model("models/bull/dynamicbutton.mdl"),trace.HitPos,trace.HitNormal:Angle()+Angle(90,0,0))
elseif!self.GhostEntity.Type||self.GhostEntity.Type~=Type||(self.GhostEntity.Type==1&&self.GhostEntity:GetModel()~=self:GetClientInfo("model"))then
 if Type==1 then
 self.GhostEntity:SetModel(self:GetClientInfo("model"))
elseif Type==2||Type==3 then
 self.GhostEntity:SetModel("models/bull/dynamicbutton.mdl")
end
 self.GhostEntity.Type=Type
 end
 self:UpdateGhost(self.GhostEntity,self:GetOwner())
end
