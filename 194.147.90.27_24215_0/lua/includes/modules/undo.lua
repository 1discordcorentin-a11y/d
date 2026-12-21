-- oink.industries
-- lua source: lua/includes/modules/undo.lua

module("undo",package.seeall)







do

 local ClientUndos={}
local bIsDirty=true





 function GetTable()
return ClientUndos
 end






 local function UpdateUI()

local Panel=controlpanel.Get("Undo")
if!IsValid(Panel)then return end

 local ComboBox=Panel.UndoListPanel
 if!IsValid(ComboBox)then
 Panel:Clear()
Panel:Help("#spawnmenu.utilities.undo.help")

ComboBox=Panel:ListBox()
ComboBox:SetTall(500)
Panel.UndoListPanel=ComboBox
 else
 ComboBox:Clear()
end

 local Limit=100
 local Count=0
 for k,v in ipairs(ClientUndos)do

 local Item=ComboBox:AddItem(tostring(v.Name))
Item.DoClick=function()RunConsoleCommand("gmod_undonum",tostring(v.Key))end

 Count=Count+1
 if Count>Limit then break end

 end

 end





 net.Receive("Undo_AddUndo",function()

local key=net.ReadInt(16)
local name=net.ReadString()


if name[ 1]=="#"&&string.find(name," (",nil,true)then
 local undoName,undoSecondary=string.match(name,"^(#.*) %((.*)%)$")
if undoName&&undoSecondary then
 name=string.format("%s (%s)",language.GetPhrase(undoName),language.GetPhrase(undoSecondary))
end
 end

 table.insert(ClientUndos,1,{Key=key,Name=name})

MakeUIDirty()

end)


net.Receive("Undo_FireUndo",function()

local name=net.ReadString()
local hasCustomText=net.ReadBool()
local customtext
 if hasCustomText then
 customtext=net.ReadString()
end

 hook.Run("OnUndo",name,customtext)

end)








net.Receive("Undo_Undone",function()

local key=net.ReadInt(16)

local NewUndo={}
local i=1
 for k,v in ipairs(ClientUndos)do

 if v.Key!=key then
 NewUndo[ i]=v
 i=i+1
 end
 end

 ClientUndos=NewUndo
 NewUndo=nil

 MakeUIDirty()

end)






function MakeUIDirty()

bIsDirty=true

 end







 local function CPanelUpdate(panel)



if bIsDirty then




 timer.Simple(0,UpdateUI)
bIsDirty=false

 end

 end






 function SetupUI()

local UndoPanel=controlpanel.Get("Undo")
if!IsValid(UndoPanel)then return end


 MakeUIDirty()


UndoPanel.Think=CPanelUpdate

 end

 hook.Add("PopulateToolMenu","Undo_RegisterToolMenu",function()

spawnmenu.AddToolMenuOption("Utilities","User","Undo","#spawnmenu.utilities.undo","","",function(pnl)
SetupUI()
end)

end)

end


 do return end
