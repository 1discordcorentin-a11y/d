-- oink.industries
-- lua source: addons/pac3/lua/pac3/editor/client/shortcuts.lua

function pace.OnShortcutSave()
if!IsValid(pace.current_part)then return end

 local part=pace.current_part:GetRootPart()
surface.PlaySound("buttons/button9.wav")
pace.SaveParts(nil,"part "..(part:GetName()||"my outfit"),part,true)
end

function pace.OnShortcutWear()
if!IsValid(pace.current_part)then return end

 local part=pace.current_part:GetRootPart()
surface.PlaySound("buttons/button9.wav")
pace.SendPartToServer(part)
pace.FlashNotification('Wearing group: '.. part:GetName())
end

local last=0

function pace.CheckShortcuts()
if gui.IsConsoleVisible()then return end
 if!pace.Editor||!pace.Editor:IsValid()then return end
 if last>RealTime()||input.IsMouseDown(MOUSE_LEFT)then return end

 if input.IsKeyDown(KEY_LALT)&&input.IsKeyDown(KEY_E)then
 pace.Call("ToggleFocus",true)
last=RealTime()+0.2
 end

 if input.IsKeyDown(KEY_LCONTROL)&&input.IsKeyDown(KEY_E)then
 pace.Call("ToggleFocus")
last=RealTime()+0.2
 end

 if input.IsKeyDown(KEY_LALT)&&input.IsKeyDown(KEY_LCONTROL)&&input.IsKeyDown(KEY_P)then
 RunConsoleCommand("pac_restart")
end


 if pace.IsFocused()then
 if input.IsKeyDown(KEY_LCONTROL)&&input.IsKeyDown(KEY_S)then
 pace.Call("ShortcutSave")
last=RealTime()+0.2
 end


 if input.IsKeyDown(KEY_LCONTROL)&&input.IsKeyDown(KEY_N)then
 pace.Call("ShortcutWear")
last=RealTime()+0.2
 end

 if input.IsKeyDown(KEY_LCONTROL)&&input.IsKeyDown(KEY_T)then
 pace.SetTPose(!pace.GetTPose())
last=RealTime()+0.2
 end

 if input.IsKeyDown(KEY_LCONTROL)&&input.IsKeyDown(KEY_F)then
 pace.properties.search:SetVisible(true)
pace.properties.search:RequestFocus()
pace.properties.search:SetEnabled(true)
pace.property_searching=true

 last=RealTime()+0.2
 end

 end
end

pac.AddHook("Think","pace_shortcuts",pace.CheckShortcuts)

do
 local hold=false
 local last=0

 local function thinkUndo()







if!input.IsKeyDown(KEY_Z)&&!input.IsKeyDown(KEY_Y)then
 hold=false
 end

 if hold then return end

 if input.IsControlDown()&&((input.IsKeyDown(KEY_LSHIFT)&&input.IsKeyDown(KEY_Z))||input.IsKeyDown(KEY_Y))then
 pace.Redo()
hold=true
 elseif input.IsControlDown()&&input.IsKeyDown(KEY_Z)then
 pace.Undo()
hold=true
 end
 end

 local hold=false

 local function thinkCopy()
if!input.IsKeyDown(KEY_C)then
 hold=false
 end

 if hold||!(input.IsControlDown()&&input.IsKeyDown(KEY_C))then return end


 hold=true
 local part=pace.current_part

 if!part||!part:IsValid()then
 pace.FlashNotification('No part selected to copy')
return
 end

 pace.Copy(part)

surface.PlaySound("buttons/button9.wav")
end

 local hold=false

 local function thinkCut()
if!input.IsKeyDown(KEY_X)then
 hold=false
 end

 if hold||!(input.IsControlDown()&&input.IsKeyDown(KEY_X))then return end


 hold=true
 local part=pace.current_part

 if!part||!part:IsValid()then
 pace.FlashNotification('No part selected to cut')
return
 end

 pace.Cut(part)

surface.PlaySound("buttons/button9.wav")
end

 local hold=false

 local function thinkDelete()
if!input.IsKeyDown(KEY_DELETE)then
 hold=false
 end

 if hold||!input.IsKeyDown(KEY_DELETE)then return end


 hold=true
 local part=pace.current_part

 if!part||!part:IsValid()then
 pace.FlashNotification('No part to delete')
return
 end

 pace.RemovePart(part)

surface.PlaySound("buttons/button9.wav")
end

 local REVERSE_COLLAPSE_CONTROLS=CreateConVar('pac_reverse_collapse','1',{FCVAR_ARCHIVE},'Reverse Collapse/Expand hotkeys')
local hold=false

 local function thinkExpandAll()
if!input.IsKeyDown(KEY_LALT)&&!input.IsKeyDown(KEY_RALT)&&!input.IsKeyDown(KEY_0)then
 hold=false
 end

 if hold||!input.IsShiftDown()||(!input.IsKeyDown(KEY_LALT)&&!input.IsKeyDown(KEY_RALT))||!input.IsKeyDown(KEY_0)then return end


 hold=true
 local part=pace.current_part

 if!part||!part:IsValid()then
 pace.FlashNotification('No part to expand')
return
 end

 part:CallRecursive('SetEditorExpand',!REVERSE_COLLAPSE_CONTROLS:GetBool())

surface.PlaySound("buttons/button9.wav")
pace.RefreshTree(true)
end

 local hold=false

 local function thinkCollapseAll()
if!input.IsKeyDown(KEY_LALT)&&!input.IsKeyDown(KEY_RALT)&&!input.IsKeyDown(KEY_0)then
 hold=false
 end

 if hold||input.IsShiftDown()||(!input.IsKeyDown(KEY_LALT)&&!input.IsKeyDown(KEY_RALT))||!input.IsKeyDown(KEY_0)then return end


 hold=true
 local part=pace.current_part

 if!part||!part:IsValid()then
 pace.FlashNotification('No part to collapse')
return
 end

 part:CallRecursive('SetEditorExpand',REVERSE_COLLAPSE_CONTROLS:GetBool())

surface.PlaySound("buttons/button9.wav")
pace.RefreshTree(true)
end

 local hold=false

 local function thinkPaste()
if!input.IsKeyDown(KEY_V)then
 hold=false
 end

 if hold||!(input.IsControlDown()&&input.IsKeyDown(KEY_V))then return end


 hold=true
 local part=pace.Clipboard

 if!part then
 pace.FlashNotification('No part is stored in clipboard')
return
 end

 local findParent

 if part==pace.current_part then
 findParent=part:GetParent()

if!findParent||!findParent:IsValid()then
 findParent=part
 end
 elseif pace.current_part&&pace.current_part:IsValid()then
 findParent=pace.current_part
 else
 pace.RecordUndoHistory()
findParent=pace.Call("CreatePart","group","paste data")
pace.RecordUndoHistory()
end

 pace.Paste(findParent)

surface.PlaySound("buttons/button9.wav")
end

 pac.AddHook("Think","pace_keyboard_shortcuts",function()
if!pace.IsActive()then return end
 if!pace.Focused then return end
 if IsValid(vgui.GetKeyboardFocus())&&vgui.GetKeyboardFocus():GetClassName():find('Text')then return end
 if gui.IsConsoleVisible()then return end
 thinkUndo()
thinkCopy()
thinkPaste()
thinkCut()
thinkDelete()
thinkExpandAll()
thinkCollapseAll()
end)
end
