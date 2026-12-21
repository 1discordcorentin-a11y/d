-- oink.industries
-- lua source: addons/prop2mesh/lua/weapons/gmod_tool/stools/prop2mesh.lua
TOOL.Category="Render"
TOOL.Name="#tool.prop2mesh.name"

local prop2mesh=prop2mesh
local math=math
local ents=ents
local table=table
local IsValid=IsValid

local function GetClientFilters(csv)
local ret={}

for k,v in pairs(string.Split(string.lower(string.Trim(csv)),","))do
 v=string.Trim(v)
ret[v]=true
 end

 return ret
end









































































































































































































































































































































































































































































































































































































































function TOOL:RightClick(tr)
return tr.Hit
end
function TOOL:LeftClick(tr)
return tr.Hit
end
function TOOL:Reload(tr)
return tr.Hit
end





language.Add("tool.prop2mesh.name","Prop2Mesh")
language.Add("tool.prop2mesh.desc","Convert groups of props into a single mesh")

TOOL.Information={
{name="right0",stage=0},
{name="right1",stage=1},
{name="right2",stage=1,icon2="gui/key.png"},
{name="right3",stage=1,icon2="gui/e.png"},
}

language.Add("tool.prop2mesh.right0","Select a p2m entity")
language.Add("tool.prop2mesh.right1","Select the entities you wish to convert")
language.Add("tool.prop2mesh.right2","Select [SHIFT] all entities within radius of your aim position")
language.Add("tool.prop2mesh.right3","Select [E] all entities parented to your aim entity")

local ConVars={
["tool_legacymode"]=0,
["tool_setfrozen"]=0,
["tool_setmodel"]="models/p2m/cube.mdl",
["tool_setautocenter"]=0,
["tool_setautoremove"]=0,
["tool_setalphazero"]=0,
["tool_setuvsize"]=0,
["tool_setbump"]=0,
["tool_filter_radius"]=512,
["tool_filter_mcolor"]=0,
["tool_filter_mmatrl"]=0,
["tool_filter_mmass"]=0,
["tool_filter_iinvs"]=1,
["tool_filter_iprnt"]=0,
["tool_filter_icnst"]=0,








["tool_filter_ilist"]="prop_effect, acf_armor, sent_prop2mesh_legacy",
}
TOOL.ClientConVar=ConVars





local help_font="DebugFixedSmall"
local function BuildPanel_ToolSettings(self)
local pnl=vgui.Create("DForm")
pnl:SetName("Tool Settings")


local btn=pnl:Button("Reset all tool options")
btn.DoClick=function()
for var,_ in pairs(ConVars)do
 local convar=GetConVar("prop2mesh_".. var)
if convar then
 convar:Revert()
end
 end
 timer.Simple(0.1,self.tempfixfilters)
end


 local preset=vgui.Create("ControlPresets",pnl)

local cvarlist={}
for k,v in pairs(ConVars)do
 local name="prop2mesh_".. k
 cvarlist[name]=v
 preset:AddConVar(name)
end

 preset:SetPreset("prop2mesh")
preset:AddOption("#preset.default",cvarlist)

preset.OnSelect=function(_,index,value,data)
if!data then return end
 for k,v in pairs(data)do
 RunConsoleCommand(k,v)
end
 timer.Simple(0.1,self.tempfixfilters)
end

 pnl:AddItem(preset)


local help=pnl:Help("Danger zone")
help:DockMargin(0,0,0,0)
help:SetFont(help_font)
help.Paint=function(_,w,h)
surface.SetDrawColor(0,0,0,255)
surface.DrawLine(0,h - 1,w,h - 1)
end

 local cbox=pnl:CheckBox("Spawn frozen","prop2mesh_tool_setfrozen")
cbox.OnChange=function(_,value)
cbox.Label:SetTextColor(value&&Color(255,0,0)||nil)
end

 local cbox=pnl:CheckBox("Enable legacy mode","prop2mesh_tool_legacymode")
