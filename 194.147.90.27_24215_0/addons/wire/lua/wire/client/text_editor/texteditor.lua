-- oink.industries
-- lua source: addons/wire/lua/wire/client/text_editor/texteditor.lua





local string_Explode=string.Explode
local table_concat=table.concat
local string_sub=string.sub
local table_remove=table.remove
local math_floor=math.floor
local math_Clamp=math.Clamp
local math_ceil=math.ceil
local string_match=string.match
local string_gmatch=string.gmatch
local string_gsub=string.gsub
local string_rep=string.rep
local string_byte=string.byte
local string_format=string.format
local string_reverse=string.reverse
local math_min=math.min
local table_insert=table.insert
local table_sort=table.sort
local surface_SetDrawColor=surface.SetDrawColor
local surface_DrawRect=surface.DrawRect
local surface_DrawOutlinedRect=surface.DrawOutlinedRect
local surface_SetFont=surface.SetFont
local surface_GetTextSize=surface.GetTextSize
local surface_PlaySound=surface.PlaySound
local surface_SetTextPos=surface.SetTextPos
local surface_SetTextColor=surface.SetTextColor
local surface_DrawText=surface.DrawText
local draw_SimpleText=draw.SimpleText
local draw_WordBox=draw.WordBox
local draw_RoundedBox=draw.RoundedBox

WireTextEditor={Modes={}}

for _,filename in ipairs(file.Find("wire/client/text_editor/modes/*.lua","LUA"))do
 include("wire/client/text_editor/modes/".. filename)
end

WireTextEditor.Modes.Default={SyntaxColorLine=function(self,row)return{{self.Rows[row],{Color(255,255,255,255),false}}}end}

local wire_expression2_autocomplete_controlstyle=CreateClientConVar("wire_expression2_autocomplete_controlstyle","0",true,false)

local AC_STYLE_DEFAULT=0
local AC_STYLE_VISUALCSHARP=1
local AC_STYLE_SCROLLER=2
local AC_STYLE_SCROLLER_ENTER=3
local AC_STYLE_ECLIPSE=4
local AC_STYLE_ATOM=5

local EDITOR={}

function EDITOR:Init()
self:SetCursor("beam")

self.Rows={""}
self.Caret={1,1}
self.Start={1,1}
self.Scroll={1,1}
self.Size={1,1}
self.Undo={}
self.Redo={}
self.PaintRows={}

self.CurrentMode=assert(WireTextEditor.Modes.Default)

self.LineNumberWidth=2

 self.Blink=RealTime()

self.ScrollBar=vgui.Create("DVScrollBar",self)
self.ScrollBar:SetUp(1,1)

self.TextEntry=vgui.Create("TextEntry",self)
self.TextEntry:SetMultiline(true)
self.TextEntry:SetSize(0,0)

self.TextEntry.OnLoseFocus=function(self)self.Parent:_OnLoseFocus()end
 self.TextEntry.OnTextChanged=function(self)self.Parent:_OnTextChanged()end
 self.TextEntry.OnKeyCodeTyped=function(self,code)return self.Parent:_OnKeyCodeTyped(code)end

 self.TextEntry.Parent=self

 self.LastClick=0

 self.e2fs_functions={}
self.e2fs_methods={}

self.e2_functionsig_lookup={}

self.Colors={
dblclickhighlight=Color(0,100,0),
background=Color(32,32,32)
}
end

function EDITOR:SetMode(mode_name)
self.CurrentMode=WireTextEditor.Modes[mode_name||"Default"]
if!self.CurrentMode then
 Msg("Couldn't find text editor mode '".. tostring(mode_name).. "'")
self.CurrentMode=assert(WireTextEditor.Modes.Default,"Couldn't find default text editor mode")
end
end

function EDITOR:DoAction(name,...)
if!self.CurrentMode then return end
 local f=assert(self.CurrentMode,"No current mode set")[name]
if!f then f=WireTextEditor.Modes.Default[name]end
 if f then return f(self,...)end
end

function EDITOR:GetParent()
return self.parentpanel
end

function EDITOR:RequestFocus()
self.TextEntry:RequestFocus()
end

function EDITOR:OnGetFocus()
self.TextEntry:RequestFocus()
end

function EDITOR:CursorToCaret()
local x,y=self:CursorPos()

x=x -(self.LineNumberWidth+6)
if x<0 then x=0 end
 if y<0 then y=0 end

 local line=math_floor(y/ self.FontHeight)
local char=math_floor(x/ self.FontWidth+0.5)

line=line+self.Scroll[1]
char=char+self.Scroll[2]

if line>#self.Rows then line=#self.Rows end
 local length=#self.Rows[line]
if char>length+1 then char=length+1 end

 return{line,char}
end

local wire_expression2_editor_highlight_on_double_click=CreateClientConVar("wire_expression2_editor_highlight_on_double_click","1",true,false)

function EDITOR:OpenContextMenu()
self:AC_SetVisible(false)
local menu=DermaMenu()

if self:CanUndo()then
 menu:AddOption("Undo",function()
self:DoUndo()
end)
end
 if self:CanRedo()then
 menu:AddOption("Redo",function()
self:DoRedo()
end)
end

 if self:CanUndo()||self:CanRedo()then
 menu:AddSpacer()
end

 if self:HasSelection()then
 menu:AddOption("Cut",function()
self:Cut()
end)
menu:AddOption("Copy",function()
self:Copy()
end)
end

 menu:AddOption("Paste",function()
if self.CurrentMode.clipboard then
 self:SetSelection(self.CurrentMode.clipboard)
else
 self:SetSelection()
end
 end)

if self:HasSelection()then
 menu:AddOption("Delete",function()
self:SetSelection()
end)
end

 menu:AddSpacer()

menu:AddOption("Select all",function()
self:SelectAll()
end)

menu:AddSpacer()

menu:AddOption("Indent",function()
self:Indent(false)
end)
menu:AddOption("Outdent",function()
self:Indent(true)
end)

if self:HasSelection()then
 menu:AddSpacer()

menu:AddOption("Comment Block",function()
self:CommentSelection(false)
end)
menu:AddOption("Uncomment Block",function()
self:CommentSelection(true)
end)

menu:AddOption("Comment Selection",function()
self:BlockCommentSelection(false)
end)
menu:AddOption("Uncomment Selection",function()
self:BlockCommentSelection(true)
end)
end

 self:DoAction("PopulateMenu",menu)

menu:AddSpacer()

menu:AddOption("Copy with BBCode colors",function()
local str=string_format("[code][font=%s]",self:GetParent().FontConVar:GetString())

local prev_colors
 local first_loop=true

 for i=1,#self.Rows do
 local colors=self:SyntaxColorLine(i)

for _,v in pairs(colors)do
 local color=v[2][1]

if(prev_colors&&prev_colors==color)||WireLib.Trim(v[1])==""then
 str=str .. v[1]
else
 prev_colors=color

 if first_loop then
 str=str .. string_format('[color="#%x%x%x"]',color.r - 50,color.g - 50,color.b - 50).. v[1]
first_loop=false
 else
 str=str .. string_format('[/color][color="#%x%x%x"]',color.r - 50,color.g - 50,color.b - 50).. v[1]
end
 end
 end

 str=str .. "\r\n"

end

 str=str .. "[/color][/font][/code]"

self.CurrentMode.clipboard=str
 SetClipboardText(str)
end)

menu:Open()
return menu
end

function EDITOR:OnMousePressed(code)
if code==MOUSE_LEFT then
 local cursor=self:CursorToCaret()
if(CurTime()- self.LastClick)<1&&self.tmp&&cursor[1]==self.Caret[1]&&cursor[2]==self.Caret[2]then
 self.Start=self:getWordStart(self.Caret)
self.Caret=self:getWordEnd(self.Caret)
self.tmp=false

 if wire_expression2_editor_highlight_on_double_click:GetBool()then
 self.HighlightedAreasByDoubleClick={}
local all_finds=self:FindAllWords(self:GetSelection())
if all_finds then
 all_finds[0]={1,1}
self.HighlightedAreasByDoubleClick[0]={{1,1},{1,1}}
for i=1,#all_finds do

 local start=all_finds[i][1]- all_finds[i-1][1]
local stop=all_finds[i][2]- all_finds[i-1][2]
local caretstart=self:MovePosition(self.HighlightedAreasByDoubleClick[i-1][1],start)
local caretstop=self:MovePosition(self.HighlightedAreasByDoubleClick[i-1][2],stop)
self.HighlightedAreasByDoubleClick[i]={caretstart,caretstop}


if caretstart[1]~=self.Start[1]||caretstart[2]~=self.Start[2]||
caretstop[1]~=self.Caret[1]||caretstop[2]~=self.Caret[2]then
 local c=self:GetSyntaxColor("dblclickhighlight")
self:HighlightArea({caretstart,caretstop},c.r,c.g,c.b,100)
end
 end
 end
 end
 return
 elseif self.HighlightedAreasByDoubleClick then
 for i=1,#self.HighlightedAreasByDoubleClick do
 self:HighlightArea(self.HighlightedAreasByDoubleClick[i])
end
 self.HighlightedAreasByDoubleClick=nil
 end

 self.tmp=true

 self.LastClick=CurTime()
self:RequestFocus()
self.Blink=RealTime()
self.MouseDown=true

 self.Caret=self:CopyPosition(cursor)
if!input.IsKeyDown(KEY_LSHIFT)&&!input.IsKeyDown(KEY_RSHIFT)then
 self.Start=self:CopyPosition(cursor)
end
 self:AC_Check()
elseif code==MOUSE_RIGHT then
 self:OpenContextMenu()
end
end

function EDITOR:OnMouseReleased(code)
if!self.MouseDown then return end

 if code==MOUSE_LEFT then
 self.MouseDown=nil
 if!self.tmp then return end
 self.Caret=self:CursorToCaret()
end
end

