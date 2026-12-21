-- oink.industries
-- lua source: addons/starfallex/lua/starfall/editor/themes.lua




SF.Editor.Themes={}

include("xml.lua")

SF.Editor.Themes.Themes={}
SF.Editor.Themes.CurrentTheme=nil
SF.Editor.Themes.ThemeConVar=CreateClientConVar("sf_editor_theme","default",true,false)
SF.Editor.Themes.DebugOutput=false

local themeformat_version=1
SF.Editor.Themes.Version=themeformat_version

local function debugPrint(...)
if!SF.Editor.Themes.DebugOutput then return end
 local args={...}
args[1]="[TextMate Debug]"..args[1]
return print(string.format(...))
end

function SF.Editor.Themes.Load()
if!file.Exists("sf_themes.txt","DATA")then
 SF.Editor.Themes.SwitchTheme("default")
return
 end



 local contents=file.Read("sf_themes.txt")
local result=util.JSONToTable(contents)

if!result then
 print("A problem occurred during parsing sf_themes.txt, the file will be renamed to sf_themes_old.txt")
file.Write("sf_themes_old.txt",contents)
file.Delete("sf_themes.txt")

SF.Editor.Themes.SwitchTheme("default")

return
 end

 result.default=SF.Editor.Themes.Themes.default
 SF.Editor.Themes.Themes=result



 local conVarTheme=SF.Editor.Themes.ThemeConVar:GetString()
if SF.Editor.Themes.Themes[conVarTheme]then
 SF.Editor.Themes.SwitchTheme(conVarTheme)
else
 SF.Editor.Themes.SwitchTheme("default")
end
end

function SF.Editor.Themes.Save()
file.Write("sf_themes.txt",util.TableToJSON(SF.Editor.Themes.Themes))
end

function SF.Editor.Themes.AddTheme(name,tbl)
tbl.Version=themeformat_version
 SF.Editor.Themes.Themes[name]=tbl

 if name~="default"then
 SF.Editor.Themes.Save()
end
end

function SF.Editor.Themes.RemoveTheme(name)
if name=="default"then
 print("Can't remove the default theme")
return
 end

 if SF.Editor.Themes.ThemeConVar:GetString()==name then
 SF.Editor.Themes.SwitchTheme("default")
end

 SF.Editor.Themes.Themes[name]=nil

 SF.Editor.Themes.Save()
end

function SF.Editor.Themes.SwitchTheme(name)

local theme=SF.Editor.Themes.Themes[name]

if!theme then
 print("No such theme ".. name)
return
 end
 if theme.Version~=themeformat_version then
 SF.Editor.Themes.SwitchTheme("default")
print("Theme "..name.." isn't compatible with this starfall version, you have to reimport it!")
return
 end
 for k,v in pairs(SF.Editor.Themes.Themes.default)do
 if!theme[k]then
 theme[k]=v
 end
 end

 SF.Editor.Themes.CurrentTheme=theme
 SF.Editor.Themes.ThemeConVar:SetString(name)
if SF.Editor.editor then
 SF.Editor.editor:OnThemeChange(theme)
end
end

local function parseTextMate(text)
local xml=SF.Editor.Themes.CreateXMLParser()
xml:parse(text:Trim())

if!xml._handler.root.children then
 error("No XML tags found.")
end

 local plist=xml._handler.root.children[1]



local function parseDict(dict)
if!dict.children then return{}end

 local tbl={}

for i=1,#dict.children,2 do
 local value=dict.children[i+1]

if value.name=="string"then
 tbl[dict.children[i].value]=value.value
 elseif value.name=="dict"then
 tbl[dict.children[i].value]=parseDict(value)
elseif value.name=="array"then
 tbl[dict.children[i].value]={}