cbox.OnChange=function(_,value)
cbox.Label:SetTextColor(value&&Color(255,0,0)||nil)
end

 local cbox=pnl:CheckBox("Set selection alpha to 0 when done","prop2mesh_tool_setalphazero")
cbox.OnChange=function(_,value)
cbox.Label:SetTextColor(value&&Color(255,0,0)||nil)
end

 local cbox=pnl:CheckBox("Remove selected ents when done","prop2mesh_tool_setautoremove")
cbox.OnChange=function(_,value)
cbox.Label:SetTextColor(value&&Color(255,0,0)||nil)
end


 local help=pnl:Help("Selection filters")
help:DockMargin(0,0,0,0)
help:SetFont(help_font)
help.Paint=function(_,w,h)
surface.SetDrawColor(0,0,0,255)
surface.DrawLine(0,h - 1,w,h - 1)
end

 local sld=pnl:NumSlider("Selection radius","prop2mesh_tool_filter_radius",0,2048,0)
sld.Scratch:SetDisabled(true)
pnl:ControlHelp("Hold LSHIFT while selecting to apply below filters to all entities within this radius.")

pnl:CheckBox("Only select entities with same color","prop2mesh_tool_filter_mcolor")
pnl:CheckBox("Only select entities with same material","prop2mesh_tool_filter_mmatrl")
pnl:CheckBox("Ignore all invisible entities","prop2mesh_tool_filter_iinvs")
pnl:CheckBox("Ignore all parented entities","prop2mesh_tool_filter_iprnt")
pnl:CheckBox("Ignore all constrained entities","prop2mesh_tool_filter_icnst")

local sld=pnl:NumSlider("Ignore by mass","prop2mesh_tool_filter_mmass",0,50000,0)
pnl:ControlHelp("Ignore entities with mass above this value.")


local class_list_convar=GetConVar("prop2mesh_tool_filter_ilist")
local class_list_filter=GetClientFilters(class_list_convar:GetString())
local class_list_display={"prop_physics","prop_effect","gmod_wire_hologram","starfall_hologram","acf_armor","sent_prop2mesh_legacy"}

local combo=vgui.Create("DComboBox",pnl)
pnl:AddItem(combo)

local id=combo:SetText("Class filters...")
combo:SetFont(help_font)
combo:SetSortItems(false)

combo.OnMenuOpened=function(_,menu)
menu:GetChild(menu:ChildCount()):SetFont("DermaDefaultBold")
end

 combo.OnSelect=function(_,id,value,func)
combo:SetText("Class filters...")
if isfunction(func)then func(id,value,true)end
 end

 local function onChoose(id,value,cmd)
class_list_filter=GetClientFilters(class_list_convar:GetString())
if class_list_filter[value]==true then class_list_filter[value]=nil else class_list_filter[value]=true end
 if cmd then RunConsoleCommand("prop2mesh_tool_filter_ilist",table.concat(table.GetKeys(class_list_filter),","))end
 combo.ChoiceIcons[id]=class_list_filter[value]&&"icon16/cross.png"||nil
 end

 local choices={}
for k,v in SortedPairsByValue(class_list_display)do
 local id=combo:AddChoice(v,onChoose,nil,class_list_filter[v]&&"icon16/cross.png")
choices[id]=v
 end

 if Primitive then
 combo:AddSpacer()

local v="primitive_shape"
choices[combo:AddChoice(v,onChoose,nil,class_list_filter[v]&&"icon16/cross.png")]=v

 local v="primitive_airfoil"
choices[combo:AddChoice(v,onChoose,nil,class_list_filter[v]&&"icon16/cross.png")]=v

 local v="primitive_staircase"
choices[combo:AddChoice(v,onChoose,nil,class_list_filter[v]&&"icon16/cross.png")]=v

 local v="primitive_ladder"
