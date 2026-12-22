-- oink.industries
-- lua source: addons/vg_framework/lua/vg/framework/base/anim_cl.lua
local CURRENT_EASING = 'linear'

local tween = vg.tween
local new = tween.new

local activePanels = {}
local activeCount = 0

local function createAnim(panel, duration, values, onChange, complited)
    local anim = new(duration, panel, values, CURRENT_EASING)
    anim:set(0)

    anim.onChange = onChange
    anim.complited = complited

    local animList = panel.animList
    if not animList then
        animList = {}
        panel.animList = animList

        activeCount = activeCount + 1
        activePanels[#activePanels + 1] = panel
    end

    animList[#animList + 1] = anim
end

local function updatingAnim(panel, animList, index, frameTime)
    local anim = animList[index]
    if not anim then return end

    if anim:update(frameTime) then
        local callback = anim.complited
        if callback then callback(panel) end

        animList[index] = nil
        return
    end

    if not anim.onChange then return end
    anim.onChange(anim, panel)
end

local function removePanel(index)
    activePanels[index] = activePanels[activeCount]
    activePanels[activeCount] = nil

    activeCount = activeCount - 1
end

hook.Add('Think', 'vg.anim:Updating', function()
    if activeCount == 0 then return end
    local frameTime = RealFrameTime()

    for i = activeCount, 1, -1 do
        local panel = activePanels[i]

        if not IsValid(panel) then
            removePanel(i)
            continue
        end

        local animList = panel.animList
        if not animList then
            removePanel(i)
            continue
        end

        for k in next, animList do
            updatingAnim(panel, animList, k, frameTime)
        end
    end
end)

vg.anims = {}
vg.anims.create = createAnim
