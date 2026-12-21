-- oink.industries
-- lua source: lua/entities/revamped_textscreen.lua
AddCSLuaFile()
ENT.Type="anim"
ENT.Base="base_anim"
ENT.PrintName="Text Screen"
ENT.Author="Mikey"
ENT.Spawnable=false
ENT.PhysicsSounds=true
ENT.AdminSpawnable=false
ENT.RenderGroup=RENDERGROUP_TRANSLUCENT
ENT.AutomaticFrameAdvance=true

AddCSLuaFile("includes/3d2dvgui.lua")
AddCSLuaFile("includes/purify.lua")

local function ToColor(tbl)
return Color(tbl.r,tbl.g,tbl.b,tbl.a)||Color(tbl[1],tbl[2],tbl[3],tbl[4])
end

local function sanitizeHTMLString(str)
local outStr=str
 outStr=string.Replace(outStr,"<","&lt;")
outStr=string.Replace(outStr,">","&gt;")
outStr=string.Replace(outStr,"\"","&quot;")
outStr=string.Replace(outStr,"'","&#39;")
return outStr
end

local CharLimitCVar=TEXTSCREEN_REVAMPED.CharLimitCVar


 do
 include("includes/3d2dvgui.lua")
language.Add("sboxlimit_revamped_textscreens","You've hit the Textscreens limit!")







































































































































































































end

function ENT:Initialize()


























do
 self.originalModelSize=self:OBBMaxs()
self.pixelScale=0.2
 self.size=Vector(0,0,0)
self.htmlPanel=nil

 self.firstFrame=true
 self.nextRenderCheck=0.1
 self.modelColor=Color(255,0,0,5)
self.sizeAnim=0
 self.shouldDraw=true
 self.entries=self.entries||{}
self.fullbright=self.fullbright==nil&&false||self.fullbright
 self.pixelized=self.pixelized==nil&&false||self.pixelized
 self.mesh=Mesh()
end
 self:DrawShadow(false)
end
























































function ENT:TestCollision(startpos,delta,isbox,extents)
if!IsValid(self.PhysCollide)then
 return
 end


 local max=extents
 local min=-extents
 max.z=max.z - min.z
 min.z=0

 local hit,norm,frac=self.PhysCollide:TraceBox(self:GetPos(),self:GetAngles(),startpos,startpos+delta,min,max)

if!hit then
 return
 end

 return{
HitPos=hit,
Normal=norm,
Fraction=frac,
}
end

 do
 function ENT:SetFullbright(b)
self.fullbright=b
 end

 function ENT:SetPixelized(b)
self.pixelized=b
 end

 function ENT:SetSize(size)
self.size=size
 self.htmlPanel:SetSize(self.size[1],self.size[2])
end

 function ENT:SetText(text)
self.text=text
 end

 function ENT:Think()
do
 local physobj=self:GetPhysicsObject()

if!IsValid(self.PhysCollide)then
 local scale=Vector(0.5,self.size[1]*self.pixelScale,self.size[2]*self.pixelScale)

self.PhysCollide=CreatePhysCollideBox(Vector(scale.x*-0.5,scale.y*-0.5,scale.z*-0.5),Vector(scale.x*0.5,scale.y*0.5,scale.z*0.5))
end

 if IsValid(physobj)then
 physobj:SetPos(self:GetPos())
physobj:SetAngles(self:GetAngles())
end
 if IsValid(self.htmlPanel)&&self.htmlPanel:GetHTMLMaterial()then
 if self.shouldDraw then
 if self.sizeAnim<=0 then
 self:SetNoDraw(false)
end
 self.sizeAnim=math.min(self.sizeAnim+FrameTime()*2,1)
else
 self.sizeAnim=math.max(0,self.sizeAnim - FrameTime()*2)
if self.sizeAnim<=0 then
 self:SetNoDraw(!(self:GetNWEntity("owner")==LocalPlayer()&&self.firstFrame))
end
 end
 end

 self.nextRenderCheck=self.nextRenderCheck - FrameTime()

if self.nextRenderCheck<=0 then
 local renderDist=TEXTSCREEN_REVAMPED.RenderDistanceCVar:GetFloat()^2
 local eyeDist=LocalPlayer():EyePos():DistToSqr(self:GetPos())
