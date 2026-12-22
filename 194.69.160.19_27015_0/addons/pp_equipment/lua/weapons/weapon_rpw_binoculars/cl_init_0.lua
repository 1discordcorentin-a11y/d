-- oink.industries
-- lua source: addons/pp_equipment/lua/weapons/weapon_rpw_binoculars/cl_init.lua
include( "shared.lua" )

language.Add("weapon_rpw_binoculars", "Binoculars")

surface.CreateFont( "rangefinder", {
	font = "TargetID",
	extended = false,
	size = 32,
	weight = 600,
	blursize = 0,
	scanlines = 0,
	antialias = true,
	underline = false,
	italic = false,
	strikeout = false,
	symbol = false,
	rotary = false,
	shadow = false,
	additive = false,
	outline = false,
} )

SWEP.PrintName 				= "Jumelles"
SWEP.Slot 					= 0
SWEP.SlotPos 				= 1
SWEP.DrawAmmo 				= false
SWEP.DrawCrosshair 			= false
SWEP.ViewModelFlip 			= false

SWEP.WepSelectIcon 			= surface.GetTextureID("vgui/swepicons/weapon_rpw_binoculars")
SWEP.DrawWeaponInfoBox		= false
SWEP.BounceWeaponIcon 		= false

SWEP.ViewModelFOV			= 65

local defaultMask=Material("vgui/hud/rpw_binoculars_overlay")
local masks={
    weapon_rpw_binoculars=defaultMask,
    weapon_rpw_binoculars_nvg=defaultMask,
    weapon_rpw_binoculars_scout=Material("vgui/hud/rpw_binoculars_overlay_usa"),
    weapon_rpw_binoculars_explorer=Material("vgui/hud/rpw_binoculars_overlay_uk"),
    weapon_rpw_binoculars_vintage=Material("vgui/hud/rpw_binoculars_overlay_ger")
}
local fallback

function SWEP:IsRPWOpticallyRaised(ply)
    if not IsValid(ply) or not ply:Alive() or self:GetOwner()~=ply or ply:GetActiveWeapon()~=self then return false end
    if self.GetRPWOpticalZoom then return self:GetRPWOpticalZoom() end
    return self.Zoom_InZoom==true
end

function SWEP:IsRPWOpticsVisible(ply)
    if not self:IsRPWOpticallyRaised(ply) then return false end
    if GetViewEntity()~=ply or ply:GetObserverMode()~=OBS_MODE_NONE or ply:ShouldDrawLocalPlayer() then return false end
    if render.GetRenderTarget()~=nil or ARC9 and (ARC9.OverDraw or ARC9.RTScopeRender) then return false end
    if PP_SquadView and (PP_SquadView.Rendering or ply:GetNW2Bool("PP_SquadView.Fullscreen",false)) then return false end
    if PPReprint and PPReprint.IsPrinting and PPReprint.IsPrinting(ply) then return false end
    local hud=PP and PP.HUD
    return not hud or not hud.IsGameplayHUDVisible or hud.IsGameplayHUDVisible(ply)
end

local function quad(x0,x1,y0,y1,right0,right1)
    return {{x=x0,y=y0},{x=right0,y=y0},{x=right1,y=y1},{x=x1,y=y1}}
end

local function makeFallback(width,height,size)
    local cx,cy=width/2,height/2
    local rx,ry,spacing=size*.205,size*.18,size*.167
    local bands={}
    for band=0,39 do
        local a,b=band/20-1,(band+1)/20-1
        local reach0,reach1=rx*math.sqrt(1-a*a),rx*math.sqrt(1-b*b)
        local y0,y1=cy+ry*a,cy+ry*b
        bands[#bands+1]=quad(0,0,y0,y1,cx-spacing-reach0,cx-spacing-reach1)
        bands[#bands+1]=quad(cx+spacing+reach0,cx+spacing+reach1,y0,y1,width,width)
        local gap0,gap1=math.max(0,spacing-reach0),math.max(0,spacing-reach1)
        if gap0>0 or gap1>0 then bands[#bands+1]=quad(cx-gap0,cx-gap1,y0,y1,cx+gap0,cx+gap1) end
    end
    return {width=width,height=height,bands=bands,top=cy-ry,bottom=cy+ry}
end

local function isUsable(material)
    if material:IsError() then return false end
    local texture=material:GetTexture("$basetexture")
    return texture~=nil and not texture:IsError() and not texture:IsErrorTexture()
end

hook.Add("HUDPaintBackground","PP.RPW.BinocularMask",function()
    local ply=LocalPlayer()
    if not IsValid(ply) then return end
    local weapon=ply:GetActiveWeapon()
    if not IsValid(weapon) then return end
    local mask=masks[weapon:GetClass()]
    if not mask or not weapon.IsRPWOpticsVisible or not weapon:IsRPWOpticsVisible(ply) then return end
    local width,height=ScrW(),ScrH()
    local size=math.min(width,height*2.1)
    surface.SetDrawColor(0,0,0,255)
    if not isUsable(mask) then
        if not fallback or fallback.width~=width or fallback.height~=height then
            fallback=makeFallback(width,height,size)
        end
        draw.NoTexture()
        surface.DrawRect(0,0,width,fallback.top)
        surface.DrawRect(0,fallback.bottom,width,height-fallback.bottom)
        for _,band in ipairs(fallback.bands) do surface.DrawPoly(band) end
        return
    end
    local x,y=(width-size)/2,(height-size)/2
    if x>0 then
        surface.DrawRect(0,0,x,height)
        surface.DrawRect(x+size,0,x,height)
    elseif y>0 then
        surface.DrawRect(0,0,width,y)
        surface.DrawRect(0,y+size,width,y)
    end
    surface.SetMaterial(mask)
    surface.SetDrawColor(255,255,255,255)
    surface.DrawTexturedRect(x,y,size,size)
end)

function SWEP:DrawHUD()
	if self:IsRPWOpticsVisible(LocalPlayer()) then
		local w = ScrW()
		local h = ScrH()

		local tr = self.Owner:GetEyeTrace()
		local range = (math.ceil(100*(tr.StartPos:Distance(tr.HitPos)*0.024))/100)
		local zoom = math.ceil(90/self.Owner:GetFOV())
		local hud = PP and PP.UI and PP.UI.HUD
		if hud and hud.EquipmentHint and hud.WeaponTargetReadout then
			local distance = tr.HitSky and "Hors portée" or string.format("%.2f m", range)
			hud.WeaponTargetReadout("Distance", distance)
			hud.EquipmentHint("jumelles", "Zoom · " .. zoom .. "×", nil, "target", self.PrintName)
			return
		end

		if tr.HitSky then
			range = "-"
		else
			range = range.."m"
		end

		surface.SetFont( "rangefinder" )
		surface.SetTextColor( 255, 255, 255, 255 )
		surface.SetTextPos( (w*0.165), (h/2) + 16 )
		surface.DrawText( "Range: "..range )


		surface.SetTextPos( (w*0.775), (h/2) + 16 )
		surface.DrawText( "Zoom: "..zoom.."x" )
	end
end

function SWEP:AdjustMouseSensitivity()
	if self:IsRPWOpticallyRaised(LocalPlayer()) then
		local zoom = 90/self.Owner:GetFOV()
		local adjustedsens = 1 / zoom
		return adjustedsens
	end
end

