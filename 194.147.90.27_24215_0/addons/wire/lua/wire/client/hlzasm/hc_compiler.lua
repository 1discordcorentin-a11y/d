-- oink.industries
-- lua source: addons/wire/lua/wire/client/hlzasm/hc_compiler.lua





















HCOMP={}






include("wire/client/hlzasm/hc_opcodes.lua")
include("wire/client/hlzasm/hc_expression.lua")
include("wire/client/hlzasm/hc_preprocess.lua")
include("wire/client/hlzasm/hc_syntax.lua")
include("wire/client/hlzasm/hc_codetree.lua")
include("wire/client/hlzasm/hc_optimize.lua")
include("wire/client/hlzasm/hc_output.lua")
include("wire/client/hlzasm/hc_tokenizer.lua")







function HCOMP:formatPrefix(param1,param2,param3)
local line,col,file
 if param2 then
 line=param1
 col=param2
 file=param3
 elseif param1 then
 if param1.CurrentPosition then
 line=param1.CurrentPosition.Line
 col=param1.CurrentPosition.Col
 file=param1.CurrentPosition.File
 end
 else
 local currentPosition=self:CurrentSourcePosition()
line=currentPosition.Line
 col=currentPosition.Col
 file=currentPosition.File
 end

 if(!file)||(!line)||(!col)then
 error("[global 1:1] Internal error 048")
end


 return "["..file.." "..line..":"..col.."]",file,line,col
end












function HCOMP:Error(msg,param1,param2,param3)
local prefix,file,line,col=self:formatPrefix(param1,param2,param3)
self.ErrorMessage=prefix..": "..msg
 self.ErrorPosition={Line=line,Col=col,File=file}
error(self.ErrorMessage)
end







function HCOMP:Warning(msg,param1,param2,param3)
local prefixstr,file,line,col=self:formatPrefix(param1,param2,param3)
local parent=self:CurrentSourcePosition().ParentFile
 print(prefixstr..": Warning: "..msg)
if self.SilencedFiles[file]then
 if self.SilencedFiles[file].Silenced||self.SilencedParents[parent]then
 return
 end
 elseif self.SilencedParents[parent]then
 return
 end
 local warning={}
