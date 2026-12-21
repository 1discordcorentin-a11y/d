-- oink.industries
-- lua source: addons/wire/lua/wire/client/hlzasm/hc_codetree.lua


function HCOMP:NewLeaf(parentLeaf)
local leaf={
Opcode="INVALID",
Operands={},
ParentLabel=self.CurrentParentLabel,
}

if parentLeaf then
 leaf.CurrentPosition=parentLeaf.CurrentPosition
 else
 leaf.CurrentPosition=self:CurrentSourcePosition()
end
 return leaf
end

function HCOMP:NewOpcode(opcode,op1,op2)
local leaf=self:NewLeaf()
leaf.Opcode=opcode
 leaf.Operands[1]=op1
 leaf.Operands[2]=op2
 return leaf
end



















































function HCOMP:AddLeafToTail(leaf)
if self.BusyRegisters then
 leaf.BusyRegisters=self.BusyRegisters
 end

 if self.GenerateInlineFunction then
 table.insert(self.InlineFunctionCode,leaf)
else
 table.insert(self.CodeTree,leaf)
end
end




function HCOMP:FreeRegister()

for i=1,#self.RegisterBusy do
 if!self.RegisterBusy[i]then return i end
 end












 self:Error("Out of free registers",self.ErrorReportLeaf)
return 1
end



function HCOMP:GetUserRegisters()
return self.UserRegisters
end






function HCOMP:MakeFirstOperandTemporary(operands)
local freeReg=self:FreeRegister()


local movLeaf=self:NewLeaf(self.ErrorReportLeaf)
movLeaf.Opcode="mov"
movLeaf.Operands[1]={
Register=freeReg
}
movLeaf.Operands[2]=operands[1]
self:GenerateLeaf(movLeaf)


operands[1]=movLeaf.Operands[1]
operands[1].Temporary=true
 self.RegisterBusy[freeReg]=true

 return freeReg
end


function HCOMP:ReadOperandFromStack(operands,index,forceRead)
local stackOffset=operands[index].Stack
 local freeReg=self:FreeRegister()


local rstackLeaf=self:NewLeaf(self.ErrorReportLeaf)
rstackLeaf.Opcode="rstack"
rstackLeaf.Operands[1]={
Register=freeReg,
}
if tonumber(stackOffset)then
 rstackLeaf.Operands[2]={
Constant=stackOffset,
Segment=16
}
else

 self.RegisterBusy[freeReg]=true


 local offsetReg,isTemp=self:GenerateLeaf(operands[index].Stack,true)
rstackLeaf.Operands[2]={
Register=offsetReg,
Segment=16,
Temporary=isTemp
}
self.RegisterBusy[offsetReg]=isTemp

 self.RegisterBusy[freeReg]=false
 end


 self:GenerateLeaf(rstackLeaf)



self.RegisterBusy[freeReg]=true


 operands[index]=rstackLeaf.Operands[1]
operands[index].Temporary=true
 operands[index].Stack=stackOffset
end



function HCOMP:ReadOperandFromMemory(operands,index)
if operands[index].MemoryPointer.Opcode then
 local addrReg,isTemp=self:GenerateLeaf(operands[index].MemoryPointer,true)
operands[index]={MemoryRegister=addrReg,Segment=operands[index].Segment,Temporary=isTemp}
self.RegisterBusy[addrReg]=isTemp
 return addrReg
 else
 local freeReg=self:FreeRegister()
if operands[index].MemoryPointer.Stack then
 if!tonumber(operands[index].MemoryPointer.Stack)then self:Error("Internal error 186")end
 local rstackLeaf=self:NewLeaf(self.ErrorReportLeaf)
rstackLeaf.Opcode="rstack"
rstackLeaf.Operands[1]={Register=freeReg}
rstackLeaf.Operands[2]={Constant=operands[index].MemoryPointer.Stack,Segment=16}
self:GenerateLeaf(rstackLeaf)
operands[index]={MemoryRegister=freeReg,Segment=operands[index].Segment,Temporary=true}
self.RegisterBusy[freeReg]=true
 return addrReg
 else
 if operands[index].MemoryPointer.Register then
 operands[index]={MemoryRegister=operands[index].MemoryPointer.Register,Temporary=operands[index].MemoryPointer.Temporary}
return operands[index].Register
 elseif operands[index].MemoryPointer.Constant then
 if istable(operands[index].MemoryPointer.Constant)then

 for _,item in pairs(operands[index].MemoryPointer.Constant)do
 if item.Type==self.TOKEN.IDENT then
 operands[index]={MemoryPointer=operands[index].MemoryPointer.Constant}
