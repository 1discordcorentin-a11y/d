-- oink.industries
-- lua source: addons/classicbox-scripts/lua/autorun/client/cl_screengrab.lua
net.Receive("screengrab_takescreen",function()
local quality=net.ReadUInt(7)
local steamid=net.ReadUInt64()

local function SendData(data,fail_reason)
express.Send("screengrab_sendscreen",{data=data,steamid=steamid,fail_reason=fail_reason})
end

 if!system.HasFocus()then
 SendData(nil,1)
return
 end

 if gui.IsGameUIVisible()then
 SendData(nil,2)
return
 end

 local PostRender=GAMEMODE.PostRender

 function GAMEMODE:PostRender()
local data=render.Capture({
format="jpg",
x=0,
y=0,
w=ScrW(),
h=ScrH(),
quality=quality
})

GAMEMODE.PostRender=PostRender
 SendData(data)

if PostRender then
 PostRender()
end
 end
end)

express.Receive("screengrab_sendscreen",function(data)
local frame=vgui.Create("CBFrame")
frame:SetSize(ScrW()*0.95,ScrH()*0.95)
frame:SetTitle("Скриншот")
frame:MakePopup()
frame:Center()

local OnMousePressed=frame.OnMousePressed

 function frame:OnMousePressed(code)
if code==MOUSE_RIGHT then
 local menu=DermaMenu(false,frame)

local save=menu:AddOption("Сохранить",function()
classicbox.StringRequest("Сохранить","Укажите путь сохранения скриншота","classicbox_screenshots/screenshot_".. os.time().. ".jpg",function(path)
file.CreateDir(string.GetPathFromFilename(path))

local succesful=file.Write(path,data)
notification.AddLegacy(succesful&&"Скриншот успешно сохранен!"||"Не удалось сохранить скриншот!",succesful&&NOTIFY_GENERIC||NOTIFY_ERROR,2.5)
surface.PlaySound(succesful&&"ambient/water/drip".. math.random(1,4).. ".wav"||"buttons/button10.wav")
end)
end)

save:SetIcon("icon16/page_copy.png")
menu:Open()
end

 return OnMousePressed(self,code)
end

 local screenshot=vgui.Create("HTML",frame)
screenshot:SetHTML([[<style>body{margin: 0;padding: 0;overflow: hidden;background: #000;}img{width: 100%;height: 100%;object-fit: fill;}</style><img>]])
screenshot:SetMouseInputEnabled(false)
screenshot:Dock(FILL)

function screenshot:OnDocumentReady()
screenshot:RunJavascript([[document.querySelector("img").src = "data:image/jpeg;base64,]].. string.JavascriptSafe(util.Base64Encode(data)).. [[";]])
end
end)