choices[combo:AddChoice(v,onChoose,nil,class_list_filter[v]&&"icon16/cross.png")]=v
 end

 combo:AddSpacer()
combo:AddChoice("cancel")

self.tempfixfilters=function()
local class_list_filter=GetClientFilters(class_list_convar:GetString())
for id,value in pairs(choices)do
 combo.ChoiceIcons[id]=class_list_filter[value]&&"icon16/cross.png"||nil
 end
 end


 local help=pnl:Help("Entity options")
help:DockMargin(0,0,0,0)
help:SetFont(help_font)
help.Paint=function(_,w,h)
surface.SetDrawColor(0,0,0,255)
surface.DrawLine(0,h - 1,w,h - 1)
end

 local txt,lbl=pnl:TextEntry("Entity model:","prop2mesh_tool_setmodel")

local sld=pnl:NumSlider("Texture Size","prop2mesh_tool_setuvsize",0,512,0)
pnl:ControlHelp("Tile uvs (1 / n) or set to 0 to use model uvs.")

local cbx=pnl:CheckBox("Enable Bumpmap:","prop2mesh_tool_setbump")
pnl:ControlHelp("Created mesh will have bumpmaps.")

local cbx=pnl:CheckBox("Autocenter data:","prop2mesh_tool_setautocenter")
pnl:ControlHelp("Created mesh will be centered around average position of selection.")

local help=pnl:Help("You can further modify p2m entities via the context menu.")
help:SetFont(help_font)

return pnl
end

local function BuildPanel_Profiler(self)
local pnl=vgui.Create("DForm")
pnl:SetName("Profiler")
pnl:DockPadding(0,0,0,10)

local tree=vgui.Create("DTree",pnl)
tree:SetTall(256)
tree:Dock(FILL)
pnl:AddItem(tree)

pnl.Header.OnCursorEntered=function()
tree:Clear()

local struct={}
for k,v in ipairs(ents.FindByClass("sent_prop2mesh*"))do
 local root=CPPI&&IsValid(v:CPPIGetOwner())&&v:CPPIGetOwner():Nick()||k

 if!struct[root]then
 local sdata={
root=tree:AddNode(root,"icon16/user.png"),
num_mdls=0,
num_tris=0,
num_verts=0,
num_ctrl=0,
num_ents=0,
num_size=0,
seen_crc={},
}

sdata.node_mdls=sdata.root:AddNode("","icon16/bullet_black.png")
sdata.node_tris=sdata.root:AddNode("","icon16/bullet_black.png")
sdata.node_verts=sdata.root:AddNode("","icon16/bullet_black.png")
sdata.node_ctrl=sdata.root:AddNode("","icon16/bullet_black.png")
sdata.node_ents=sdata.root:AddNode("","icon16/bullet_black.png")
sdata.node_size=sdata.root:AddNode("","icon16/bullet_black.png")
sdata.root:SetExpanded(true,true)

struct[root]=sdata
 end

 local sdata=struct[root]

sdata.num_ctrl=sdata.num_ctrl+#v.prop2mesh_controllers
 sdata.num_ents=sdata.num_ents+1

 sdata.node_ctrl:SetText(string.format("%d total controllers",sdata.num_ctrl))
sdata.node_ents:SetText(string.format("%d total entities",sdata.num_ents))

for i,info in ipairs(v.prop2mesh_controllers)do
 local pcount,vcount=prop2mesh.getMeshInfo(info.crc,info.uniqueID)
if pcount&&vcount then
 sdata.num_mdls=sdata.num_mdls+pcount
 sdata.num_tris=sdata.num_tris+vcount/ 3
 sdata.num_verts=sdata.num_verts+vcount
 end

 if info.crc&&!sdata.seen_crc[info.crc]then
 sdata.seen_crc[info.crc]=true
 local zip=prop2mesh.getMeshData(info.crc)
