-- oink.industries
-- lua source: addons/drones_rewrite/lua/effects/dronesrewrite_beam.lua
-- Кешируем материалы один раз вне функций. 
-- Это избавляет от лишней нагрузки, так как Material() больше не вызывается каждый кадр.
local matLaser = Material("effects/laser1")
local matGlow = Material("sprites/light_glow02_add")

function EFFECT:Init(data)
	self.startPos = data:GetStart()
	self.endPos = data:GetOrigin()
	
	local clr = data:GetAngles()
	self.color = Color(clr.x, clr.y, clr.z)
	
	self.entity = data:GetEntity()
	self.dieTime = CurTime() + 0.05

	-- Проверяем, существует ли энтити (дрон) на момент создания эффекта
	if IsValid(self.entity) then
		self:SetRenderBoundsWS(self.entity:LocalToWorld(self.startPos), self.endPos)
	else
		-- Если дрона уже нет, обнуляем время жизни, чтобы эффект безопасно удалился
		self.dieTime = 0 
	end
end

function EFFECT:Think()
	-- Если энтити удалили (например, дрон взорвался во время выстрела), прекращаем эффект
	if not IsValid(self.entity) then return false end
	
	return CurTime() < self.dieTime
end

function EFFECT:Render()
	-- Дополнительная защита перед рендером
	if not IsValid(self.entity) then return end

	local start = self.entity:LocalToWorld(self.startPos)

	render.SetMaterial(matLaser)
	render.DrawBeam(start, self.endPos, math.Rand(6, 16), 1, math.Rand(1, 5), self.color)

	render.SetMaterial(matGlow)
	render.DrawSprite(self.endPos, math.random(32, 64), math.random(32, 64), self.color)

	-- Кешируем нормаль вектора, чтобы не высчитывать её дважды для спрайтов
	local normal = (start - self.endPos):GetNormal()
	
	render.DrawSprite(self.endPos + normal * 8, 32, 32, self.color)
	render.DrawSprite(self.endPos + normal * 16, 16, 16, self.color)
end
