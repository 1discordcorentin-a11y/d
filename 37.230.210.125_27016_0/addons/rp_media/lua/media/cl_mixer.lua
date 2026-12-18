-- oink.industries
-- lua source: addons/rp_media/lua/media/cl_mixer.lua
local UI = MEDIA.UI
local S, C, font = UI.S, UI.C, UI.font

local unitsPerMetre = 52.49
local width, height = 440, 816

local qualities = {
  { id = 1080, label = "1080p", tip = "The sharpest picture, the heaviest for your computer" },
  { id = 720, label = "720p", tip = "Sharp enough up close, noticeably lighter" },
  { id = 504, label = "480p", tip = "Soft up close, fine from across a room" },
  { id = 360, label = "360p", tip = "Blurry up close, light" },
  { id = 216, label = "240p", tip = "Rough up close, very light" },
  { id = 144, label = "144p", tip = "The roughest picture, costs next to nothing" },
}

local sounds = {
  { id = 192, label = "192 kbps", tip = "Rich stereo sound, the most traffic" },
  { id = 96, label = "96 kbps", tip = "For a weak connection: mono, duller highs, half the traffic" },
}

local modes = {
  { id = "3d", label = "From the speakers", tip = "Each radio, TV and speaker is heard from where it stands" },
  { id = "stereo", label = "Like headphones (stereo)", tip = "Stereo at 192 kbps in both ears; only the loudness follows the distance and the walls" },
}

local switches = {
  { convar = "media_screen", label = "Video on screens", tip = "Off: screens stay dark and cost nothing, the sound still plays" },
  { convar = "media_speaker_light", label = "Speaker lights", tip = "Speakers glow with the beat" },
}