if zip then
 sdata.num_size=sdata.num_size+#zip
 end
 end
 end

 sdata.node_mdls:SetText(string.format("%d total models",sdata.num_mdls))
sdata.node_tris:SetText(string.format("%d total triangles",sdata.num_tris))
sdata.node_verts:SetText(string.format("%d total vertices",sdata.num_verts))
sdata.node_size:SetText(string.format("%s total file size",string.NiceSize(sdata.num_size)))
end
 end

 return pnl
end

local function BuildPanel_AddonSettings(self)
local pnl=vgui.Create("DForm")
pnl:SetName("Addon Settings")

local btn=pnl:Button("Open Wiki")
btn.DoClick=function()
gui.OpenURL("https://github.com/shadowscion/Prop2Mesh/wiki")
end

 local help=pnl:Help("Stranger zone")
help:DockMargin(0,0,0,0)
help:SetFont(help_font)
help.Paint=function(_,w,h)
surface.SetDrawColor(0,0,0,255)
surface.DrawLine(0,h - 1,w,h - 1)
end

 local cbox=pnl:CheckBox("Disable legacy cubes","prop2mesh_legacy_hide")
cbox.OnChange=function(_,value)
cbox.Label:SetTextColor(value&&Color(255,0,0)||nil)
end

 local cbox=pnl:CheckBox("Disable obj generation","prop2mesh_render_disable_obj")
cbox:SetTooltip("Note: unless you rejoin, this will not apply to already generated meshes")
cbox.OnChange=function(_,value)
cbox.Label:SetTextColor(value&&Color(255,0,0)||nil)
end

 local cbox=pnl:CheckBox("Disable rendering","prop2mesh_render_disable")
cbox.OnChange=function(_,value)
cbox.Label:SetTextColor(value&&Color(255,0,0)||nil)
end

 local cbox=pnl:CheckBox("Disable everything","prop2mesh_disable")
cbox:SetTooltip("Note: unless you rejoin, this will not apply to already generated meshes")
cbox.OnChange=function(_,value)
cbox.Label:SetTextColor(value&&Color(255,0,0)||nil)
end
 pnl:ControlHelp("This must also be enabled on the server.")

return pnl
end

TOOL.BuildCPanel=function(self)
self:AddPanel(BuildPanel_AddonSettings(self))
self:AddPanel(BuildPanel_ToolSettings(self))
self:AddPanel(BuildPanel_Profiler(self))
end





local multitool={modes={},lines={}}

multitool.lines_font="multitool_16"
multitool.title_font="multitool_32"

surface.CreateFont(multitool.lines_font,{font="Consolas",size=16,weight=200,shadow=false})
surface.CreateFont(multitool.title_font,{font="Consolas",size=32,weight=200,shadow=false})

multitool.lines_color_text1=Color(255,255,255,255)
multitool.lines_color_text2=Color(0,0,0,255)
multitool.lines_color_bg1=Color(25,25,25,200)
multitool.lines_color_bg2=Color(75,75,75,200)
multitool.lines_color_bg3=Color(0,255,0,255)
multitool.title_color_text=Color(255,255,255,255)
multitool.title_color_bg1=Color(50,50,50,255)

multitool.lines_display_lim=10

if p2m_dmodelpanel then
 p2m_dmodelpanel:Remove()
p2m_dmodelpanel=nil
end
timer.Simple(1,function()
if!p2m_dmodelpanel then
 p2m_dmodelpanel=vgui.Create("DModelPanel")
p2m_dmodelpanel:SetSize(200,200)
p2m_dmodelpanel:SetModel("models/hunter/blocks/cube025x025x025.mdl")

local pos=p2m_dmodelpanel.Entity:GetPos()
p2m_dmodelpanel:SetLookAt(pos)
p2m_dmodelpanel:SetCamPos(pos - Vector(-25,0,0))
p2m_dmodelpanel:SetVisible(false)
end
end)