return nil
 end
 end
 end
 operands[index]={Memory=operands[index].MemoryPointer.Constant}
return nil
 else
 local movLeaf=self:NewLeaf(self.ErrorReportLeaf)
movLeaf.Opcode="mov"
movLeaf.Operands[1]={Register=freeReg,Temporary=true}
movLeaf.Operands[2]=operands[index].MemoryPointer
 self.RegisterBusy[freeReg]=true

 local addrReg,isTemp=self:GenerateLeaf(movLeaf,true)
operands[index]={MemoryRegister=addrReg,Temporary=isTemp}
self.RegisterBusy[addrReg]=isTemp
 return addrReg
 end
 end
 end
end


function HCOMP:TurnUnknownLabelIntoKnown(operand)
local label=operand.UnknownOperationByLabel
 operand.UnknownOperationByLabel=nil

 if label.Type=="Variable"then
 operand.Memory=label
 elseif label.Type=="Pointer"then
 operand.Constant=label.Expression||{{Type=self.TOKEN.IDENT,Data=label.Name,Position=self.ErrorReportLeaf.CurrentPosition}}
else
 if!label.Name then self:Error("Internal error 033")end
 self:Error("Undefined label: "..label.Name,self.ErrorReportLeaf)
end
end


















function HCOMP:GenerateLeaf(leaf,needResult)

self.ErrorReportLeaf=leaf







 if leaf.PreviousLeaf then
 self:GenerateLeaf(leaf.PreviousLeaf,false)
leaf.PreviousLeaf=nil
 end


 if!leaf.Opcode then
 if!leaf.PreviousLeaf then
 if istable(leaf.Constant)then
 self:Warning("Trying to generate invalid code ("..self:PrintTokens(leaf.Constant)..")",leaf)
elseif!leaf.ForceTemporary then
 self:Warning("Trying to generate invalid code",leaf)
