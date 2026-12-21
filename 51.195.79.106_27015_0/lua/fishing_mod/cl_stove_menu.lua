-- oink.industries
-- lua source: lua/fishing_mod/cl_stove_menu.lua
local PANEL = {}
local frame = fishingmod.uiControl("NxGenericFrame", "DFrame")

local function disableKeyboard(panel)
	panel:SetKeyboardInputEnabled(false)
	for _, child in ipairs(panel:GetChildren()) do disableKeyboard(child) end
end

function PANEL:Init()
	if frame == "DFrame" then
		self:SetTitle(fishingmod.getPhrase("stove_heat"))
		self:SetSize(yscale(390), yscale(44) + 32)
		self:Center()
	else
		self:AddTitle(fishingmod.getPhrase("stove_heat"))
	end

	local slider = fishingmod.uiControl("NxNumSlider", "DNumSlider")
	local font = slider == "NxNumSlider" and "NxBody" or "DermaDefault"
	self.heat = self:Add(slider)
	self.heat:Dock(TOP)
	self.heat:SetTall(yscale(44))
	self.heat:SetMinMax(0, 100)
	self.heat:SetDecimals(0)
	self.heat:SetText(fishingmod.getPhrase("heat"))
	self.heat.Label:SetFont(font)
	self.heat.Label:SizeToContents()
	self.heat.TextArea:SetFont(font)
	self.heat.TextArea:SetWide(yscale(48))
	self.heat:SetValue(GetConVar("fishingmod_stove_heat"):GetFloat())
	self.heat.Scratch:SetConVar("fishingmod_stove_heat")
	self.heat.TextArea:SetMouseInputEnabled(false)
	if frame ~= "DFrame" then self:SetContentSize(yscale(390), yscale(44)) end
	disableKeyboard(self)
end

function PANEL:SetStove(stove)
	self.stove = stove
end

function PANEL:Think()
	if frame == "DFrame" then vgui.GetControlTable(frame).Think(self) end
	local pl = LocalPlayer()

	if not IsValid(self.stove) or not IsValid(pl) or not pl:Alive() then
		self:Close()
		return
	end

	if self.stove:GetPos():DistToSqr(pl:GetShootPos()) > 40000 then self:Close() end
end

function PANEL:Close()
	self:SetVisible(false)
	if fishingmod.StoveMenu == self then fishingmod.StoveMenu = nil end
	self:Remove()
end

function PANEL:OnRemove()
	if fishingmod.StoveMenu == self then fishingmod.StoveMenu = nil end
end

vgui.Register("Fishingmod:StoveMenu", PANEL, frame)

hook.Add("PlayerBindPress", "Fishingmod:UseStove", function(pl, bind, pressed)
	if not pressed or bind ~= "+use" or not pl:Alive() then return end
	if fishingmod.adapter.dispatchesStoveUse() then return end
	local stove = pl:GetEyeTrace().Entity
	if not IsValid(stove) or stove:GetClass() ~= "fishing_mod_catch_stove" then return end
	if stove:GetPos():DistToSqr(pl:GetShootPos()) > 14400 then return end
	stove:ShowHeatAdjuster()
end)