for k,v in pairs(value.children)do
 tbl[dict.children[i].value][#tbl[dict.children[i].value]+1]=parseDict(v)
end
 end
 end

 return tbl
 end


 local parsed=parseDict(plist.children[1])

local tbl={}



tbl.Name=parsed.name||"No name"

local function parseColor(hex)
if!hex then return end
 return Color(tonumber("0x".. hex:sub(2,3)),
tonumber("0x".. hex:sub(4,5)),
tonumber("0x".. hex:sub(6,7)),
#hex>=9&&tonumber("0x".. hex:sub(8,9)))
end

 tbl.background=parseColor(parsed.settings[1].settings.background)
tbl.line_highlight=parseColor(parsed.settings[1].settings.lineHighlight)
tbl.caret=parseColor(parsed.settings[1].settings.caret)
tbl.selection=parseColor(parsed.settings[1].settings.selection)
tbl.notfound={parseColor(parsed.settings[1].settings.foreground),nil,0}
tbl.operator={parseColor(parsed.settings[1].settings.foreground),nil,0}



if parsed.gutterSettings then
 tbl.gutter_foreground=parseColor(parsed.gutterSettings.foreground)
tbl.gutter_background=parseColor(parsed.gutterSettings.background)
tbl.gutter_divider=parseColor(parsed.gutterSettings.divider)
end


 local map={
["Keyword"]={"keyword","storageType"},
["Built-in constant"]={"constant","directive"},
["Constant"]={"constant","directive"},
["Constants"]={"constant","directive"},
["Function name"]={"function","userfunction","method"},
["Function"]={"function","userfunction","method"},
["Library function"]={"function","userfunction","method"},
["String"]={"string"},
["Number"]={"number"},
["Comment"]={"comment"},
["Class name"]={"library"},
["Operators"]={"operator"},
["Storage type"]={"storageType"},
["Variable"]={"identifier"}
}

local newmap={}
for k,v in pairs(map)do
 k=k:gsub("%s",""):lower()
newmap[k]=v
 end
 map=newmap

 PrintTable(parsed.settings)
for k,v in pairs(parsed.settings)do
 local foreground,background,fontStyle=parseColor(v.settings.foreground),parseColor(v.settings.background),v.settings.fontStyle
 fontStyle=fontStyle||"normal"

if fontStyle:lower()=="italic"then fontStyle=1
 elseif fontStyle:lower()=="bold"then fontStyle=1
 else fontStyle=0 end
 if!v.name then continue end
 local names=string.Explode(",",v.name:gsub("%s",""):lower())
for _,name in pairs(names)do
 local token=map[name]
if token then
 debugPrint("Parsing %q as %s",name,table.concat(token,","))
for k,v in pairs(token)do
 tbl[v]={foreground,background,fontStyle}
end
 else
 debugPrint("[TextMate Import] Ignored setting:%q",name)
end
 end
 end

 tbl.operator=tbl.operator||tbl.keyword



 local strId=tbl.Name:Trim():Replace(" ",""):lower()

return tbl,strId
end






function SF.Editor.Themes.ParseTextMate(text)
local ok,themeTable,strId=pcall(parseTextMate,text)

if!ok then
 return nil,nil,themeTable
 end

 return themeTable,strId
end

SF.Editor.Themes.AddTheme("default",{
Name="Default Theme",

["background"]=Color(39,40,34),
["line_highlight"]=Color(39,40,34),

["gutter_foreground"]=Color(143,144,138),
["gutter_background"]=Color(47,49,41),
["gutter_divider"]=Color(47,49,41),

["caret"]=Color(240,240,240),
["selection"]=Color(73,72,62),

["word_highlight"]=Color(30,150,30),


["keyword"]={Color(249,38,114),nil,0},
["storageType"]={Color(249,38,114),nil,0},
["directive"]={Color(230,219,116),nil,0},
["comment"]={Color(117,113,94),nil,1},
["string"]={Color(230,219,116),nil,0},
["number"]={Color(174,129,255),nil,0},
["function"]={Color(137,189,255),nil,0},
["method"]={Color(137,189,255),nil,0},
["library"]={Color(137,189,255),nil,0},
["operator"]={Color(249,38,114),nil,0},
["notfound"]={Color(230,230,230),nil,0},
["bracket"]={Color(230,230,230),nil,0},
["userfunction"]={Color(166,226,42),nil,0},
["constant"]={Color(174,129,255),nil,0},
["identifier"]={Color(230,230,230),nil,0}
})

SF.Editor.Themes.Load()
