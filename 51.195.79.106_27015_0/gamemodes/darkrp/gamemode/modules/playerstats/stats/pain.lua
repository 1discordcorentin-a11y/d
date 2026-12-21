-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/playerstats/stats/pain.lua
AddCSLuaFile()

C.Name = "pain"
C.Base = "base_float"
C.ActiveDuringIsolation = true
C.PrintName = "Pain"

C.debug_barcolor = Color(200,10,10)

C.reduce_bias = 30
C.reduce_multiplier = 1.2
C.heal_per_second = 5
C.minimal_pain_for_sound = 5
C.scream_delay_min = 2
C.scream_delay_max = 5

C.b_replicate = true
C.b_csinterp = false -- pain does not require this

if SERVER then

	local DmgProxy = class()
	function DmgProxy:constructor(dmg)
		self.dmg = dmg:GetDamage()
		self.fall = dmg:IsFallDamage()
	end
	function DmgProxy:GetDamage()
		return self.dmg
	end
	function DmgProxy:IsFallDamage()
		return self.fall
	end

	function C:CaptureState(now)
		local data = playerstats.classes:FindClassTable("base_float").CaptureState(self, now)
		data.nextscream = self:SaveClock(self.nextscream, now)
		if self.lastdamage ~= nil then
			assert(type(self.lastdamage) == "table", "Invalid pain damage proxy")
			for field in pairs(self.lastdamage) do
				assert(field == "dmg" or field == "fall", "Unknown pain damage field")
			end

			local fall = self.lastdamage:IsFallDamage()
			assert(type(fall) == "boolean", "Invalid damage fall flag")
			data.lastdamage = {dmg = self:StateNumber(self.lastdamage:GetDamage()), fall = fall}
		end
		return data
	end

	function C:RestoreState(data, now)
		playerstats.classes:FindClassTable("base_float").RestoreState(self, data, now)
		self.nextscream = self:ReadClock(data.nextscream, now)
		local damage
		if data.lastdamage ~= nil then
			local saved = self:StateTable(data.lastdamage)
			for field in pairs(saved) do
				assert(field == "dmg" or field == "fall", "Unknown pain damage field")
			end

			assert(type(saved.fall) == "boolean", "Invalid damage fall flag")
			damage = setmetatable({dmg = self:StateNumber(saved.dmg), fall = saved.fall}, DmgProxy.meta)
		end
		self.lastdamage = damage
	end

	function C:ShiftTime(elapsed)
		playerstats.classes:FindClassTable("base_float").ShiftTime(self, elapsed)
		self:ShiftClock("nextscream", elapsed)
	end

	function C:Initialize()
		self:Set(0)
		self.nextscream = 0
		-- Do not add dependencies while damage or Think iterates the stat list.
		self.player:GetStat("luck")
		self.player:GetStat("painkiller")
	end

	function C:Think()
		local painkiller = self.player:GetStat"painkiller":Get()
		self:Add(-self.heal_per_second-painkiller)
		return CurTime() + 1
	end

	function C:OnChange( change )
		if change > 0 and self:Get() > self.minimal_pain_for_sound and
		self.nextscream < CurTime() and
		PainReaction and PainReaction.MakePain then
			self.nextscream = CurTime() + math.random(self.scream_delay_min, self.scream_delay_max)
			PainReaction.MakePain( self.player, self.lastdamage )
			self.lastdamage = nil
		end
	end

	function C:OnDamage( dmg )
		local basedmg = dmg:GetDamage()
		local pl = self.player

		-- Part from pain reactions
		if basedmg <= 0 then return end
		if not pl:Alive() then return end

		-- in chance player can not feel hurt, that lucky one
		if self.player:GetStat"luck":LuckyRoll( 1, 10 ) then return end

		self.lastdamage = DmgProxy(dmg)
		self:Add(dmg:GetDamage() * (2-self.player:GetStat"painkiller":Get()/100) * 0.7 )
	end