self.shouldDraw=(self:GetNWEntity("owner")==LocalPlayer()&&self.firstFrame)||eyeDist<=renderDist
 self.nextRenderCheck=0.1
 end
 end
 end

 function ENT:OnRemove()
if self.htmlPanel==nil then return end
 self.htmlPanel:Remove()
if IsValid(self.PhysCollide)then
 self.PhysCollide:Destroy()
end
 end

 function ENT:UpdateHTML()
if IsValid(self.htmlPanel)then
 self.htmlPanel:Remove()
end

 self.htmlPanel=vgui.Create("DHTML")

self.htmlPanel:SetSize(0,0)
local newHtml=""

newHtml=newHtml .. [[
			<head>
				<meta name="referrer" content="origin" />
				<style>
		]]

for i,fontName in ipairs(TEXTSCREEN_REVAMPED.FONTS)do
 newHtml=newHtml .. string.format([[
				@font-face {
					font-family: '%s'; /* The name you will use in CSS */
					src: url('asset://garrysmod/resource/fonts/%s.ttf') format('truetype'); /* Path relative to the GMod root, using the file:// protocol */
				}
			]],fontName,fontName)
end

 newHtml=newHtml .. [[
					body {
						background: transparent;
						overflow: hidden;
						overflow-wrap: anywhere;
						margin: 0;
						padding: 0;
						paint-order: stroke fill;
						user-select: none;
						--font: 'Arial';
						--size: 6;
						--weight: 400;
						--style: none;
						--color: rgb(255, 255, 255);
						--shadow-color: rgba( 0, 0, 0, 0.0 );
						--shadow-blur: 1;
						--shadow-x: 0;
						--shadow-y: 0;
						--stroke: 1;
						--stroke-color: rgba( 0, 0, 0, 1 );
					}

					.container {
						display: flex;
						flex-direction: column;
						position: relative;
						padding: 0;
						margin: 0;
						overflow: hidden;
						overflow-wrap: anywhere;
						width: max-content;
						height: max-content;
						align-items: center;
						justify-content: center;
						background: #fff0;
						max-width: 1024px;
						max-height: 1024px;
					}
					text {
						display: block;
						position: relative;
						text-align: center;
						white-space: pre-wrap;
						color: var(--color);
						margin: 
							calc( max( 0.01, max( 0, var( --shadow-y ) * -1 ) * 0.2 ) * 1em + var(--shadow-blur) * 0.2em )
							calc( max( 0.01, max( 0, var( --shadow-x ) ) * 0.2 ) * 1em + var(--shadow-blur) * 0.2em )
							calc( max( 0.01, max( 0, var( --shadow-y ) ) * 0.2 ) * 1em + var(--shadow-blur) * 0.2em )
							calc( max( 0.01, max( 0, var( --shadow-x ) * -1 ) * 0.2 ) * 1em + var(--shadow-blur) * 0.2em );
						padding: 0;
						font-weight: var(--weight);
						font-family: var(--font);
						font-size: calc( var(--size) * 1em );
						font-style: var(--style);
						text-shadow:
							calc( var( --shadow-x ) * 0.2em ) calc( var( --shadow-y ) * 0.2em ) calc( var( --shadow-blur ) * 0.1em ) var( --shadow-color ),
							calc( var( --shadow-x ) * 0.2em ) calc( var( --shadow-y ) * 0.2em ) calc( var( --shadow-blur ) * 0.1em ) var( --shadow-color ),
							calc( var( --shadow-x ) * 0.2em ) calc( var( --shadow-y ) * 0.2em ) calc( var( --shadow-blur ) * 0.1em ) var( --shadow-color );
						-webkit-text-stroke: calc( var( --stroke ) * ( var( --size ) / 6 ) * 3px ) var( --stroke-color );
					}
				</style>
			</head>
			<body>
				<div class="container" id="main">
		]]



self.htmlPanel:QueueJavascript(TEXTSCREEN_REVAMPED.DOMPurify)
local entries=self.entries

 local txt=""
for i,entry in ipairs(entries)do
 local entryTxt=entry.text
 entryTxt=sanitizeHTMLString(entryTxt)
