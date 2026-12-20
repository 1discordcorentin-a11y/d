-- oink.industries
-- lua source: addons/weapon_selector_corrige/lua/autorun/client/cl_weapon_selector.lua
if not CLIENT then return end
local active, expires = nil, 0
local opacity = 0
local cv = CreateClientConVar('custom_weapon_selector','1',true,false)
local function weapons()
 local p=LocalPlayer(); if not IsValid(p) then return {} end
 local t=p:GetWeapons()
 table.sort(t,function(a,b) if a:GetSlot()~=b:GetSlot() then return a:GetSlot()<b:GetSlot() end if a:GetSlotPos()~=b:GetSlotPos() then return a:GetSlotPos()<b:GetSlotPos() end return a:GetClass()<b:GetClass() end)
 return t
end
local cvs = CreateClientConVar('custom_weapon_selector_sound','1',true,false)
local lastTick = 0
local function snd(name, volume, pitch)
 if not cvs:GetBool() then return end
 local p=LocalPlayer(); if not IsValid(p) then return end
 p:EmitSound(name, 55, pitch, volume, CHAN_ITEM)
end
local function show(w)
 -- petit tic doux a chaque changement (leger pitch aleatoire = moins repetitif)
 if w~=active or RealTime()>=expires then
  local now=RealTime()
  if now-lastTick>0.03 then snd('ui/buttonrollover.wav',0.16,math.random(118,124)); lastTick=now end
 end
 active=w; expires=RealTime()+3
end
hook.Add('HUDShouldDraw','CWS.Hide',function(n) if cv:GetBool() and n=='CHudWeaponSelection' then return false end end)
-- Respecte aussi les touches personnalisees et les appuis avant le prochain tick.
local function actionDown(p, flag, command)
 if p:KeyDown(flag) then return true end
 local key=input.LookupBinding(command,true)
 if not key then return false end
 local code=input.GetKeyCode(key)
 return code~=nil and code>0 and input.IsButtonDown(code)
end
hook.Add('PlayerBindPress','CWS.Bind',function(p,bind,pressed)
 if not cv:GetBool() or not pressed or not p:Alive() or p:InVehicle() then return end
 bind=string.lower(bind)
 local held=p:GetActiveWeapon()
 local physgun=IsValid(held) and held:GetClass()=='weapon_physgun'
 local using=actionDown(p,IN_USE,'+use')
 -- Ferme une selection en cours avant de manipuler un prop.
 if bind=='+use' then
  active=nil; expires=0
  return
 end
 if bind=='invnext' or bind=='invprev' then
  -- E + molette, ou molette avec le Physgun en train de saisir.
  -- Ne pas retourner true : le moteur doit recevoir la commande native.
  if using or (physgun and actionDown(p,IN_ATTACK,'+attack')) then
   active=nil; expires=0
   return
  end
 end
 local t=weapons(); if #t==0 then return end
 if bind=='invnext' or bind=='invprev' then
  local current=(RealTime()<expires and IsValid(active)) and active or p:GetActiveWeapon()
  local i=table.KeyFromValue(t,current) or 1
  show(t[(i-1+(bind=='invnext' and 1 or -1))%#t+1]); return true
 end
 local slot=tonumber(bind:match('^slot(%d+)$'))
 if slot then
  local list={}; for _,w in ipairs(t) do if w:GetSlot()==slot-1 then list[#list+1]=w end end
  if #list>0 then local i=RealTime()<expires and table.KeyFromValue(list,active) or nil; show(list[i and i%#list+1 or 1]) end
  return true
 end
 if RealTime()<expires and IsValid(active) then
  if bind=='+attack' then input.SelectWeapon(active); expires=0; snd('common/wpn_select.wav',0.45,math.random(98,104)); return true end
  if bind=='+attack2' then expires=0; snd('common/wpn_hudoff.wav',0.25,108); return true end
 end
end)
local function updateFonts()
 local scale=math.Clamp(ScrH()/1080,0.8,1.35)
 surface.CreateFont('CWS.Font',{font='Roboto',size=math.floor(18*scale),weight=500,antialias=true})
end
updateFonts()
hook.Add('OnScreenSizeChanged','CWS.FontResize',updateFonts)
hook.Add('HUDPaint','CWS.Draw',function()
 local p=LocalPlayer()
 if not cv:GetBool() or not IsValid(p) or not p:Alive() or p:InVehicle() then opacity=0; expires=0; return end
 local visible=RealTime()<expires
 opacity=math.Approach(opacity,visible and 1 or 0,RealFrameTime()*9)
 if opacity<=0 then return end
 local groups,slots={},{}
 for _,w in ipairs(weapons()) do
  local slot=w:GetSlot()+1
  if not groups[slot] then groups[slot]={}; slots[#slots+1]=slot end
  table.insert(groups[slot],w)
 end
 if #slots==0 then return end
 local scale=math.Clamp(ScrH()/1080,0.8,1.35)
 local gap=math.floor(9*scale)
 local width=math.min(math.floor(250*scale),math.floor((ScrW()-32-gap*(#slots-1))/#slots))
 if width<12 then return end
 local h=math.floor(42*scale)
 local radius=0
 local left=(ScrW()-(width*#slots+gap*(#slots-1)))/2
 local y=math.floor(22*scale-(1-opacity)*7)
 local function tint(r,g,b,a) return Color(r,g,b,math.floor(a*opacity)) end
 for col,slot in ipairs(slots) do
  local x=left+(col-1)*(width+gap)
  for i,w in ipairs(groups[slot]) do
   local yy=y+(i-1)*(h+gap)
   local selected=w==active
   draw.RoundedBox(radius,x,yy+2,width,h,tint(0,0,0,65))
   draw.RoundedBox(radius,x,yy,width,h,selected and tint(222,160,48,250) or tint(30,32,36,225))
   local name=language.GetPhrase(w:GetPrintName() or w:GetClass())
   surface.SetFont('CWS.Font')
   if surface.GetTextSize(name)>width-12 then
    local short=name
    while #short>0 and surface.GetTextSize(short..'…')>width-12 do
     short=string.gsub(short,'[\128-\191]*$','')
     short=string.sub(short,1,-2)
    end
    name=short..'…'
   end
   draw.SimpleText(name,'CWS.Font',x+width/2,yy+h/2,selected and tint(24,22,18,255) or tint(237,238,240,255),TEXT_ALIGN_CENTER,TEXT_ALIGN_CENTER)
  end
 end
end)

