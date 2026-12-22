-- oink.industries
-- lua source: addons/pp_interface/lua/pp/interface/modules/scoreboard/vgui/es2_particle_pnl.lua
local presentation = PPGM.Library.Presentation
local random = math.random
local rand = math.Rand
local sqrt = math.sqrt
local sin = math.sin

local PANEL={}

local function extend(child, parent)
    setmetatable(child,{__index = parent})
end

local Particle2D = {}
function Particle2D:New(parent_panel)
    if not IsValid(parent_panel) then error("No valid parent panel") end

    local obj = {}
    obj.panel = parent_panel

    obj.x = 0
    obj.y = 0
    obj.ix = 0
    obj.iy = 0

    obj.w = 4
    obj.h = 4

    obj.color = Color(255,255,255)

    setmetatable(obj, self)
    self.__index = self

    return obj
end

function Particle2D:Paint()
    surface.SetDrawColor( self.color.r, self.color.g, self.color.b, self.color.a )
    surface.DrawRect(self.x, self.y, self.w, self.h)
end

function Particle2D:Move(px, py, w, h)

    local newx = self.x + px
    local newy = self.y + py
    if newx > w then
        newx = 0
        newy = random(1,h-1)
    elseif newx < 0 then
        newx = w
        newy = random(1,h-1)
    end

    if newy > h then
        newy = 0
        newx = random(1,w-1)
    elseif newy < 0 then
        newy = h
        newx = random(1,w-1)
    end

    self.x = newx
    self.y = newy
end

function Particle2D:Init()

end

function Particle2D:Think()

end

local DotsParticle = {}
extend(DotsParticle, Particle2D)
function DotsParticle:Init()
	self.near, self.alpha, self.edgeCount = {}, {}, 0
    local w,h = self.panel:GetSize()
    self.line_clr = Color(200,200,200,20)
    self.x = random(0,w)
    self.y = random(0,h)

    self.force_x = (random()-0.5)*0.7
    self.force_y = (random()-0.5)*0.7
    self.xinert = 0
    self.yinert = 0
end

local DISTANCE_SQR = 15000
local CELL = math.ceil(sqrt(DISTANCE_SQR))
local floor = math.floor

local function interact(particle, x, y, force)
	if not x then return end
	local dx, dy = particle.x - x, particle.y - y
	local distance = dx * dx + dy * dy
	if distance < DISTANCE_SQR and distance > 0 then
		local c = particle.line_clr
		surface.SetDrawColor(c.r, c.g, c.b, c.a * (DISTANCE_SQR / distance * 0.7))
		surface.DrawLine(x, y, particle.x, particle.y)
		particle.xinert = particle.xinert + dx / DISTANCE_SQR * force
		particle.yinert = particle.yinert + dy / DISTANCE_SQR * force
	end
	particle.xinert = Lerp(0.01, particle.xinert, 0)
	particle.yinert = Lerp(0.01, particle.yinert, 0)
end

local function connect(a, b)
	local dx, dy = a.x - b.x, a.y - b.y
	local distance = dx * dx + dy * dy
	if distance <= 0 or distance >= DISTANCE_SQR then return end
	local factor = DISTANCE_SQR / distance * 0.7
	local i, j = a.edgeCount + 1, b.edgeCount + 1
	a.near[i], a.alpha[i], a.edgeCount = b, factor, i
	b.near[j], b.alpha[j], b.edgeCount = a, factor, j
end

