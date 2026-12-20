-- oink.industries
-- lua source: addons/cloud-gaming/lua/cloud-gaming-shit/plugins/skills/skill_functions/cl_criminal.lua
function SkillFunc.HitDistance(hitman, target, customer)
    local w, h = ScrW(), ScrH()
    local hit = LocalPlayer():getHitTarget()

    local function RemoveHooks()
        hook.Remove("HUDPaint", "Skills.HitDistance")
    end
    hook.Add("HUDPaint", "Skills.HitDistance", function()
        if !hit || !IsValid(hit) then return RemoveHooks() end
		local dist = math.Round(hit:GetPos():DistToSqr(LocalPlayer():GetPos()) / 25000)
        draw.SimpleText("Target distance: " .. dist .. "m", "dank_ui.medium", w / 2, 10, Color(255, 0, 0, 255), TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
    end)
    hook.Add("onHitFailed", "Skills.HitFailed", RemoveHooks)
    hook.Add("onHitCompleted", "Skills.HitCompleted", RemoveHooks)
end
