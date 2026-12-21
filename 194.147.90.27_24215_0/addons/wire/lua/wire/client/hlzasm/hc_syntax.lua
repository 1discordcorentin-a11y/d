-- oink.industries
-- lua source: addons/wire/lua/wire/client/hlzasm/hc_syntax.lua








local VectorSyntax={
FLOAT={{}},
SCALAR={{}},
VECTOR1F={{"x"}},
VECTOR2F={{"x"},{"y"}},
VECTOR3F={{"x"},{"y"},{"z"}},
VECTOR4F={{"x"},{"y"},{"z"},{"w"}},
VEC1F={{"x"}},
VEC2F={{"x"},{"y"}},
VEC3F={{"x"},{"y"},{"z"}},
VEC4F={{"x"},{"y"},{"z"},{"w"}},
UV={{"x","u"},{"y","v"}},
COLOR={{"x","r"},{"y","g"},{"z","b"},{"w","a"}},
MATRIX={},
}
for i=0,15 do VectorSyntax.MATRIX[i+1]={tostring(i)}end






function HCOMP:Opcode()local TOKEN,TOKENSET=self.TOKEN,self.TOKENSET
 local opcodeName=self.TokenData
 local opcodeNo=self.OpcodeNumber[self.TokenData]
local operandCount=self.OperandCount[opcodeNo]

if self.OpcodeObsolete[opcodeName]then
 self:Warning("Instruction \""..opcodeName.."\" is obsolete")
end
 if self.OpcodeOld[opcodeName]then
 self:Warning("Mnemonic \""..opcodeName.."\" is an old mnemonic for this instruction. Please use the newer mnemonic \""..self.OpcodeOld[opcodeName].."\".")
end


 local opcodeLeaf=self:NewLeaf()
opcodeLeaf.Opcode=opcodeName
 opcodeLeaf.ExplictAssign=true


 for i=1,operandCount do
 local segmentOffset,constantValue,expressionLeaf
 local isMemoryReference,useSpecialMemorySyntax


 if self:MatchToken(TOKEN.LSUBSCR)then
 isMemoryReference=true
 useSpecialMemorySyntax=true
 end


 if((self:PeekToken()==TOKEN.SEGMENT)||(self:PeekToken()==TOKEN.REGISTER))&&
((self:PeekToken(1)==TOKEN.DCOLON)||
(useSpecialMemorySyntax&&(self:PeekToken(1)==TOKEN.PLUS)))then
 if self:MatchToken(TOKEN.SEGMENT)then

 segmentOffset=self.TokenData
 elseif self:MatchToken(TOKEN.REGISTER)then
 if self.TokenData>=96 then
 segmentOffset=17+self.TokenData - 96
 else
 segmentOffset=self.TokenData+8
 end
 end

 if useSpecialMemorySyntax then
 if!self:MatchToken(TOKEN.DCOLON)then self:ExpectToken(TOKEN.PLUS)end
 else
 self:ExpectToken(TOKEN.DCOLON)
end
 end


 if!useSpecialMemorySyntax then
 if self:MatchToken(TOKEN.HASH)then isMemoryReference=true end
 end


 local c,v,e=self:ConstantExpression()
if c then
 if v
 then constantValue=v
 else constantValue=e
 end
 else
 expressionLeaf=self:Expression()
if expressionLeaf.Opcode then
 self:Warning("Using complex expression as operand: might corrupt user register")
end

 end


 if self:MatchToken(TOKEN.DCOLON)then
 if(!segmentOffset)&&
((self:PeekToken()==TOKEN.SEGMENT)||(self:PeekToken()==TOKEN.REGISTER))then
 if self:MatchToken(TOKEN.SEGMENT)then

 segmentOffset=self.TokenData
 elseif self:MatchToken(TOKEN.REGISTER)then
 if self.TokenData>=96 then
 segmentOffset=17+self.TokenData - 96
 else
 segmentOffset=self.TokenData+8
 end
 end
 else
 self:Error("Invalid segment offset syntax")
end
 end


 if useSpecialMemorySyntax then
 self:ExpectToken(TOKEN.RSUBSCR)
end


 if isMemoryReference then
 if expressionLeaf then
 if expressionLeaf.Register then
 opcodeLeaf.Operands[i]={MemoryRegister=expressionLeaf.Register,Segment=segmentOffset}
else
 opcodeLeaf.Operands[i]={MemoryPointer=expressionLeaf,Segment=segmentOffset}
end
 else
 opcodeLeaf.Operands[i]={MemoryPointer=constantValue,Segment=segmentOffset}
end
 else
 if expressionLeaf then
 if expressionLeaf.Register then
 if(expressionLeaf.Register>=16)&&(expressionLeaf.Register<=23)&&segmentOffset then

 local register=expressionLeaf.Register
 local segment=segmentOffset


 if(segment>=1)&&(segment<=8)then expressionLeaf.Register=segment+15 end
 if(segment>=9)&&(segment<=16)then expressionLeaf.Register=segment - 8 end


 if(register>=1)&&(register<=8)then segmentOffset=register+8 end
 if(register>=16)&&(register<=23)then segmentOffset=register - 15 end
 end
 opcodeLeaf.Operands[i]={Register=expressionLeaf.Register,Segment=segmentOffset}
else
 if segmentOffset then
 opcodeLeaf.Operands[i]=self:NewLeaf()
opcodeLeaf.Operands[i].Opcode="add"
opcodeLeaf.Operands[i].Operands[1]={Register=segmentOffset+15}
opcodeLeaf.Operands[i].Operands[2]=expressionLeaf
 else
 opcodeLeaf.Operands[i]=expressionLeaf
 end
 end
 else
 opcodeLeaf.Operands[i]={Constant=constantValue,Segment=segmentOffset}
end
 end


 if expressionLeaf then
 opcodeLeaf.Operands[i].PreviousLeaf=expressionLeaf.PreviousLeaf
 end


 if i<operandCount then
 self:ExpectToken(TOKEN.COMMA)
else
 if self:MatchToken(TOKEN.COMMA)then
 self:Error("Invalid operand count")
end
 end
 end


 if self.BusyRegisters then
 if opcodeLeaf.Operands[1]&&opcodeLeaf.Operands[1].Register&&