-- Calculer chaque distance une seule fois, tout en conservant les deux tracés
-- d'origine de chaque segment et le passage des points au premier plan.
local function indexDots(panel, width)
	local grid = panel.cells
	local stride = math.ceil(width / CELL) + 3
	local generation = panel.generation + 1
	panel.generation = generation
	for _, dot in ipairs(panel.particles) do
		dot.edgeCount = 0
		local key = (floor(dot.y / CELL) + 1) * stride + floor(dot.x / CELL) + 2
		for row = key - stride, key + stride, stride do
			for i = row - 1, row + 1 do
				local bucket = grid[i]
				if not bucket or bucket.generation ~= generation then continue end
				for j = 1, bucket.count do connect(dot, bucket[j]) end
			end
		end
		local bucket = grid[key]
		if not bucket then
			bucket = {}
			grid[key] = bucket
		end
		if bucket.generation ~= generation then bucket.generation, bucket.count = generation, 0 end
		bucket.count = bucket.count + 1
		bucket[bucket.count] = dot
	end
end

function DotsParticle:Think(dt, w, h)
	self:Move((self.force_x + self.xinert) * dt, (self.force_y + self.yinert) * dt, w, h)
end

function DotsParticle:Paint(mx, my, force)
	surface.SetDrawColor(self.color)
	surface.DrawRect(self.x - self.w * 0.5, self.y - self.h * 0.5, self.w, self.h)
	interact(self, mx, my, force)
	local c = self.line_clr
	for i = 1, self.edgeCount do
		local other = self.near[i]
		surface.SetDrawColor(c.r, c.g, c.b, c.a * self.alpha[i])
		surface.DrawLine(other.x, other.y, self.x, self.y)
	end
end
escore2.DotsParticle = DotsParticle

local SnowParticle = {}
extend(SnowParticle, Particle2D)
function SnowParticle:Init()
    local w,h = self.panel:GetSize()
    self.line_clr = Color(200,200,200,20)
    self.x = random(0,w)
    self.y = random(0,h)
    self.w = rand(2,5)
    self.h = self.w

    self.force_x = rand(0.1, 0.6)
    self.force_y = rand(0.5, 1.2)
    self.xinert = 0
    self.yinert = 0
    self.sin_shift = random(0, 100)

    local color_shift = random(-self.w * 50, -10)
    self.color.a = self.color.a + color_shift

    local blueness = random(0, 50)
    self.color.r = self.color.r - blueness
    self.color.g = self.color.g - blueness
end

function SnowParticle:Think(dt, w, h, now)
	local dx = sin(now + self.sin_shift) * self.force_x
	self:Move((dx + self.xinert) * dt, (self.force_y + self.yinert) * dt, w, h)
end

function SnowParticle:Paint(mx, my, force)
	presentation.draw:Circle(self.x, self.y, self.w, self.color)
	interact(self, mx, my, force)
end
escore2.SnowParticle = SnowParticle

AccessorFunc(PANEL, "particle_class", "EffectClass")

function PANEL:Init()
    self.particles = {}

    self:SetMouseInputEnabled(false)
	self:SetSize(400,400)
    self:SetEffectClass(DotsParticle)
end

function PANEL:ClearParticles()
	table.Empty(self.particles)
	self.cells, self.generation = {}, 0
end

function PANEL:CreateParticles(count)
    count = count or 200
    self:ClearParticles()
    for k = 1, count do
        local particle = self.particle_class:New(self)
        particle:Init()
        table.insert(self.particles, particle)
    end
end

function PANEL:Think()
	if #self.particles == 0 then return end
	local dt, now = RealFrameTime() * 100, CurTime()
	local w, h = self:GetSize()
	if w < 2 or h < 2 then return end
	for _, particle in ipairs(self.particles) do particle:Think(dt, w, h, now) end
end

function PANEL:Paint(w, h)
	if #self.particles == 0 then return end
	if self.particle_class == DotsParticle then indexDots(self, w) end
	local x, y, force
	if escore2.addon:GetVar("mouse_interaction") then
		x, y = input.GetCursorPos()
		force = input.IsMouseDown(MOUSE_LEFT) and -50 or 50
	end
	for _, particle in ipairs(self.particles) do particle:Paint(x, y, force) end
end

vgui.Register( "escore2.particle_panel", PANEL, "DPanel" )

if IsValid(escore2.bg) then
    escore2:Build()
end
