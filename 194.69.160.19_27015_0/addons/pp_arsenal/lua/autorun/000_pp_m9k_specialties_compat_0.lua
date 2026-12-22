-- oink.industries
-- lua source: addons/pp_arsenal/lua/autorun/000_pp_m9k_specialties_compat.lua
if SERVER then
    AddCSLuaFile()

    local function patchImprovisedExplosive()
        local stored = scripted_ents.GetStored("m9k_improvised_explosive")
        local definition = stored and stored.t
        if not istable(definition) or definition.PPEmitSoundCompat then return end
        definition.PPEmitSoundCompat = true

        function definition:TinyExplo()
            if not IsValid(self) then return end
            if not IsValid(self.Owner) then
                self:Remove()
                return
            end

            local effectdata = EffectData()
            effectdata:SetOrigin(self:GetPos())
            effectdata:SetNormal(Vector(0, 0, 1))
            effectdata:SetEntity(self)
            effectdata:SetScale(1)
            effectdata:SetRadius(67)
            effectdata:SetMagnitude(8)
            util.Effect("m9k_gdcw_cinematicboom", effectdata)
            util.Effect("HelicopterMegaBomb", effectdata)
            util.Effect("ThumperDust", effectdata)

            util.BlastDamage(self, self.Owner, self:GetPos(), 100, 60)
            util.ScreenShake(self:GetPos(), 1500, 255, 2.25, 800)
            self:EmitSound(
                "ambient/explosions/explode_" .. math.random(1, 4) .. ".wav",
                90,
                100,
                1,
                CHAN_AUTO
            )
            self:Remove()
        end
    end

    timer.Simple(0, patchImprovisedExplosive)
    hook.Add("InitPostEntity", "PP_M9K_Specialties_Compat", patchImprovisedExplosive)
    hook.Add("OnReloaded", "PP_M9K_Specialties_Compat", function()
        timer.Simple(0, patchImprovisedExplosive)
    end)
    return
end

if PP_M9K_SPECIALTIES_LANGUAGE_COMPAT then return end
PP_M9K_SPECIALTIES_LANGUAGE_COMPAT = true

local originalLanguageAdd = language.Add
language.Add = function(key, value)
    if key == "ent_mad_c4" and not isstring(value) then
        value = "C4"
    end
    return originalLanguageAdd(key, value)
end