local function GetMaxLineSize(tbl,font)
if font then
 surface.SetFont(font)
end
 local text_w,text_h=0,0
 for i=1,#tbl do
 local tw,th=surface.GetTextSize(tbl[i])
if text_w<tw then text_w=tw end
 if text_h<th then text_h=th end
 end
 return text_w,text_h
end

local index=CreateClientConVar("prop2mesh_multitool_index",1,false,true)
function multitool:GetIndex()
return index:GetInt()
end
function multitool:SetIndex(int)
index:SetInt(int)
end





function multitool:PlayerBindPress(ply,bind,pressed)
if self.sleep||!pressed||!IsValid(self.entity)then
 return
 end

 local add
 if bind=="invnext"then add=1 end
 if bind=="invprev"then add=-1 end
 if!add then
 return
 end

 self:onTrigger()

local value=self:GetIndex()
local vdiff=math.Clamp(value+add,1,self.lines_c)

if value~=vdiff then
 LocalPlayer():EmitSound("weapons/pistol/pistol_empty.wav")
self:SetIndex(vdiff)
self:onTrigger()
end

 return true
end





function multitool:Think()
local ply=LocalPlayer()
local weapon=ply:GetActiveWeapon()
if IsValid(weapon)then
 self.sleep=weapon:GetClass()~="gmod_tool"
else
 self.sleep=true
 end
 if self.sleep then
 if p2m_dmodelpanel&&p2m_dmodelpanel:IsVisible()then
 p2m_dmodelpanel:SetVisible(false)
end
 return
 end
 self.trace=ply:GetEyeTrace()
if!IsValid(self.entity)then
 if IsValid(self.trace.Entity)&&self.trace.Entity:GetClass()=="sent_prop2mesh"then
 self.entity=self.trace.Entity
 self:onTrigger()
end
 if p2m_dmodelpanel&&p2m_dmodelpanel:IsVisible()then
 p2m_dmodelpanel:SetVisible(false)
end
 else
 if self.trace.Entity~=self.entity then
 if p2m_dmodelpanel then
 p2m_dmodelpanel:SetVisible(false)
end
 self.entity=nil
 else
 local stage=weapon:GetStage()
if self.stage~=stage then
 self.entity.prop2mesh_triggertool=true
 self.stage=stage
 end
 if!self.shift then
 if LocalPlayer():KeyDown(IN_SPEED)then
 self.shift=true
 self:onTrigger()
end
 end
 if self.shift then
 if!LocalPlayer():KeyDown(IN_SPEED)then
 self.shift=nil
 self:onTrigger()
end
 end
 if self.entity.prop2mesh_triggertool then
 self.entity.prop2mesh_triggertool=nil
 self:onTrigger()
else
 end
 end
 end
end





function multitool:HUDPaint()
if self.sleep||!IsValid(self.entity)then
 return
 end

 local _w=ScrW()
local _h=ScrH()
local _x=_w*0.5
 local _y=_h*0.5

 local mode=self.modes[self.active]
if mode.hud then
 mode:hud(_x,_y,_w,_h)
end

 local px=_x - self.lines_w*1.5
 local py=_y - self.lines_t*0.5

 if px<0 then px=self.lines_h end
 if py<0 then py=self.lines_h end

 if self.scroll then
 surface.SetDrawColor(0,0,0,225)
surface.DrawRect(px+self.lines_w,py,8,self.scroll_a)
surface.SetDrawColor(255,255,255,225)
surface.DrawRect(px+self.lines_w+1,py+self.scroll_y+1,6,self.scroll_h - 2)
end


 surface.SetDrawColor(self.title_color_bg1)
surface.DrawRect(px,py - self.title_h,self.lines_w+(self.scroll&&8||0),self.title_h)
surface.SetFont(self.title_font)
surface.SetTextColor(self.title_color_text)
surface.SetTextPos(px+4,py - self.title_h)
surface.DrawText(self.title)