function EDITOR:SetText(text)
self.Rows=string_Explode("\r?\n",text,true)
if self.Rows[#self.Rows]~=""then
 self.Rows[#self.Rows+1]=""
end

 self.Caret={1,1}
self.Start={1,1}
self.Scroll={1,1}
self.Undo={}
self.Redo={}
self.PaintRows={}
self:AC_Reset()

self.ScrollBar:SetUp(self.Size[1],#self.Rows - 1)
end

function EDITOR:GetValue()
return(string_gsub(table_concat(self.Rows,"\n"),"\r",""))
end

function EDITOR:HighlightLine(line,r,g,b,a)
if!self.HighlightedLines then self.HighlightedLines={}end
 if!r&&self.HighlightedLines[line]then
 self.HighlightedLines[line]=nil
 return true
 elseif r&&g&&b&&a then
 self.HighlightedLines[line]={r,g,b,a}
return true
 end
 return false
end
function EDITOR:ClearHighlightedLines()self.HighlightedLines=nil end

function EDITOR:PaintLine(row)
if row>#self.Rows then return end

 if!self.PaintRows[row]then
 self.PaintRows[row]=self:SyntaxColorLine(row)
end

 local width,height=self.FontWidth,self.FontHeight

 local backgroundColor=self:GetSyntaxColor("background")

if row==self.Caret[1]&&self.TextEntry:HasFocus()then
 surface_SetDrawColor(backgroundColor.r+10,backgroundColor.g+10,backgroundColor.b+10,255)
surface_DrawRect(self.LineNumberWidth+5,(row - self.Scroll[1])*height,self:GetWide()-(self.LineNumberWidth+5),height)
end

 if self.HighlightedLines&&self.HighlightedLines[row]then
 local color=self.HighlightedLines[row]
surface_SetDrawColor(color[1],color[2],color[3],color[4])
surface_DrawRect(self.LineNumberWidth+5,(row - self.Scroll[1])*height,self:GetWide()-(self.LineNumberWidth+5),height)
end

 if self:HasSelection()then
 local start,stop=self:MakeSelection(self:Selection())
local line,char=start[1],start[2]
local endline,endchar=stop[1],stop[2]

surface_SetDrawColor(0,0,160,255)
local length=self.Rows[row]:len()- self.Scroll[2]+1

 char=char - self.Scroll[2]
endchar=endchar - self.Scroll[2]
if char<0 then char=0 end
 if endchar<0 then endchar=0 end

 if row==line&&line==endline then
 surface_DrawRect(char*width+self.LineNumberWidth+6,(row - self.Scroll[1])*height,width*(endchar - char),height)
elseif row==line then
 surface_DrawRect(char*width+self.LineNumberWidth+6,(row - self.Scroll[1])*height,width*(length - char+1),height)
elseif row==endline then
 surface_DrawRect(self.LineNumberWidth+6,(row - self.Scroll[1])*height,width*endchar,height)
elseif row>line&&row<endline then
 surface_DrawRect(self.LineNumberWidth+6,(row - self.Scroll[1])*height,width*(length+1),height)
end
 end


 draw_SimpleText(tostring(row),self.CurrentFont,self.LineNumberWidth+2,(row - self.Scroll[1])*height,Color(128,128,128,255),TEXT_ALIGN_RIGHT)

local offset=-self.Scroll[2]+1
 for _,cell in ipairs(self.PaintRows[row])do
 if offset<0 then
 if cell[1]:len()>-offset then
 local line=cell[1]:sub(1-offset)
offset=line:len()

if cell[2][2]then
 draw_SimpleText(line .. " ",self.CurrentFont .. "_Bold",self.LineNumberWidth+6,(row - self.Scroll[1])*height,cell[2][1])
else
 draw_SimpleText(line .. " ",self.CurrentFont,self.LineNumberWidth+6,(row - self.Scroll[1])*height,cell[2][1])
end
 else
 offset=offset+cell[1]:len()
end
 else
 if cell[2][2]then
 draw_SimpleText(cell[1].. " ",self.CurrentFont .. "_Bold",offset*width+self.LineNumberWidth+6,(row - self.Scroll[1])*height,cell[2][1])
else
 draw_SimpleText(cell[1].. " ",self.CurrentFont,offset*width+self.LineNumberWidth+6,(row - self.Scroll[1])*height,cell[2][1])
end

 offset=offset+cell[1]:len()
end
 end


end

function EDITOR:PerformLayout()
self.ScrollBar:SetSize(16,self:GetTall())
self.ScrollBar:SetPos(self:GetWide()- 16,0)

self.Size[1]=math_floor(self:GetTall()/ self.FontHeight)- 1
 self.Size[2]=math_floor((self:GetWide()-(self.LineNumberWidth+6)- 16)/ self.FontWidth)- 1

 self.ScrollBar:SetUp(self.Size[1],#self.Rows - 1)
end

function EDITOR:HighlightArea(area,r,g,b,a)
if!self.HighlightedAreas then self.HighlightedAreas={}end
 if!r then
 local _start,_stop=area[1],area[2]
for k,v in pairs(self.HighlightedAreas)do
 local start=v[1][1]
local stop=v[1][2]
if start[1]==_start[1]&&start[2]==_start[2]&&stop[1]==_stop[1]&&stop[2]==_stop[2]then
 table.remove(self.HighlightedAreas,k)
break
 end
 end
 return true
 elseif r&&g&&b&&a then
 self.HighlightedAreas[#self.HighlightedAreas+1]={area,r,g,b,a}
return true
 end
 return false
end
function EDITOR:ClearHighlightedAreas()self.HighlightedAreas=nil end

do

 local matchSearch={
["{"]={"}",true},
["}"]={"{",false},

["["]={"]",true},
["]"]={"[",false},

["("]={")",true},
[")"]={"(",false},
}


local function fixPos(row,pos,downward)
return downward&&pos||#row - pos+1
 end

 local function matchBalanced(self,startPos,opening,closing,downward)
local searchStr="[".. string.PatternSafe(opening .. closing).. "]"
local balance=0

 local startIndex=startPos[1]
local endIndex=downward&&#self.Rows||1
 local skip=downward&&1||-1

 for row=startIndex,endIndex,skip do
 local rowStr=downward&&self.Rows[row]||self.Rows[row]:reverse()
local pos=row==startPos[1]&&fixPos(rowStr,startPos[2],downward)||1

 repeat
 local foundPos=rowStr:find(searchStr,pos)

if foundPos then
 local editorPos={row,fixPos(rowStr,foundPos,downward)}
local token=self:GetTokenAtPosition(editorPos)

if token~="comment"&&token~="string"then
 local char=rowStr[foundPos]

if char==opening then
 balance=balance+1
 else
 balance=balance - 1
 end

 if balance==0 then
 return editorPos
 end
 end

 pos=foundPos+1
 end
 until!foundPos
 end
 end

 local function isMatchable(self,pos)
local char=self.Rows[pos[1]]:sub(pos[2],pos[2])
if!matchSearch[char]then return false end

 local token=self:GetTokenAtPosition(pos)
if token=="comment"||token=="string"then return false end

 return true
 end

 local function getMatchingCharacter(self,pos)
local char=self.Rows[pos[1]]:sub(pos[2],pos[2])
local info=matchSearch[char]

return matchBalanced(self,pos,char,info[1],info[2])
end

 function EDITOR:PaintTextOverlay()

if self.TextEntry:HasFocus()&&self.Caret[2]- self.Scroll[2]>=0 then
 local width,height=self.FontWidth,self.FontHeight

 if(RealTime()- self.Blink)%0.8<0.4 then
 surface_SetDrawColor(240,240,240,255)
surface_DrawRect((self.Caret[2]- self.Scroll[2])*width+self.LineNumberWidth+6,(self.Caret[1]- self.Scroll[1])*height,1,height)
end


 if self.HighlightedAreas then
 local xofs=self.LineNumberWidth+6
 for _,data in pairs(self.HighlightedAreas)do
 local area,r,g,b,a=data[1],data[2],data[3],data[4],data[5]
surface_SetDrawColor(r,g,b,a)
local start,stop=self:MakeSelection(area)

if start[1]==stop[1]then
 surface_DrawRect(xofs+(start[2]-self.Scroll[2])*width,(start[1]-self.Scroll[1])*height,(stop[2]-start[2])*width,height)
elseif start[1]<stop[1]then
 for i=start[1],stop[1]do
 if i==start[1]then
 surface_DrawRect(xofs+(start[2]-self.Scroll[2])*width,(i-self.Scroll[1])*height,(#self.Rows[start[1]]-start[2])*width,height)
elseif i==stop[1]then
 surface_DrawRect(xofs+(self.Scroll[2]-1)*width,(i-self.Scroll[1])*height,(#self.Rows[stop[1]]-stop[2])*width,height)
else
 surface_DrawRect(xofs+(self.Scroll[2]-1)*width,(i-self.Scroll[1])*height,#self.Rows[i]*width,height)
end
 end
 end
 end
 end


 local startPos,endPos

 startPos=self:CopyPosition(self.Caret)
startPos[2]=startPos[2]- 1

 if isMatchable(self,startPos)then
 endPos=getMatchingCharacter(self,startPos)
end


 if!endPos then
 startPos[2]=startPos[2]+1

 if isMatchable(self,startPos)then
 endPos=getMatchingCharacter(self,startPos)
end
 end

 if startPos&&endPos then
 surface_SetDrawColor(255,0,0,50)

local xofs=self.LineNumberWidth+6
 surface_DrawRect((startPos[2]- self.Scroll[2])*width+xofs,(startPos[1]- self.Scroll[1])*height,width,height)
surface_DrawRect((endPos[2]- self.Scroll[2])*width+xofs,(endPos[1]- self.Scroll[1])*height,width,height)
end
 end
 end
end

local wire_expression2_editor_display_caret_pos=CreateClientConVar("wire_expression2_editor_display_caret_pos","0",true,false)

function EDITOR:Paint()
self.LineNumberWidth=self.FontWidth*#tostring(self.Scroll[1]+self.Size[1]+1)

if!input.IsMouseDown(MOUSE_LEFT)then
 self:OnMouseReleased(MOUSE_LEFT)
end

 if!self.PaintRows then
 self.PaintRows={}
end

 if self.MouseDown then
 self.Caret=self:CursorToCaret()
end

 local backgroundColor=self:GetSyntaxColor("background")

surface_SetDrawColor(backgroundColor.r - 28,backgroundColor.g - 28,backgroundColor.b - 28)
surface_DrawRect(0,0,self.LineNumberWidth+4,self:GetTall())

surface_SetDrawColor(backgroundColor)
surface_DrawRect(self.LineNumberWidth+5,0,self:GetWide()-(self.LineNumberWidth+5),self:GetTall())

self.Scroll[1]=math_floor(self.ScrollBar:GetScroll()+1)

for i=self.Scroll[1],self.Scroll[1]+self.Size[1]+1 do
 self:PaintLine(i)
end


 self:PaintTextOverlay()

if wire_expression2_editor_display_caret_pos:GetBool()then
 local str="Length: "..#self:GetValue().. " Lines: "..#self.Rows .. " Ln: ".. self.Caret[1].. " Col: ".. self.Caret[2]
if self:HasSelection()then
 str=str .. " Sel: "..#self:GetSelection()
end
 surface_SetFont("Default")
local w,h=surface_GetTextSize(str)
local _w,_h=self:GetSize()
draw_WordBox(4,_w - w -(self.ScrollBar:IsVisible()&&16||0)- 10,_h - h - 10,str,"Default",Color(0,0,0,100),Color(255,255,255,255))
end

 self:DoAction("Paint")

return true
end




function EDITOR:SetCaret(caret,maintain_selection)
self.Caret=self:CopyPosition(caret)

self.Caret[1]=math.Clamp(self.Caret[1],1,#self.Rows)
self.Caret[2]=math.Clamp(self.Caret[2],1,#self.Rows[self.Caret[1]]+1)

if maintain_selection==nil then
 maintain_selection=input.IsKeyDown(KEY_LSHIFT)||input.IsKeyDown(KEY_RSHIFT)
end

 if!maintain_selection then
 self.Start=self:CopyPosition(self.Caret)
end

 self:ScrollCaret()
end


function EDITOR:CopyPosition(caret)
return{caret[1],caret[2]}
end

function EDITOR:MovePosition(caret,offset)
local row,col=caret[1],caret[2]

if offset>0 then
 local numRows=#self.Rows
 while true do
 local length=#(self.Rows[row])- col+2
 if offset<length then
 col=col+offset
 break
 elseif row==numRows then
 col=col+length - 1
 break
 else
 offset=offset - length
 row=row+1
 col=1
 end
 end
 elseif offset<0 then
 offset=-offset

 while true do
 if offset<col then
 col=col - offset
 break
 elseif row==1 then
 col=1
 break
 else
 offset=offset - col
 row=row - 1
 col=#(self.Rows[row])+1
 end
 end
 end

 return{row,col}
end


function EDITOR:HasSelection()
return self.Caret[1]~=self.Start[1]||self.Caret[2]~=self.Start[2]
end

function EDITOR:Selection()
return{{self.Caret[1],self.Caret[2]},{self.Start[1],self.Start[2]}}
end

function EDITOR:MakeSelection(selection)
local start,stop=selection[1],selection[2]

if start[1]<stop[1]||(start[1]==stop[1]&&start[2]<stop[2])then
 return start,stop
 else
 return stop,start
 end
end


function EDITOR:GetArea(selection)
local start,stop=self:MakeSelection(selection)

if start[1]==stop[1]then
 return string_sub(self.Rows[start[1]],start[2],stop[2]- 1)
else
 local text=string_sub(self.Rows[start[1]],start[2])

for i=start[1]+1,stop[1]-1 do
 text=text .. "\n".. self.Rows[i]
end

 return text .. "\n".. string_sub(self.Rows[stop[1]],1,stop[2]- 1)
end
end

function EDITOR:SetArea(selection,text,isundo,isredo,before,after)
local start,stop=self:MakeSelection(selection)

local buffer=self:GetArea(selection)

if start[1]~=stop[1]||start[2]~=stop[2]then

 self.Rows[start[1]]=string_sub(self.Rows[start[1]],1,start[2]- 1).. string_sub(self.Rows[stop[1]],stop[2])
self.PaintRows[start[1]]=false

 for _=start[1]+1,stop[1]do
 table_remove(self.Rows,start[1]+1)
table_remove(self.PaintRows,start[1]+1)
self.PaintRows={}
end


 if self.Rows[#self.Rows]~=""then
 self.Rows[#self.Rows+1]=""
self.PaintRows[#self.Rows+1]=false
 end
 end

 if!text||text==""then
 self.ScrollBar:SetUp(self.Size[1],#self.Rows - 1)

self.PaintRows={}

self:OnTextChanged()

if isredo then
 self.Undo[#self.Undo+1]={{self:CopyPosition(start),self:CopyPosition(start)},buffer,after,before}
return before
 elseif isundo then
 self.Redo[#self.Redo+1]={{self:CopyPosition(start),self:CopyPosition(start)},buffer,after,before}
return before
 else
 self.Redo={}
self.Undo[#self.Undo+1]={{self:CopyPosition(start),self:CopyPosition(start)},buffer,self:CopyPosition(selection[1]),self:CopyPosition(start)}
return start
 end
 end


 local rows=string_Explode("\r?\n",text,true)

local remainder=string_sub(self.Rows[start[1]],start[2])
self.Rows[start[1]]=string_sub(self.Rows[start[1]],1,start[2]- 1).. rows[1]
self.PaintRows[start[1]]=false

 for i=2,#rows do
 table_insert(self.Rows,start[1]+i - 1,rows[i])
table_insert(self.PaintRows,start[1]+i - 1,false)
self.PaintRows={}
end

 stop={start[1]+#rows - 1,#(self.Rows[start[1]+#rows - 1])+1}

self.Rows[stop[1]]=self.Rows[stop[1]].. remainder
 self.PaintRows[stop[1]]=false


 if self.Rows[#self.Rows]~=""then
 self.Rows[#self.Rows+1]=""
self.PaintRows[#self.Rows+1]=false
 self.PaintRows={}
end

 self.ScrollBar:SetUp(self.Size[1],#self.Rows - 1)

self.PaintRows={}

self:OnTextChanged()

if isredo then
 self.Undo[#self.Undo+1]={{self:CopyPosition(start),self:CopyPosition(stop)},buffer,after,before}
return before
 elseif isundo then
 self.Redo[#self.Redo+1]={{self:CopyPosition(start),self:CopyPosition(stop)},buffer,after,before}
return before
 else
 self.Redo={}
self.Undo[#self.Undo+1]={{self:CopyPosition(start),self:CopyPosition(stop)},buffer,self:CopyPosition(selection[1]),self:CopyPosition(stop)}
return stop
 end
end


function EDITOR:GetSelection()
return self:GetArea(self:Selection())
end

function EDITOR:SetSelection(text)
self:SetCaret(self:SetArea(self:Selection(),text),false)
end

function EDITOR:OnTextChanged()
end

function EDITOR:_OnLoseFocus()
if self.TabFocus then
 self:RequestFocus()
self.TabFocus=nil
 end
end


local function unindent(line)



return line:match("^ ? ? ? ?(.*)$")
end

function EDITOR:_OnTextChanged()
local ctrlv=false
 local text=self.TextEntry:GetText()
self.TextEntry:SetText("")

if(input.IsKeyDown(KEY_LCONTROL)||input.IsKeyDown(KEY_RCONTROL))&&!(input.IsKeyDown(KEY_LALT)||input.IsKeyDown(KEY_RALT))then

 if input.IsKeyDown(KEY_V)then

 ctrlv=true
 else

 return
 end
 end

 if text==""then return end
 if!ctrlv then
 if text=="\n"||text=="`"then return end
 if text=="}"&&GetConVarNumber('wire_expression2_autoindent')~=0 then
 local row=self.Rows[self.Caret[1]]
self:SetSelection(text)
if string.match(row,"[^%s]")==nil then
 local caret=self:Selection()[1]
self:Indent(true)
self.Caret=caret
 self.Caret[2]=#(self.Rows[caret[1]])+1
 self.Start[2]=self.Caret[2]
end
 return
 end
 end

 self:SetSelection(text)
self:AC_Check()
end

function EDITOR:OnMouseWheeled(delta)
if self.AC_Panel&&self.AC_Panel:IsVisible()then
 local mode=wire_expression2_autocomplete_controlstyle:GetInt()
if mode==AC_STYLE_SCROLLER||mode==AC_STYLE_SCROLLER_ENTER then
 self.AC_Panel.Selected=self.AC_Panel.Selected - delta
 if self.AC_Panel.Selected>#self.AC_Suggestions then self.AC_Panel.Selected=1 end
 if self.AC_Panel.Selected<1 then self.AC_Panel.Selected=#self.AC_Suggestions end
 self:AC_FillInfoList(self.AC_Suggestions[self.AC_Panel.Selected])
self.AC_Panel:RequestFocus()
return
 else
 self:AC_SetVisible(false)
end
 end

 self.Scroll[1]=self.Scroll[1]- 4*delta
 if self.Scroll[1]<1 then self.Scroll[1]=1 end
 if self.Scroll[1]>#self.Rows then self.Scroll[1]=#self.Rows end
 self.ScrollBar:SetScroll(self.Scroll[1]- 1)
end

function EDITOR:OnShortcut()
end

function EDITOR:ScrollCaret()
if self.Caret[1]- self.Scroll[1]<2 then
 self.Scroll[1]=self.Caret[1]- 2
 if self.Scroll[1]<1 then self.Scroll[1]=1 end
 end

 if self.Caret[1]- self.Scroll[1]>self.Size[1]- 2 then
 self.Scroll[1]=self.Caret[1]- self.Size[1]+2
 if self.Scroll[1]<1 then self.Scroll[1]=1 end
 end

 if self.Caret[2]- self.Scroll[2]<4 then
 self.Scroll[2]=self.Caret[2]- 4
 if self.Scroll[2]<1 then self.Scroll[2]=1 end
 end

 if self.Caret[2]- 1 - self.Scroll[2]>self.Size[2]- 4 then
 self.Scroll[2]=self.Caret[2]- 1 - self.Size[2]+4
 if self.Scroll[2]<1 then self.Scroll[2]=1 end
 end

 self.ScrollBar:SetScroll(self.Scroll[1]- 1)
end


local wire_expression2_editor_find_use_patterns=CreateClientConVar("wire_expression2_editor_find_use_patterns","0",true,false)
local wire_expression2_editor_find_ignore_case=CreateClientConVar("wire_expression2_editor_find_ignore_case","0",true,false)
local wire_expression2_editor_find_whole_word_only=CreateClientConVar("wire_expression2_editor_find_whole_word_only","0",true,false)
local wire_expression2_editor_find_wrap_around=CreateClientConVar("wire_expression2_editor_find_wrap_around","0",true,false)
local wire_expression2_editor_find_dir=CreateClientConVar("wire_expression2_editor_find_dir","1",true,false)

function EDITOR:HighlightFoundWord(caretstart,start,stop)
caretstart=caretstart||self:CopyPosition(self.Start)
if istable(start)then
 self.Start=self:CopyPosition(start)
elseif isnumber(start)then
 self.Start=self:MovePosition(caretstart,start)
end
 if istable(stop)then
 self.Caret={stop[1],stop[2]+1}
elseif isnumber(stop)then
 self.Caret=self:MovePosition(caretstart,stop+1)
end
 self:ScrollCaret()
end

function EDITOR:Find(str,looped)
if looped&&looped>=2 then return end
 if str==""then return end
 local _str=str

 local use_patterns=wire_expression2_editor_find_use_patterns:GetBool()
local ignore_case=wire_expression2_editor_find_ignore_case:GetBool()
local whole_word_only=wire_expression2_editor_find_whole_word_only:GetBool()
local wrap_around=wire_expression2_editor_find_wrap_around:GetBool()
local dir=wire_expression2_editor_find_dir:GetBool()


local temptext=self:GetValue()
if ignore_case then
 temptext=temptext:lower()
str=str:lower()
end
 local _start,_stop=temptext:find(str,1,!use_patterns)
if!_start||!_stop then return false end

 if dir then
 local line=self.Rows[self.Start[1]]
local text=line:sub(self.Start[2]).. "\n"
text=text .. table_concat(self.Rows,"\n",self.Start[1]+1)
if ignore_case then text=text:lower()end

 if!use_patterns then
 str=string.PatternSafe(str)
end

 if whole_word_only then
 str="%f[%w_]".. str .. "%f[^%w_]"
end

 local start,stop=text:find(str,2)
if start&&stop then
 self:HighlightFoundWord(nil,start - 1,stop - 1)
return true
 end

 if wrap_around then
 self:SetCaret({1,1},false)
return self:Find(_str,(looped||0)+1)
end

 return false
 else
 local text=table_concat(self.Rows,"\n",1,self.Start[1]-1)
local line=self.Rows[self.Start[1]]
text=text .. "\n".. line:sub(1,self.Start[2]-1)

str=string_reverse(str)
text=string_reverse(text)

if ignore_case then text=text:lower()end

 if!use_patterns then
 str=string.PatternSafe(str)
end

 if whole_word_only then
 str="%f[%w_]".. str .. "%f[^%w_]"
end

 local start,stop=text:find(str,2)
if start&&stop then
 self:HighlightFoundWord(nil,-(start-1),-(stop+1))
return true
 end

 if wrap_around then
 self:SetCaret({#self.Rows,#self.Rows[#self.Rows]},false)
return self:Find(_str,(looped||0)+1)
end

 return false
 end
end

function EDITOR:Replace(str,replacewith)
if str==""||str==replacewith then return end

 local use_patterns=wire_expression2_editor_find_use_patterns:GetBool()

local selection=self:GetSelection()

local _str=str
 if!use_patterns then
 str=string.PatternSafe(str)
replacewith=replacewith:gsub("%%","%%%1")
end

 if selection:match(str)~=nil then
 self:SetSelection(selection:gsub(str,replacewith))
return self:Find(_str)
else
 return self:Find(_str)
end
end

function EDITOR:ReplaceAll(str,replacewith)
if str==""then return end

 local whole_word_only=wire_expression2_editor_find_whole_word_only:GetBool()
local ignore_case=wire_expression2_editor_find_ignore_case:GetBool()
local use_patterns=wire_expression2_editor_find_use_patterns:GetBool()

if!use_patterns then
 str=string.PatternSafe(str)
replacewith=replacewith:gsub("%%","%%%1")
end

 if ignore_case then
 str=str:lower()
end

 local pattern
 if whole_word_only then
 pattern="%f[%w_]()".. str .. "%f[^%w_]()"
else
 pattern="()".. str .. "()"
end

 local txt=self:GetValue()

if ignore_case then
 local txt2=txt
 txt=txt:lower()

local positions={}

for startpos,endpos in string_gmatch(txt,pattern)do
 positions[#positions+1]={startpos,endpos}
end


 for i=#positions,1,-1 do
 local startpos,endpos=positions[i][1],positions[i][2]
txt2=string_sub(txt2,1,startpos-1).. replacewith .. string_sub(txt2,endpos)
end


 self:SelectAll()
self:SetSelection(txt2)
else
 txt=string_gsub(txt,pattern,replacewith)

self:SelectAll()
self:SetSelection(txt)
end
end

function EDITOR:CountFinds(str)
if str==""then return 0 end

 local whole_word_only=wire_expression2_editor_find_whole_word_only:GetBool()
local ignore_case=wire_expression2_editor_find_ignore_case:GetBool()
local use_patterns=wire_expression2_editor_find_use_patterns:GetBool()

if!use_patterns then
 str=string.PatternSafe(str)
end

 local txt=self:GetValue()

if ignore_case then
 txt=txt:lower()
str=str:lower()
end

 if whole_word_only then
 str="%f[%w_]()".. str .. "%f[^%w_]()"
end

 return select(2,txt:gsub(str,""))
end

function EDITOR:FindAllWords(str)
if str==""then return end

 local txt=self:GetValue()





local pattern="%f[%w_]()".. string.PatternSafe(str).. "%f[^%w_]()"

local ret={}
for start,stop in txt:gmatch(pattern)do
 ret[#ret+1]={start,stop}
end

 return ret
end

function EDITOR:CreateFindWindow()
self.FindWindow=vgui.Create("DFrame",self)

local pnl=self.FindWindow
 pnl:SetSize(322,201)
pnl:ShowCloseButton(true)
pnl:SetDeleteOnClose(false)
pnl:MakePopup()
pnl:SetVisible(false)
pnl:SetTitle("Find")
pnl:SetScreenLock(true)
do
 local old=pnl.Close
 function pnl.Close()
self.ForceDrawCursor=false
 old(pnl)
end
 end


 local x,y=self:GetParent():GetPos()
local w,h=self:GetSize()
pnl:SetPos(x+w/2-150,y+h/2-100)

pnl.TabHolder=vgui.Create("DPropertySheet",pnl)
pnl.TabHolder:StretchToParent(1,23,1,1)


local common_panel=vgui.Create("DPanel",pnl)
common_panel:SetSize(225,60)
common_panel:SetPos(10,130)
common_panel.Paint=function()
local w,h=common_panel:GetSize()
draw_RoundedBox(4,0,0,w,h,Color(0,0,0,150))
end

 local use_patterns=vgui.Create("DCheckBoxLabel",common_panel)
use_patterns:SetText("Use Patterns")
use_patterns:SetToolTip("Use/Don't use Lua patterns in the find.")
use_patterns:SizeToContents()
use_patterns:SetConVar("wire_expression2_editor_find_use_patterns")
use_patterns:SetPos(4,4)
do
 local old=use_patterns.Button.SetValue
 use_patterns.Button.SetValue=function(pnl,b)
if wire_expression2_editor_find_whole_word_only:GetBool()then return end
 old(pnl,b)
end
 end

 local case_sens=vgui.Create("DCheckBoxLabel",common_panel)
case_sens:SetText("Ignore Case")
case_sens:SetToolTip("Ignore/Don't ignore case in the find.")
case_sens:SizeToContents()
case_sens:SetConVar("wire_expression2_editor_find_ignore_case")
case_sens:SetPos(4,24)

local whole_word=vgui.Create("DCheckBoxLabel",common_panel)
whole_word:SetText("Match Whole Word")
whole_word:SetToolTip("Match/Don't match the entire word in the find.")
whole_word:SizeToContents()
whole_word:SetConVar("wire_expression2_editor_find_whole_word_only")
whole_word:SetPos(4,44)
do
 local old=whole_word.Button.Toggle
 whole_word.Button.Toggle=function(pnl)
old(pnl)
if pnl:GetValue()then use_patterns:SetValue(false)end
 end
 end

 local wrap_around=vgui.Create("DCheckBoxLabel",common_panel)
wrap_around:SetText("Wrap Around")
wrap_around:SetToolTip("Start/Don't start from the top after reaching the bottom, or the bottom after reaching the top.")
wrap_around:SizeToContents()
wrap_around:SetConVar("wire_expression2_editor_find_wrap_around")
wrap_around:SetPos(130,4)

local dir_down=vgui.Create("DCheckBoxLabel",common_panel)
local dir_up=vgui.Create("DCheckBoxLabel",common_panel)

dir_up:SetText("Up")
dir_up:SizeToContents()
dir_up:SetPos(130,24)
dir_up:SetTooltip("Note: Most patterns won't work when searching up because the search function reverses the string to search backwards.")
dir_up:SetValue(!wire_expression2_editor_find_dir:GetBool())
dir_down:SetText("Down")
dir_down:SizeToContents()
dir_down:SetPos(130,44)
dir_down:SetValue(wire_expression2_editor_find_dir:GetBool())

function dir_up.Button:Toggle()
dir_up:SetValue(true)
dir_down:SetValue(false)
RunConsoleCommand("wire_expression2_editor_find_dir","0")
end
 function dir_down.Button:Toggle()
dir_down:SetValue(true)
dir_up:SetValue(false)
RunConsoleCommand("wire_expression2_editor_find_dir","1")
end

 do

 local findtab=vgui.Create("DPanel")


local FindLabel=vgui.Create("DLabel",findtab)
FindLabel:SetText("Find:")
FindLabel:SetPos(4,4)
FindLabel:SetTextColor(Color(0,0,0,255))


local FindEntry=vgui.Create("DTextEntry",findtab)
FindEntry:SetPos(30,4)
FindEntry:SetSize(200,20)
FindEntry:RequestFocus()
FindEntry.OnEnter=function(pnl)
self:Find(pnl:GetValue())
pnl:RequestFocus()
end


 local FindNext=vgui.Create("DButton",findtab)
FindNext:SetText("Find Next")
FindNext:SetToolTip("Find the next match and highlight it.")
FindNext:SetPos(233,4)
FindNext:SetSize(70,20)
FindNext.DoClick=function(pnl)
self:Find(FindEntry:GetValue())
end


 local Find=vgui.Create("DButton",findtab)
Find:SetText("Find")
Find:SetToolTip("Find the next match, highlight it, and close the Find window.")
Find:SetPos(233,29)
Find:SetSize(70,20)
Find.DoClick=function(pnl)
self.FindWindow:Close()
self:Find(FindEntry:GetValue())
end


 local Count=vgui.Create("DButton",findtab)
Count:SetText("Count")
Count:SetPos(233,95)
Count:SetSize(70,20)
Count:SetTooltip("Count the number of matches in the file.")
Count.DoClick=function(pnl)
Derma_Message(self:CountFinds(FindEntry:GetValue()).. " matches found.","","Ok")
end


 local Cancel=vgui.Create("DButton",findtab)
Cancel:SetText("Cancel")
Cancel:SetPos(233,120)
Cancel:SetSize(70,20)
Cancel.DoClick=function(pnl)
self.FindWindow:Close()
end

 pnl.FindTab=pnl.TabHolder:AddSheet("Find",findtab,"icon16/page_white_find.png",false,false)
pnl.FindTab.Entry=FindEntry
 end

 do

 local replacetab=vgui.Create("DPanel")


local FindLabel=vgui.Create("DLabel",replacetab)
FindLabel:SetText("Find:")
FindLabel:SetPos(4,4)
FindLabel:SetTextColor(Color(0,0,0,255))


local FindEntry=vgui.Create("DTextEntry",replacetab)
local ReplaceEntry
 FindEntry:SetPos(30,4)
FindEntry:SetSize(200,20)
FindEntry:RequestFocus()
FindEntry.OnEnter=function(pnl)
self:Replace(pnl:GetValue(),ReplaceEntry:GetValue())
ReplaceEntry:RequestFocus()
end


 local ReplaceLabel=vgui.Create("DLabel",replacetab)
ReplaceLabel:SetText("Replace With:")
ReplaceLabel:SetPos(4,32)
ReplaceLabel:SizeToContents()
ReplaceLabel:SetTextColor(Color(0,0,0,255))


ReplaceEntry=vgui.Create("DTextEntry",replacetab)
ReplaceEntry:SetPos(75,29)
ReplaceEntry:SetSize(155,20)
ReplaceEntry:RequestFocus()
ReplaceEntry.OnEnter=function(pnl)
self:Replace(FindEntry:GetValue(),pnl:GetValue())
pnl:RequestFocus()
end


 local FindNext=vgui.Create("DButton",replacetab)
FindNext:SetText("Find Next")
FindNext:SetToolTip("Find the next match and highlight it.")
FindNext:SetPos(233,4)
FindNext:SetSize(70,20)
FindNext.DoClick=function(pnl)
self:Find(FindEntry:GetValue())
end


 local ReplaceNext=vgui.Create("DButton",replacetab)
ReplaceNext:SetText("Replace")
ReplaceNext:SetToolTip("Replace the current selection if it matches, else find the next match.")
ReplaceNext:SetPos(233,29)
ReplaceNext:SetSize(70,20)
ReplaceNext.DoClick=function(pnl)
self:Replace(FindEntry:GetValue(),ReplaceEntry:GetValue())
end


 local ReplaceAll=vgui.Create("DButton",replacetab)
ReplaceAll:SetText("Replace All")
ReplaceAll:SetToolTip("Replace all occurences of the match in the entire file, and close the Find window.")
ReplaceAll:SetPos(233,54)
ReplaceAll:SetSize(70,20)
ReplaceAll.DoClick=function(pnl)
self.FindWindow:Close()
self:ReplaceAll(FindEntry:GetValue(),ReplaceEntry:GetValue())
end


 local Count=vgui.Create("DButton",replacetab)
Count:SetText("Count")
Count:SetPos(233,95)
Count:SetSize(70,20)
Count:SetTooltip("Count the number of matches in the file.")
Count.DoClick=function(pnl)
Derma_Message(self:CountFinds(FindEntry:GetValue()).. " matches found.","","Ok")
end


 local Cancel=vgui.Create("DButton",replacetab)
Cancel:SetText("Cancel")
Cancel:SetPos(233,120)
Cancel:SetSize(70,20)
Cancel.DoClick=function(pnl)
self.FindWindow:Close()
end

 pnl.ReplaceTab=pnl.TabHolder:AddSheet("Replace",replacetab,"icon16/page_white_wrench.png",false,false)
pnl.ReplaceTab.Entry=FindEntry
 end


 local gototab=vgui.Create("DPanel")


local GotoLabel=vgui.Create("DLabel",gototab)
GotoLabel:SetText("Go to Line:")
GotoLabel:SetPos(4,4)
GotoLabel:SetTextColor(Color(0,0,0,255))


local GoToEntry=vgui.Create("DTextEntry",gototab)
GoToEntry:SetPos(57,4)
GoToEntry:SetSize(173,20)
GoToEntry:SetNumeric(true)


local Goto=vgui.Create("DButton",gototab)
Goto:SetText("Go to Line")
Goto:SetPos(233,4)
Goto:SetSize(70,20)


local function GoToAction(panel)
local val=tonumber(GoToEntry:GetValue())
if val then
 val=math_Clamp(val,1,#self.Rows)
self:SetCaret({val,#self.Rows[val]+1},false)
end
 GoToEntry:SetText(tostring(val))
self.FindWindow:Close()
end
 GoToEntry.OnEnter=GoToAction
 Goto.DoClick=GoToAction

 pnl.GoToLineTab=pnl.TabHolder:AddSheet("Go to Line",gototab,"icon16/page_white_go.png",false,false)
pnl.GoToLineTab.Entry=GoToEntry


 do
 local old=pnl.FindTab.Tab.OnMousePressed
 pnl.FindTab.Tab.OnMousePressed=function(...)
pnl.FindTab.Entry:SetText(pnl.ReplaceTab.Entry:GetValue()||"")
local active=pnl.TabHolder:GetActiveTab()
if active==pnl.GoToLineTab.Tab then
 pnl:SetHeight(200)
pnl.TabHolder:StretchToParent(1,23,1,1)
end
 old(...)
end
 end

 do
 local old=pnl.ReplaceTab.Tab.OnMousePressed
 pnl.ReplaceTab.Tab.OnMousePressed=function(...)
pnl.ReplaceTab.Entry:SetText(pnl.FindTab.Entry:GetValue()||"")
local active=pnl.TabHolder:GetActiveTab()
if active==pnl.GoToLineTab.Tab then
 pnl:SetHeight(200)
pnl.TabHolder:StretchToParent(1,23,1,1)
end
 old(...)
end
 end

 do
 local old=pnl.GoToLineTab.Tab.OnMousePressed
 pnl.GoToLineTab.Tab.OnMousePressed=function(...)
pnl:SetHeight(86)
pnl.TabHolder:StretchToParent(1,23,1,1)
pnl.GoToLineTab.Entry:SetText(self.Caret[1])
old(...)
end
 end
end

function EDITOR:OpenFindWindow(mode)
if!self.FindWindow then self:CreateFindWindow()end
 self.FindWindow:SetVisible(true)
self.FindWindow:MakePopup()
self.ForceDrawCursor=true

 local selection=self:GetSelection():Left(100)

if mode=="find"then
 if selection&&selection~=""then self.FindWindow.FindTab.Entry:SetText(selection)end
 self.FindWindow.TabHolder:SetActiveTab(self.FindWindow.FindTab.Tab)
self.FindWindow.FindTab.Entry:RequestFocus()
self.FindWindow:SetHeight(201)
self.FindWindow.TabHolder:StretchToParent(1,23,1,1)
elseif mode=="find and replace"then
 if selection&&selection~=""then self.FindWindow.ReplaceTab.Entry:SetText(selection)end
 self.FindWindow.TabHolder:SetActiveTab(self.FindWindow.ReplaceTab.Tab)
self.FindWindow.ReplaceTab.Entry:RequestFocus()
self.FindWindow:SetHeight(201)
self.FindWindow.TabHolder:StretchToParent(1,23,1,1)
elseif mode=="go to line"then
 self.FindWindow.TabHolder:SetActiveTab(self.FindWindow.GoToLineTab.Tab)
local caretPos=self.Caret[1]
self.FindWindow.GoToLineTab.Entry:SetText(caretPos)
self.FindWindow.GoToLineTab.Entry:RequestFocus()
self.FindWindow.GoToLineTab.Entry:SelectAllText()
self.FindWindow.GoToLineTab.Entry:SetCaretPos(tostring(caretPos):len())
self.FindWindow:SetHeight(83)
self.FindWindow.TabHolder:StretchToParent(1,23,1,1)
end
end

function EDITOR:CanUndo()
return#self.Undo>0
end

function EDITOR:DoUndo()
if#self.Undo>0 then
 local undo=self.Undo[#self.Undo]
self.Undo[#self.Undo]=nil

 self:SetCaret(self:SetArea(undo[1],undo[2],true,false,undo[3],undo[4]),false)
end
end

function EDITOR:CanRedo()
return#self.Redo>0
end

function EDITOR:DoRedo()
if#self.Redo>0 then
 local redo=self.Redo[#self.Redo]
self.Redo[#self.Redo]=nil

 self:SetCaret(self:SetArea(redo[1],redo[2],false,true,redo[3],redo[4]),false)
end
end

function EDITOR:SelectAll()
self.Caret={#self.Rows,#(self.Rows[#self.Rows])+1}
self.Start={1,1}
self:ScrollCaret()
end

function EDITOR:Indent(shift)


local tab_scroll=self:CopyPosition(self.Scroll)


local tab_start,tab_caret=self:MakeSelection(self:Selection())
tab_start[2]=1

 if tab_caret[2]~=1 then
 tab_caret[1]=tab_caret[1]+1
 tab_caret[2]=1
 end


 self.Caret=self:CopyPosition(tab_caret)
self.Start=self:CopyPosition(tab_start)

if self.Caret[2]==1 then
 self.Caret=self:MovePosition(self.Caret,-1)
end
 if shift then

 local tmp=self:GetSelection():gsub("\n ? ? ? ?","\n")


self:SetSelection(unindent(tmp))
else

 self:SetSelection("    ".. self:GetSelection():gsub("\n","\n    "))
end

 self.Caret=self:CopyPosition(tab_caret)
self.Start=self:CopyPosition(tab_start)

self.Scroll=self:CopyPosition(tab_scroll)

self:ScrollCaret()
end


function EDITOR:BlockCommentSelection(removecomment)
if!self:HasSelection()then return end

 local scroll=self:CopyPosition(self.Scroll)

local new_selection=self:DoAction("BlockCommentSelection",removecomment)
if!new_selection then return end

 self.Start,self.Caret=self:MakeSelection(new_selection)

self.Scroll=scroll

 self:ScrollCaret()
end




function EDITOR:CommentSelection(removecomment)
if!self:HasSelection()then return end


 local scroll=self:CopyPosition(self.Scroll)


local sel_start,sel_caret=self:MakeSelection(self:Selection())
sel_start[2]=1

 if sel_caret[2]~=1 then
 sel_caret[1]=sel_caret[1]+1
 sel_caret[2]=1
 end


 self.Caret=self:CopyPosition(sel_caret)
self.Start=self:CopyPosition(sel_start)

if self.Caret[2]==1 then
 self.Caret=self:MovePosition(self.Caret,-1)
end
 local new_selection=self:DoAction("CommentSelection",removecomment)
if!new_selection then return end

 self.Start,self.Caret=self:MakeSelection(new_selection)


self.Scroll=scroll

 self:ScrollCaret()
end

function EDITOR:ContextHelp()
local word
 if self:HasSelection()then
 word=self:GetSelection()
else
 local row,col=unpack(self.Caret)
local line=self.Rows[row]
if!line:sub(col,col):match("^[a-zA-Z0-9_]$")then
 col=col - 1
 end
 if!line:sub(col,col):match("^[a-zA-Z0-9_]$")then
 surface_PlaySound("buttons/button19.wav")
return
 end


 local startcol=col
 while startcol>1&&line:sub(startcol-1,startcol-1):match("^[a-zA-Z0-9_]$")do
 startcol=startcol - 1
 end


 local _,endcol=line:find("[^a-zA-Z0-9_]",col)
endcol=(endcol||0)- 1

 word=line:sub(startcol,endcol)
end

 self:DoAction("ShowContextHelp",word)
end

function EDITOR:Copy()
if!self:HasSelection()then return end
 self.CurrentMode.clipboard=string_gsub(self:GetSelection(),"\n","\r\n")
return SetClipboardText(self.CurrentMode.clipboard)
end

function EDITOR:Cut()
self:Copy()
return self:SetSelection("")
end


function EDITOR:PreviousTab()
local parent=self:GetParent()

local currentTab=parent:GetActiveTabIndex()- 1
 if currentTab<1 then currentTab=currentTab+parent:GetNumTabs()end

 parent:SetActiveTabIndex(currentTab)
end

function EDITOR:NextTab()
local parent=self:GetParent()

local currentTab=parent:GetActiveTabIndex()+1
 local numTabs=parent:GetNumTabs()
if currentTab>numTabs then currentTab=currentTab - numTabs end

 parent:SetActiveTabIndex(currentTab)
end

function EDITOR:DuplicateLine()

local old_start=self:CopyPosition(self.Start)
local old_end=self:CopyPosition(self.Caret)
local old_scroll=self:CopyPosition(self.Scroll)

local str=self:GetSelection()
if str~=""then
 self:SetSelection(str:rep(2))
else

 self.Start={self.Start[1],1}
self.Caret={self.Start[1],#self.Rows[self.Start[1]]+1}

local str=self:GetSelection()

self:SetSelection(str .. "\n".. str)
end


 self.Caret=old_end
 self.Start=old_start
 self.Scroll=old_scroll
 self:ScrollCaret()
end

function EDITOR:_OnKeyCodeTyped(code)
local handled=true
 self.Blink=RealTime()

local alt=input.IsKeyDown(KEY_LALT)||input.IsKeyDown(KEY_RALT)
if alt then return end

 local shift=input.IsKeyDown(KEY_LSHIFT)||input.IsKeyDown(KEY_RSHIFT)
local control=input.IsKeyDown(KEY_LCONTROL)||input.IsKeyDown(KEY_RCONTROL)


if!shift&&control&&code==KEY_INSERT then
 shift,control,code=true,false,KEY_C
 elseif shift&&!control&&code==KEY_DELETE then
 shift,control,code=false,true,KEY_X
 end

 if control then
 if code==KEY_A then
 self:SelectAll()
elseif code==KEY_Z then
 self:DoUndo()
elseif code==KEY_Y then
 self:DoRedo()
elseif code==KEY_X then
 self:Cut()
elseif code==KEY_C then
 self:Copy()







elseif code==KEY_F then
 self:OpenFindWindow("find")
elseif code==KEY_H then
 self:OpenFindWindow("find and replace")
elseif code==KEY_G then
 self:OpenFindWindow("go to line")
elseif code==KEY_K then
 self:CommentSelection(shift)
elseif code==KEY_L then
 if self.Rows[self.Caret[1]]~=""then
 self.Start={self.Start[1],1}
self.Caret={self.Start[1]+1,1}

if!shift then self:Copy()end
 self:SetSelection("")
end
 elseif code==KEY_Q then
 self:GetParent():Close()
elseif code==KEY_T then
 self:GetParent():NewTab()
elseif code==KEY_W then
 self:GetParent():CloseTab()
elseif code==KEY_PAGEUP then
 self:PreviousTab()
elseif code==KEY_PAGEDOWN then
 self:NextTab()
elseif code==KEY_UP then
 self.Scroll[1]=self.Scroll[1]- 1
 if self.Scroll[1]<1 then self.Scroll[1]=1 end
 elseif code==KEY_DOWN then
 self.Scroll[1]=self.Scroll[1]+1
 elseif code==KEY_LEFT then
 self:SetCaret(self:wordLeft(self.Caret))
elseif code==KEY_RIGHT then
 self:SetCaret(self:wordRight(self.Caret))







elseif code==KEY_HOME then
 self:SetCaret({1,1})
elseif code==KEY_END then
 self:SetCaret({#self.Rows,1})
elseif code==KEY_D then
 self:DuplicateLine()
elseif code==KEY_BACKSPACE then
 local pos=self:wordLeft(self.Caret)
if self.Rows[self.Caret[1]]~=""then
 self:SetSelection(self:GetArea({pos,self.Caret}))
end
 else
 handled=false
 end

 else

 if code==KEY_ENTER then
 local mode=wire_expression2_autocomplete_controlstyle:GetInt()
if mode==AC_STYLE_ECLIPSE&&self.AC_HasSuggestions&&self.AC_Suggestions[1]&&self.AC_Panel&&self.AC_Panel:IsVisible()then
 if self:AC_Use(self.AC_Suggestions[1])then return end
 end
 local row=self.Rows[self.Caret[1]]:sub(1,self.Caret[2]-1)
local diff=(row:find("%S")||(row:len()+1))-1
 local tabs=string_rep("    ",math_floor(diff/ 4))
if GetConVarNumber('wire_expression2_autoindent')~=0 then
 local row=string_gsub(row,'%b""',"")
local _,num1=string_gsub(row,"{","")
local _,num2=string_gsub(row,"%b{}","")
if num1>num2 then tabs=tabs .. "    "end
 end

 self:SetSelection("\n".. tabs)
elseif code==KEY_UP then
 if self.AC_Panel&&self.AC_Panel:IsVisible()then
 local mode=wire_expression2_autocomplete_controlstyle:GetInt()
if mode==AC_STYLE_VISUALCSHARP||mode==AC_STYLE_ATOM then
 self.AC_Panel:RequestFocus()
return
 end
 end

 self.Caret[1]=self.Caret[1]- 1
 self:SetCaret(self.Caret)
elseif code==KEY_DOWN then
 if self.AC_Panel&&self.AC_Panel:IsVisible()then
 local mode=wire_expression2_autocomplete_controlstyle:GetInt()
if mode==AC_STYLE_VISUALCSHARP||mode==AC_STYLE_ATOM then
 self.AC_Panel:RequestFocus()
return
 end
 end

 self.Caret[1]=self.Caret[1]+1
 self:SetCaret(self.Caret)
elseif code==KEY_LEFT then
 if self:HasSelection()&&!shift then
 self:SetCaret(self.Caret,false)
else
 self:SetCaret(self:MovePosition(self.Caret,-1))
end
 elseif code==KEY_RIGHT then
 if self:HasSelection()&&!shift then
 self:SetCaret(self.Caret,false)
else
 self:SetCaret(self:MovePosition(self.Caret,1))
end
 elseif code==KEY_PAGEUP then
 self.Caret[1]=self.Caret[1]- math_ceil(self.Size[1]/ 2)
self.Scroll[1]=self.Scroll[1]- math_ceil(self.Size[1]/ 2)
self:SetCaret(self.Caret)
elseif code==KEY_PAGEDOWN then
 self.Caret[1]=self.Caret[1]+math_ceil(self.Size[1]/ 2)
self.Scroll[1]=self.Scroll[1]+math_ceil(self.Size[1]/ 2)
self:SetCaret(self.Caret)
elseif code==KEY_HOME then
 local row=self.Rows[self.Caret[1]]
local first_char=row:find("%S")||row:len()+1
 if self.Caret[2]==first_char then
 self.Caret[2]=1
 else
 self.Caret[2]=first_char
 end
 self:SetCaret(self.Caret)
elseif code==KEY_END then
 local length=#(self.Rows[self.Caret[1]])
self.Caret[2]=length+1
 self:SetCaret(self.Caret)
elseif code==KEY_BACKSPACE then
 if self:HasSelection()then
 self:SetSelection()
else
 local buffer=self:GetArea({self.Caret,{self.Caret[1],1}})
local delta=-1
 if self.Caret[2]%4==1&&#buffer>0&&string_rep(" ",#buffer)==buffer then
 delta=-4
 end
 self:SetCaret(self:SetArea({self.Caret,self:MovePosition(self.Caret,delta)}))
end
 elseif code==KEY_DELETE then
 if self:HasSelection()then
 self:SetSelection()
else
 local buffer=self:GetArea({{self.Caret[1],self.Caret[2]+4},{self.Caret[1],1}})
local delta=1
 if self.Caret[2]%4==1&&string_rep(" ",#buffer)==buffer&&#(self.Rows[self.Caret[1]])>=self.Caret[2]+4 - 1 then
 delta=4
 end
 self:SetCaret(self:SetArea({self.Caret,self:MovePosition(self.Caret,delta)}))
end
 elseif code==KEY_F1 then
 self:ContextHelp()
else
 handled=false
 end
 end

 if code==KEY_TAB&&self.AC_Panel&&self.AC_Panel:IsVisible()then
 local mode=wire_expression2_autocomplete_controlstyle:GetInt()
if mode==AC_STYLE_DEFAULT||mode==AC_STYLE_ECLIPSE||mode==AC_STYLE_ATOM then
 self.AC_Panel:RequestFocus()
if(mode==AC_STYLE_ECLIPSE||mode==AC_STYLE_ATOM)&&self.AC_Panel.Selected==0 then self.AC_Panel.Selected=1 end
 return
 end
 handled=true
 end

 if code==KEY_TAB||(control&&(code==KEY_I||code==KEY_O))then
 if code==KEY_O then shift=!shift end
 if code==KEY_TAB&&control then shift=!shift end
 if self:HasSelection()then
 self:Indent(shift)
else

 if shift then
 local newpos=self.Caret[2]-4
 if newpos<1 then newpos=1 end
 self.Start={self.Caret[1],newpos}
if self:GetSelection():find("%S")then

 self.Start=self:CopyPosition(self.Caret)
else
 self:SetSelection("")
end
 else
 local count=(self.Caret[2]+2)%4+1
 self:SetSelection(string_rep(" ",count))
end
 end

 if code==KEY_TAB then self.TabFocus=true end
 handled=true
 end

 if control&&!handled then
 handled=self:OnShortcut(code)
end

 self:AC_Check()

return handled
end






local AC_COLOR_CONSTANT=Color(204,137,204)
local AC_COLOR_CONSTANT_SELECTED=Color(168,113,168,192)

local AC_COLOR_FUNCTION=Color(65,105,255)
local AC_COLOR_FUNCTION_SELECTED=Color(49,80,169,192)

local AC_COLOR_VARIABLE=Color(137,204,137)
local AC_COLOR_VARIABLE_SELECTED=Color(113,168,113,192)

local AC_COLOR_EVENT=Color(64,168,100)
local AC_COLOR_EVENT_SELECTED=Color(43,112,67,192)

local AC_COLOR_KEYWORD=Color(137,204,204)
local AC_COLOR_KEYWORD_SELECTED=Color(113,168,168,192)

local AC_COLOR_TYPE=Color(179,120,71)
local AC_COLOR_TYPE_SELECTED=Color(153,103,61,192)

local AC_COLOR_USERFUNCTION=Color(75,89,75)
local AC_COLOR_USERFUNCTION_SELECTED=Color(64,77,64,192)


function EDITOR:IsVarLine()
local line=self.Rows[self.Caret[1]]
local word=line:match("^@(%w+)")
return(word=="inputs"||word=="outputs"||word=="persist")
end

function EDITOR:IsDirectiveLine()
local line=self.Rows[self.Caret[1]]
return line:match("^@")~=nil
end

function EDITOR:getWordStart(caret,getword)
local line=self.Rows[caret[1]]

for startpos,endpos in line:gmatch("()[a-zA-Z0-9_]+()")do
 if startpos<=caret[2]&&endpos>=caret[2]then
 return{caret[1],startpos},getword&&line:sub(startpos,endpos-1)||nil
 end
 end
 return{caret[1],1}
end

function EDITOR:getWordEnd(caret,getword)
local line=self.Rows[caret[1]]

for startpos,endpos in line:gmatch("()[a-zA-Z0-9_]+()")do
 if startpos<=caret[2]&&endpos>=caret[2]then
 return{caret[1],endpos},getword&&line:sub(startpos,endpos-1)||nil
 end
 end
 return{caret[1],#line+1}
end






function EDITOR:AC_GetCurrentWord()
local startpos,word=self:getWordStart(self.Caret,true)
local symbolinfront=self:GetArea({{startpos[1],startpos[2]- 1},startpos})
return word,symbolinfront
end

function EDITOR:AC_GetPreviousWord()
local ln,col=self.Caret[1],self.Caret[2]
local row=self.Rows[ln]
local startpos,_,word=row:sub(1,col - 1):find("(%w+)[^%w]+(%w*)$",1)
if!startpos then startpos,word=1,""end

 return word,self:GetArea({{ln,startpos - 1},{ln,startpos}})
end




local function CheckDifference(word1,word2)
local d,sn,tn={},#word1,#word2
 local byte,min=string_byte,math_min
 for i=0,sn do d[i*tn]=i end
 for j=0,tn do d[j]=j end
 for i=1,sn do
 local si=byte(word1,i)
for j=1,tn do
 d[i*tn+j]=min(d[(i-1)*tn+j]+1,d[i*tn+j-1]+1,d[(i-1)*tn+j-1]+(si==byte(word2,j)&&0||1))
end
 end
 return d[#d]
end






function EDITOR:AC_NewAutoCompletion(tbl)
self.AC_AutoCompletion=tbl
end

local tbl={}






local function GetTableForConstant(str)
return{
nice_str=function(t)return t.data[1]end,
str=function(t)return t.data[1]end,
replacement=function(t)return t.data[1]end,
data={str},

selected_color=AC_COLOR_CONSTANT_SELECTED,
color=AC_COLOR_CONSTANT
}
end

local function FindConstants(self,word)
local len=#word
 local wordu=word:upper()
local count=0

 local suggestions={}

for name in pairs(wire_expression2_constants)do
 if name:sub(1,len)==wordu then
 count=count+1
 suggestions[count]=GetTableForConstant(name)
end
 end

 return suggestions
end

local function FindKeywords(self,word)
local suggestions,count={},0
 for kw in pairs(self.CurrentMode.Keywords)do
 if kw:sub(1,#word)==word then
 count=count+1
 local function get()return kw end

 suggestions[count]={
nice_str=get,str=get,data={kw},

replacement=function(self,editor)
return kw,#kw
 end,

selected_color=AC_COLOR_KEYWORD_SELECTED,
color=AC_COLOR_KEYWORD,

description=function()return "The keyword ".. kw end
}
end
 end

 return suggestions
end

tbl[1]=function(self)
if self.ac_event||self.ac_directive_line||self.ac_function_type then return end

 local word,sym=self:AC_GetCurrentWord()
if!word||word==""then return end
 if sym==":"then return end
 if word:sub(1,1):lower()~=word:sub(1,1)then return end

 return FindKeywords(self,word)
end

tbl[2]=function(self)
if self.ac_event||self.ac_directive_line then return end

 local word=self:AC_GetCurrentWord()

local line,char=self.Caret[1],self.Caret[2]
local after=self.Rows[line]:sub(char,char+1)

if word&&word~=""&&word:sub(1,1)=="_"&&!after:find(":",1,true)then
 return FindConstants(self,word)
end
end






local function GetTableForFunction(udf)
return{
nice_str=function(t)return t.data[2]end,
str=function(t)return t.data[1]end,
replacement=function(t,editor)
local caret=editor:CopyPosition(editor.Caret)
caret[2]=caret[2]- 1
 local wordend=editor:getWordEnd(caret)
local has_bracket=editor:GetArea({wordend,{wordend[1],wordend[2]+1}})=="("
local ret=t:str()
return ret..(has_bracket&&""||"()"),#ret+1
 end,
others=function(t)return t.data[3]end,
description=udf&&function(t)
return "A userfunction\n"
end||function(t)
if t.data[4]&&E2Helper.Descriptions[t.data[4]]then
 return E2Helper.Descriptions[t.data[4]]
end
 if t.data[1]&&E2Helper.Descriptions[t.data[1]]then
 return E2Helper.Descriptions[t.data[1]]
end
 end,
data={},

selected_color=udf&&AC_COLOR_USERFUNCTION_SELECTED||AC_COLOR_FUNCTION_SELECTED,
color=udf&&AC_COLOR_USERFUNCTION||AC_COLOR_FUNCTION
}
end

local function FindFunctions(self,has_colon,word)

word=string.PatternSafe(word)

local len=#word
 local wordl=word:lower()
local count=0
 local suggested={}
local suggestions={}

local function handle(id,udf)
if wordl==id:lower():sub(1,len)then
 local name,types=id:match("(.+)(%b())")
local first_type,colon,other_types=types:match("%((%w*)(:?)(.*)%)")
if(colon==":")==has_colon then
 first_type=first_type:upper()
other_types=other_types:upper()
if!suggested[name]then
 count=count+1
 suggested[name]=count


 if colon==":"then
 local t=GetTableForFunction(udf)
t.data={name,first_type .. ":".. name .. "(".. other_types .. ")",{},id}
suggestions[count]=t
 else
 local t=GetTableForFunction(udf)
t.data={name,name .. "(".. first_type .. ")",{},id}
suggestions[count]=t
 end
 else

 local others=suggestions[suggested[name]]:others(self)
local i=#others+1


 if colon==":"then
 local t=GetTableForFunction(udf)
t.data={name,first_type .. ":".. name .. "(".. other_types .. ")",nil,id}
others[i]=t
 else
 local t=GetTableForFunction(udf)
t.data={name,name .. "(".. first_type .. ")",nil,id}
others[i]=t
 end
 end
 end
 end
 end

 for id in pairs(wire_expression2_funcs)do
 handle(id)
end

 for id in pairs(self.e2_functionsig_lookup)do
 handle(id,true)
end

 return suggestions
end

tbl[3]=function(self)
if self.ac_event||self.ac_directive_line||self.ac_function_type then return end

 local word,symbolinfront=self:AC_GetCurrentWord()
if word&&word~=""&&word:sub(1,1):upper()~=word:sub(1,1)then
 return FindFunctions(self,(symbolinfront==":"),word)
end
end






function EDITOR:AC_SaveVariables()
local ok,directives,code=E2Lib.PreProcessor.Execute(self:GetValue())

if!ok||!directives then
 return
 end

 local ok,tokens=E2Lib.Tokenizer.Execute(code)
if!ok then return end

 local variable_names,count={},0
 local ident_variant=E2Lib.Tokenizer.Variant.Ident


 for _,tok in ipairs(tokens)do
 if tok.variant==ident_variant then
 count=count+1
 variable_names[count]=tok.value
 end
 end

 self.AC_Directives=directives
 self.AC_Variables=variable_names
end






local function GetTableForVariables(str)
return{
nice_str=function(t)return t.data[1]end,
str=function(t)return t.data[1]end,
replacement=function(t)return t.data[1],#t.data[1]end,
data={str},
selected_color=AC_COLOR_VARIABLE_SELECTED,
color=AC_COLOR_VARIABLE
}
end


local function FindVariables(self,word)
local len=#word
 local wordl=word:lower()
local count=0

 local suggested={}
local suggestions={}

if!self.AC_Directives||!self.AC_Variables then self:AC_SaveVariables()end
 local directives,variables=self.AC_Directives,self.AC_Variables

 if!directives&&!variables then
 return
 end

 for _,v in pairs(directives["inputs"][1])do
 if v:lower():sub(1,len)==wordl then
 if!suggested[v]then
 suggested[v]=true
 count=count+1
 suggestions[count]=GetTableForVariables(v)
end
 end
 end

 for _,v in pairs(directives["outputs"][1])do
 if v:lower():sub(1,len)==wordl then
 if!suggested[v]then
 suggested[v]=true
 count=count+1
 suggestions[count]=GetTableForVariables(v)
end
 end
 end

 for _,v in pairs(directives["persist"][1])do
 if v:lower():sub(1,len)==wordl then
 if!suggested[v]then
 suggested[v]=true
 count=count+1
 suggestions[count]=GetTableForVariables(v)
end
 end
 end

 if variables then
 for _,v in ipairs(variables)do
 if v:lower():sub(1,len)==wordl then
 if!suggested[v]then
 suggested[v]=true
 count=count+1
 suggestions[count]=GetTableForVariables(v)
end
 end
 end
 end

 return suggestions
end

tbl[4]=function(self)
if self.ac_event||self.ac_directive_line||self.ac_function_type then return end

 local word=self:AC_GetCurrentWord()
if word&&word~=""&&word:sub(1,1):upper()==word:sub(1,1)then
 return FindVariables(self,word)
end
end

local wire_expression2_autocomplete=CreateClientConVar("wire_expression2_autocomplete","1",true,false)
tbl.RunOnCheck=function(self)

if!self:GetParent().E2||!wire_expression2_autocomplete:GetBool()then
 self:AC_SetVisible(false)
return false
 end

 local caret=self:CopyPosition(self.Caret)
local tokenname=self:GetTokenAtPosition(caret)

if tokenname&&(tokenname=="string"||tokenname=="comment")then
 caret[2]=caret[2]- 1
 tokenname=self:GetTokenAtPosition(caret)

if tokenname&&(tokenname=="string"||tokenname=="comment")then
 self:AC_SetVisible(false)
return false
 end
 end

 if self:IsVarLine()&&!self.AC_WasVarLine then
 self.AC_WasVarLine=true
 elseif!self:IsVarLine()&&self.AC_WasVarLine then
 self.AC_WasVarLine=nil
 self:AC_SaveVariables()
else
 local word=self:AC_GetCurrentWord()
if word&&word:match("^%u")then

 timer.Create("E2_AC_SaveVariable",0.6,1,function()
if self&&self.AC_SaveVariables then
 self:AC_SaveVariables()
end
 end)
end
 end

 self.ac_directive_line=self:IsDirectiveLine()

local prev_word=self:AC_GetPreviousWord()

self.ac_event=prev_word=="event"
self.ac_function_type=prev_word=="function"

return true
end






function EDITOR:AC_Check(notimer)

if!notimer then
 timer.Create("E2_AC_Check",0,1,function()
if self.AC_Check then self:AC_Check(true)end
 end)
return
 end

 if!self.AC_AutoCompletion then self:AC_NewAutoCompletion(tbl)end
 if!self.AC_Panel then self:AC_CreatePanel()end
 if self.AC_AutoCompletion.RunOnCheck then
 local ret=self.AC_AutoCompletion.RunOnCheck(self)
if ret==false then
 return
 end
 end

 self.AC_Suggestions={}
self.AC_HasSuggestions=false

 local suggestions={}
for i,ac in ipairs(self.AC_AutoCompletion)do
 local _suggestions=ac(self)
if _suggestions&&#_suggestions>0 then
 suggestions=table.Add(suggestions,_suggestions)
end
 end

 if#suggestions>0 then

 local word,_=self:AC_GetCurrentWord()

table_sort(suggestions,function(a,b)
local diff1=CheckDifference(word,a.str(a))
local diff2=CheckDifference(word,b.str(b))
return diff1<diff2
 end)

if word==suggestions[1].str(suggestions[1])&&#suggestions==1 then
 self:AC_SetVisible(false)
return
 end

 for i=1,10 do
 self.AC_Suggestions[i]=suggestions[i]
end
 self.AC_HasSuggestions=true


 local panel=self.AC_Panel
 self:AC_SetVisible(true)


local caret=self:CopyPosition(self.Caret)
caret[2]=caret[2]- 1
 local wordstart=self:getWordStart(caret)

local x=self.FontWidth*(wordstart[2]- self.Scroll[2]+1)+22
 local y=self.FontHeight*(wordstart[1]- self.Scroll[1]+1)+2

 panel:SetPos(x,y)


self:AC_FillList()
return
 end

 self:AC_SetVisible(false)
end

local function FindEvents(self,word)
local suggestions,count={},0
 for name,data in pairs(E2Lib.Env.Events)do
 if name:sub(1,#word)==word then
 count=count+1


 if!data.replacement then
 local buf={}
for k,event_arg in ipairs(data.args)do
 local ty=event_arg.type
 local tyname=wire_expression_types2[ty][1]:lower()
if tyname=="normal"then tyname="number"end
 buf[k]=(event_arg.placeholder||ty:upper()).. ":".. tyname
 end
 data.replacement=name .. "(".. table.concat(buf,", ").. ") {"
end


 if!data.display then

 local arg_types={}
for k,v in ipairs(data.args)do
 arg_types[k]=v.type
 end

 data.display=name .. "(".. table.concat(arg_types,", ").. ")"
end

 local function repl(self,editor)
local caret=editor:CopyPosition(editor.Caret)
caret[2]=caret[2]+1
 return data.replacement,#data.replacement
 end

 local function get()return data.display end

 suggestions[count]={
nice_str=get,str=get,replacement=repl,data={name},

selected_color=AC_COLOR_EVENT_SELECTED,
color=AC_COLOR_EVENT
}
end
 end

 return suggestions
end

tbl[5]=function(self)
if!self.ac_event||self.ac_directive_line then return end

 local word,symbol=self:AC_GetCurrentWord()

if!word||word==""then return end
 if word:sub(1,1):lower()~=word:sub(1,1)then return end

 return FindEvents(self,word)
end

local function FindTypes(self,word)
local suggestions,count={},0

 for type_name in pairs(wire_expression_types)do
 type_name=type_name:lower()
if type_name=="normal"then type_name="number"end

 if type_name:sub(1,#word)==word then
 count=count+1

 local function get()return type_name end
 suggestions[count]={
nice_str=get,str=get,replacement=function()return type_name,#type_name end,data={type_name},

selected_color=AC_COLOR_TYPE_SELECTED,
color=AC_COLOR_TYPE
}
end
 end

 return suggestions
end


tbl[6]=function(self)
if self.ac_event then return end
 local word,sym=self:AC_GetCurrentWord()

if!word||word==""then return end

 if self.ac_function_type then
 return FindTypes(self,word)
end

 if word:sub(1,1):lower()==word:sub(1,1)&&sym==":"then
 local last_word=self:AC_GetPreviousWord()
if last_word:sub(1,1):match("%u")then

 return FindTypes(self,word)
end
 end
end





local wire_expression2_autocomplete_highlight_after_use=CreateClientConVar("wire_expression2_autocomplete_highlight_after_use","1",true,false)
function EDITOR:AC_Use(suggestion)
if!suggestion then return false end
 local ret=false


 local wordstart=self:getWordStart(self.Caret)
local wordend=self:getWordEnd(self.Caret)


local replacement,caretoffset=suggestion:replacement(self)


local selection=self:GetArea({wordstart,wordend})
if selection==replacement then
 return false
 end


 if replacement&&replacement~=""then
 self:SetArea({wordstart,wordend},replacement)


if caretoffset then
 self.Start={wordstart[1],wordstart[2]+caretoffset}
self.Caret={wordstart[1],wordstart[2]+caretoffset}
else
 if wire_expression2_autocomplete_highlight_after_use:GetBool()then
 self.Start=wordstart
 self.Caret={wordstart[1],wordstart[2]+#replacement}
else
 self.Start={wordstart[1],wordstart[2]+#replacement}
self.Caret={wordstart[1],wordstart[2]+#replacement}
end
 end
 ret=true
 end

 self:ScrollCaret()

self:RequestFocus()
self.AC_HasSuggestion=false
 return ret
end





function EDITOR:AC_CreatePanel()

local panel=vgui.Create("DPanel",self)
panel:SetSize(100,202)
panel.Selected={}
panel.Paint=function(pnl,w,h)
surface_SetDrawColor(20,20,20,220)
surface_DrawRect(0,0,w,h)

surface_SetDrawColor(70,70,70,255)
surface_DrawOutlinedRect(0,0,w,h)
end


 panel.Think=function(pnl,code)
if!self.AC_HasSuggestions||!self.AC_Panel_Visible then return end

 local mode=wire_expression2_autocomplete_controlstyle:GetInt()
if mode==AC_STYLE_DEFAULT then

 if input.IsKeyDown(KEY_ENTER)||input.IsKeyDown(KEY_SPACE)then
 self:AC_SetVisible(false)
self:AC_Use(self.AC_Suggestions[pnl.Selected])
elseif input.IsKeyDown(KEY_TAB)&&!pnl.AlreadySelected then
 if input.IsKeyDown(KEY_LCONTROL)then
 pnl.Selected=pnl.Selected - 1
 if pnl.Selected<1 then pnl.Selected=#self.AC_Suggestions end
 else
 pnl.Selected=pnl.Selected+1
 if pnl.Selected>#self.AC_Suggestions then pnl.Selected=1 end
 end
 self:AC_FillInfoList(self.AC_Suggestions[pnl.Selected])
pnl:RequestFocus()
pnl.AlreadySelected=true
 elseif pnl.AlreadySelected&&!input.IsKeyDown(KEY_TAB)then
 pnl.AlreadySelected=nil
 elseif input.IsKeyDown(KEY_UP)||input.IsKeyDown(KEY_DOWN)||input.IsKeyDown(KEY_LEFT)||input.IsKeyDown(KEY_RIGHT)then
 self:AC_SetVisible(false)
end
 elseif mode==AC_STYLE_VISUALCSHARP||mode==AC_STYLE_ATOM then

 if input.IsKeyDown(KEY_TAB)||input.IsKeyDown(KEY_ENTER)||input.IsKeyDown(KEY_SPACE)then
 self:AC_SetVisible(false)
self:AC_Use(self.AC_Suggestions[pnl.Selected])
elseif input.IsKeyDown(KEY_DOWN)&&!pnl.AlreadySelected then
 pnl.Selected=pnl.Selected+1
 if pnl.Selected>#self.AC_Suggestions then pnl.Selected=1 end
 self:AC_FillInfoList(self.AC_Suggestions[pnl.Selected])
pnl.AlreadySelected=true
 elseif input.IsKeyDown(KEY_UP)&&!pnl.AlreadySelected then
 pnl.Selected=pnl.Selected - 1
 if pnl.Selected<1 then pnl.Selected=#self.AC_Suggestions end
 self:AC_FillInfoList(self.AC_Suggestions[pnl.Selected])
pnl.AlreadySelected=true
 elseif pnl.AlreadySelected&&!input.IsKeyDown(KEY_UP)&&!input.IsKeyDown(KEY_DOWN)then
 pnl.AlreadySelected=nil
 end

 elseif mode==AC_STYLE_SCROLLER then

 if input.IsMouseDown(MOUSE_MIDDLE)then
 self:AC_SetVisible(false)
self:AC_Use(self.AC_Suggestions[pnl.Selected])
end

 elseif mode==AC_STYLE_SCROLLER_ENTER then

 if input.IsKeyDown(KEY_ENTER)then
 self:AC_SetVisible(false)
self:AC_Use(self.AC_Suggestions[pnl.Selected])
end

 elseif mode==AC_STYLE_ECLIPSE then

 if input.IsKeyDown(KEY_ENTER)then
 self:AC_SetVisible(false)
self:AC_Use(self.AC_Suggestions[pnl.Selected])
elseif input.IsKeyDown(KEY_SPACE)then
 self:AC_SetVisible(false)
elseif input.IsKeyDown(KEY_DOWN)&&!pnl.AlreadySelected then
 pnl.Selected=pnl.Selected+1
 if pnl.Selected>#self.AC_Suggestions then pnl.Selected=1 end
 self:AC_FillInfoList(self.AC_Suggestions[pnl.Selected])
pnl.AlreadySelected=true
 elseif input.IsKeyDown(KEY_UP)&&!pnl.AlreadySelected then
 pnl.Selected=pnl.Selected - 1
 if pnl.Selected<1 then pnl.Selected=#self.AC_Suggestions end
 self:AC_FillInfoList(self.AC_Suggestions[pnl.Selected])
pnl.AlreadySelected=true
 elseif pnl.AlreadySelected&&!input.IsKeyDown(KEY_UP)&&!input.IsKeyDown(KEY_DOWN)then
 pnl.AlreadySelected=nil
 end

 end
 end


 local list=vgui.Create("DPanelList",panel)
list:StretchToParent(1,1,1,1)
list.Paint=function()end


 local infolist=vgui.Create("DPanelList",panel)
infolist:SetPos(1000,1000)
infolist:SetSize(100,200)
infolist:EnableVerticalScrollbar(true)
infolist.Paint=function()end

 self.AC_Panel=panel
 panel.list=list
 panel.infolist=infolist
 self:AC_SetVisible(false)
end







local wire_expression2_autocomplete_moreinfo=CreateClientConVar("wire_expression2_autocomplete_moreinfo","1",true,false)

local function SimpleWrap(txt,width)
local ret=""

local prev_end,prev_newline=0,0
 for cur_end in txt:gmatch("[^ \n]+()")do
 local w,_=surface_GetTextSize(txt:sub(prev_newline,cur_end))
if w>width then
 ret=ret .. txt:sub(prev_newline,prev_end).. "\n"
prev_newline=prev_end+1
 end
 prev_end=cur_end
 end
 ret=ret .. txt:sub(prev_newline)

return ret
end

function EDITOR:AC_FillInfoList(suggestion)
local panel=self.AC_Panel

 if!suggestion||!suggestion.description||!wire_expression2_autocomplete_moreinfo:GetBool()then
 panel:SetSize(panel.curw,panel.curh)
panel.infolist:SetPos(1000,1000)
return
 end

 local infolist=panel.infolist
 infolist:Clear()

local desc_label=vgui.Create("DLabel")
infolist:AddItem(desc_label)

local desc=suggestion:description(self)

local maxw=164
 local maxh=0

 local others
 if suggestion.others then others=suggestion:others(self)end

 if desc&&desc~=""then
 desc="Description:\n".. desc
 end

 if others&&#others>0 then
 desc=(desc||"")..((desc&&desc~="")&&"\n"||"").. "Others with the same name:"


surface_SetFont(self.CurrentFont)
for _,v in pairs(others)do
 local nice_name=v:nice_str(self)

local namew,nameh=surface_GetTextSize(nice_name)

local label=vgui.Create("DLabel")
label:SetText("")
label.Paint=function(pnl)
local w,h=pnl:GetSize()
surface_SetDrawColor(v.color)
surface_DrawRect(0,0,4,h)
surface_SetFont(self.CurrentFont)
surface_SetTextPos(6,h/2-nameh/2)
surface_SetTextColor(255,255,255,255)
surface_DrawText(nice_name)
end

 infolist:AddItem(label)

if namew+15>maxw then maxw=namew+15 end
 maxh=maxh+20
 end
 end

 if!desc||desc==""then
 panel:SetSize(panel.curw,panel.curh)
infolist:SetPos(1000,1000)
return
 end


 desc=SimpleWrap(desc,maxw)
desc_label:SetText(desc)
desc_label:SizeToContents()
local _,texth=surface_GetTextSize(desc)


if panel.curh<texth+4 then panel:SetTall(texth+6)else panel:SetTall(panel.curh)end
 if maxh+texth>panel:GetTall()then maxw=maxw+25 end


 panel:SetWide(panel.curw+maxw)
infolist:SetPos(panel.curw,1)
infolist:SetSize(maxw - 1,panel:GetTall()- 2)
end





function EDITOR:AC_FillList()
local panel=self.AC_Panel
 panel.list:Clear()
panel.Selected=0
 local maxw=15

 surface.SetFont(self.CurrentFont)


for count,suggestion in pairs(self.AC_Suggestions)do
 local nice_name=suggestion:nice_str(self)

local txt=vgui.Create("DLabel")
txt:SetText("")
txt:SetCursor("hand")
txt.count=count
 txt.suggestion=suggestion


 txt.Paint=function(pnl,w,h)
local backgroundColor
 if panel.Selected==pnl.count then
 surface_SetDrawColor(50,50,50,150)
backgroundColor=suggestion.selected_color
 else
 surface_SetDrawColor(30,30,30,150)
backgroundColor=suggestion.color
 end

 surface_DrawRect(0,0,w,h)
surface_SetDrawColor(backgroundColor.r,backgroundColor.g,backgroundColor.b,backgroundColor.a)
surface_DrawRect(0,0,4,h)

surface.SetFont(self.CurrentFont)
local _,h2=surface.GetTextSize(nice_name)

surface.SetTextPos(6,(h/ 2)-(h2/ 2))
surface.SetTextColor(255,255,255,255)
surface.DrawText(nice_name)
end


 txt.OnMousePressed=function(pnl,code)
if code==MOUSE_LEFT then
 self:AC_SetVisible(false)
self:AC_Use(pnl.suggestion)
end
 end


 txt.OnCursorEntered=function(pnl)
panel.Selected=pnl.count
 self:AC_FillInfoList(pnl.suggestion)
end

 panel.list:AddItem(txt)


local w,_=surface_GetTextSize(nice_name)
w=w+15
 if w>maxw then maxw=w end
 end


 panel:SetSize(maxw,#self.AC_Suggestions*20+2)
panel.curw=maxw
 panel.curh=#self.AC_Suggestions*20+2
 panel.list:StretchToParent(1,1,1,1)
panel.infolist:SetPos(1000,1000)
end





function EDITOR:AC_SetVisible(bool)
if self.AC_Panel_Visible==bool||!self.AC_Panel then return end
 self.AC_Panel_Visible=bool
 self.AC_Panel:SetVisible(bool)
self.AC_Panel.infolist:SetPos(1000,1000)
end





function EDITOR:AC_Reset()
self.AC_HasSuggestions=false
 self.AC_Suggestions=false
 self.AC_Directives=nil
 local panel=self.AC_Panel
 if!panel then return end
 self:AC_SetVisible(false)
panel.list:Clear()
panel.infolist:Clear()
panel:SetSize(100,202)
panel.infolist:SetPos(1000,1000)
panel.infolist:SetSize(100,200)
panel.list:StretchToParent(1,1,1,1)
end

function EDITOR:Think()
self:DoAction("Think")
end




function EDITOR:wordLeft(caret)
local row=self.Rows[caret[1]]
if caret[2]==1 then
 if caret[1]==1 then return caret end
 caret={caret[1]-1,#self.Rows[caret[1]-1]}
row=self.Rows[caret[1]]
end
 local pos=row:sub(1,caret[2]-1):match("[^%w@]()[%w@]+[^%w@]*$")
caret[2]=pos||1
 return caret
end

function EDITOR:wordRight(caret)
local row=self.Rows[caret[1]]
if caret[2]>#row then
 if caret[1]==#self.Rows then return caret end
 caret={caret[1]+1,1}
row=self.Rows[caret[1]]
if row:sub(1,1)~=" "then return caret end
 end
 local pos=row:match("[^%w@]()[%w@]",caret[2])
caret[2]=pos||(#row+1)
return caret
end

function EDITOR:GetTokenAtPosition(caret)
local column=caret[2]
local line=self.PaintRows[caret[1]]
if line then
 local startindex=1
 for _,data in pairs(line)do
 startindex=startindex+#data[1]
if startindex>=column then return data[3]end
 end
 end
end



function EDITOR:ResetTokenizer(row)
self.line=self.Rows[row]
self.position=0
 self.character=""
self.tokendata=""

self:DoAction("ResetTokenizer",row)
end

function EDITOR:NextCharacter()
if!self.character then return end

 self.tokendata=self.tokendata .. self.character
 self.position=self.position+1

 if self.position<=self.line:len()then
 self.character=self.line:sub(self.position,self.position)
else
 self.character=nil
 end
end

function EDITOR:SkipPattern(pattern)

if!self.character then return nil end
 local startpos,endpos,text=self.line:find(pattern,self.position)

if startpos~=self.position then return nil end
 local buf=self.line:sub(startpos,endpos)
if!text then text=buf end




 self.position=endpos+1
 if self.position<=#self.line then
 self.character=self.line:sub(self.position,self.position)
else
 self.character=nil
 end
 return text
end

function EDITOR:NextPattern(pattern)
if!self.character then return false end
 local startpos,endpos,text=self.line:find(pattern,self.position)

if startpos~=self.position then return false end
 local buf=self.line:sub(startpos,endpos)
if!text then text=buf end

 self.tokendata=self.tokendata .. text


 self.position=endpos+1
 if self.position<=#self.line then
 self.character=self.line:sub(self.position,self.position)
else
 self.character=nil
 end
 return true
end

function EDITOR:GetSyntaxColor(name)
return self.Colors[name]||self:DoAction("GetSyntaxColor",name)
end

function EDITOR:SetSyntaxColors(colors)
for name,color in pairs(colors)do
 self:SetSyntaxColor(name,color)
end
end

function EDITOR:SetSyntaxColor(name,color)
if self.Colors[name]then
 self.Colors[name]=color
 else
 return self:DoAction("SetSyntaxColor",name,color)
end
end

function EDITOR:SyntaxColorLine(row)
return self:DoAction("SyntaxColorLine",row)
end


vgui.Register("Expression2Editor",EDITOR,"Panel")

concommand.Add("wire_expression2_reloadeditor",function(ply,command,args)
local code=wire_expression2_editor&&wire_expression2_editor:GetCode()
wire_expression2_editor=nil
 ZCPU_Editor=nil
 ZGPU_Editor=nil
 include("wire/client/text_editor/texteditor.lua")
include("wire/client/text_editor/wire_expression2_editor.lua")
initE2Editor()
if code then wire_expression2_editor:SetCode(code)end
end)
