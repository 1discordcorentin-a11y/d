-- oink.industries
-- lua source: addons/wire/lua/entities/gmod_wire_egp/lib/egplib/textlayouter.lua







local TextWrapIndex={}
TextWrapIndex.__index=TextWrapIndex


AccessorFunc(TextWrapIndex,"m_FontName","Font")

AccessorFunc(TextWrapIndex,"m_Text","Text")

AccessorFunc(TextWrapIndex,"w","Wide")
AccessorFunc(TextWrapIndex,"h","Tall")

AccessorFunc(TextWrapIndex,"m_LimitHeight","LimitHeight")

AccessorFunc(TextWrapIndex,"m_TabWidth","TabWidth")

AccessorFunc(TextWrapIndex,"m_Spacing","Spacing")

AccessorFunc(TextWrapIndex,"x","OffsetX")
AccessorFunc(TextWrapIndex,"y","OffsetY")



AccessorFunc(TextWrapIndex,"m_Cutoff","CutoffText")
AccessorFunc(TextWrapIndex,"m_HCutoff","HeightCutoffText")

AccessorFunc(TextWrapIndex,"m_Justify","Justify")

AccessorFunc(TextWrapIndex,"m_JustifyLast","JustifyLast")





function EGP:TextLayouter(fontName)

local self=setmetatable({},TextWrapIndex)


 self:SetText("")
 self:SetWide(0)
 self:SetTall(0)
 self:SetLimitHeight(false)
 self:SetTabWidth(5)
 self:SetSpacing(0)
 self:SetPos(0,0)
 self:SetCutoffText('-')
 self:SetHeightCutoffText("..")
 self:SetJustify(true)
 self:SetJustifyLast(false)

 self:SetFont(fontName||"default")

 return self

end




function TextWrapIndex:SetFont(fontName)

self.m_FontName=fontName

 surface.SetFont(fontName)


 self.SpaceW,self.SpaceH=surface.GetTextSize(' ')
 self.CharW,self.CharH=surface.GetTextSize('W')
 self.CutoffW,self.CutoffH=surface.GetTextSize(self:GetCutoffText())

end




function TextWrapIndex:GetPos()

return self:GetOffsetX(),self:GetOffsetY()

end




function TextWrapIndex:SetPos(x,y)

self:SetOffsetX(x)
 self:SetOffsetY(y)

end




function TextWrapIndex:GetSize()

return self:GetWide(),self:GetTall()

end




function TextWrapIndex:SetSize(width,height)

self:SetWide(width)
 self:SetTall(height)

end




function TextWrapIndex:GetOptimalWidth()

return self.CharW+self.SpaceW

end




function TextWrapIndex:Draw()

if!self.TextData then

 self:Reset()

 end

 surface.SetFont(self:GetFont())

 for i,textData in ipairs(self.TextData)do


 surface.SetTextPos(self.x+textData[1],self.y+textData[2])
 surface.DrawText(textData[3])

 end

end




function TextWrapIndex:Reset()



self:SetWide(math.max(self:GetOptimalWidth(),self:GetWide()))

 self.TextData={}

 surface.SetFont(self:GetFont())

 local y=0
 local numWords=0

 for paragraph in self:GetText():gmatch("[^\n]+")do

 y,numWords=self:ComputeParagraph(paragraph,y,numWords)

 end

 if numWords==0 then return 0 end

 return y+self:GetSpacing()+self.CharH

end




function TextWrapIndex:JustifyLine(width,startI,endI)

if!self:GetJustify()then return end


 if!self.TextData[ startI]||!self.TextData[ endI]then return end


 local x=self.TextData[ startI][1]
 local spaceW=math.max(self.SpaceW,(self:GetWide()- width - x)/(endI - startI))

 for i=startI,endI do

 self.TextData[i][1]=x

 x=x+surface.GetTextSize(self.TextData[i][3])+spaceW

 end

end




function TextWrapIndex:SplitWord(word,width,x,y,lineWidth,lastI,numWords)


if width<=self:GetWide()then

 return false,x,y,lineWidth,lastI,numWords

 end

 local nextX=(x==0&&0||(x+self.SpaceW))+width


 while nextX>self:GetWide()do


 local cutoffPos=math.floor((width - nextX+self:GetWide())/ width*#word)


 if cutoffPos>0 then


 local part1=word:sub(1,cutoffPos)..self:GetCutoffText()

 word=word:sub(cutoffPos+1)

 table.insert(self.TextData,{x,y,part1})



 numWords=numWords+1
 lastI=numWords
 width=surface.GetTextSize(word)





 end

 x=0
 y=y+self.CharH+self:GetSpacing()
 nextX=width+self.SpaceW

 end


 table.insert(self.TextData,{x,y,word})



 return true,x+width+self.SpaceW,y,nextX+self.SpaceW,lastI+1,numWords+1

end




function TextWrapIndex:ComputeParagraph(line,y,numWords)

local x=0
 local lastI=numWords+1
 local lineWidth=0
 local splitWord=false
 local onlyLine=true

 for word in line:gmatch("[^ ]+")do

 local width=surface.GetTextSize(word)


 splitWord,x,y,lineWidth,lastI,numWords=self:SplitWord(
word,
width,
x,y,
lineWidth,
lastI,
numWords
)




 if!splitWord then


 if(x+self.SpaceW+width)>=self:GetWide()then

 if y+self.CharH>self:GetTall()then
 self.TextData[#self.TextData][3]=string.Left(self.TextData[#self.TextData][3],-3).. self:GetHeightCutoffText()
break
 end


 self:JustifyLine(lineWidth,lastI,numWords)

 x=0
 y=y+self.CharH+self:GetSpacing()
 lastI=numWords+1
 lineWidth=0
 onlyLine=false

 end



 table.insert(self.TextData,{x,y,word})

 x=x+self.SpaceW+width
 lineWidth=lineWidth+width
 numWords=numWords+1
 splitWord=false

 else

 onlyLine=false

 end

 end


 if onlyLine then

 self:JustifyLine(lineWidth,lastI,numWords)

 end


 return y+self.CharH+self:GetSpacing(),numWords

end