surface.SetFont(self.lines_font)
for i=self.lines_display_min,self.lines_display_max do
 local ypos=py+self.lines_h*(i - self.lines_display_min)
if i==self.lines_display_sel then
 surface.SetTextColor(mode.lines_color_htext||self.lines_color_text2)
surface.SetDrawColor(mode.lines_color_hbg||self.lines_color_bg3)
surface.DrawRect(px+2,ypos+2,self.lines_w - 4,self.lines_h - 4)

if self.model&&p2m_dmodelpanel then
 p2m_dmodelpanel:SetPos(px+self.lines_w,ypos - self.model*0.5)
self.model=nil
 end
 else
 surface.SetTextColor(self.lines_color_text1)
surface.SetDrawColor(i%2==0&&self.lines_color_bg1||self.lines_color_bg2)
surface.DrawRect(px,ypos,self.lines_w,self.lines_h)
end
 surface.SetTextPos(px+4,ypos+4)
surface.DrawText(self.lines[i])
end
end





function multitool:onTrigger()
if!IsValid(self.entity)then
 return
 end
 self.stage=LocalPlayer():GetActiveWeapon():GetStage()

local mode=self.modes[self.active]

self.title=mode.title_text
 self.title_w=mode.title_w
 self.title_h=mode.title_h

 mode:getLines()

self.lines_c=#self.lines

 if self:GetIndex()>self.lines_c then
 self:SetIndex(self.lines_c)
end

 self.lines_display_sel=self:GetIndex()
self.lines_display_num=math.min(self.lines_display_lim - 1,self.lines_c)
self.lines_display_min=math.max(self.lines_display_sel - self.lines_display_num,1)
self.lines_display_max=math.min(self.lines_display_min+self.lines_display_num,self.lines_c)

self.lines_w,self.lines_h=GetMaxLineSize(self.lines,self.lines_font)
self.lines_w=math.max(self.lines_w,self.title_w)+8
 self.lines_h=self.lines_h+8
 self.lines_t=self.lines_h*self.lines_display_num

 if self.lines_display_num<self.lines_c - 1 then
 local all=self.lines_c - 1
 local vis=self.lines_display_num
 local pos=(self.lines_display_sel - 1)/ all

 self.scroll_a=self.lines_t+self.lines_h
 self.scroll_h=(vis/ all)*self.scroll_a
 self.scroll_y=pos*(self.scroll_a - self.scroll_h)
self.scroll=true
 else
 self.scroll=nil
 end

 if p2m_dmodelpanel then

 local tbl=self.entity.prop2mesh_controllers[self.lines_display_sel - 1]
if tbl then
 self.model=self.lines_h*self.lines_display_lim*0.5
 p2m_dmodelpanel:SetSize(self.model,self.model)
p2m_dmodelpanel:SetColor(tbl.col)
p2m_dmodelpanel.Entity:SetMaterial(tbl.mat)
p2m_dmodelpanel:SetVisible(true)
else
 p2m_dmodelpanel:SetVisible(false)
self.model=nil
 end
 end
end





function multitool:PreDrawHalos()
if self.sleep||!IsValid(self.entity)then
 return
 end
 local info=self.entity.prop2mesh_controllers[self:GetIndex()- 1]
if info then
 halo.Add({info.ent},color_white,2,2,5,true)
end
end


local function SetToolMode(convar_name,value_old,value_new)
if!multitool.modes[value_new]then
 if multitool.active then
 for k,v in ipairs({"PreDrawHalos","PostDrawHUD","Think","PlayerBindPress"})do
 hook.Remove(v,"prop2mesh_multitool")
end
 multitool:SetIndex(1)
multitool.entity=nil
 multitool.active=nil
 if p2m_dmodelpanel then
 p2m_dmodelpanel:SetVisible(false)
