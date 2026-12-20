-- oink.industries
-- lua source: addons/cloud-gaming/lua/cloud-gaming-shit/plugins/media/cl_media.lua
local open = false


local convar 

timer.Simple(5, function()
    convar = GetConVar("whk_mediaenabled")
end)

local function OpenMenu(ent)
    if open then return end
    open = true
    local frame = vgui.Create("dank_ui.frame")
    frame:SetSize(500, 135)
	frame:SetTitle("TV")
    frame.OnClose = function()
        open = false
    end

    local volume = frame:Add("Slider")
    volume:SetWide(frame:GetWide())
    volume:SetPos(5, frame:GetTall() - volume:GetTall() - 5)
    volume:SetMin(0)
    volume:SetMax(1.0)
    volume:SetValue(Cloud.Media.GetVolume())
    volume:SetDecimals(2)
    volume.OnValueChanged = function(_, val)
        if ent.mediaclip then
            ent.mediaclip:setVolume(val)	
        end
		Cloud.Media.SetVolume(val)
    end

    local req = vgui.Create("DButton", frame)
    local link = vgui.Create("DTextEntry", frame)
    link:SetSize(frame:GetWide() - 10, 25)
    link:SetPos(5, 35)
    link:SetUpdateOnType(true)
    link:SetValue("enter url here")
    link.OnValueChange = function(self, val)
        if string.StartWith(val, "https://www.") then
            req:SetEnabled(true)
        else
            req:SetEnabled(false)
        end
    end

    local w = (frame:GetWide() - 22.5) / 4

    req:SetPos(5, link.y + link:GetTall() + 5)
    req:SetSize(w, 30)
    req:SetText("Request")
    req:SetEnabled(false)
    req.DoClick = function()
        local val = link:GetValue()
        if (val and string.StartWith(val, "https://www.")) then
            net.Start("Cloud.Media.Set")
                net.WriteEntity(ent)
                net.WriteString(val)
            net.SendToServer()
        end
        frame:Close()
    end

    local stop = vgui.Create("DButton", frame)
    stop:SetSize(w, req:GetTall())
    stop:SetPos(req.x + req:GetWide() + 5, req.y)
    stop:SetText("Stop")
    stop.DoClick = function()
        if ent.mediaclip then
            ent.mediaclip:stop()
        end
    end

    local lock = vgui.Create("DButton", frame)
    lock:SetSize(w, req:GetTall())
    lock:SetPos(stop.x + stop:GetWide() + 5, req.y)
    lock:SetText(ent:GetLocked() and "Unlock" or "Lock")
    lock.DoClick = function()
        net.Start("Cloud.Media.Lock")
            net.WriteEntity(ent)
        net.SendToServer()
        lock:SetText(ent:GetLocked() and "Unlock" or "Lock")
    end

    local disable = vgui.Create("DButton", frame)
    disable:SetSize(w, req:GetTall())
    disable:SetPos(lock.x + lock:GetWide() + 5, req.y)
    disable:SetText(convar:GetBool() and "Disable" or "Enable")
    disable.DoClick = function()
        frame:Close()
        convar:SetBool(!convar:GetBool())
    end

    frame:MakePopup()
    frame:Center()
end

net.Receive("Cloud.Media.Menu", function()
    OpenMenu(net.ReadEntity())
end)

local function Display()
	local ply = net.ReadEntity()
	local url = net.ReadString()
	gui.OpenURL(url)
end
net.Receive('gsg.display', Display)
net.Receive('Tokens.Rewards', Cloud.TokenPic)
