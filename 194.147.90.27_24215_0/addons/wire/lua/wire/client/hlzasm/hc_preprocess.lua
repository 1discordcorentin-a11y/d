-- oink.industries
-- lua source: addons/wire/lua/wire/client/hlzasm/hc_preprocess.lua










function HCOMP:LoadFile(filename)
return file.Read("data/"..self.Location.."/"..filename,"GAME")
end


function HCOMP:SaveFile(filename,text)
file.Write(self.Location.."/"..filename,text)
end


local function trimString(str)
return string.gsub(str,"^%s*(.-)%s*$","%1")
end






function HCOMP:ParsePreprocessMacro(lineText,macroPosition)

local macroLine=trimString(lineText)


local macroNameEnd=(string.find(macroLine," ")||0)
local macroName=trimString(string.sub(macroLine,2,macroNameEnd-1))
local macroParameters=trimString(string.sub(macroLine,macroNameEnd+1))


if self.SkipToEndIf then
 if macroName=="else"then
 if self.EndIfsToSkip==0 then
 self.SkipToEndIf=false
 return self:ParsePreprocessMacro(lineText,macroPosition)
end
 end
 if macroName=="endif"then
 if self.EndIfsToSkip>0 then
 self.EndIfsToSkip=self.EndIfsToSkip - 1
 else
 self.SkipToEndIf=false
 return self:ParsePreprocessMacro(lineText,macroPosition)
end
 end
 if macroName=="ifdef"||macroName=="ifndef"then
 self.EndIfsToSkip=self.EndIfsToSkip+1
 end
 local InComment=false

 while self:getChar()~=""do
 if self:getChar()=='/'&&!InComment then
 self:nextChar()
if self:getChar()=='*'then
 self:nextChar()
InComment=true
 end
 if self:getChar()=='*'then
 self:nextChar()
if self:getChar()=='/'then
 self:nextChar()
InComment=false
 end
 end
 end
 if(self.Code[1].Col==1)&&(self:getChar()=="#")&&!InComment then
 self.Code[1].NextCharPos=self.Code[1].NextCharPos - 1
 break
 end
 self:nextChar()
end
 return
 end

 if macroName=="pragma"then
 local pragmaName=string.lower(trimString(string.sub(macroParameters,1,(string.find(macroParameters," ")||0)-1)))
local pragmaCommand=trimString(string.sub(macroParameters,(string.find(macroParameters," ")||0)+1))

if pragmaName=="set"then
 local entryName=trimString(string.sub(pragmaCommand,1,(string.find(pragmaCommand," ")||0)-1))
local entryValue=trimString(string.sub(pragmaCommand,(string.find(pragmaCommand," ")||0)+1))

if entryValue=="true"then
 self.Settings[entryName]=true
 elseif entryValue=="false"then
 self.Settings[entryName]=false
 else
 self.Settings[entryName]=tonumber(entryValue)||entryValue
 end
 elseif pragmaName=="language"then
 if string.lower(pragmaCommand)=="hlzasm"then self.Settings.CurrentLanguage="HLZASM"end
 if string.lower(pragmaCommand)=="zasm"then self.Settings.CurrentLanguage="ZASM"end
 elseif pragmaName=="crt"then
 local crtFilename="lib\\"..string.lower(pragmaCommand).."\\init.txt"
local fileText=self:LoadFile(crtFilename)
if fileText then
 table.insert(self.Code,1,{Text=fileText,Line=1,Col=1,File=crtFilename,ParentFile=macroPosition.File,NextCharPos=1})
else
 self:Error("Unable to include CRT library "..pragmaCommand,
macroPosition.Line,macroPosition.Col,macroPosition.File)
end

 self.Defines[string.upper(pragmaCommand)]=""
table.insert(self.SearchPaths,"lib\\"..string.lower(pragmaCommand))
elseif pragmaName=="cpuname"then
 CPULib.CPUName=pragmaCommand
 elseif pragmaName=="searchpath"then
 table.insert(self.SearchPaths,pragmaCommand)
elseif pragmaName=="silence"||pragmaName=="mute"then
 if pragmaCommand=="self"then
 self.SilencedFiles[macroPosition.File]={Silenced=true,FromParent=false}
elseif pragmaCommand=="includes"||pragmaCommand=="other"then
 self.SilencedParents[macroPosition.File]=true
 end
 elseif pragmaName=="allow"||pragmaName=="zap"then
 if!self.Settings.AutoBusyRegisters then
 self.Settings.AutoBusyRegisters=true
 end
 local StartRegister,EndRegister=string.match(macroParameters,"([^,%s]+)%s*,%s*([^,%s]+)")
if StartRegister==nil then
 self:Error("Missing register range argument",
macroPosition.Line,macroPosition.Col,macroPosition.File)
end
 local StartInd,EndInd=-1,-1
 for ind,reg in ipairs(self.RegisterName)do
 if reg==StartRegister then
 StartInd=ind
 end
 if reg==EndRegister then
 EndInd=ind
 break
 end
 end
 if StartInd~=-1&&EndInd~=-1 then
 table.insert(self.Settings.AutoBusyRegisterRanges,{false,StartInd,EndInd})