local function playing()
  local eye = MEDIA.ViewPos()
  local out = {}
  for class in pairs(MEDIA.Classes) do
    for _, ent in ipairs(ents.FindByClass(class)) do
      local status = ent:GetNW2String("MediaStatus", "idle")
      if MEDIA.Root(ent) == ent and (status == "playing" or status == "paused") and MEDIA.Streaming(ent) then
        out[#out + 1] = ent
      end
    end
  end
  table.sort(out, function(a, b) return a:GetPos():DistToSqr(eye) < b:GetPos():DistToSqr(eye) end)
  return out
end

local function nameOf(ent)
  local tv = MEDIA.IsScreen(ent)
  local owner = MEDIA.Owner(ent)
  if IsValid(owner) and owner:IsPlayer() then return MEDIA.T(tv and "%s's TV" or "%s's radio", owner:Nick()) end
  return MEDIA.T(tv and "TV" or "Radio")
end


local function Device(parent, ent, first)
  local top = first and 0 or S(12)
  local p = UI.plain(parent)
  p:Dock(TOP)
  p:DockMargin(0, first and 0 or S(4), 0, 0)
  p:SetTall(top + S(76))

  local function level() return MEDIA.DeviceLevel(ent) end
  local mute = UI.Button(p, { icon = "volume", variant = "icon", width = 32, height = 32, size = 13,
    lit = function() local _, muted = level() return muted end,
    onClick = function()
      local volume, muted = level()
      MEDIA.SetDeviceLevel(ent, volume, not muted)
    end })
  local slider = UI.Slider(p, {
    label = MEDIA.T("Volume for me"), inline = true, min = 0, max = MEDIA.LoudestDevice * 100, step = 5,
    format = function(v) return v .. "%" end,
    onInput = function(value)
      if not IsValid(ent) then return end
      local _, muted = level()
      MEDIA.SetDeviceLevel(ent, value / 100, muted)
    end,
  })
  slider:SetTooltip(MEDIA.T("Volume for me"))

  p.PerformLayout = function(_, w)
    mute:SetPos(w - S(2) - mute:GetWide(), top + S(8) + S(2))
    slider:SetPos(S(4), top + S(48))
    slider:SetWide(w - S(6))
  end
  p.Think = function()
    if not IsValid(ent) then return end
    local volume, muted = level()
    slider:SetValue(math.Round(volume * 100))
    slider:SetLit(not muted)
    mute.icon = muted and "mute" or "volume"
    mute:SetTooltip(MEDIA.T(muted and "Muted for you. Click to hear it again" or "Mute for you only"))
  end
  p.Paint = function(_, w)
    if not first then surface.SetDrawColor(C.line) surface.DrawRect(0, 0, w, 1) end
    if not IsValid(ent) then return end
    local moving = ent:GetNW2String("MediaStatus", "idle") == "playing"
    local _, muted = level()
    local cy = top + S(8) + S(18)
    UI.eqBars(S(4) + S(14), cy, S(14), moving and not muted, muted and C.faint or C.accent, p)
    local x = S(4) + S(28) + S(4)
    local room = w - x - S(4) - mute:GetWide() - S(2)
    local title = ent:GetNW2String("MediaTitle", "")
    local big = font(14, 600)
    draw.SimpleText(UI.fit(title ~= "" and title or MEDIA.T("Track"), big, room), big, x, cy - S(1),
      muted and C.muted or C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
    local far = math.Round(ent:GetPos():Distance(MEDIA.ViewPos()) / unitsPerMetre)
    local tail = MEDIA.T(moving and " · %d m" or " · %d m · paused", far)
    local small = font(12, 500)
    local name = UI.fit(nameOf(ent), small, room - UI.textWidth(tail, small))
    draw.SimpleText(name .. tail, small, x, cy + S(1), C.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
  end
  return p
end


local function Line(parent, label, options, tip)
  local line = UI.plain(parent)
  line:Dock(TOP)
  line:SetTall(S(44))
  line:SetCursor("hand")
  line:SetTooltip(tip)
  local pick = UI.Dropdown(line, { options = options.options, selected = options.selected, width = 150, height = 28,
    onChange = options.onChange })
  line.PerformLayout = function(_, w, h) pick:SetPos(w - pick:GetWide(), math.Round((h - pick:GetTall()) / 2)) end
  line.OnMousePressed = function(_, code)
    if code ~= MOUSE_LEFT then return end
    pick.wasOpen = IsValid(pick.menu) or FrameNumber() - (pick.menuFrame or -10) <= 1
    line.pressed = true
  end
  line.OnMouseReleased = function(_, code)
    if code ~= MOUSE_LEFT or not line.pressed then return end
    line.pressed = false
    if line:IsHovered() then pick:DoClick() end
  end
  line.Paint = function(_, w, h)
    surface.SetDrawColor(C.line)
    surface.DrawRect(0, 0, w, 1)
    local f = font(13, 500)
    draw.SimpleText(UI.fit(label, f, w - pick:GetWide() - S(12)), f, 0, h / 2, C.text2, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
  end
  return pick
end

local function build(window)
  UI.rescale()
  window:SetSize(S(width), math.min(S(height), ScrH() - S(80)))
  UI.Frame(window, { compact = true, title = MEDIA.T("MIXER"), sub = MEDIA.T("only for you") })


  local card = UI.plain(window)
  card:Dock(TOP)
  card:DockPadding(S(16), S(12), S(16), S(2))
  card:SetTall(S(12 + 46 + 8 + 44 * 5 + 44 * #switches + 2))
  card.Paint = function(_, w, h) UI.box(S(14), 0, 0, w, h, C.s1) end

  local volume = GetConVar("media_volume")
  local mine = UI.Slider(card, {
    label = MEDIA.T("My volume"), min = 0, max = 100, step = 1,
    format = function(v) return v .. "%" end,
    onInput = function(value) RunConsoleCommand("media_volume", tostring(value / 100)) end,
  })
  mine:Dock(TOP)
  mine:DockMargin(0, 0, 0, S(8))
  mine:SetTooltip(MEDIA.T("How loud every radio and TV sounds to you"))

  local sound = Line(card, MEDIA.T("Sound quality"), { options = sounds, selected = MEDIA.SoundTier(),
    onChange = function(id) RunConsoleCommand("media_sound_quality", tostring(id)) end },
    MEDIA.T("How rich the sound is. Lower needs less internet"))

  local mode = Line(card, MEDIA.T("Sound"), { options = modes, selected = MEDIA.SoundMode(),
    onChange = function(id) RunConsoleCommand("media_sound_mode", id) end },
    MEDIA.T("From the speakers: you hear where the sound comes from. Like headphones: stereo, without direction"))

  local lines = GetConVar("media_screen_lines")
  local function nearest()
    local best = qualities[1]
    for _, quality in ipairs(qualities) do
      if math.abs(quality.id - lines:GetInt()) < math.abs(best.id - lines:GetInt()) then best = quality end
    end
    return best.id
  end
  local pick = Line(card, MEDIA.T("Picture quality"), { options = qualities, selected = nearest(),
    onChange = function(id) RunConsoleCommand("media_screen_lines", tostring(id)) end },
    MEDIA.T("How sharp the screens' video is. Lower is easier on your computer"))

  local lighting = GetConVar("media_screen_lighting")
  local lit = Line(card, MEDIA.T("Screen light"), { options = MEDIA.ScreenLightings, selected = lighting:GetBool() and 1 or 0,
    onChange = function(id) RunConsoleCommand("media_screen_lighting", tostring(id)) end },
    MEDIA.T("The wall behind the screen takes the colours of the picture's edges, side by side"))

  local show = Line(card, MEDIA.T("Speaker show"), { options = MEDIA.Shows, selected = MEDIA.CurrentShow().id,
    onChange = function(id) RunConsoleCommand("media_speaker_show", tostring(id)) end },
    MEDIA.T("How the speakers follow the music: how their light flickers, how the woofers "
      .. "move and what colour they take. Classic: as it first was"))

  local toggles = {}
  for _, item in ipairs(switches) do
    local convar = GetConVar(item.convar)
    if convar then
      local switch = UI.Switch(card, { label = MEDIA.T(item.label), spread = true,
        onChange = function(on) RunConsoleCommand(item.convar, on and "1" or "0") end })
      switch:Dock(TOP)
      switch:SetTooltip(MEDIA.T(item.tip))
      switch:SetOn(convar:GetBool())
      local paint = switch.Paint
      switch.Paint = function(self, w, h)
        surface.SetDrawColor(C.line)
        surface.DrawRect(0, 0, w, 1)
        paint(self, w, h)
      end
      toggles[#toggles + 1] = { switch = switch, convar = convar }
    end
  end

  local pane = UI.Pane(window, MEDIA.T("PLAYING NEARBY"))
  pane:Dock(FILL)
  pane:DockMargin(0, S(12), 0, 0)
  local scroll = vgui.Create("DScrollPanel", pane)
  scroll:Dock(FILL)
  UI.styleScroll(scroll)

  local shown
  local function refresh()
    local devices = playing()
    local ids = {}
    for i, ent in ipairs(devices) do ids[i] = ent:EntIndex() end
    table.sort(ids)
    local key = table.concat(ids, ",")
    if key == shown then return end
    local first = shown == nil
    shown = key
    scroll:Clear()
    local canvas = scroll:GetCanvas()
    if not first then
      canvas.shownAt = RealTime()
      canvas.Think = function(self)
        if not self.shownAt then return end
        local t = UI.entrance(self.shownAt, 0.15)
        self:SetAlpha(255 * t)
        if t >= 1 then self.shownAt = nil self.Think = nil end
      end
    end
    pane.count = #devices > 0 and #devices or nil
    if #devices == 0 then
      UI.Placeholder(scroll, MEDIA.T("Nothing is playing"), MEDIA.T("Radios and TVs you can hear show up here"), "music")
      return
    end
    for i, ent in ipairs(devices) do Device(scroll, ent, i == 1) end
  end
  refresh()

  local baseThink = window.Think
  window.Think = function(self)
    if baseThink then baseThink(self) end
    if not mine:IsDragging() then mine:SetValue(math.Round(volume:GetFloat() * 100)) end
    for _, toggle in ipairs(toggles) do toggle.switch:SetOn(toggle.convar:GetBool()) end
    if not IsValid(sound.menu) and sound.selected ~= MEDIA.SoundTier() then sound:Select(MEDIA.SoundTier()) end
    if not IsValid(mode.menu) and mode.selected ~= MEDIA.SoundMode() then mode:Select(MEDIA.SoundMode()) end
    if not IsValid(pick.menu) and pick.selected ~= nearest() then pick:Select(nearest()) end
    local lightOn = lighting:GetBool() and 1 or 0
    if not IsValid(lit.menu) and lit.selected ~= lightOn then lit:Select(lightOn) end
    if not IsValid(show.menu) and show.selected ~= MEDIA.CurrentShow().id then show:Select(MEDIA.CurrentShow().id) end
    if RealTime() >= (self.refreshAt or 0) then
      self.refreshAt = RealTime() + 0.5
      refresh()
    end
  end
end

MEDIA.BuildMixer = build

local own
concommand.Add("media_mixer", function()
  if IsValid(own) then own:Close() return end
  own = vgui.Create("DFrame")
  build(own)
  own:Center()
  own:MakePopup()
end, nil, "Open or close your own media settings and the list of what is playing nearby")

list.Set("DesktopWindows", "MediaMixer", {
  title = "Media",
  icon = "rp_media/mixer.png",
  width = width,
  height = height,
  onewindow = true,
  init = function(_, window)
    MEDIA.BuildMixer(window)
    window:Center()
  end,
})