end
 end
 return
 end










 local opcodeWritesFirstOperand=(#leaf.Operands==2)||
((#leaf.Operands==1)&&(self.OpcodeWritesOperand[leaf.Opcode]))


local genOperands={}
local i=#leaf.Operands
 while i>=1 do
 if leaf.Operands[i].PreviousLeaf then
 self:GenerateLeaf(leaf.Operands[i].PreviousLeaf,false)
leaf.Operands[i].PreviousLeaf=nil
 end


 if leaf.Operands[i].UnknownOperationByLabel then

 local label=leaf.Operands[i].UnknownOperationByLabel
 leaf.Operands[i].UnknownOperationByLabel=nil
 if label.Type=="Variable"then
 leaf.Operands[i].Memory=label
 elseif label.Type=="Pointer"then
 leaf.Operands[i].Constant=label.Expression||{{Type=self.TOKEN.IDENT,Data=label.Name,Position=self.ErrorReportLeaf.CurrentPosition}}
else
 if!label.Name then self:Error("Internal error 033")end
 self:Error("Undefined label: "..label.Name,self.ErrorReportLeaf)
end
 end
 if leaf.Operands[i].MemoryPointer&&
istable(leaf.Operands[i].MemoryPointer)&&
leaf.Operands[i].MemoryPointer.UnknownOperationByLabel then

 local label=leaf.Operands[i].MemoryPointer.UnknownOperationByLabel
 leaf.Operands[i].MemoryPointer.UnknownOperationByLabel=nil
 if label.Type=="Variable"then
 leaf.Operands[i].MemoryPointer={Memory=label}
elseif label.Type=="Pointer"then
 leaf.Operands[i].MemoryPointer=label.Expression||{{Type=self.TOKEN.IDENT,Data=label.Name,Position=self.ErrorReportLeaf.CurrentPosition},TokenList=true}
elseif label.Type=="Register"then
 leaf.Operands[i].MemoryPointer={MemoryRegister=label.Value}
else
 if!label.Name then self:Error("Internal error 033")end
 self:Error("Undefined label: "..label.Name,self.ErrorReportLeaf)
end
 end

 if leaf.Operands[i].Opcode then

 local resultReg,isTemp=self:GenerateLeaf(leaf.Operands[i],true)
if resultReg then
 self.RegisterBusy[resultReg]=isTemp
 genOperands[i]={
Register=resultReg,
Temporary=isTemp,
}
else

 genOperands[i]={
Constant=self.Settings.MagicValue,
}
self:Error("Expression messed up",leaf)
end
 else
 genOperands[i]={}
for k,v in pairs(leaf.Operands[i])do genOperands[i][k]=v end




 if genOperands[i].Stack then
 if((i==1)&&(leaf.Opcode~="mov"))||
(i==2)then
 self:ReadOperandFromStack(genOperands,i)
end
 end


 if istable(genOperands[i].MemoryPointer)&&!genOperands[i].MemoryPointer.TokenList then
 self:ReadOperandFromMemory(genOperands,i)
end



 if genOperands[i].PointerToLabel then
 local label=genOperands[i].PointerToLabel
 if(label.Type=="Variable")||(label.Type=="Unknown")then

 genOperands[i]=
{Constant=
{{Type=self.TOKEN.AND,Position=leaf.CurrentPosition},
{Type=self.TOKEN.IDENT,Data=genOperands[i].PointerToLabel.Name,Position=leaf.CurrentPosition},
}
}
elseif label.Type=="Stack"then
 genOperands[i]={Constant=genOperands[i].PointerToLabel.StackOffset}
elseif label.Type=="Pointer"then
 genOperands[i]={Constant={{Type=self.TOKEN.IDENT,Data=genOperands[i].PointerToLabel.Name,Position=leaf.CurrentPosition}}}
end
 end


 if genOperands[i].ForceTemporary then
 local initReg
 if genOperands[i].Register then
 initReg=genOperands[i].Register
 elseif genOperands[i].MemoryRegister then
 initReg=genOperands[i].MemoryRegister
 end
 genOperands[i].ForceTemporary=false

 if self.RegisterBusy[initReg]then
 local freeReg=self:FreeRegister()
self.RegisterBusy[initReg]=false

 local pushLeaf=self:NewLeaf(leaf)
pushLeaf.Opcode="push"
pushLeaf.Operands[1]={Register=initReg}
self:GenerateLeaf(pushLeaf)

local movLeaf=self:NewLeaf(leaf)
movLeaf.Opcode="mov"
movLeaf.Operands[1]={Register=freeReg,Temporary=true}
movLeaf.Operands[2]={Register=initReg}
self.RegisterBusy[freeReg]=true

 local addrReg,isTemp=self:GenerateLeaf(movLeaf,true)
genOperands[i]={Register=addrReg,Temporary=isTemp}
self.RegisterBusy[addrReg]=isTemp

 local popLeaf=self:NewLeaf(leaf)
popLeaf.Opcode="pop"
popLeaf.Operands[1]={Register=initReg}
self:GenerateLeaf(popLeaf)

self.RegisterBusy[initReg]=true
 else
 genOperands[i].Temporary=true
 self.RegisterBusy[initReg]=true
 end
 end
 end

 i=i - 1
 end


 local destRegister,isDestTemp

 if opcodeWritesFirstOperand then

 if(#leaf.Operands>1)&&(genOperands[2].TrigonometryHack)then
 genOperands[2]=genOperands[1]
end



 if(!leaf.ExplictAssign)&&
(genOperands[1].Register)&&(!genOperands[1].Temporary)&&
((self.RegisterBusy[genOperands[1].Register]==true)||
(self.RegisterBusy[genOperands[1].Register]==nil))then
 self:MakeFirstOperandTemporary(genOperands)
end


 if(genOperands[1].Stack)&&(leaf.Opcode=="mov")then

 leaf.Opcode="sstack"
if tonumber(genOperands[1].Stack)then
 genOperands[1].Constant=genOperands[1].Stack
 genOperands[1].Register=nil
 else
 local offsetReg,isTemp=self:GenerateLeaf(genOperands[1].Stack,true)
genOperands[1]={Register=offsetReg,Temporary=isTemp}
self.RegisterBusy[offsetReg]=isTemp
 end
 genOperands[1].Segment=16
 genOperands[1].Stack=nil
 end


 if leaf.ExplictAssign&&(genOperands[1].Stack)then

 local sstackLeaf=self:NewLeaf(leaf)
sstackLeaf.Opcode="sstack"
if tonumber(genOperands[1].Stack)then
 sstackLeaf.Operands[1]={Constant=genOperands[1].Stack}
else
 local offsetReg,isTemp=self:GenerateLeaf(genOperands[1].Stack,true)
sstackLeaf.Operands[1]={Register=offsetReg,Temporary=isTemp}
self.RegisterBusy[offsetReg]=isTemp
 end

 genOperands[1].Stack=nil
 sstackLeaf.Operands[1].Segment=16
 sstackLeaf.Operands[2]=genOperands[1]
leaf.NextLeaf=sstackLeaf
 end




 if(genOperands[1].Stack)&&(genOperands[1].Register)then
 local tempReg=genOperands[1].Register
 local stackOffset=genOperands[1].Stack


 local operationLeaf=self:NewLeaf(leaf)
operationLeaf.Opcode=leaf.Opcode
 operationLeaf.Operands[1]={
Register=tempReg,
Temporary=true
}
self.RegisterBusy[tempReg]=true
 if#leaf.Operands>1 then


 operationLeaf.Operands[2]=genOperands[2]
operationLeaf.Operands[2].Stack=nil
 end
 self:GenerateLeaf(operationLeaf)


leaf.Opcode="sstack"
genOperands[2]={
Register=tempReg,
Temporary=true
}
genOperands[1]={
Constant=stackOffset,
Segment=16
}
self.RegisterBusy[tempReg]=true
 end


 if needResult then
 if genOperands[1].Register&&(!leaf.ExplictAssign)then


 destRegister=genOperands[1].Register
 isDestTemp=genOperands[1].Temporary
 else

 if leaf.Opcode=="sstack"then

 destRegister=self:FreeRegister()
leaf.Opcode="mov"
genOperands[1]={Register=destRegister,Temporary=true}
isDestTemp=true







 else
 if leaf.ExplictAssign then
 if leaf.ReturnAfterAssign then

 self:GenerateOpcode(leaf,genOperands)
leaf.Opcode=nil

 local movLeaf=self:NewLeaf(leaf)
destRegister=self:FreeRegister()
movLeaf.Opcode="mov"
movLeaf.Operands[1]={
Register=destRegister
}
movLeaf.Operands[2]=genOperands[1]
self:GenerateLeaf(movLeaf)
self.RegisterBusy[destRegister]=true
 isDestTemp=true
 else
 local movLeaf=self:NewLeaf(leaf)
destRegister=self:FreeRegister()
movLeaf.Opcode="mov"
movLeaf.Operands[1]={
Register=destRegister
}
movLeaf.Operands[2]=genOperands[1]
self:GenerateLeaf(movLeaf)
self.RegisterBusy[destRegister]=true
 isDestTemp=true
 end
 else
 destRegister=self:MakeFirstOperandTemporary(genOperands)
isDestTemp=true
 end
 end
 end
 end
 end


 if(!((leaf.Opcode=="mov")&&genOperands[1].Register&&(genOperands[1].Register==genOperands[2].Register)))&&
(leaf.Opcode)then
 self:GenerateOpcode(leaf,genOperands)
end


 if leaf.NextLeaf then
 self:GenerateLeaf(leaf.NextLeaf,false)
end


 for i=1,#genOperands do
 if genOperands[i].Temporary then
 if genOperands[i].Register then
 self.RegisterBusy[genOperands[i].Register]=false
 elseif genOperands[i].MemoryRegister then
 self.RegisterBusy[genOperands[i].MemoryRegister]=false
 else
 self:Error("Internal error 379",leaf)
end
 end
 end










 return destRegister,isDestTemp
end




function HCOMP:GenerateOpcode(leaf,operands)








table.insert(self.GeneratedCode,{
Opcode=leaf.Opcode,
Operands=operands,
Comment=leaf.Comment,
CurrentPosition=leaf.CurrentPosition,
})
end


function HCOMP:GenerateMarker(leaf)
table.insert(self.GeneratedCode,{
ZeroPadding=leaf.ZeroPadding,
Data=leaf.Data,
Label=leaf.Label,
Comment=leaf.Comment,

SetWritePointer=leaf.SetWritePointer,
SetPointerOffset=leaf.SetPointerOffset,
CurrentPosition=leaf.CurrentPosition,
})
end




function HCOMP:StageGenerateLeaf(leaf)
if self.Settings.OutputCodeTree then self:PrintLeaf(leaf)end

 if self.Settings.NoUnreferencedLeaves==true then
 if leaf.ParentLabel&&(leaf.ParentLabel.Referenced==false)then

 return false
 end
 end

 if(leaf.Opcode=="DATA")||
(leaf.Opcode=="LABEL")||
(leaf.Opcode=="MARKER")then
 self:GenerateMarker(leaf)
return false
 else

 self.RegisterBusy={false,false,false,false,false,false,true,true}
self.RegisterStackOffset={}

if leaf.BusyRegisters then
 for k,v in pairs(leaf.BusyRegisters)do
 self.RegisterBusy[k]=v
 end
 end

 self:GenerateLeaf(leaf)

return false
 end
end