else
 self:Error(StartRegister .. " to ".. EndRegister .. " is an invalid range!",
macroPosition.Line,macroPosition.Col,macroPosition.File)
end
 elseif pragmaName=="disallow"||pragmaName=="preserve"then
 if!self.Settings.AutoBusyRegisters then
 self.Settings.AutoBusyRegisters=true
 end
 local StartRegister,EndRegister=string.match(macroParameters,"([^,%s]+)%s*,%s*([^,%s]+)")
if StartRegister==nil then
 self:Error("Missing register range argument",
macroPosition.Line,macroPosition.Col,macroPosition.File)
end
 local StartInd,EndInd=-1,-1
 for ind,reg in ipairs(self.RegisterName)do
 if reg==StartRegister then
 StartInd=ind
 end
 if reg==EndRegister then
 EndInd=ind
 break
 end
 end
 if StartInd~=-1&&EndInd~=-1 then
 table.insert(self.Settings.AutoBusyRegisterRanges,{true,StartInd,EndInd})
else
 self:Error(StartRegister .. " to ".. EndRegister .. " is an invalid range!",
macroPosition.Line,macroPosition.Col,macroPosition.File)
end
 end
 elseif macroName=="define"then
 local defineName=trimString(string.sub(macroParameters,1,(string.find(macroParameters," ")||0)-1))
local defineValue=string.sub(macroParameters,(string.find(macroParameters," ")||0)+1)
if tonumber(defineName)then
 self:Error("Bad idea to redefine numbers",
macroPosition.Line,macroPosition.Col,macroPosition.File)
end
 self.Defines[defineName]=defineValue
 elseif macroName=="undef"then
 local defineName=trimString(string.sub(macroParameters,1,(string.find(macroParameters," ")||0)-1))
if tonumber(defineName)then
 self:Error("Bad idea to undefine numbers",
macroPosition.Line,macroPosition.Col,macroPosition.File)
end
 self.Defines[defineName]=nil
 elseif macroName=="ifdef"then
 local defineName=trimString(string.sub(macroParameters,1,(string.find(macroParameters," ")||0)-1))
if self.Defines[defineName]then
 self.IFDEFLevel[#self.IFDEFLevel+1]=false
 else
 if self.Settings.NewIfDefs then
 self.SkipToEndIf=true
 self.EndIfsToSkip=0
 end
 self.IFDEFLevel[#self.IFDEFLevel+1]=true
 end
 elseif macroName=="ifndef"then
 local defineName=trimString(string.sub(macroParameters,1,(string.find(macroParameters," ")||0)-1))
if!self.Defines[defineName]then
 self.IFDEFLevel[#self.IFDEFLevel+1]=false
 else
 if self.Settings.NewIfDefs then
 self.SkipToEndIf=true
 self.EndIfsToSkip=0
 end
 self.IFDEFLevel[#self.IFDEFLevel+1]=true
 end
 elseif macroName=="else"then
 if#self.IFDEFLevel==0 then
 self:Error("Unexpected #else macro",
macroPosition.Line,macroPosition.Col,macroPosition.File)
end

 self.IFDEFLevel[#self.IFDEFLevel]=!self.IFDEFLevel[#self.IFDEFLevel]
elseif macroName=="endif"then
 if#self.IFDEFLevel==0 then
 self:Error("Unexpected #endif macro",
macroPosition.Line,macroPosition.Col,macroPosition.File)
end

 self.IFDEFLevel[#self.IFDEFLevel]=nil
 elseif(macroName=="include")||
(macroName=="#include##")then
 local symL,symR
 local fileName


 if macroName=="#include##"then
 symL,symR="<",">"
fileName=trimString(string.sub(macroParameters,1,-1))
else
 symL,symR=string.sub(macroParameters,1,1),string.sub(macroParameters,-1,-1)
fileName=trimString(string.sub(macroParameters,2,-2))
end


 local fullFileName
 if(symL=="\"")&&(symR=="\"")then
 fullFileName=self.WorkingDir..fileName
 elseif(symL=="<")&&(symR==">")then
 fullFileName=fileName
 else
 self:Error("Invalid syntax for #include macro (wrong brackets)",
macroPosition.Line,macroPosition.Col,macroPosition.File)
end


 local fileText=self:LoadFile(fullFileName)
if(symL=="<")&&(symR==">")&&(!fileText)then
 for _,searchPath in pairs(self.SearchPaths)do
 if!fileText then
 fileText=self:LoadFile(searchPath.."\\"..fullFileName)
fileName=searchPath.."\\"..fullFileName
 end
 end
 end


 if fileText then
 table.insert(self.Code,1,{Text=fileText,Line=1,Col=1,File=fileName,ParentFile=macroPosition.File,NextCharPos=1})
else
 self:Error("Cannot open file: "..fileName,
macroPosition.Line,macroPosition.Col,macroPosition.File)
end
 else
 self:Error("Invalid macro: #"..macroName,
macroPosition.Line,macroPosition.Col,macroPosition.File)
end
end