txt=txt .. string.format([[
				<text style="
				--font: %s;
				--size: %s;
				--style: %s;
				--weight: %s;
				--color: %s;
				--stroke: %s;
				--stroke-color: %s;
				--shadow-blur: %s;
				--shadow-color: %s;
				--shadow-x: %s;
				--shadow-y: %s;
				">%s</text>]],
entry.effectData.font,
entry.effectData.size,
entry.effectData.style,
entry.effectData.weight,
entry.effectData.color&&ToHex(entry.effectData.color)||"#FFFFFF",
entry.effectData.stroke,
entry.effectData.strokeColor&&ToHex(entry.effectData.strokeColor)||"#000000",
entry.effectData.shadowBlur,
entry.effectData.shadowColor&&ToHex(entry.effectData.shadowColor)||"#000000",
entry.effectData.shadowOffset[1],
entry.effectData.shadowOffset[2],
entryTxt).. "\n"
end

 txt=string.Replace(txt,">\n",">")
txt=string.TrimRight(txt)








newHtml=newHtml .. txt
 newHtml=newHtml .. "</div>"
newHtml=newHtml .. "</body>"

self.htmlPanel:SetHTML(newHtml)

self.htmlPanel:SetPaintedManually(true)

self.htmlPanel:AddFunction("textscreen","resizeTextscreen",function(w,h)




local scale=Vector(0.5,w*self.pixelScale,h*self.pixelScale)
local sclMat=Matrix()
sclMat:SetScale(scale/(self.originalModelSize[1]- 0.25)/ 2)
self:EnableMatrix("RenderMultiply",sclMat)
self:SetRenderBounds(-scale,scale)
self:SetSize(Vector(w,h,0))

timer.Simple(0.02,function()
self.meshUpdated=true
 end)

if LocalPlayer()~=self:GetNWEntity("owner")then return end

 net.Start("SetTextscreenText")
net.WriteEntity(self)
net.WriteFloat(scale[2])
net.WriteFloat(scale[3])
net.WriteUInt(#self.entries,8)
for _,entry in ipairs(self.entries)do
 net.WriteString(entry.text)
local effectData=entry.effectData||{}
net.WriteString(effectData.font)
net.WriteFloat(effectData.size)
net.WriteString(effectData.style)
net.WriteString(effectData.weight)
net.WriteColor(effectData.color)
net.WriteFloat(effectData.stroke)
net.WriteColor(effectData.strokeColor)
net.WriteFloat(effectData.shadowBlur)
net.WriteColor(effectData.shadowColor)
net.WriteFloat(effectData.shadowOffset&&effectData.shadowOffset[1])
net.WriteFloat(effectData.shadowOffset&&effectData.shadowOffset[2])
end
 net.WriteBool(self.fullbright)
net.WriteBool(self.pixelized)
net.SendToServer()
end)

self.htmlPanel:QueueJavascript([[
			const elem = document.getElementById( "main" );
			var rect = elem.getBoundingClientRect();
			textscreen.resizeTextscreen( rect.width, rect.height );
		]])
end

 local debugwhite=Material("debug/env_cubemap_model")

function ENT:DrawModelOrMesh()
if!IsValid(self.htmlPanel)&&self.text~=""then
 self:UpdateHTML()
end

 if self.size[1]<=0||self.size[2]<=0 then return end

 self.htmlPanel:UpdateHTMLTexture()

local renderCube=IsValid(LocalPlayer():GetActiveWeapon())&&LocalPlayer():GetActiveWeapon():GetClass()=="gmod_tool"
renderCube=renderCube||IsValid(LocalPlayer():GetActiveWeapon())&&LocalPlayer():GetActiveWeapon():GetClass()=="weapon_physgun"

if renderCube&&TEXTSCREEN_REVAMPED.ShowTextscreenBoundsCVar:GetBool()then


 render.SetColorMaterial()

render.DrawBox(
self:GetPos(),
self:GetAngles(),
self:OBBMins(),
self:OBBMaxs(),
self.modelColor
)

render.DrawWireframeBox(
self:GetPos(),
self:GetAngles(),
self:OBBMins(),
self:OBBMaxs(),
self.modelColor,
true
)
end

 local htmlMat=self.htmlPanel:GetHTMLMaterial()

if self.meshUpdated then
 if htmlMat then
 local matSclX,matSclY=htmlMat:Width()*self.pixelScale,htmlMat:Height()*self.pixelScale
 local sclX,sclY=self.size[1]*self.pixelScale,self.size[2]*self.pixelScale

 local totalSclX=1/ matSclX*sclX
 local totalSclY=1/ matSclY*sclY

 local matdata={
["$basetexture"]=htmlMat:GetName(),
["$translucent"]=1,

["$basetexturetransform"]="center 0 0 scale ".. totalSclX .. " ".. totalSclY .. " rotate 0 translate 0 0",
["$model"]=1
}

self.mat=CreateMaterial(htmlMat:GetName().. "_textscreen",self.fullbright&&"UnlitGeneric"||"VertexLitGeneric",matdata)

self.mesh=Mesh(self.mat)
mesh.Begin(self.mesh,MATERIAL_QUADS,2)

mesh.Position(Vector(0,-sclX,sclY)*0.5)
mesh.TexCoord(0,0,0)
mesh.TangentS(1,0,0)
mesh.TangentT(0,1,0)
mesh.UserData(1,0,0,1)
mesh.Normal(1,0,0)
mesh.Color(255,255,255,255)
mesh.AdvanceVertex()

mesh.Position(Vector(0,sclX,sclY)*0.5)
mesh.TexCoord(0,1,0)
mesh.TangentS(1,0,0)
mesh.TangentT(0,1,0)
mesh.UserData(1,0,0,1)
mesh.Normal(1,0,0)
mesh.Color(255,255,255,255)
mesh.AdvanceVertex()

mesh.Position(Vector(0,sclX,-sclY)*0.5)
mesh.TexCoord(0,1,1)
mesh.TangentS(1,0,0)
mesh.TangentT(0,1,0)
mesh.UserData(1,0,0,1)
mesh.Normal(1,0,0)
mesh.Color(255,255,255,255)
mesh.AdvanceVertex()

mesh.Position(Vector(0,-sclX,-sclY)*0.5)
mesh.TexCoord(0,0,1)
mesh.TangentS(1,0,0)
mesh.TangentT(0,1,0)
mesh.UserData(1,0,0,1)
mesh.Normal(1,0,0)
mesh.Color(255,255,255,255)
mesh.AdvanceVertex()



mesh.Position(Vector(0,-sclX,-sclY)*0.5)
mesh.TexCoord(0,0,1)
mesh.TangentS(1,0,0)
mesh.TangentT(0,1,0)
mesh.UserData(1,0,0,1)
mesh.Normal(-1,0,0)
mesh.Color(255,255,255,255)
mesh.AdvanceVertex()

mesh.Position(Vector(0,sclX,-sclY)*0.5)
mesh.TexCoord(0,1,1)
mesh.TangentS(1,0,0)
mesh.TangentT(0,1,0)
mesh.UserData(1,0,0,1)
mesh.Normal(-1,0,0)
mesh.Color(255,255,255,255)
mesh.AdvanceVertex()

mesh.Position(Vector(0,sclX,sclY)*0.5)
mesh.TexCoord(0,1,0)
mesh.TangentS(1,0,0)
mesh.TangentT(0,1,0)
mesh.UserData(1,0,0,1)
mesh.Normal(-1,0,0)
mesh.Color(255,255,255,255)
mesh.AdvanceVertex()

mesh.Position(Vector(0,-sclX,sclY)*0.5)
mesh.TexCoord(0,0,0)
mesh.TangentS(1,0,0)
mesh.TangentT(0,1,0)
mesh.UserData(1,0,0,1)
mesh.Normal(-1,0,0)
mesh.Color(255,255,255,255)
mesh.AdvanceVertex()

mesh.End()
self.meshUpdated=false
 end
 end

 if htmlMat then
 local scl=1 -(math.cos(self.sizeAnim*math.pi)*0.5+0.5)
local mat=Matrix()
mat:Translate(self:WorldSpaceCenter())
mat:SetAngles(self:GetAngles())
mat:SetScale(Vector(scl,scl,scl))


render.PushFilterMin(self.pixelized&&TEXFILTER.POINT||TEXFILTER.ANISOTROPIC)
render.PushFilterMag(self.pixelized&&TEXFILTER.POINT||TEXFILTER.ANISOTROPIC)

cam.PushModelMatrix(mat)
render.SetMaterial(self.mat||debugwhite)
self.mesh:Draw()
cam.PopModelMatrix()

render.PopFilterMin()
render.PopFilterMag()
end

 self.firstFrame=false
 end

 function ENT:Draw()
render.SetBlend(0)
self:DrawModel()
render.SetBlend(1)
self:DrawModelOrMesh()
render.RenderFlashlights(function()self:DrawModelOrMesh()end)
end
end