end
 end
 return
 end
 if!multitool.active then
 hook.Add("PreDrawHalos","prop2mesh_multitool",function()
multitool:PreDrawHalos()
end)
hook.Add("PostDrawHUD","prop2mesh_multitool",function()
multitool:HUDPaint()
end)
hook.Add("Think","prop2mesh_multitool",function()
multitool:Think()
end)
hook.Add("PlayerBindPress","prop2mesh_multitool",function(ply,bind,pressed)
if multitool:PlayerBindPress(ply,bind,pressed)then
 return true
 end
 end)
multitool:SetIndex(1)
multitool.entity=nil
 end
 multitool.active=value_new
 multitool:onTrigger()
end
cvars.AddChangeCallback("gmod_toolmode",SetToolMode)

for k,v in ipairs({"PreDrawHalos","PostDrawHUD","Think","PlayerBindPress"})do
 hook.Remove(v,"prop2mesh_multitool")
end

hook.Add("Think","prop2mesh_fixmultitoolmode",function()
local tool=LocalPlayer():GetTool()
if tool then
 if tool.Mode&&tool.Mode~=multitool.active then
 SetToolMode(nil,nil,tool.Mode)
end
 hook.Remove("Think","prop2mesh_fixmultitoolmode")
end
end)





local mode={}
multitool.modes.prop2mesh=mode

mode.title_text="PROP2MESH TOOL"

surface.SetFont(multitool.title_font)
mode.title_w,mode.title_h=surface.GetTextSize(mode.title_text)

local lang_tmp0="[Right] click to select this p2m entity"
local lang_tmp1="[-Left] click to automatically add controllers"
local lang_tmp2="[+Left] click to add controller"
local lang_tmp3="[+Right] click to SET models on controller [%s]"
local lang_tmp4="[-Right] click to ADD models to controller [%s]"

function mode:getLines()
if multitool.stage==0 then
 multitool.lines={lang_tmp0}
return
 end
 if multitool.stage==1 then
 multitool.lines={multitool.shift&&lang_tmp1||lang_tmp2}