warning.trace={start_line=line,start_col=col}
warning.message=msg
 if file~=self.FileName then
 warning.message="(in file: '"..file.."') ".. warning.message
 end
 self.Warnings[#self.Warnings+1]=warning
end





function HCOMP:PrintLine(file,...)
if self.Settings.OutputToFile then
 local ffile=self.Settings[file]||file
 local outputString=""
local argc=select("#",...)
for i=1,argc do
 if i<argc then
 outputString=outputString..select(i,...).."\t"
else
 outputString=outputString..select(i,...)
end
 end
 outputString=outputString.."\n"
self.OutputText[ffile]=(self.OutputText[ffile]||"").. outputString


 if#self.OutputText[ffile]>96000 then
 collectgarbage("step")
end
 else
 print(...)
end
end






function HCOMP:WriteByte(byte,block,negate)

if negate then
 byte=byte*-1
 end

 if self.WriteByteCallback then
 self.WriteByteCallback(self.WriteByteCaller,self.WritePointer,byte)
end

 if!byte then error("[global 1:1] Internal error 108")end


 if block.CurrentPosition then
 local currentPositionKey=block.CurrentPosition.Line..":"..block.CurrentPosition.File
 self.DebugInfo.PositionByPointer[self.WritePointer]=block.CurrentPosition
 if self.DebugInfo.PointersByLine[currentPositionKey]then
 self.DebugInfo.PointersByLine[currentPositionKey][2]=self.WritePointer
 else
 self.DebugInfo.PointersByLine[currentPositionKey]={self.WritePointer,self.WritePointer}
end
 else
 self.DebugInfo.PositionByPointer[self.WritePointer]={Line=0,Col=0,File="undefined"}
end


 if self.Settings.OutputBinaryListing then
 if!self.CurrentBinaryListingLine then
 self.CurrentBinaryListingLine="db "
end
 self.CurrentBinaryListingLine=self.CurrentBinaryListingLine .. byte .. ","
if#self.CurrentBinaryListingLine>60 then
 self:PrintLine("binlist",string.sub(self.CurrentBinaryListingLine,1,#self.CurrentBinaryListingLine-1))
self.CurrentBinaryListingLine=nil
 end
 end
 self.WritePointer=self.WritePointer+1
end








function HCOMP:StartCompile(sourceCode,fileName,writeByteCallback,writeByteCaller)

self.WriteByteCallback=writeByteCallback
 self.WriteByteCaller=writeByteCaller


 local keywordsTable=WireTextEditor.Modes.ZCPU.keywordsTable
 local keywordsTableOriginal=WireTextEditor.Modes.ZCPU.keywordsTableOriginal

 for k,v in pairs(keywordsTable)do
 if keywordsTableOriginal[k]==nil then
 keywordsTable[k]=nil
 end
 end


 self.FileName=string.sub(fileName,string.find(fileName,"\\$")||1)
if string.GetPathFromFilename then
 local filePath=string.GetPathFromFilename(fileName)
self.WorkingDir=string.sub(filePath,(string.find(string.lower(filePath),"chip")||-4)+5)
else
 self.WorkingDir=""
end


 self.Settings={}


self.Settings.CurrentLanguage="HLZASM"
self.Settings.CurrentPlatform="CPU"
self.Settings.MagicValue=-700500
 self.Settings.OptimizeLevel=0


 self.Settings.OutputCodeTree=false
 self.Settings.OutputResolveListing=false
 self.Settings.OutputFinalListing=false
 self.Settings.OutputTokenListing=false
 self.Settings.OutputBinaryListing=false
 self.Settings.OutputDebugListing=false
 self.Settings.OutputToFile=false
 self.Settings.OutputOffsetsInListing=true
 self.Settings.OutputLabelsInListing=true
 self.Settings.GenerateComments=true


 self.Settings.AutoBusyRegisters=false
 self.Settings.AutoBusyRegisterRanges={}
self.Settings.FixedSizeOutput=false
 self.Settings.SeparateDataSegment=false
 self.Settings.GenerateLibrary=false
 self.Settings.AlwaysEnterLeave=false
 self.Settings.NoUnreferencedLeaves=false
 self.Settings.DataSegmentOffset=0

 self.Settings.NewIfDefs=true


 self.SearchPaths={
"lib",
"inc"
}


self.Stage=1
 self.Tokens={}
self.Code={{Text=sourceCode,Line=1,Col=1,File=self.FileName,NextCharPos=1}}


self.Structs={}
self.StructSize={}


self.DebugInfo={}
self.DebugInfo.Labels={}
self.DebugInfo.PositionByPointer={}
self.DebugInfo.PointersByLine={}
self.Warnings={}
self.SilencedFiles={}
self.SilencedParents={}

self.ExportedSymbols={}
self.LabelLookup={}
self.LabelLookupCounter=0


 self.Functions={}

self.CurFunction={}

self.Defines={}
self.Defines["__LINE__"]=0
 self.Defines["__FILE__"]=""
self.IFDEFLevel={}
self.SkipToEndIf=false
 self.EndIfsToSkip=0


 self.OutputText={}
return self.Warnings
end







function HCOMP:Compile()
return self:UnprotectedCompile()






end





function HCOMP:UnprotectedCompile()
if self.Stage==1 then




 local stageResult=self:Tokenize()
if!stageResult then

 if self.Settings.OutputTokenListing then
 for k,v in pairs(self.Tokens)do
 self:PrintLine("toklist",k,self.TOKEN_NAME[v.Type],v.Data,v.Position.File.." "..v.Position.Line..":"..v.Position.Col)
end
 end


 self.Code=nil
 self.SourceCode=nil
 self.Defines=nil


 self.CurrentToken=1


 self.CodeTree={}
self.GlobalLabels={}
self.LabelCounter=0
 self.UserRegisters={}
self.BlockDepth=0
 self.GlobalStringTable={}


self.SpecialLeaf=nil
 self.LocalLabels=nil
 self.StackPointer=nil
 self.TokenData=nil
 self.StringsTable=nil
 self.ParameterPointer=nil
 self.BlockType=nil


 self:SetSpecialLabels()

self.Stage=2
 end
 return true
 elseif self.Stage==2 then




 local stageResult=self:Statement()
if!stageResult then

 self.CurrentLeafIndex=1


 self.GeneratedCode={}
self.Stage=3
 end
 return true
 elseif self.Stage==3 then





 local stageResult=false
 if self.CodeTree[self.CurrentLeafIndex]&&self:StageGenerateLeaf(self.CodeTree[self.CurrentLeafIndex])then
 stageResult=true
 end

 if!stageResult then
 self.CurrentLeafIndex=self.CurrentLeafIndex+1
 if!self.CodeTree[self.CurrentLeafIndex]then
 self.Stage=4
 end
 end
 return true
 elseif self.Stage==4 then




 local stageResult


 if self.Settings.OptimizeLevel==0 then
 stageResult=false
 else
 stageResult=self:OptimizeCode()
end
 if!stageResult then

 self.CurrentBlockIndex=1
 self.Stage=5


 self.PointerOffset=0
 self.WritePointer=0
 self.DataPointer=0
 end
 return true
 elseif self.Stage==5 then





 local stageResult=false
 if self.GeneratedCode[self.CurrentBlockIndex]&&self:Resolve(self.GeneratedCode[self.CurrentBlockIndex])then
 stageResult=true
 end
 if!stageResult then
 self.CurrentBlockIndex=self.CurrentBlockIndex+1
 if!self.GeneratedCode[self.CurrentBlockIndex]then

 self:SetSpecialLabels()


self.CurrentBlockIndex=1
 self.Stage=6


 self.PointerOffset=0
 self.WritePointer=0
 self.DataPointer=0
 end
 end

 return true
 elseif self.Stage==6 then




 local stageResult=false
 if self.GeneratedCode[self.CurrentBlockIndex]&&self:Output(self.GeneratedCode[self.CurrentBlockIndex])then
 stageResult=true
 end
 if!stageResult then
 self.CurrentBlockIndex=self.CurrentBlockIndex+1
 if!self.GeneratedCode[self.CurrentBlockIndex]then
 self.Stage=7


 for labelName,labelData in pairs(self.GlobalLabels)do
 if string.sub(labelName,1,2)~="__"then
 if labelData.DebugAsVector then
 self.DebugInfo.Labels[string.upper(labelData.Name)]={
Vector=labelData.Value,
Size=labelData.DebugAsVector
}
elseif(labelData.Type=="Variable")||(labelData.DebugAsVariable)then
 self.DebugInfo.Labels[string.upper(labelData.Name)]={
Offset=labelData.Value
}
elseif labelData.Type=="Pointer"then
 self.DebugInfo.Labels[string.upper(labelData.Name)]={
Pointer=labelData.Value
}
end
 end
 end


 if self.Settings.OutputBinaryListing then
 if self.CurrentBinaryListingLine then
 self:PrintLine("binlist",string.sub(self.CurrentBinaryListingLine,1,#self.CurrentBinaryListingLine-1))
self.CurrentBinaryListingLine=nil
 end
 end


 if self.Settings.OutputDebugListing then
 self:PrintLine("dbglist","Labels:")
self:PrintLine("dbglist","Name","Offset","Type")
for k,v in pairs(self.DebugInfo.Labels)do
 if v.Offset then self:PrintLine("dbglist",k,v.Offset,"MEMORY")
elseif v.Pointer then self:PrintLine("dbglist",k,v.Pointer,"POINTER")
elseif v.StackOffset then self:PrintLine("dbglist",k,v.StackOffset,"STACK")
end
 end

 self:PrintLine("dbglist","Position by pointer:")
self:PrintLine("dbglist","Pointer","Line","Column","File")
for k,v in pairs(self.DebugInfo.PositionByPointer)do
 self:PrintLine("dbglist",k,v.Line,v.Col,v.File)
end

 self:PrintLine("dbglist","Pointers by line:")
self:PrintLine("dbglist","Line","Start","End")
for k,v in pairs(self.DebugInfo.PointersByLine)do
 self:PrintLine("dbglist",k,v[1],v[2])
end
 end


 if self.Settings.GenerateLibrary then
 if self.DBString then
 self:PrintLine("lib",self.DBString)
self.DBString=nil
 end

 self:PrintLine("lib","")

for symName,symData in pairs(self.ExportedSymbols)do
 local printText="#pragma export "
if symData.FunctionName then
 printText=printText .. string.lower(self.TOKEN_TEXT["TYPE"][2][symData.ReturnType])
printText=printText .. string.rep("*",symData.ReturnPtrLevel)

printText=printText .. " ".. symData.FunctionName .. "("
for varIdx,varData in pairs(symData.Parameters)do
 printText=printText .. string.lower(self.TOKEN_TEXT["TYPE"][2][varData.Type])
printText=printText .. string.rep("*",varData.PtrLevel)
printText=printText .. " ".. varData.Name
 if varIdx<#symData.Parameters then
 printText=printText .. ", "
end
 end
 printText=printText .. ")"
end
 self:PrintLine("lib",printText)
end
 end


 self.LabelLookup=nil
 self.LabelLookupCounter=nil


 for k,v in pairs(self.OutputText)do self:SaveFile(self.WorkingDir..k..".txt",v)end
 end
 end

 return true
 else

 self.Stage=1
 return false
 end
end







function HCOMP:GetLabel(name,declareLocalVariable)
local trueName=string.upper(name)



if declareLocalVariable then
 if self.LocalLabels[trueName]then
 return self.LocalLabels[trueName],!self.LocalLabels[trueName].Defined
 else
 self.LocalLabels[trueName]={
Type="Unknown",
Name=name,
Position=self:CurrentSourcePosition(),
}
return self.LocalLabels[trueName],true
 end
 else

 if self.LocalLabels&&self.LocalLabels[trueName]then
 return self.LocalLabels[trueName],!self.LocalLabels[trueName].Defined
 elseif self.GlobalLabels[trueName]then
 local wasReferenced=self.GlobalLabels[trueName].Referenced
 self.GlobalLabels[trueName].Referenced=true
 return self.GlobalLabels[trueName],!self.GlobalLabels[trueName].Defined,wasReferenced
 else
 self.GlobalLabels[trueName]={
Type="Unknown",
Name=name,
Position=self:CurrentSourcePosition(),
Referenced=true,
}
return self.GlobalLabels[trueName],true,false
 end
 end
end




function HCOMP:DefineLabel(name,declareLocalVariable)
local label,isNew,wasReferenced=self:GetLabel(name,declareLocalVariable)
if!isNew then
 if label.Position then
 self:Error("Variable redefined: \""..name.."\", previously defined at "..
 self:formatPrefix(label.Position.Line,label.Position.Col,label.Position.File))
else
 self:Error("Variable redefined: \""..name.."\"")
end
 end


 label.Referenced=false||wasReferenced
 return label
end




function HCOMP:RedefineLabel(oldName,newName)
local label=self:GetLabel(oldName)
self.GlobalLabels[string.upper(label.Name)]=nil

 label.Name=newName
 local prevLabel=self.GlobalLabels[string.upper(label.Name)]
if prevLabel then
 if prevLabel.Position then
 self:Error("Variable redefined: \""..newName.."\", previously defined at "..
 self:formatPrefix(prevLabel.Position.Line,prevLabel.Position.Col,prevLabel.Position.File))
else
 self:Error("Variable redefined: \""..newName.."\"")
end
 else
 self.GlobalLabels[string.upper(label.Name)]=label
 end
end





function HCOMP:GetTempLabel()
local labelName="__"..self.LabelCounter
 self.GlobalLabels[labelName]={
Type="Unknown",
Name=labelName,
}

self.LabelCounter=self.LabelCounter+1
 return self.GlobalLabels[labelName]
end





function HCOMP:SetLabel(name,value)
local label=self:GetLabel(name)
label.Type="Pointer"
label.Value=value
end





function HCOMP:SetSpecialLabels()

self:DefineLabel("__PTR__").Type="Pointer"
self:SetLabel("programsize",self.WritePointer)
self:SetLabel("__PROGRAMSIZE__",self.WritePointer)
self:SetLabel("__DATE_YEAR__",tonumber(os.date("%Y")))
self:SetLabel("__DATE_MONTH__",tonumber(os.date("%m")))
self:SetLabel("__DATE_DAY__",tonumber(os.date("%d")))
self:SetLabel("__DATE_HOUR__",tonumber(os.date("%H")))
self:SetLabel("__DATE_MINUTE__",tonumber(os.date("%M")))
self:SetLabel("__DATE_SECOND__",tonumber(os.date("%S")))

if string.match(self.Settings.CurrentPlatform,"GPU$")then
 self:SetLabel("regClk",65535)
self:SetLabel("regReset",65534)
self:SetLabel("regHWClear",65533)
self:SetLabel("regVertexMode",65532)
self:SetLabel("regHalt",65531)
self:SetLabel("regRAMReset",65530)
self:SetLabel("regAsyncReset",65529)
self:SetLabel("regAsyncClk",65528)
self:SetLabel("regAsyncFreq",65527)
self:SetLabel("regIndex",65526)

self:SetLabel("regHScale",65525)
self:SetLabel("regVScale",65524)
self:SetLabel("regHWScale",65523)
self:SetLabel("regRotation",65522)
self:SetLabel("regTexSize",65521)
self:SetLabel("regTexDataPtr",65520)
self:SetLabel("regTexDataSz",65519)
self:SetLabel("regRasterQ",65518)
self:SetLabel("regTexBuffer",65517)


self:SetLabel("regWidth",65515)
self:SetLabel("regHeight",65514)
self:SetLabel("regRatio",65513)
self:SetLabel("regParamList",65512)

self:SetLabel("regCursorX",65505)
self:SetLabel("regCursorY",65504)
self:SetLabel("regCursor",65503)
self:SetLabel("regCursorButtons",65502)

self:SetLabel("regBrightnessW",65495)
self:SetLabel("regBrightnessR",65494)
self:SetLabel("regBrightnessG",65493)
self:SetLabel("regBrightnessB",65492)
self:SetLabel("regContrastW",65491)
self:SetLabel("regContrastR",65490)
self:SetLabel("regContrastG",65489)
self:SetLabel("regContrastB",65488)

self:SetLabel("regCircleQuality",65485)
self:SetLabel("regOffsetX",65484)
self:SetLabel("regOffsetY",65483)
self:SetLabel("regRotation",65482)
self:SetLabel("regScale",65481)
self:SetLabel("regCenterX",65480)
self:SetLabel("regCenterY",65479)
self:SetLabel("regCircleStart",65478)
self:SetLabel("regCircleEnd",65477)
self:SetLabel("regLineWidth",65476)
self:SetLabel("regScaleX",65475)
self:SetLabel("regScaleY",65474)
self:SetLabel("regFontAlign",65473)
self:SetLabel("regFontHalign",65473)
self:SetLabel("regZOffset",65472)
self:SetLabel("regFontValign",65471)
self:SetLabel("regCullDistance",65470)
self:SetLabel("regCullMode",65469)
self:SetLabel("regLightMode",65468)
self:SetLabel("regVertexArray",65467)
self:SetLabel("regTexRotation",65466)
self:SetLabel("regTexScale",65465)
self:SetLabel("regTexCenterU",65464)
self:SetLabel("regTexCenterV",65463)
self:SetLabel("regTexOffsetU",65462)
self:SetLabel("regTexOffsetV",65461)
end
end






function HCOMP:IntegerToBinary(n)

n=math.floor(n||0)
if n<0 then
 local bits=self:IntegerToBinary(2^48+n)
bits[48-1]=1
 return bits
 end


 local bits={}
local cnt=0
 while(n>0)&&(cnt<48)do
 local bit=n%2
 bits[cnt]=bit

 n=(n-bit)/2
 cnt=cnt+1
 end


 while cnt<48 do
 bits[cnt]=0
 cnt=cnt+1
 end

 return bits
end






function HCOMP:BinaryToInteger(bits)
local n=#bits
 local result=0


 for i=0,48-2 do
 result=result+(bits[i]||0)*(2^i)
end


 if bits[48-1]==1 then
 return -2^(48-1)+result
 else
 return result
 end
end






function HCOMP:BinaryOr(m,n)
local bits_m=self:IntegerToBinary(m)
local bits_n=self:IntegerToBinary(n)
local bits={}

for i=0,48-1 do
 bits[i]=math.min(1,bits_m[i]+bits_n[i])
end

 return self:BinaryToInteger(bits)
end






function HCOMP:BinaryAnd(m,n)
local bits_m=self:IntegerToBinary(m)
local bits_n=self:IntegerToBinary(n)
local bits={}

for i=0,48-1 do
 bits[i]=bits_m[i]*bits_n[i]
end

 return self:BinaryToInteger(bits)
end






function HCOMP:BinaryNot(n)
local bits_n=self:IntegerToBinary(n)
local bits={}

for i=0,48-1 do
 bits[i]=1-bits_n[i]
end
 return self:BinaryToInteger(bits)
end






function HCOMP:BinaryXor(m,n)
local bits_m=self:IntegerToBinary(m)
local bits_n=self:IntegerToBinary(n)
local bits={}

for i=0,48-1 do
 bits[i]=(bits_m[i]+bits_n[i])%2
 end

 return self:BinaryToInteger(bits)
end






function HCOMP:BinarySHR(n,cnt)
local bits_n=self:IntegerToBinary(n)
local bits={}

local rslt=#bits_n
 for i=0,48-cnt-1 do
 bits[i]=bits_n[i+cnt]
end
 for i=48-cnt,rslt-1 do
 bits[i]=0
 end

 return self:BinaryToInteger(bits)
end






function HCOMP:BinarySHL(n,cnt)
local bits_n=self:IntegerToBinary(n)
local bits={}

for i=cnt,48-1 do
 bits[i]=bits_n[i-cnt]
end
 for i=0,cnt-1 do
 bits[i]=0
 end

 return self:BinaryToInteger(bits)
end
