-- oink.industries
-- lua source: addons/pp_consumables/lua/pp/consumables/modules/alcohol/cl_effects.lua
local A = PPAlcohol
if not PP or not PP.UI or not PP.UI.Loaded then include("pp/interface/modules/panels/bootstrap.lua") end
local U=PP.UI
local smoothed = 0
local function visible(ply)
    return IsValid(ply) and not PPChar.ReadPlayerState(ply, "PPChar_NoActiveCharacter", false)
        and (not PP or not PP.HUD or not PP.HUD.IsGameplayHUDVisible or PP.HUD.IsGameplayHUDVisible(ply))
end
hook.Add("Think","PPAlcohol.VisualLevel",function()
    local p=LocalPlayer()
    local level=IsValid(p) and A.Level(p) or 0
    if level == 0 and smoothed < .0001 then smoothed = 0 return end
    local target=level > 0 and visible(p) and level/100 or 0
    smoothed=Lerp(math.min(FrameTime()*2,1),smoothed,target)
end)
hook.Add("RenderScreenspaceEffects","PPAlcohol.Drunk",function()
    local p=LocalPlayer()
    if smoothed<0.02 or not visible(p) then return end
    U.Vision.Intoxication(smoothed,p:GetNW2Bool("PPAlcohol.Coma",false))
end)

hook.Add("CalcView","PPAlcohol.Sway",function(ply,origin,angles)
    if smoothed>0.1 and visible(ply) and A.IsReady(ply) then angles.r=angles.r+math.sin(CurTime()*1.3)*smoothed*2 end
end)
local function drawStatus()
	local p = LocalPlayer()
	if not IsValid(p) or p:GetNW2Float("PPAlcohol.TreatmentUntil", 0) <= CurTime() or not visible(p) then return end
	U.HUD.Intoxication("TRAITEMENT ANTI-INTOXICATION EN COURS", "treatment")
end
hook.Add("HUDPaint","PPAlcohol.Status",function()
    if PPReprint and PPReprint.DrawHUDModule then PPReprint.DrawHUDModule("PPAlcohol.Status",drawStatus) else drawStatus() end
end)