for i=1,#multitool.entity.prop2mesh_controllers do
 multitool.lines[#multitool.lines+1]=string.format(multitool.shift&&lang_tmp4||lang_tmp3,multitool.entity.prop2mesh_controllers[i].name||i)
end
 end
end

local _gray=Color(125,125,125)
local _red=Color(255,0,0)
local _green=Color(0,255,0)
local _blue=Color(0,0,255)

function mode:hud()
cam.Start3D()
local pos=multitool.entity:GetPos()
local min,max=multitool.entity:GetModelBounds()
render.DrawWireframeBox(pos,multitool.entity:GetAngles(),min,max,_gray)
render.DrawLine(pos,pos+multitool.entity:GetForward()*3,_green)
render.DrawLine(pos,pos+multitool.entity:GetRight()*3,_red)
render.DrawLine(pos,pos+multitool.entity:GetUp()*3,_blue)
cam.End3D()
end





local mode={}
multitool.modes.remover=mode

mode.title_text="REMOVER TOOL"

surface.SetFont(multitool.title_font)
mode.title_w,mode.title_h=surface.GetTextSize(mode.title_text)

mode.lines_color_hbg=Color(255,0,0,255)

local lang_tmp1="remove entity"
local lang_tmp2="remove controller [%s]"

function mode:getLines()
multitool.lines={lang_tmp1}
for i=1,#multitool.entity.prop2mesh_controllers do
 multitool.lines[#multitool.lines+1]=string.format(lang_tmp2,multitool.entity.prop2mesh_controllers[i].name||i)
end
end





local mode={}
multitool.modes.material=mode

mode.title_text="MATERIAL TOOL"

surface.SetFont(multitool.title_font)
mode.title_w,mode.title_h=surface.GetTextSize(mode.title_text)

local lang_tmp1="entity [%s]"
local lang_tmp2="controller [%s] [%s]"

function mode:getLines()
multitool.lines={string.format(lang_tmp1,multitool.entity:GetMaterial())}
for i=1,#multitool.entity.prop2mesh_controllers do
 multitool.lines[#multitool.lines+1]=string.format(lang_tmp2,multitool.entity.prop2mesh_controllers[i].name||i,multitool.entity.prop2mesh_controllers[i].mat)
end
end





local mode={}
multitool.modes.colour=mode

mode.title_text="COLOR TOOL"

surface.SetFont(multitool.title_font)
mode.title_w,mode.title_h=surface.GetTextSize(mode.title_text)

local lang_tmp1="entity [%d %d %d %d]"
local lang_tmp2="controller [%s] [%d %d %d %d]"

function mode:getLines()
local col=multitool.entity:GetColor()
multitool.lines={string.format(lang_tmp1,col.r,col.g,col.b,col.a)}
for i=1,#multitool.entity.prop2mesh_controllers do
 col=multitool.entity.prop2mesh_controllers[i].col
 multitool.lines[#multitool.lines+1]=string.format(lang_tmp2,multitool.entity.prop2mesh_controllers[i].name||i,col.r,col.g,col.b,col.a)
end
end





local mode={}
multitool.modes.colmat=mode

mode.title_text="COLORMATER TOOL"

surface.SetFont(multitool.title_font)
mode.title_w,mode.title_h=surface.GetTextSize(mode.title_text)

local lang_tmp1="entity [%d %d %d %d] [%s]"
local lang_tmp2="controller [%s] [%d %d %d %d] [%s]"

function mode:getLines()
local col=multitool.entity:GetColor()
multitool.lines={string.format(lang_tmp1,col.r,col.g,col.b,col.a,multitool.entity:GetMaterial())}
for i=1,#multitool.entity.prop2mesh_controllers do
 col=multitool.entity.prop2mesh_controllers[i].col
 multitool.lines[#multitool.lines+1]=string.format(lang_tmp2,
multitool.entity.prop2mesh_controllers[i].name||i,col.r,col.g,col.b,col.a,multitool.entity.prop2mesh_controllers[i].mat)
end
end





local lang_tmp1="clip entity"
local lang_tmp2="clip controller [%s] [%d clips]"

local cliptext=function(self)
multitool.lines={lang_tmp1}
local controllers=multitool.entity.prop2mesh_controllers
 for i=1,#controllers do
 local num=controllers[i].clips&&#controllers[i].clips||0
 multitool.lines[#multitool.lines+1]=string.format(lang_tmp2,multitool.entity.prop2mesh_controllers[i].name||i,num)
end
end



local mode={}
multitool.modes.visual_adv=mode

mode.title_text="VISUAL CLIP ADV TOOL"

surface.SetFont(multitool.title_font)
mode.title_w,mode.title_h=surface.GetTextSize(mode.title_text)

mode.getLines=cliptext



local mode={}
multitool.modes.proper_clipping=mode

mode.title_text="PROPER CLIPPING TOOL"

surface.SetFont(multitool.title_font)
mode.title_w,mode.title_h=surface.GetTextSize(mode.title_text)

mode.getLines=cliptext





local mode={}
multitool.modes.resizer=mode

mode.title_text="RESIZER TOOL"

surface.SetFont(multitool.title_font)
mode.title_w,mode.title_h=surface.GetTextSize(mode.title_text)

local lang_tmp1="apply scale to all controllers"
local lang_tmp2="controller [%s] [%d %d %d]"

function mode:getLines()
multitool.lines={lang_tmp1}
for i=1,#multitool.entity.prop2mesh_controllers do
 local scale=multitool.entity.prop2mesh_controllers[i].scale
 multitool.lines[#multitool.lines+1]=string.format(lang_tmp2,multitool.entity.prop2mesh_controllers[i].name||i,scale.x,scale.y,scale.z)
end
end
