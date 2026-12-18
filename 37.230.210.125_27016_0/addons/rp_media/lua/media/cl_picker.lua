-- oink.industries
-- lua source: addons/rp_media/lua/media/cl_picker.lua
local UI = MEDIA.UI
local S, rescale, C, font, box, circle, eqBars =
  UI.S, UI.rescale, UI.C, UI.font, UI.box, UI.circle, UI.eqBars
local Button, styleScroll, Pane, Row, Placeholder =
  UI.Button, UI.styleScroll, UI.Pane, UI.Row, UI.Placeholder
local send, meters, readPacked = UI.send, UI.meters, UI.readPacked

local picker

function MEDIA.OpenPicker(speaker, list)
  if IsValid(picker) then picker:Close() end
  UI.closeMenu()
  rescale()

  local frame = vgui.Create("DFrame")
  picker = frame
  frame:SetSize(math.min(ScrW() - S(40), S(600)), math.min(ScrH() - S(40), S(520)))
  frame:Center()
  UI.Frame(frame, { title = MEDIA.T("SPEAKER"), bodyTop = 84,
    sub = MEDIA.T("Connect it to a player within %s to play in sync", meters(MEDIA.SpeakerRange())) })
  frame:MakePopup()
  hook.Add("OnPauseMenuShow", "media.picker", function()
    if IsValid(frame) then
      frame:Close()
      return false
    end
  end)
  frame.OnClose = function()
    hook.Remove("OnPauseMenuShow", "media.picker")
    RemoveTooltip()
    picker = nil
  end
  local baseThink = frame.Think
  frame.Think = function(self)
    if not IsValid(speaker) then return self:Close() end
    baseThink(self)
  end

  local pane = Pane(frame, MEDIA.T("PLAYERS IN RANGE"))
  pane:Dock(FILL)
  pane.count = #list > 0 and #list or nil
  local scroll = vgui.Create("DScrollPanel", pane)
  scroll:Dock(FILL)
  styleScroll(scroll)
  if #list == 0 then
    Placeholder(scroll, MEDIA.T("No players of yours in range"),
      MEDIA.T("Place a boombox or a screen within %s of the speaker", meters(MEDIA.SpeakerRange())), "music")
    return
  end
  for _, item in ipairs(list) do
    local full = not item.linked and item.speakers >= MEDIA.SpeakersPerDevice()
    local playing = item.status == "playing" and (item.title or "") ~= ""
    local kind = MEDIA.T(item.kind)
    local title = item.mine and MEDIA.T("Your %s", kind) or MEDIA.T("%s's %s", item.owner, kind)
    local subtitle = (item.linked and MEDIA.T("Connected") .. "  ·  " or "")
      .. (playing and MEDIA.T("Playing %s", item.title) or MEDIA.T("Not playing"))
      .. "  ·  " .. MEDIA.T("%d/%d speakers", item.speakers, MEDIA.SpeakersPerDevice())
    local actions = {}
    if item.linked then
      actions[1] = { icon = "close", tooltip = MEDIA.T("Disconnect"), onClick = function()
        send(speaker, "unlink")
        frame:Close()
      end }
    end
    local row = Row(scroll, {
      title = title, subtitle = subtitle, value = meters(item.distance), dim = full, actions = actions, current = item.linked,
      lead = function(self, cx, cy)
        if item.linked or playing then
          eqBars(cx, cy, S(14), playing, item.linked and C.accent or C.muted, self)
        else
          circle(cx, cy, S(4), C.faint)
        end
      end,
    })
    row.DoClick = function()
      if full or item.linked then return end
      send(speaker, "link", { device = item.index })
      frame:Close()
    end
  end
end

net.Receive(MEDIA.Net.speaker, function()
  local speaker = net.ReadEntity()
  local list = readPacked()
  if IsValid(speaker) then MEDIA.OpenPicker(speaker, list) end
end)