(self.BusyRegisters[opcodeLeaf.Operands[1].Register]==false)&&
(self.BlockDepth>0)then
 self:Warning("Warning: using an unpreserved register")
end

 if opcodeLeaf.Operands[1]&&opcodeLeaf.Operands[1].MemoryRegister&&
(self.BusyRegisters[opcodeLeaf.Operands[1].MemoryRegister]==false)&&
(self.BlockDepth>0)then
 self:Warning("Warning: using an unpreserved register")
end
 end


 self:AddLeafToTail(opcodeLeaf)
self:MatchToken(TOKEN.COLON)
return true
end




function HCOMP:BlockStart(blockType)
if self.BlockDepth==0 then

 self.HeadLeaf=self:NewLeaf()
self.HeadLeaf.Opcode="enter"
self.HeadLeaf.Operands[1]={Constant=self.Settings.MagicValue}
self:AddLeafToTail(self.HeadLeaf)

self.LocalLabels={}
self.StackPointer=0
 if self.GenerateInlineFunction then
 self.ParameterPointer=0
 else
 self.ParameterPointer=1
 end

 self.StringsTable={}

self.BlockType={}
self.SpecialLeaf={}


self.BusyRegisters={false,false,false,false,false,false,true,true}
self.RegisterIdentities={}
for i=#self.BusyRegisters,128 do
 self.BusyRegisters[i]=true
 end
 if self.Settings.AutoBusyRegisters then
 for _,range in ipairs(self.Settings.AutoBusyRegisterRanges)do
 for i=range[2],range[3]do
 if self.RegisterName[i]~='N/A'then
 self.BusyRegisters[i]=range[1]
end
 end
 end
 end
 end


 local breakLeaf=self:NewLeaf()
breakLeaf.Opcode="LABEL"
breakLeaf.Label=self:GetTempLabel()
breakLeaf.Label.Type="Pointer"
breakLeaf.Label.Leaf=breakLeaf


 local continueLeaf=self:NewLeaf()
continueLeaf.Opcode="LABEL"
continueLeaf.Label=self:GetTempLabel()
continueLeaf.Label.Type="Pointer"
continueLeaf.Label.Leaf=continueLeaf
 self:AddLeafToTail(continueLeaf)


if(blockType=="WHILE")||
(blockType=="DO")then
 self.CurrentStepLeaf=nil
 end

 self.SpecialLeaf[#self.SpecialLeaf+1]={
Break=breakLeaf,
Continue=continueLeaf,
JumpBack=self:NewLeaf(),
Step=self.CurrentStepLeaf,
}

