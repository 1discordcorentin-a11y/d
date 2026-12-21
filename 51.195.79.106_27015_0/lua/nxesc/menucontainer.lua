-- oink.industries
-- lua source: lua/nxesc/menucontainer.lua
include("mainsection.lua")
include("altsection.lua")

local PANEL = {}
local paddingOffset = yscale(24)

function PANEL:Init()
	self:SetSize(ScrW(), ScrH())
	self:RegisterGamePanel()

	local block = self:Add("EditablePanel")
	local main = block:Add("NxEscMainSection")
	main:Dock(LEFT)
	main:DockMargin(0, 0, paddingOffset, 0)

	local alt = block:Add("NxEscAltSection")
	alt:SetWide(math.min(yscale(960), ScrW() - main:GetWide() - paddingOffset * 3))
	alt:Dock(LEFT)

	block:SetSize(main:GetWide() + paddingOffset + alt:GetWide(), ScrH() - paddingOffset)
	block:SetPos(0, paddingOffset)
	block:CenterHorizontal()
end

function PANEL:Close()
	self:SetVisible(false)
	self.nextBackgroundFrame = nil
end

function PANEL:Think()
	if gui.IsGameUIVisible() then self:Close() end
end

local background
local hooks = hook.GetTable()

hook.Add("RenderScene", "nxesc2", function(origin, angles, fov)
	local menu = spawnedMenuContainer
	if not IsValid(menu) or not menu:IsVisible() or gui.IsGameUIVisible() then return end
	if render.GetRenderTarget() then return end

	-- The menu paints its cached world view; keep camera and map props updated.
	local scene = hooks.RenderScene
	if scene.Eye then scene.Eye(origin, angles, fov) end
	if scene.csprops then scene.csprops(origin, angles, fov) end
	render.Clear(0, 0, 0, 255, true, true)
	return true
end)

function PANEL:Paint(w, h)
	if gui.IsGameUIVisible() then return end
	if not background then
		background = GetRenderTargetEx("nxesc_background", w, h, RT_SIZE_FULL_FRAME_BUFFER,
			MATERIAL_RT_DEPTH_SEPARATE, bit.bor(2, 256), 0, IMAGE_FORMAT_RGBA8888)
	end

	local now = SysTime()
	if not self.nextBackgroundFrame or now >= self.nextBackgroundFrame then
		self.nextBackgroundFrame = now + 1 / 60
		render.PushRenderTarget(background)
			render.Clear(0, 0, 0, 255, true, true)
			render.RenderView({x = 0, y = 0, w = w, h = h, drawhud = false, drawviewmodel = false, dopostprocess = false})
			local effects = hooks.RenderScreenspaceEffects
			if effects and effects.RespawnTimer then effects.RespawnTimer() end
			render.BlurRenderTarget(background, 4, 4, 1)
		render.PopRenderTarget()
	end

	render.DrawTextureToScreenRect(background, -5, -5, w + 10, h + 10)
	surface.SetDrawColor(0, 0, 0, 200)
	surface.DrawRect(0, 0, w, h)
end

derma.DefineControl("NxEscMenuContainer", "", PANEL, "EditablePanel")

