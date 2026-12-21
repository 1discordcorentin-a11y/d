-- oink.industries
-- lua source: addons/classicbox-scripts/lua/includes/extensions/client/panel/scriptedpanels.lua






local PanelFactory={}

local panel_metatable=FindMetaTable("Panel")

baseclass.Set("Panel",panel_metatable)
baseclass.Set("Label",panel_metatable)
baseclass.Set("EditablePanel",panel_metatable)


vgui.CreateX=vgui.Create

function vgui.GetControlTable(classname)
return PanelFactory[ classname]
end

function vgui.Exists(classname)
return PanelFactory[ classname]!=nil
end

function vgui.Create(classname,parent,name)


if PanelFactory[ classname]then

 local metatable=PanelFactory[ classname]

local panel=vgui.Create(metatable.Base,parent,name||classname)
if!panel then
 Error("Tried to create panel with invalid base '".. metatable.Base .. "'\n")
 end

 table.Merge(panel:GetTable(),metatable)
panel.BaseClass=PanelFactory[ metatable.Base]
panel.ClassName=classname


 if panel.Init then
 panel:Init()
end

 panel:Prepare()

return panel

 end

 return vgui.CreateX(classname,parent,name||classname)

end

function vgui.CreateFromTable(metatable,parent,name)

if!istable(metatable)then return nil end

 local panel=vgui.Create(metatable.Base,parent,name)

table.Merge(panel:GetTable(),metatable)
panel.BaseClass=PanelFactory[ metatable.Base]


if panel.Init then
 panel:Init()
end

 panel:Prepare()

return panel

end

function vgui.Register(classname,mtable,base)


PANEL=nil


 if hook.Run("PreRegisterPANEL",classname,mtable,base)==false then
 return
 end


 mtable.Base=base||"Panel"
mtable.Init=mtable.Init||function()end

 PanelFactory[ classname]=mtable
 baseclass.Set(classname,mtable)

local mt={}
mt.__index=function(t,k)

if PanelFactory[ mtable.Base]&&PanelFactory[ mtable.Base][k]then return PanelFactory[ mtable.Base][k]end
 return panel_metatable[k]

end

 setmetatable(mtable,mt)

return mtable

end

function vgui.RegisterTable(mtable,base)


PANEL=nil

 mtable.Base=base||"Panel"
mtable.Init=mtable.Init||function()end

 return mtable

end

function vgui.RegisterFile(filename)

local OldPanel=PANEL

 PANEL={}


include(filename)

local mtable=PANEL
 PANEL=OldPanel

 mtable.Base=mtable.Base||"Panel"
mtable.Init=mtable.Init||function()end

 return mtable

end
