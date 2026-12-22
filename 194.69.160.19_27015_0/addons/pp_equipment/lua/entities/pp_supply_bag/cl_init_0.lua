-- oink.industries
-- lua source: addons/pp_equipment/lua/entities/pp_supply_bag/cl_init.lua
include("shared.lua")

local DISPLAY_RANGE_SQR = 320 ^ 2
local DISPLAY_SCALE = 0.075
local DISPLAY_GAP = 7
local DISPLAY_WIDTH = 244
local DISPLAY_HEIGHT = 96
local DISPLAY = {
	ammo = {label = "Munitions", icon = "ammo"},
	armor = {label = "Kevlar", icon = "shield"},
	health = {label = "Médical", icon = "health"},
}
local HOLD_DURATION = ENT.HoldDuration
local progressBag, progressStart

net.Receive(ENT.HoldProgressChannel, function()
	if net.ReadBool() then
		progressBag = net.ReadEntity()
		progressStart = net.ReadFloat()
	else
		progressBag, progressStart = nil, nil
	end
end)

hook.Add("HUDPaint", "projetpatate/supply-bags/resupply-progress", function()
	if not IsValid(progressBag) then return end
	local ply = LocalPlayer()
	if not IsValid(ply) or not ply:Alive() or not ply:KeyDown(IN_USE) then return end
	if gui.IsGameUIVisible() or vgui.CursorVisible() then return end
	local gameplayHUD = PP and PP.HUD
	if gameplayHUD and gameplayHUD.IsGameplayHUDVisible and not gameplayHUD.IsGameplayHUDVisible(ply) then return end
	local ui = PP and PP.UI
	local hud = ui and ui.HUD
	if not hud or not hud.WeaponTargetReadout or not progressBag:HasSupplyLineOfSight(ply) then return end

	local fraction = math.Clamp((CurTime() - progressStart) / HOLD_DURATION, 0, 1)
	hud.WeaponTargetReadout("Ravitaillement", nil, fraction, "amber")
end)

local function paintSupplyLabel(self, display, stock, ui)
	local x, y = -DISPLAY_WIDTH / 2, -DISPLAY_HEIGHT
	local tint = ui.Color("amber")

	ui.OperationalPanel(x, y, DISPLAY_WIDTH, DISPLAY_HEIGHT, "console")
	ui.DrawIcon(display.icon, x + 17, y + 23, 32, tint)
	ui.Text(display.label, "worldBody", x + 65, y + 11, "text")
	ui.Text(self.PPSupplyDisplayAmount, "worldSmall", x + 65, y + 44, tint)
	ui.Bar(x + 65, y + 77, DISPLAY_WIDTH - 82, 3, stock / self.Capacity, tint)
end

function ENT:Draw()
	self:DrawModel()

	local origin = self:WorldSpaceCenter()
	local viewOffset = EyePos() - origin
	if viewOffset:LengthSqr() > DISPLAY_RANGE_SQR or halo.RenderedEntity() == self then return end

	local display = DISPLAY[self:GetSupplyKind()]
	local stock = self:GetStock()
	local ui = PP and PP.UI
	local world = ui and (ui.Modern or ui).World
	if not display or stock <= 0 or not world or not world.QueueWorldLabel or not ui.OperationalPanel then return end

	local _, boundsTop = self:WorldSpaceAABB()
	origin.z = boundsTop.z + DISPLAY_GAP
	local orientation = Angle(0, viewOffset:Angle().y + 90, 90)
	if self.PPSupplyDisplayStock ~= stock then
		self.PPSupplyDisplayStock = stock
		self.PPSupplyDisplayAmount = string.format("%d / %d", stock, self.Capacity)
	end
	world.QueueWorldLabel(self, origin, orientation, DISPLAY_SCALE, paintSupplyLabel, display, stock, ui)
end