if(blockType=="FOR")||
(blockType=="WHILE")||
(blockType=="DO")then
 self.CurrentContinueLeaf=self.SpecialLeaf[#self.SpecialLeaf].Continue
 self.CurrentBreakLeaf=self.SpecialLeaf[#self.SpecialLeaf].Break
 end


 table.insert(self.BlockType,blockType||"FUNCTION")
self.BlockDepth=self.BlockDepth+1
end




function HCOMP:BlockEnd()

local endPreviousBlock=self.SpecialLeaf[#self.SpecialLeaf].EndPreviousBlock


 if self.SpecialLeaf[#self.SpecialLeaf].JumpBack.Opcode~="INVALID"then
 self.SpecialLeaf[#self.SpecialLeaf].JumpBack.CurrentPosition=self:CurrentSourcePosition()
self:AddLeafToTail(self.SpecialLeaf[#self.SpecialLeaf].JumpBack)
end


 self.SpecialLeaf[#self.SpecialLeaf].Break.CurrentPosition=self:CurrentSourcePosition()
self:AddLeafToTail(self.SpecialLeaf[#self.SpecialLeaf].Break)


if self.CurrentContinueLeaf==self.SpecialLeaf[#self.SpecialLeaf].Continue then
 if self.SpecialLeaf[#self.SpecialLeaf-1]then
 self.CurrentContinueLeaf=self.SpecialLeaf[#self.SpecialLeaf-1].Continue
 self.CurrentBreakLeaf=self.SpecialLeaf[#self.SpecialLeaf-1].Break
 self.CurrentStepLeaf=self.SpecialLeaf[#self.SpecialLeaf-1].Step
 else
 self.CurrentContinueLeaf=nil
 self.CurrentBreakLeaf=nil
 self.CurrentStepLeaf=nil
 end
 end


 self.SpecialLeaf[#self.SpecialLeaf]=nil


 local blockType=self.BlockType[#self.BlockType]
self.BlockType[#self.BlockType]=nil

 self.BlockDepth=self.BlockDepth - 1
 if self.BlockDepth==0 then

 self.HeadLeaf.Operands[1].Constant=-self.StackPointer
 if(self.StackPointer==0)&&
(self.ParameterPointer==0)&&
(!self.Settings.AlwaysEnterLeave)then self.HeadLeaf.Opcode="DATA"end


 local leaveLeaf=self:NewLeaf()
leaveLeaf.Opcode="leave"
if(self.StackPointer~=0)||
(self.ParameterPointer~=0)||
(self.Settings.AlwaysEnterLeave)then
 self:AddLeafToTail(leaveLeaf)
end


 if blockType=="FUNCTION"then
 if!self.GenerateInlineFunction then
 local retLeaf=self:NewLeaf()
retLeaf.Opcode="ret"
self:AddLeafToTail(retLeaf)
end
 end


 for string,leaf in pairs(self.StringsTable)do
 self:AddLeafToTail(leaf)
end
 self.StringsTable=nil


 for labelName,labelData in pairs(self.LocalLabels)do
 self.DebugInfo.Labels["local."..labelName]={StackOffset=labelData.StackOffset}
end

 self.LocalLabels=nil
 self.StackPointer=nil
 self.ParameterPointer=nil

 self.BlockType=nil
 self.SpecialLeaf=nil


 self.BusyRegisters=nil


 if self.GenerateInlineFunction then
 self.Functions[self.GenerateInlineFunction].InlineCode=self.InlineFunctionCode
 self.GenerateInlineFunction=nil
 self.InlineFunctionCode=nil
 end


 self.CurrentParentLabel=nil
 end


 if endPreviousBlock then
 self:BlockEnd()
end
end




function HCOMP:ParseElse(parentBlockExists)

local jumpLeaf=self:NewLeaf()
jumpLeaf.Opcode="jmp"
self:AddLeafToTail(jumpLeaf)


local jumpOverLabelLeaf=self:NewLeaf()
local jumpOverLabel=self:GetTempLabel()
jumpOverLabelLeaf.Opcode="LABEL"
jumpOverLabel.Type="Pointer"
jumpOverLabel.Leaf=jumpOverLabelLeaf
 jumpOverLabelLeaf.Label=jumpOverLabel
 self:AddLeafToTail(jumpOverLabelLeaf)

if parentBlockExists&&self.SpecialLeaf[#self.SpecialLeaf].ConditionalBreak then
 self:AddLeafToTail(self.SpecialLeaf[#self.SpecialLeaf].ConditionalBreak)
end


 local needBlock=self:MatchToken(self.TOKEN.LBRACKET)
self:BlockStart("ELSE")


jumpLeaf.Operands[1]={PointerToLabel=self.SpecialLeaf[#self.SpecialLeaf].Break.Label}

if needBlock then

 self.SpecialLeaf[#self.SpecialLeaf].EndPreviousBlock=parentBlockExists
 else

 local previousBlockDepth=#self.BlockType
 self:Statement()


if#self.BlockType==previousBlockDepth then

 self:BlockEnd()


if parentBlockExists then self:BlockEnd()end
 else

 self.SpecialLeaf[#self.SpecialLeaf].EndPreviousBlock=true

 self.SpecialLeaf[#self.SpecialLeaf-1].EndPreviousBlock=parentBlockExists
 end
 end
end



function HCOMP:DeclareRegisterVariable()
if self.BlockDepth>0 then
 for reg=1,#self.BusyRegisters do
 if!self.BusyRegisters[reg]then
 self.BusyRegisters[reg]=true
 return reg
 end
 end
 self:Error("Out of free registers for declaring local variables")
else
 self:Error("Unable to declare a register variable")
end
end




function HCOMP:DefineVariable(isFunctionParam,isForwardDecl,isRegisterDecl,isStructMember)local TOKEN,TOKENSET=self.TOKEN,self.TOKENSET
 local varType,varSize,isStruct
 if self:MatchToken(TOKEN.IDENT)then
 varType=self.TokenData
 varSize=0
 isStruct=true
 WireTextEditor.Modes.ZCPU.keywordsTable[string.upper(varType)]=true
 else
 self:ExpectToken(TOKEN.TYPE)
varType=self.TokenData
 varSize=1
 if varType==5 then varSize=4 end
 end


 local labelsList={}


while true do

 local pointerLevel=0
 while self:MatchToken(TOKEN.TIMES)do pointerLevel=pointerLevel+1 end


 if isStruct then
 if pointerLevel>0
 then varSize=1
 else varSize=self.StructSize[varType]
end
 end


 self:ExpectToken(TOKEN.IDENT)
local varName=self.TokenData


 local arraySize
 while self:MatchToken(TOKEN.LSUBSCR)do
 if self:MatchToken(TOKEN.RSUBSCR)then
 if isFunctionParam then
 pointerLevel=1
 end
 else
 local c,v=self:ConstantExpression(true)
if c then
 if!arraySize then arraySize={}end
 arraySize[#arraySize+1]=v
 else
 self:Error("Array size must be constant")
end

 self:ExpectToken(TOKEN.RSUBSCR)
end
 end


 local bytesArraySize
 if arraySize then
 for k,v in pairs(arraySize)do
 bytesArraySize=(bytesArraySize||0)+v*varSize
 end
 end


 table.insert(labelsList,{Name=varName,Type=varType,PtrLevel=pointerLevel,Size=bytesArraySize||varSize})

if!isStructMember then
 if self:MatchToken(TOKEN.LPAREN)then

 local label
 label=self:DefineLabel(varName)
self:PreviousToken()
self:PreviousToken()
self:PreviousToken()
local ptrlevel=0
 if self:MatchToken(TOKEN.TIMES)then

 self:PreviousToken()
while self:MatchToken(TOKEN.TIMES)do
 ptrlevel=ptrlevel+1
 self:PreviousToken()
self:PreviousToken()
end
 end
 if!self:MatchToken(TOKEN.IDENT)then
 self:MatchToken(TOKEN.TYPE)
end
 local returnType=self.TokenData
 self.CurrentToken=self.CurrentToken+ptrlevel
 self:MatchToken(TOKEN.IDENT)
local funcName=self.TokenData
 self.CurFunction={Name=funcName,ReturnType=returnType,ReturnPtrLevel=ptrlevel}
self:NextToken()
label.Type="Pointer"
label.Defined=true


 self.CurrentParentLabel=label


 label.Leaf=self:NewLeaf()
label.Leaf.Opcode="LABEL"
label.Leaf.Label=label
 self:AddLeafToTail(label.Leaf)


local _,functionVariables=nil,{}

self:BlockStart()
if!self:MatchToken(TOKEN.RPAREN)then
 _,functionVariables=self:DefineVariable(true)
self:ExpectToken(TOKEN.RPAREN)


if self.Settings.GenerateComments then
 for i=1,#functionVariables do
 label.Leaf.Comment=(label.Leaf.Comment||"")..(functionVariables[i].Name)
if i<#functionVariables then label.Leaf.Comment=label.Leaf.Comment..","end
 end
 end
 end


 if isForwardDecl then
 local newName=label.Name.."@"
for i=1,#functionVariables do
 newName=newName..functionVariables[i].Name..functionVariables[i].Type
 if i<#functionVariables then
 newName=newName.."_"
end
 end
 self:RedefineLabel(label.Name,newName)
end


 if self.Settings.GenerateComments then label.Leaf.Comment=varName.."("..(label.Leaf.Comment||"")..")"end
 self:ExpectToken(TOKEN.LBRACKET)
return true,functionVariables,varName,varType,pointerLevel
 else

 local initializerLeaves,initializerValues
 if self:MatchToken(TOKEN.EQUAL)then
 if!self.LocalLabels then
 if self:MatchToken(TOKEN.LBRACKET)then
 if!bytesArraySize then self:Error("Cannot initialize value: not an array")end

 initializerValues={}
while!self:MatchToken(TOKEN.RBRACKET)do
 local c,v=self:ConstantExpression(true)
if!c
 then self:Error("Cannot have expressions in global initializers")
else table.insert(initializerValues,v)
end
 self:MatchToken(TOKEN.COMMA)
end
 else
 if bytesArraySize then self:Error("Cannot initialize value: is an array")end

 local c,v=self:ConstantExpression(true)
if!c then

 self:Error("Cannot have expressions in global initializers")
else
 initializerValues={v}
end
 end
 else
 if self:MatchToken(TOKEN.LBRACKET)then
 if!bytesArraySize then self:Error("Cannot initialize value: not an array")end

 initializerLeaves={}
while!self:MatchToken(TOKEN.RBRACKET)do
 table.insert(initializerLeaves,self:Expression())
self:MatchToken(TOKEN.COMMA)
end

 if#initializerLeaves>256 then
 self:Error("Too much local variable initializers")
end
 else
 if bytesArraySize then self:Error("Cannot initialize value: is an array")end
 initializerLeaves={self:Expression()}
end
 end
 end


 if self.LocalLabels then
 local label=self:DefineLabel(varName,true)

if isRegisterDecl then
 label.Type="Register"
label.Value=self:DeclareRegisterVariable()
self.RegisterIdentities[varName]=label.Value
 if isStruct then self:Error("Cannot hold structure variables in registers - yet")end
 else
 label.Type="Stack"
if isStruct&&(pointerLevel>0)then label.PointerToStruct=true end
 end
 label.Defined=true
 if varType==5 then label.ForceType="vector"end
 if isStruct then label.Struct=varType end


 if bytesArraySize then label.Array=bytesArraySize end

 if!isRegisterDecl then
 if!isFunctionParam then

 self.StackPointer=self.StackPointer -(bytesArraySize||varSize)
label.StackOffset=self.StackPointer
 else

 self.ParameterPointer=self.ParameterPointer+(bytesArraySize||varSize)
label.StackOffset=self.ParameterPointer
 end
 end


 if isRegisterDecl then
 if initializerLeaves then
 local movLeaf=self:NewLeaf()
movLeaf.Opcode="mov"
movLeaf.Operands[1]={Register=label.Value}
movLeaf.Operands[2]=initializerLeaves[1]
movLeaf.ExplictAssign=true
 self:AddLeafToTail(movLeaf)
end
 else
 if initializerLeaves then
 for i=1,#initializerLeaves do
 local movLeaf=self:NewLeaf()
movLeaf.Opcode="mov"
movLeaf.Operands[1]={Stack=label.StackOffset+i-1}
movLeaf.Operands[2]=initializerLeaves[i]
movLeaf.ExplictAssign=true
 self:AddLeafToTail(movLeaf)
end
 for i=#initializerLeaves+1,bytesArraySize||1 do
 local movLeaf=self:NewLeaf()
movLeaf.Opcode="mov"
movLeaf.Operands[1]={Stack=label.StackOffset+i-1}
movLeaf.Operands[2]={Constant=0}
movLeaf.ExplictAssign=true
 self:AddLeafToTail(movLeaf)
end
 end
 end
 else

 local label=self:DefineLabel(varName)

if isRegisterDecl then
 label.Type="Register"
label.Value=self:DeclareRegisterVariable()
self.RegisterIdentities[varName]=label.Value
 else
 label.Type="Variable"
if isStruct&&(pointerLevel>0)then label.PointerToStruct=true end
 end
 label.Defined=true
 if varType==5 then label.ForceType="vector"end
 if isStruct then label.Struct=varType end


 if bytesArraySize then label.Array=bytesArraySize end


 label.Leaf=self:NewLeaf()
label.Leaf.ParentLabel=self.CurrentParentLabel||label
 label.Leaf.Opcode="DATA"
if initializerValues then
 label.Leaf.Data=initializerValues
 label.Leaf.ZeroPadding=(bytesArraySize||varSize)-#initializerValues
 else
 label.Leaf.ZeroPadding=bytesArraySize||varSize
 end
 label.Leaf.Label=label
 self:AddLeafToTail(label.Leaf)
end
 end
 else

 end

 if!self:MatchToken(TOKEN.COMMA)then
 return true,labelsList
 else
 local nextToken,structName=self:PeekToken(0,true)
if(nextToken==TOKEN.IDENT)&&(self.Structs[structName])then
 self:MatchToken(TOKEN.IDENT)
local structData=self.Structs[structName]
varType=self.TokenData
 varSize=0
 isStruct=true
 elseif self:MatchToken(TOKEN.TYPE)then
 varType=self.TokenData
 varSize=1
 if varType==5 then varSize=4 end
 isStruct=false
 end
 end
 end
end




function HCOMP:Statement()local TOKEN,TOKENSET=self.TOKEN,self.TOKENSET

 if self.CurrentToken==1 then
 while!(self:MatchToken(TOKEN.EOF))do
 if self:MatchToken(TOKEN.IDENT)then
 if self:PeekToken()==TOKEN.DCOLON then
 local label=self:DefineLabel(self.TokenData)
label.Type="Pointer"
label.Defined=true
 else
 self:PreviousToken()
end
 end
 self:NextToken()
end
 self.CurrentToken=1
 end



 if self:MatchToken(TOKEN.COLON)then return true end


 if self:MatchToken(TOKEN.EOF)then return false end


 local exportSymbol=self:MatchToken(TOKEN.EXPORT)
local inlineFunction=self:MatchToken(TOKEN.INLINE)
local forwardFunction=self:MatchToken(TOKEN.FORWARD)
local registerValue=self:MatchToken(TOKEN.LREGISTER)

if self:PeekToken()==TOKEN.TYPE then
 if inlineFunction then
 self.GenerateInlineFunction=true
 self.InlineFunctionCode={}
end

 local isDefined,variableList,functionName,returnType,returnPtrLevel=self:DefineVariable(false,forwardFunction,registerValue)
if isDefined then
 if functionName then
 self.Functions[functionName]={
FunctionName=functionName,
Parameters=variableList,
ReturnType=returnType,
ReturnPtrLevel=returnPtrLevel,
}
if exportSymbol then
 self.ExportedSymbols[functionName]=self.Functions[functionName]
end
 if inlineFunction then
 self.GenerateInlineFunction=functionName
 end
 else
 if exportSymbol then
 self:Error("Exporting variables not supported right now by the compiler")
end
 end
 end

 if inlineFunction&&(!functionName)then
 self:Error("Can only inline functions")
end
 if forwardFunction&&(!functionName)then
 self:Error("Can only forward-declare functions")
end
 return isDefined
 end


 local nextToken,structName=self:PeekToken(0,true)
if(nextToken==TOKEN.IDENT)&&(self.Structs[structName])then
 self:DefineVariable()
return true
 end

 if inlineFunction||exportSymbol||forwardFunction||registerValue then
 self:Error("Function definition or symbol definition expected")
end


 if self:MatchToken(TOKEN.PRESERVE)||self:MatchToken(TOKEN.ZAP)then
 local tokenType=self.TokenType
 if self.BlockDepth>0 then
 while self:MatchToken(TOKEN.REGISTER)||self:MatchToken(TOKEN.IDENT)do

 if self:MatchToken(TOKENSET.OPERATORS)then

 self:PreviousToken()
self:PreviousToken()
return self:Statement()
end
 if self.TokenType==TOKEN.IDENT then
 if self.RegisterIdentities[self.TokenData]then
 if tokenType==TOKEN.PRESERVE then
 self:Error("Trying to preserve a register variable")
end
 if self.RegisterIdentities[self.TokenData]==-1 then
 self:Error("Trying to zap variable twice")
end
 self.BusyRegisters[self.RegisterIdentities[self.TokenData]]=tokenType==TOKEN.PRESERVE
 self.RegisterIdentities[self.TokenData]=-1
 if self:MatchToken(TOKEN.MINUS)then
 self:Error("Cannot zap ranges using register variables")
end
 else
 if tokenType==TOKEN.PRESERVE then
 self:Error("Trying to preserve a variable")
end
 self:Error("Trying to zap a non register variable")
end
 end
 if self.TokenType==TOKEN.REGISTER then
 local prevTokenData=self.TokenData
 self.BusyRegisters[self.TokenData]=tokenType==TOKEN.PRESERVE
 if self:MatchToken(TOKEN.MINUS)then
 if self:MatchToken(TOKEN.REGISTER)||self:MatchToken(TOKEN.IDENT)then
 if self.TokenType==TOKEN.IDENT then
 self:Error("Cannot zap ranges using register variables")
end
 if prevTokenData>self.TokenData then
 self:Error("Start of register range is greater than end of register range")
end
 for i=prevTokenData,self.TokenData do
 if self.RegisterName[i]~="N/A"then
 self.BusyRegisters[i]=tokenType==TOKEN.PRESERVE
 end
 end
 else
 self:Error("Invalid register range")
end
 end
 end
 self:MatchToken(TOKEN.COMMA)
end
 self:MatchToken(TOKEN.COLON)
return true
 else
 self:Error("Can only zap/preserve registers inside functions/local blocks")
end
 end


 if self:MatchToken(TOKEN.OPCODE)then return self:Opcode()end


 if self:MatchToken(TOKEN.STRUCT)then
 self:ExpectToken(TOKEN.IDENT)
local structName=self.TokenData


 self.Structs[structName]={}
self.StructSize[structName]=0


 self:ExpectToken(TOKEN.LBRACKET)
while(!self:MatchToken(TOKEN.RBRACKET))&&(!self:MatchToken(TOKEN.EOF))do
 local _,variableList=self:DefineVariable(false,false,false,true)
for _,variableData in ipairs(variableList)do
 variableData.Offset=self.StructSize[structName]
self.Structs[structName][variableData.Name]=variableData
 self.StructSize[structName]=self.StructSize[structName]+variableData.Size
 end
 self:ExpectToken(TOKEN.COLON)
end
 return true
 end


 if self:MatchToken(TOKEN.VECTOR)then
 if self.BlockDepth>0 then
 self:Warning("Defining a vector inside a function block might cause issues")
end


 local vectorType=self.TokenData


 self:ExpectToken(TOKEN.IDENT)
local vectorName=self.TokenData


 local vectorNameLabelLeaf=self:NewLeaf()
vectorNameLabelLeaf.Opcode="LABEL"

local vectorNameLabel=self:DefineLabel(vectorName)
vectorNameLabel.Type="Pointer"
vectorNameLabel.Defined=true
 vectorNameLabel.Leaf=vectorNameLabelLeaf
 vectorNameLabel.DebugAsVector=#VectorSyntax[vectorType]
vectorNameLabelLeaf.Label=vectorNameLabel
 self:AddLeafToTail(vectorNameLabelLeaf)


local vectorLeaves={}
for index,labelNames in pairs(VectorSyntax[vectorType])do

 for labelIndex,labelName in pairs(labelNames)do
 local vectorLabelLeaf=self:NewLeaf()
vectorLabelLeaf.Opcode="LABEL"

local vectorLabel=self:GetLabel(vectorName.."."..labelName)
vectorLabel.Type="Pointer"
vectorLabel.Defined=true
 vectorLabel.Leaf=vectorLabelLeaf
 vectorLabelLeaf.Label=vectorLabel
 self:AddLeafToTail(vectorLabelLeaf)
end


 vectorLeaves[index]=self:NewLeaf()
vectorLeaves[index].Opcode="DATA"
vectorLeaves[index].Data={0}
self:AddLeafToTail(vectorLeaves[index])

if vectorType=="COLOR"then
 vectorLeaves[index].Data={255}
end
 end


 self.MostLikelyConstantExpression=true
 if self:MatchToken(TOKEN.COMMA)then
 for index,labelNames in pairs(VectorSyntax[vectorType])do
 local c,v,e=self:ConstantExpression(false)
if c then
 vectorLeaves[index].Data[1]=v||e
 else
 self:Error("Vector initialization must be constant")
end

 if(index==#VectorSyntax[vectorType])&&self:MatchToken(TOKEN.COMMA)then
 self:Error("Too much values for intialization")
end
 if(index<#VectorSyntax[vectorType])&&(!self:MatchToken(TOKEN.COMMA))then
 return true
 end
 end
 end
 self.MostLikelyConstantExpression=false
 return true
 end


 if self:MatchToken(TOKEN.DATA)then
 local jmpLeaf=self:NewLeaf()
jmpLeaf.Opcode="jmp"
jmpLeaf.Operands[1]={
Constant={{Type=TOKEN.IDENT,Data="_code",Position=self:CurrentSourcePosition()}}
}
self:AddLeafToTail(jmpLeaf)
return true
 end


 if self:MatchToken(TOKEN.CODE)then
 local label=self:DefineLabel("_code")
label.Type="Pointer"

label.Leaf=self:NewLeaf()
label.Leaf.Opcode="LABEL"
label.Leaf.Label=label
 self:AddLeafToTail(label.Leaf)
return true
 end


 if self:MatchToken(TOKEN.ORG)then

 local markerLeaf=self:NewLeaf()
markerLeaf.Opcode="MARKER"

local c,v=self:ConstantExpression(true)
if c then markerLeaf.SetWritePointer=v
 else self:Error("ORG offset must be constant")end

 self:AddLeafToTail(markerLeaf)
return true
 end


 if self:MatchToken(TOKEN.OFFSET)then

 local markerLeaf=self:NewLeaf()
markerLeaf.Opcode="MARKER"

local c,v=self:ConstantExpression(true)
if c then markerLeaf.SetPointerOffset=v
 else self:Error("OFFSET offset must be constant")end

 self:AddLeafToTail(markerLeaf)
return true
 end


 if self:MatchToken(TOKEN.DB)then

 self.IgnoreStringInExpression=true
 self.MostLikelyConstantExpression=true
 local dbLeaf=self:NewLeaf()
dbLeaf.Opcode="DATA"
dbLeaf.Data={}
local c,v,e=self:ConstantExpression(false)
while c||(self:PeekToken()==TOKEN.STRING)do

 if self:MatchToken(TOKEN.STRING)then
 table.insert(dbLeaf.Data,self.TokenData)
else
 table.insert(dbLeaf.Data,v||e)
end


 if self:MatchToken(TOKEN.COMMA)then
 c,v,e=self:ConstantExpression(false)
else
 c=false
 end
 end
 self.IgnoreStringInExpression=false
 self.MostLikelyConstantExpression=false

 self:AddLeafToTail(dbLeaf)
return true
 end


 if self:MatchToken(TOKEN.STRALLOC)then

 self:ExpectToken(TOKEN.IDENT)


local stringNameLabelLeaf=self:NewLeaf()
stringNameLabelLeaf.Opcode="LABEL"

local stringNameLabel=self:DefineLabel(self.TokenData)
stringNameLabel.Type="Pointer"
stringNameLabel.Defined=true
 stringNameLabel.Leaf=stringNameLabelLeaf
 stringNameLabelLeaf.Label=stringNameLabel
 self:AddLeafToTail(stringNameLabelLeaf)
self:ExpectToken(TOKEN.COMMA)

self.IgnoreStringInExpression=true
 self.MostLikelyConstantExpression=true
 local stringLeaf=self:NewLeaf()
stringLeaf.Opcode="DATA"
stringLeaf.Data={}
local c,v,e=self:ConstantExpression(false)
while c||(self:PeekToken()==TOKEN.STRING)do

 if self:MatchToken(TOKEN.STRING)then
 table.insert(stringLeaf.Data,self.TokenData)
else
 table.insert(stringLeaf.Data,v||e)
end


 if self:MatchToken(TOKEN.COMMA)then
 c,v,e=self:ConstantExpression(false)
else
 c=false
 end
 end
 table.insert(stringLeaf.Data,0)
self.IgnoreStringInExpression=false
 self.MostLikelyConstantExpression=false

 self:AddLeafToTail(stringLeaf)
return true
 end


 if self:MatchToken(TOKEN.DEFINE)then

 self:ExpectToken(TOKEN.IDENT)
local defineLabel=self:DefineLabel(self.TokenData)
defineLabel.Type="Pointer"
defineLabel.Defined=true

 self:ExpectToken(TOKEN.COMMA)

self.MostLikelyConstantExpression=true
 local c,v,e=self:ConstantExpression(false)
if c then
 if v then
 defineLabel.Value=v
 else
 defineLabel.Expression=e
 end
 else
 self:Error("Define value must be constant")
end
 self.MostLikelyConstantExpression=false

 return true
 end


 if self:MatchToken(TOKEN.ALLOC)then




 local allocLeaf=self:NewLeaf()
local allocLabel,allocSize,allocValue=nil,1,0
 local expectSize=false
 allocLeaf.Opcode="DATA"


if self:MatchToken(TOKEN.IDENT)then
 allocLabel=self:DefineLabel(self.TokenData)
allocLabel.Type="Pointer"
allocLabel.Defined=true
 allocLabel.DebugAsVariable=true

 allocLabel.Leaf=allocLeaf
 allocLeaf.Label=allocLabel

 if self:MatchToken(TOKEN.COMMA)then expectSize=true end
 end


 self.MostLikelyConstantExpression=true
 if(!allocLabel)||expectSize then
 local c,v=self:ConstantExpression(true)
if c then allocSize=v
 else self:Error("Alloc size must be constant")end
 end

 if allocLabel&&expectSize then
 if self:MatchToken(TOKEN.COMMA)then
 local c,v=self:ConstantExpression(true)
if c then allocValue=v
 else self:Error("Alloc value must be constant")end
 else
 allocValue=allocSize
 allocSize=1
 end
 end
 self.MostLikelyConstantExpression=false


 allocLeaf.ZeroPadding=allocSize
 self:AddLeafToTail(allocLeaf)
return true
 end






 if self:MatchToken(TOKEN.RETURN)&&self.HeadLeaf then
 if!self:MatchToken(TOKEN.COLON)then
 local returnExpression=self:Expression()
local copyLargeVariable=false
 if self.StructSize[self.CurFunction.ReturnType]then
 copyLargeVariable=true
 end
 local returnLeaf=self:NewLeaf()
local preReturnLeaf,postReturnLeaf
 if copyLargeVariable then
 local finalReturnExpression=returnExpression
 returnLeaf.Opcode="mov"
returnLeaf.Operands[1]={Register=1}
if returnExpression.Stack then
 finalReturnExpression={Register=8}
postReturnLeaf=self:NewOpcode("add",returnLeaf.Operands[1],{Constant=returnExpression.Stack})


end
 returnLeaf.Operands[2]=finalReturnExpression
 returnLeaf.ExplictAssign=true
 else
 returnLeaf.Opcode="mov"
returnLeaf.Operands[1]={Register=1}
returnLeaf.Operands[2]=returnExpression
 returnLeaf.ExplictAssign=true
 end
 if preReturnLeaf then
 self:AddLeafToTail(preReturnLeaf)
end
 self:AddLeafToTail(returnLeaf)
if postReturnLeaf then
 self:AddLeafToTail(postReturnLeaf)
end
 end
 self:MatchToken(TOKEN.COLON)












if!self.GenerateInlineFunction then

 local leaveLeaf=self:NewLeaf()
leaveLeaf.Opcode="leave"
if(self.StackPointer~=0)||
(self.ParameterPointer~=0)||
(self.Settings.AlwaysEnterLeave)then
 self:AddLeafToTail(leaveLeaf)
end


 local retLeaf=self:NewLeaf()
retLeaf.Opcode="ret"
self:AddLeafToTail(retLeaf)
end

 return true
 end


 if self:MatchToken(TOKEN.IF)then

 self:ExpectToken(TOKEN.LPAREN)
local firstToken=self.CurrentToken
 self:SaveParserState()
local conditionLeaf=self:Expression()
local conditionText="if ("..self:PrintTokens(self:GetSavedTokens(firstToken))..")"
self:ExpectToken(TOKEN.RPAREN)


local needBlock=self:MatchToken(TOKEN.LBRACKET)
self:BlockStart("IF")


local cmpLeaf=self:NewLeaf()
cmpLeaf.Opcode="cmp"
cmpLeaf.Operands[1]={Constant=0}
cmpLeaf.Operands[2]=conditionLeaf
 cmpLeaf.Comment=conditionText
 self:AddLeafToTail(cmpLeaf)


local conditionalBreakLeaf=self:NewLeaf()
local conditionalBreak=self:GetTempLabel()
conditionalBreakLeaf.Opcode="LABEL"
conditionalBreak.Type="Pointer"
conditionalBreak.Leaf=conditionalBreakLeaf
 conditionalBreakLeaf.Label=conditionalBreak
 self.SpecialLeaf[#self.SpecialLeaf].ConditionalBreak=conditionalBreakLeaf



 local jumpLeaf=self:NewLeaf()
jumpLeaf.Opcode="jge"
jumpLeaf.Operands[1]={PointerToLabel=conditionalBreakLeaf.Label}
self:AddLeafToTail(jumpLeaf)

if!needBlock then

 self:Statement()


self:BlockEnd()


self:AddLeafToTail(conditionalBreakLeaf)


if self:MatchToken(TOKEN.ELSE)then
 self:ParseElse(false)
end



 end

 return true
 end


 if self:MatchToken(TOKEN.WHILE)then
 local returnLabel


 self:ExpectToken(TOKEN.LPAREN)
local firstToken=self.CurrentToken
 self:SaveParserState()
local conditionLeaf=self:Expression()
local conditionText="if ("..self:PrintTokens(self:GetSavedTokens(firstToken))
self:ExpectToken(TOKEN.RPAREN)


local needBlock=self:MatchToken(TOKEN.LBRACKET)
if needBlock then
 self:BlockStart("WHILE")
end

 if!needBlock then

 local returnLabelLeaf=self:NewLeaf()
returnLabel=self:GetTempLabel()
returnLabelLeaf.Opcode="LABEL"
returnLabel.Type="Pointer"
returnLabel.Leaf=returnLabelLeaf
 returnLabelLeaf.Label=returnLabel
 self:AddLeafToTail(returnLabelLeaf)
end


 local cmpLeaf=self:NewLeaf()
cmpLeaf.Opcode="cmp"
cmpLeaf.Operands[1]={Constant=0}
cmpLeaf.Operands[2]=conditionLeaf
 cmpLeaf.Comment=conditionText
 self:AddLeafToTail(cmpLeaf)

if!needBlock then

 local jumpOverLabelLeaf=self:NewLeaf()
local jumpOverLabel=self:GetTempLabel()
jumpOverLabelLeaf.Opcode="LABEL"
jumpOverLabel.Type="Pointer"
jumpOverLabel.Leaf=jumpOverLabelLeaf
 jumpOverLabelLeaf.Label=jumpOverLabel

 local jumpOverLeaf=self:NewLeaf()
jumpOverLeaf.Opcode="jz"
jumpOverLeaf.Operands[1]={PointerToLabel=jumpOverLabel}
self:AddLeafToTail(jumpOverLeaf)


self:Statement()


local jumpBackLeaf=self:NewLeaf()
jumpBackLeaf.Opcode="jmp"
jumpBackLeaf.Operands[1]={PointerToLabel=returnLabel}
self:AddLeafToTail(jumpBackLeaf)


self:AddLeafToTail(jumpOverLabelLeaf)
else

 local jumpOverLeaf=self:NewLeaf()
jumpOverLeaf.Opcode="jz"
jumpOverLeaf.Operands[1]={PointerToLabel=self.SpecialLeaf[#self.SpecialLeaf].Break.Label}
self:AddLeafToTail(jumpOverLeaf)


self.SpecialLeaf[#self.SpecialLeaf].JumpBack.Opcode="jmp"
self.SpecialLeaf[#self.SpecialLeaf].JumpBack.Operands[1]={PointerToLabel=self.SpecialLeaf[#self.SpecialLeaf].Continue.Label}
end

 return true
 end


 if self:MatchToken(TOKEN.FOR)then
 local returnLabel


 self:ExpectToken(TOKEN.LPAREN)
local initLeaf=self:Expression()
initLeaf.Comment="init loop"
self:ExpectToken(TOKEN.COLON)
local conditionLeaf=self:Expression()
conditionLeaf.Comment="condition"
self:ExpectToken(TOKEN.COLON)
local stepLeaf=self:Expression()
stepLeaf.Comment="loop step"
self:ExpectToken(TOKEN.RPAREN)

self:AddLeafToTail(initLeaf)


self.CurrentStepLeaf=stepLeaf


 local needBlock=self:MatchToken(TOKEN.LBRACKET)
if needBlock then
 self:BlockStart("FOR")
end

 if!needBlock then

 local returnLabelLeaf=self:NewLeaf()
returnLabel=self:GetTempLabel()
returnLabelLeaf.Opcode="LABEL"
returnLabel.Type="Pointer"
returnLabel.Leaf=returnLabelLeaf
 returnLabelLeaf.Label=returnLabel
 self:AddLeafToTail(returnLabelLeaf)
end


 local cmpLeaf=self:NewLeaf()
cmpLeaf.Opcode="cmp"
cmpLeaf.Operands[1]={Constant=0}
cmpLeaf.Operands[2]=conditionLeaf
 self:AddLeafToTail(cmpLeaf)

if!needBlock then

 local jumpOverLabelLeaf=self:NewLeaf()
local jumpOverLabel=self:GetTempLabel()
jumpOverLabelLeaf.Opcode="LABEL"
jumpOverLabel.Type="Pointer"
jumpOverLabel.Leaf=jumpOverLabelLeaf
 jumpOverLabelLeaf.Label=jumpOverLabel

 local jumpOverLeaf=self:NewLeaf()
jumpOverLeaf.Opcode="jz"
jumpOverLeaf.Operands[1]={PointerToLabel=jumpOverLabel}
self:AddLeafToTail(jumpOverLeaf)


self:Statement()


local jumpBackLeaf=self:NewLeaf()
jumpBackLeaf.Opcode="jmp"
jumpBackLeaf.Operands[1]={PointerToLabel=returnLabel}
self:AddLeafToTail(stepLeaf)
self:AddLeafToTail(jumpBackLeaf)


self:AddLeafToTail(jumpOverLabelLeaf)
else

 local jumpOverLeaf=self:NewLeaf()
jumpOverLeaf.Opcode="jz"
jumpOverLeaf.Operands[1]={PointerToLabel=self.SpecialLeaf[#self.SpecialLeaf].Break.Label}
self:AddLeafToTail(jumpOverLeaf)


self.SpecialLeaf[#self.SpecialLeaf].JumpBack.Opcode="jmp"
self.SpecialLeaf[#self.SpecialLeaf].JumpBack.Operands[1]={PointerToLabel=self.SpecialLeaf[#self.SpecialLeaf].Continue.Label}
self.SpecialLeaf[#self.SpecialLeaf].JumpBack.PreviousLeaf=stepLeaf
 end

 return true
 end


 if self:MatchToken(TOKEN.CONTINUE)then
 if(self.BlockDepth>0)&&(self.CurrentContinueLeaf)then
 local jumpBackLeaf=self:NewLeaf()
jumpBackLeaf.Opcode="jmp"
jumpBackLeaf.Operands[1]={PointerToLabel=self.CurrentContinueLeaf.Label}

if self.CurrentStepLeaf then
 self:AddLeafToTail(self.CurrentStepLeaf)
end

 self:AddLeafToTail(jumpBackLeaf)
return true
 else
 self:Error("Nowhere to continue here")
end
 end


 if self:MatchToken(TOKEN.BREAK)then
 if(self.BlockDepth>0)&&(self.CurrentBreakLeaf)then
 local jumpLeaf=self:NewLeaf()
jumpLeaf.Opcode="jmp"
jumpLeaf.Operands[1]={PointerToLabel=self.CurrentBreakLeaf.Label}
self:AddLeafToTail(jumpLeaf)
return true
 else
 self:Error("Nowhere to break from here")
end
 end


 if self:MatchToken(TOKEN.GOTO)then
 local gotoExpression=self:Expression()

local jumpLeaf=self:NewLeaf()
jumpLeaf.Opcode="jmp"
jumpLeaf.Operands[1]=gotoExpression
 self:AddLeafToTail(jumpLeaf)
return true
 end


 if self:MatchToken(TOKEN.LBRACKET)then
 self:BlockStart("LBLOCK")
return true
 end


 if self:MatchToken(TOKEN.RBRACKET)then
 if self.BlockDepth>0 then
 local blockType=self.BlockType[#self.BlockType]
if(blockType=="IF")&&self:MatchToken(TOKEN.ELSE)then
 self:ParseElse(true)
else
 if blockType=="IF"then
 self:AddLeafToTail(self.SpecialLeaf[#self.SpecialLeaf].ConditionalBreak)
end
 self:BlockEnd()
end
 return true
 else
 self:Error("Unexpected bracket")
end
 end


 local firstToken=self.CurrentToken
 self:SaveParserState()

if self:MatchToken(TOKEN.IDENT)then
 if self:PeekToken()==TOKEN.COMMA then

 while true do
 local label=self:DefineLabel(self.TokenData)
label.Type="Pointer"
label.Defined=true

 label.Leaf=self:NewLeaf()
label.Leaf.Opcode="LABEL"
label.Leaf.Label=label
 self:AddLeafToTail(label.Leaf)

self:MatchToken(TOKEN.COMMA)
if!self:MatchToken(TOKEN.IDENT)then break end
 end
 self:MatchToken(TOKEN.COLON)
return true
 elseif self:PeekToken()==TOKEN.DCOLON then
 local label=self:GetLabel(self.TokenData)
label.Leaf=self:NewLeaf()
label.Leaf.Opcode="LABEL"
label.Leaf.Label=label
 self:AddLeafToTail(label.Leaf)
self:ExpectToken(TOKEN.DCOLON)
return true
 else
 self:RestoreParserState()
end
 end


 local expressionLeaf=self:Expression()
self:AddLeafToTail(expressionLeaf)


if self.Settings.GenerateComments then
 expressionLeaf.Comment=self:PrintTokens(self:GetSavedTokens(firstToken))
end


 self:MatchToken(TOKEN.COLON)
return true
end
