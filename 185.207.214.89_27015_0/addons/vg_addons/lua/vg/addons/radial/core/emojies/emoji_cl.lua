-- oink.industries
-- lua source: addons/vg_addons/lua/vg/addons/radial/core/emojies/emoji_cl.lua
local radialMenu = vg.addons.radialMenu

local browsers = {}

local function createPanel(url)
    local pnl = vgui.Create('DHTML')
    pnl:SetSize(256, 256)
    pnl:SetPos(0, 0)
    pnl:SetVisible(false)
    pnl:SetPaintedManually(true)
    pnl:SetHTML([[<html><head><style>
        html,body{margin:0;padding:0;width:100%;height:100%;background:transparent;overflow:hidden}
        img{position:absolute;top:0;left:0;width:100%;height:100%;object-fit:contain;pointer-events:none}
    </style></head><body><img src="]] .. url .. [["></body></html>]])

    return { panel = pnl }
end

local function createGif(url)
    local browser = browsers[url]
    if browser and IsValid(browser.panel) then 
        return browser
    end

    browser = createPanel(url)
    browsers[url] = browser
    return browser
end

local function getMaterial(url)
    local browser = createGif(url)
    if not IsValid(browser.panel) then return end

    browser.panel:Think()
    browser.panel:UpdateHTMLTexture()

    local mat = browser.panel:GetHTMLMaterial()
    if not mat then return end

    browser.mat = mat

    return mat
end

local function preload()
    if not radialMenu.emojis then return end

    local delay = 0
    for _, v in ipairs(radialMenu.emojis) do
        timer.Simple(delay, function() createGif(v.url) end)

        delay = delay + 0.3
    end
end
timer.Simple(2, preload)

function radialMenu.drawEmoji(url, x, y, w, h, color)
    local mat = getMaterial(url)
    if not mat then return end

    vg.drawMaterial(mat, x, y, w, h)
end

local active = {}

local playingSounds = {}

local SND_VOLUME = 0.25
local SND_NEAR = 100
local SND_FAR = 1000

local function stopEmojiSound(ply)
    local channel = playingSounds[ply]
    if IsValid(channel) then channel:Stop() end

    playingSounds[ply] = nil
end

local function startEmojiSound(ply, url)
    if not url or url == '' then return end
    stopEmojiSound(ply)

    sound.PlayURL(url, '3d mono noblock', function(channel)
        if not IsValid(channel) then return end

        if not IsValid(ply) or not active[ply] then
            channel:Stop()
            return
        end

        channel:SetPos(ply:EyePos() + Vector(0, 0, 20))
        channel:Set3DFadeDistance(SND_NEAR, SND_FAR)
        channel:SetVolume(SND_VOLUME)
        channel:EnableLooping(false)
        channel:Play()

        playingSounds[ply] = channel
    end)
end

local function showEmoji(ply, index)
    if not IsValid(ply) then return end

    local data = radialMenu.emojis and radialMenu.emojis[index]
    if not data then return end

    createGif(data.url)

    local now = CurTime()
    active[ply] = {
        url = data.url,
        name = data.name,
        start = now,
        endt = now + 5,
    }

    startEmojiSound(ply, data.sound)
end

net.Receive('vg.radial.emoji', function()
    local ply = net.ReadEntity()
    local index = net.ReadUInt(8)

    showEmoji(ply, index)
end)

local function getHeadPos(ply)
    local bone = ply:LookupBone('ValveBiped.Bip01_Head1')

    if bone then
        local pos = ply:GetBonePosition(bone)

        if pos and pos ~= ply:GetPos() then
            return pos + Vector(0, 0, 32)
        end
    end

    return ply:EyePos() + Vector(0, 0, 32)
end

local function drawEmoji(ply, data)
    local mat = getMaterial(data.url)
    if not mat then return end

    local now = CurTime()
    local age = now - data.start
    local left = data.endt - now

    local alpha = math.Clamp(left / 0.5, 0, 1)
    if alpha < 1 then return end

    local bob = math.sin(now * 3) * 1.2
    local pos = getHeadPos(ply) + Vector(0, 0, bob)

    render.SetMaterial(mat)
    render.DrawSprite(pos, 11, 11, vg.color('FFFFFF', 100 * alpha))
end

hook.Add('PostDrawTranslucentRenderables', 'vg.radial.emoji.draw', function(isDrawingDepth, isDrawSkybox, isDraw3DSkybox)
    if isDrawSkybox then return end
    if isDraw3DSkybox then return end
    if isDrawingDepth then return end

    local now = CurTime()
    for ply, data in pairs(active) do
        if not IsValid(ply) or now > data.endt then
            active[ply] = nil
        else
            drawEmoji(ply, data)
        end
    end
end)

hook.Add('Think', 'vg.radial.emoji.sound', function()
    for ply, channel in pairs(playingSounds) do
        if not IsValid(channel) then
            playingSounds[ply] = nil
        elseif not IsValid(ply) or channel:GetState() == GMOD_CHANNEL_STOPPED then
            if IsValid(channel) then channel:Stop() end
            playingSounds[ply] = nil
        else
            channel:SetPos(getHeadPos(ply))
        end
    end
end)
