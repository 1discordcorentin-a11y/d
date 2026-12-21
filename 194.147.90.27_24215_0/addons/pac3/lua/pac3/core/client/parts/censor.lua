-- oink.industries
-- lua source: addons/pac3/lua/pac3/core/client/parts/censor.lua
local BUILDER,PART=pac.PartTemplate("base_drawable")

PART.ClassName="woohoo"
PART.Group="effects"
PART.Icon="icon16/webcam_delete.png"

BUILDER:StartStorableVars()
BUILDER:GetSet("Resolution",8)
BUILDER:GetSet("Size",1,{editor_sensitivity=0.25})
BUILDER:GetSet("FixedSize",true)
BUILDER:GetSet("BlurFiltering",false)
BUILDER:GetSet("Translucent",true)
BUILDER:EndStorableVars()

function PART:SetSize(size)
self.Size=math.Clamp(size,1,32)
end



local function get_rt_size(resolution)
local exponent=math.Round(math.log(tonumber(resolution)||8,2))
if exponent~=exponent then exponent=3 end

 return 2^math.Clamp(exponent,2,10)
end

local function create_rt(self)
local size=get_rt_size(self.Resolution)
local blur=self.BlurFiltering&&true||false

 self.rt=GetRenderTargetEx(
"pac3_woohoo_rt_".. size .. "_".. tostring(blur),
size,
size,
RT_SIZE_NO_CHANGE,
MATERIAL_RT_DEPTH_NONE,
blur&&2||1,
CREATERENDERTARGETFLAGS_AUTOMIPMAP,
IMAGE_FORMAT_RGB565
)
end


function PART:SetBlurFiltering(b)
if self.BlurFiltering==b&&self.rt then return end
 self.BlurFiltering=b
 self.rt=nil
end

function PART:SetResolution(num)
local old=self.Resolution
 num=tonumber(num)||8
 if num~=num then num=8 end
 self.Resolution=math.Clamp(num,4,1024)

if!old||get_rt_size(old)~=get_rt_size(self.Resolution)then
 self.rt=nil
 end
end

function PART:OnDraw()
if!self.rt then create_rt(self)end

 render.CopyTexture(render.GetScreenEffectTexture(),self.rt)

cam.Start2D()


local pos,ang=self:GetDrawPosition()

local spos=pos:ToScreen()
local size=self.Size

 if self.FixedSize then
 size=size/ pos:Distance(pac.EyePos)*100
 end

 size=size*64

 local x,y,w,h=spos.x-size,spos.y-size,spos.x+size,spos.y+size

 render.SetScissorRect(x,y,w,h,true)
render.DrawTextureToScreenRect(self.rt,0,0,ScrW(),ScrH())
render.SetScissorRect(0,0,0,0,false)

cam.End2D()
end

BUILDER:Register()
