-- oink.industries
-- lua source: addons/pp_arsenal/lua/weapons/arc9_base/sh_effects.lua
function SWEP:DoEffects()
    if !IsFirstTimePredicted() then return end
    if self:GetProcessedValue("NoMuzzleEffect", true) then return end
    local data = EffectData()
    data:SetEntity(self)
    data:SetAttachment(self:GetQCAMuzzle())
    util.Effect("arc9_muzzleeffect", data, true)
end

function SWEP:GetQCAMuzzle()
    local processedValue = self.GetProcessedValue
    return processedValue(self, "MuzzleEffectQCA", !processedValue(self, "Akimbo", true))
end

function SWEP:GetQCAEject()
    local processedValue = self.GetProcessedValue
    return processedValue(self, "CaseEffectQCA", !processedValue(self, "Akimbo", true))
end


function SWEP:DoEject(index, attachment)
    if !IsFirstTimePredicted() then return end
    -- Les anciens événements secondaires éjectaient des maillons de bande.
    if index and index != 0 then return end
    if self:GetProcessedValue("NoShellEject", true) then return end
    local data = EffectData()
    data:SetEntity(self)
    data:SetAttachment(attachment or self:GetQCAEject())
    util.Effect("arc9_shelleffect", data, true)
end

function SWEP:GetTracerOrigin()
    local ow = self:GetOwner()
    local vm = ow.GetViewModel and ow:GetViewModel() or nil
    local wm = ow != LocalPlayer() or ow:IsNPC() or !ow:IsValid() or !vm:IsValid() or ow:ShouldDrawLocalPlayer()
    local att = self:GetQCAMuzzle()
    local muzz = self

    if !wm then
        muzz = vm
    end

    if muzz and muzz:IsValid() then
        local posang = muzz:GetAttachment(att)
        if !posang then return muzz:GetPos() end
        local pos = posang.Pos

        return pos
    end
end

function SWEP:GetMuzzleDevice(wm, n)
    if self:GetProcessedValue("IgnoreMuzzleDevice", true) then
        if wm then return self:GetWM() else return self:GetVM() end
    end

    local model
    local muzz
    local nthShot = n or self:GetNthShot()

    local ubgl = self:GetUBGL()

    if wm then
        model = self.WModel
        muzz = self:GetWM()

        if ubgl and self.MuzzleDeviceUBGLWM then
            if istable(self.MuzzleDeviceUBGLWM) then
                return self.MuzzleDeviceUBGLWM[(nthShot % #self.MuzzleDeviceUBGLWM) + 1]
            else
                return self.MuzzleDeviceUBGLWM
            end
        elseif self.MuzzleDeviceWM then
            if istable(self.MuzzleDeviceWM) then
                return self.MuzzleDeviceWM[(nthShot % #self.MuzzleDeviceWM) + 1]
            else
                return self.MuzzleDeviceWM
            end
        end
    else
        model = self.VModel
        muzz = self:GetVM()

        if ubgl and self.MuzzleDeviceUBGLVM then
            if istable(self.MuzzleDeviceUBGLVM) then
                return self.MuzzleDeviceUBGLVM[(nthShot % #self.MuzzleDeviceUBGLVM) + 1]
            else
                return self.MuzzleDeviceUBGLVM
            end
        elseif self.MuzzleDeviceVM then
            if istable(self.MuzzleDeviceVM) then
                return self.MuzzleDeviceVM[(nthShot % #self.MuzzleDeviceVM) + 1]
            else
                return self.MuzzleDeviceVM
            end
        end
    end

    if model then
        for i, k in pairs(model) do
            if k.IsMuzzleDevice then
                return k
            end
        end
    end

    return muzz
end