else -- CLIENT

	local amt = 0
	local painkiller = 0

	hook.Add("Tick","playerstats_CalcPainAmt",function()
		local lp = LocalPlayer()
		-- Player has no these methods on early start
		if not lp.GetStat then return end
		-- Dead people do not pain'
		amt = lp:Health() <= 0 and 0 or amt*0.95+lp:GetStat"pain":Get()/100*0.05
		painkiller = lp:GetStat"painkiller":Get()
	end)

	function C:OnChange( amt )
		amt = math.min(amt * (1-painkiller/100),200)
	end

	--[[
	local view = {}
	hook.Add("CalcView","playerstats_PainKick",function(ply,pos,ang,fov)
		local pwr = math.max(0,amt)*0.08
		ang:Set(ang + Angle(math.sin(RealTime()*2)*8*pwr,math.sin(RealTime()*2.3)*8*pwr,math.sin(RealTime()*0.7)*5*pwr))
		fov = fov + pwr*2
	end)
	]]

	local mat_overlay = Material"gui/screenoverlay_soft"
	local mat_painoverlay = Material"gui/painoverlay"
	local mtx_painoverlay = Matrix()
	local vec_center = Vector(0.5,0.5,0)

	local col_screenoverlay = Color(128,0,0,96)

	local veins_begin = 0.3

	local overlay_minimum = 1/256

	--print"pain reloaded"
	hook.Add("HUDPaintBackground","playerstats_PainEffects",function()
		--[[ DEBUG
		surface.SetTextPos(32,32)
		surface.SetTextColor(color_white)
		surface.SetFont"BudgetLabel"
		surface.DrawText("Kick amount :" .. kickamt)
		-- ]]

		if amt < overlay_minimum then return end
		local w, h = ScrW(), ScrH()

		mat_overlay:SetFloat("$edgesoftnessstart",1.9-amt)
		mat_overlay:SetFloat("$edgesoftnessend",1-amt)
		render.SetMaterial(mat_overlay)
	--	col_screenoverlay.a = amt*64
		render.DrawQuad(Vector(),Vector(w,0,0),Vector(w,h,0),Vector(0,h,0),col_screenoverlay)

		if amt > veins_begin then
			local heartbeat = math.pow(math.sin(RealTime()*math.pi),8)
			local heartbeat2 = math.pow(math.sin((RealTime()+0.1)*math.pi),8)
			local softstart = math.pow(1-(amt-veins_begin)/(1-veins_begin)+heartbeat*0.03,5)
			local softend = softstart-0.3
			local softstart2 = math.pow(1-(amt-veins_begin)/(1-veins_begin)+heartbeat2*0.03,5)+0.2
			local softend2 = softstart2-0.3

			local mtxscale = heartbeat*0.003
			local mtxscale2 = heartbeat2*0.003

			mat_painoverlay:SetFloat("$edgesoftnessstart", softstart)
			mat_painoverlay:SetFloat("$edgesoftnessend", softend)
			mtx_painoverlay:Identity()
			mtx_painoverlay:Translate(vec_center)
			mtx_painoverlay:Scale(Vector(1+mtxscale,1-mtxscale,1))
			mtx_painoverlay:Translate(-vec_center)
			mat_painoverlay:SetMatrix("$basetexturetransform",mtx_painoverlay)

			render.SetMaterial(mat_painoverlay)
			render.DrawScreenQuad()

			mat_painoverlay:SetFloat("$edgesoftnessstart", softstart2)
			mat_painoverlay:SetFloat("$edgesoftnessend", softend2)
			mtx_painoverlay:Identity()
			mtx_painoverlay:Translate(vec_center)
			mtx_painoverlay:Scale(Vector(0.8-mtxscale2,0.8+mtxscale2,1))
			mtx_painoverlay:Translate(-vec_center)
			mat_painoverlay:SetMatrix("$basetexturetransform",mtx_painoverlay)

			render.DrawScreenQuad()
		end
	end)

end

