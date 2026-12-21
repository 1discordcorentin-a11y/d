-- oink.industries
-- lua source: gamemodes/darkrp/entities/effects/fas2_ef_muzzleflash/init.lua
local att, ent, ply, dlight, w, CT

function EFFECT:Init(ef)
	CT = CurTime()
	
	if IsValid(ef:GetEntity()) then
		ent = ef:GetEntity()
		ply = ent.Owner

		if IsValid(ply) then
			if ply:ShouldDrawLocalPlayer() then
				w = ent.W_Wep

				if not IsValid(w) then
					return
				end

				PrintTable(w:GetAttachments())


				if w then
					att = w:GetAttachment(w:LookupAttachment("muzzle"))

					if not att then
						att = w:GetAttachment(1)
					end
					
					if att then
						if not ent.dt.Suppressed then
							ParticleEffect(ent.MuzzleEffect, att.Pos, att.Ang, att)

							local light = DynamicLight(ent:EntIndex())
							light.Pos = att.Pos
							light.Size = 400
							light.DieTime = CurTime() + 0.01
							light.Decay = 256 * 5
							light.r = 255
							light.g = 170
							light.b = 100
							light.Brightness = 5
							light.Style = 0
						else
							ParticleEffect("muzzleflash_suppressed", att.Pos, att.Ang, att)
						end
					end
				else
					att = ent:GetAttachment(1)
					
					if att then
						if not ent.dt.Suppressed then
							ParticleEffect(ent.MuzzleEffect, att.Pos, att.Ang, att)
							
							local light = DynamicLight(ent:EntIndex())
							light.Pos = att.Pos
							light.Size = 400
							light.DieTime = CurTime() + 0.01
							light.Decay = 256 * 5
							light.r = 255
							light.g = 170
							light.b = 100
							light.Brightness = 5
							light.Style = 0
						else
							ParticleEffect("muzzleflash_suppressed", att.Pos, att.Ang, att)
						end
					end
				end
			end
		end
	end
	
	self.DieTime = CT + 0.01
end

function EFFECT:Think()
	if not IsValid(self.Emitter) then
		return false
	end
	
	if CurTime() > self.DieTime then
		self.Emitter:Finish()
		return false
	else
		return true
	end
end

function EFFECT:Render()
end
