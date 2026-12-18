-- oink.industries
-- lua source: addons/rp_media/lua/media/cl_screen.lua
local enabled = CreateClientConVar("media_screen", "1", true, false, "Show video on screens (0/1)", 0, 1)
local pictureRate = CreateClientConVar("media_screen_fps", "60", true, false,
  "How many times a second a screen's picture is refreshed", 5, 240)

local openRange, closeRange = 1500, 2000
local pageWidth, pageHeight = 1920, 1080
local heightStep, leastHeight = 72, 216
local tallest = CreateClientConVar("media_screen_lines", "1080", true, false,
  "The most lines a screen's picture is taken at (144-1080)", 144, 1080)

local pictureTiers = { 1080, 720, 480, 360, 240, 144 }
local roomLight = CreateClientConVar("media_screen_lighting", "1", true, false,
  "Whether screens light their surroundings, following the picture (0/1)", 0, 1)
local pictureLines

local lightCells = 64
local screens = MEDIA.Live.screens



MEDIA.Live.parked = MEDIA.Live.parked or {}
local parked, mostParked, parkedFor = MEDIA.Live.parked, 4, 1

local function close(ent)
  local screen = screens[ent]
  screens[ent] = nil
  local panel = screen and screen.panel
  if not IsValid(panel) then return end
  if #parked >= mostParked then return panel:Remove() end
  panel.OnDocumentReady = nil
  panel:SetHTML("")
  panel:SetSize(16, 9)
  panel.parkedAt = RealTime()
  parked[#parked + 1] = panel
end


local function unpark()
  for i = #parked, 1, -1 do
    local panel = parked[i]
    if not IsValid(panel) then
      table.remove(parked, i)
    elseif RealTime() - panel.parkedAt >= parkedFor then
      table.remove(parked, i)
      return panel
    end
  end
end


local unseenFor = 3

local function heightFor(ent, screen)
  local current = screen and screen.height
  if screen and RealTime() - (screen.drawnAt or screen.openedAt or 0) > unseenFor then return leastHeight end
  local lines = pictureLines(ent)
  local limit = math.max(leastHeight, math.floor(tallest:GetInt() / heightStep) * heightStep)
  local wanted = math.Clamp(math.ceil(lines / heightStep) * heightStep, leastHeight, limit)
  if current and wanted < current and current <= limit and lines > current - heightStep * 1.5 then return current end
  return wanted
end

local sizedScript = [[(function(want){var left=2,tries=0;function step(){
if(innerHeight!==want){if(tries++<300)requestAnimationFrame(step);return}
if(left-->0){requestAnimationFrame(step);return}media.sized(want)}requestAnimationFrame(step)})(%d)]]
local function resize(screen, height)
  if screen.height == height then return end
  screen.height, screen.sizedAt = height, RealTime()
  screen.panel:SetSize(height * 16 / 9, height)
  screen.panel:RunJavascript(string.format(sizedScript, height))
end

local function hear(screen, panel)

  panel.Callbacks.media = nil
  panel:AddFunction("media", "state", function(state)
    screen.state = state
    if state == "playing" then screen.shown = true end
  end)
  panel:AddFunction("media", "sized", function(sized)
    if sized == screen.height then screen.sizedAt = nil end
  end)
  panel:AddFunction("media", "debug", function(text) screen.debug = text end)
  panel:AddFunction("media", "light", function(r, g, b, cells, level)
    r, g, b = tonumber(r), tonumber(g), tonumber(b)
    if not (r and g and b) then return end
    screen.lit, screen.litAt = { r, g, b, tonumber(level) or math.max(r, g, b) }, RealTime()
    if not isstring(cells) or #cells ~= lightCells * 6 or string.find(cells, "%X") then return end
    local into = screen.cells or {}
    for i = 1, lightCells * 3 do into[i] = tonumber(string.sub(cells, i * 2 - 1, i * 2), 16) end
    screen.cells = into
  end)
end

local function newPanel()
  local panel = vgui.Create("DHTML")
  panel:SetPaintedManually(true)
  panel:SetMouseInputEnabled(false)
  panel:SetKeyboardInputEnabled(false)
  return panel
end

local function load(screen, panel, reused)
  panel:SetSize(screen.height * 16 / 9, screen.height)
  screen.panel = panel
  hear(screen, panel)
  panel.OnDocumentReady = function(_, url)

    if reused and not string.StartWith(tostring(url), "http") then
      panel.OnDocumentReady = nil
      panel:Remove()
      return load(screen, newPanel(), false)
    end
    hear(screen, panel)
    screen.ready = true
  end
  panel:OpenURL(screen.page)
end

local function create(page, height)
  local screen = { page = page, ready = false, state = "loading", src = nil, shown = false, height = height,
    taken = height, openedAt = RealTime() }
  local panel = unpark()
  load(screen, panel or newPanel(), panel ~= nil)
  return screen
end

for _, screen in pairs(screens) do
  if IsValid(screen.panel) then hear(screen, screen.panel) end
end

local lightScript = [==[(function(){if(window.mediaLightStarted===8)return;window.mediaLightStarted=8;
clearInterval(window.mediaLightTimer);
var W=128,H=72,N=8,c=document.createElement("canvas");c.width=W;c.height=H;var x=c.getContext("2d");
var lin=[],i;for(i=0;i<256;i++){var u=i/255;lin[i]=u<=0.04045?u/12.92:Math.pow((u+0.055)/1.055,2.4)}
var at=[];for(i=0;i<W*H;i++)at[i]=(Math.floor(Math.floor(i/W)*N/H)*N+Math.floor(i%W*N/W))*3;
var sum=new Float64Array(N*N*3),each=W*H/(N*N);
function num(u){u=u<=0.0031308?u*12.92:1.055*Math.pow(u,1/2.4)-0.055;return Math.max(0,Math.min(255,Math.round(u*255)))}
function hex(n){return(n<16?"0":"")+n.toString(16)}
window.mediaLightTimer=setInterval(function(){if(!window.mediaLightOn)return;var v=document.querySelector("video,canvas");
if(!v||v.readyState<2)return;try{x.drawImage(v,0,0,W,H);var d=x.getImageData(0,0,W,H).data,p,k;
for(k=0;k<sum.length;k++)sum[k]=0;
for(p=0;p<W*H;p++){k=at[p];sum[k]+=lin[d[p*4]];sum[k+1]+=lin[d[p*4+1]];sum[k+2]+=lin[d[p*4+2]]}
var r=0,g=0,b=0,h="";
for(k=0;k<sum.length;k+=3){r+=sum[k];g+=sum[k+1];b+=sum[k+2];
h+=hex(num(sum[k]/each))+hex(num(sum[k+1]/each))+hex(num(sum[k+2]/each))}
r/=W*H;g/=W*H;b/=W*H;
media.light(num(r),num(g),num(b),h,num(Math.max(r,g,b)))}
catch(e){window.mediaLightOn=false}},50)})()]==]

local function apiOf(ent)
  return string.match(ent:GetNW2String("MediaStream", ""), "^(.*)/stream/([^/]+)/%d+$")
end

local function sync(ent)
  local base, id = apiOf(MEDIA.Root(ent))
  local screen = screens[ent]
  if not base then return close(ent) end
  local page = base .. "/screen"
  if not screen or screen.page ~= page then
    close(ent)
    screen = create(page, heightFor(ent))
    screens[ent] = screen
  else
    resize(screen, heightFor(ent, screen))
  end
  if not screen.ready then return end
  if screen.lightAsked ~= lightScript then
    screen.lightAsked = lightScript
    screen.panel:RunJavascript(lightScript)
  end

  local track, position, rate = MEDIA.Playing(ent)

  local lines, tier = tallest:GetInt(), pictureTiers[1]
  for _, height in ipairs(pictureTiers) do
    if math.abs(height - lines) < math.abs(tier - lines) then tier = height end
  end
  local src = track and (base .. "/video/" .. id .. "/" .. track .. "?q=" .. tier) or ""
  if src ~= screen.src then
    screen.src = src
    screen.shown = false
  end
  screen.panel:RunJavascript(string.format(
    "window.mediaLightOn=%s;window.sync && sync(%q, %.3f, %.3f)",
    roomLight:GetBool() and "true" or "false", src, position or 0, rate or 0))
end

function MEDIA.ScreenLoading(ent)
  local screen = screens[ent]
  return screen ~= nil and enabled:GetBool() and screen.src ~= nil and screen.src ~= ""
    and not screen.shown and screen.state ~= "error"
end

function MEDIA.ScreenDebug(ent)
  local screen = screens[ent]
  return screen and screen.debug
end

local function visit(ent)
  if not enabled:GetBool() then return close(ent) end
  local range = screens[ent] and closeRange or openRange
  if MEDIA.ViewPos():DistToSqr(ent:GetPos()) > range ^ 2 then return close(ent) end
  sync(ent)
end

timer.Create("media.screens", 0.5, 0, function()
  for ent in pairs(screens) do
    if not IsValid(ent) then close(ent) end
  end
  for class in pairs(MEDIA.Screens) do
    for _, ent in ipairs(ents.FindByClass(class)) do ProtectedCall(visit, ent) end
  end
end)

hook.Add("EntityRemoved", "media.screens", function(ent, fullUpdate)
  if not fullUpdate then close(ent) end
end)

local bezel, stripHeight, stripGap = 1, 6, 1

local function pictureSize(width, height)
  local pictureHeight = math.min((width - bezel * 2) * 9 / 16, height - bezel * 2 - stripGap - stripHeight)
  return pictureHeight * 16 / 9, pictureHeight
end

local shapes = {}
local function shapeOf(ent)
  local model = ent:GetModel() or ""
  local shape = shapes[model]
  if shape then return shape end
  local mins, maxs = ent:OBBMins(), ent:OBBMaxs()
  local size = maxs - mins
  local axes = { { size.x, 1 }, { size.y, 2 }, { size.z, 3 } }
  table.sort(axes, function(a, b) return a[1] < b[1] end)
  shape = {
    center = (mins + maxs) / 2,
    depth = axes[1][1], height = axes[2][1], width = axes[3][1],
    normal = axes[1][2], down = axes[2][2],
  }
  shapes[model] = shape
  return shape
end

local function axis(ent, index)
  if index == 1 then return ent:GetForward() end
  if index == 2 then return -ent:GetRight() end
  return ent:GetUp()
end

local function face(ent)
  local shape = shapeOf(ent)
  local center = ent:LocalToWorld(shape.center)
  local toEye = MEDIA.ViewPos() - center
  local normal, down = axis(ent, shape.normal), axis(ent, shape.down)
  if math.abs(down.z) > 0.1 then
    if down.z > 0 then down = -down end
  elseif down:Dot(toEye) < 0 then
    down = -down
  end
  return center + normal * (shape.depth / 2 + 0.1), normal, down, shape.width, shape.height
end

function pictureLines(ent)
  local shape = shapeOf(ent)
  local _, height = pictureSize(shape.width, shape.height)
  local distance = math.max(MEDIA.ViewPos():Distance(ent:LocalToWorld(shape.center)), 1)
  local focal = ScrH() * 4 / 3 / 2 / math.tan(math.rad(LocalPlayer():GetFOV()) / 2)
  return height / distance * focal
end

local function videoOf(ent)
  local screen = screens[ent]
  local now = RealTime()
  if screen then screen.drawnAt = now end
  if not (screen and screen.shown and enabled:GetBool()) then return end
  if screen.sizedAt then
    if now < screen.sizedAt + 0.5 then return screen.panel:GetHTMLMaterial(), screen.taken end
    screen.sizedAt = nil
  end
  if screen.taken ~= screen.height then screen.taken, screen.pictureAt = screen.height, 0 end
  if now >= (screen.pictureAt or 0) then
    screen.pictureAt = now + 1 / pictureRate:GetFloat()
    screen.panel:UpdateHTMLTexture()
  end
  return screen.panel:GetHTMLMaterial(), screen.taken
end

MEDIA.ScreenKit = {
  screens = screens, pageWidth = pageWidth, pageHeight = pageHeight,
  bezel = bezel, stripHeight = stripHeight, stripGap = stripGap,
  shapeOf = shapeOf, face = face, pictureSize = pictureSize, video = videoOf,
  enabled = enabled, lighting = roomLight,
}

