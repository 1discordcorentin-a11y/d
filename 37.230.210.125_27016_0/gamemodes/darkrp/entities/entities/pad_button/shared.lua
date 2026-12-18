-- oink.industries
-- lua source: gamemodes/darkrp/entities/entities/pad_button/shared.lua
AddCSLuaFile()
ENT.Type = 'anim'
ENT.Base = 'pad_base'
ENT.Spawnable = false
ENT.AdminSpawnable = false

if SERVER then
    function ENT:Initialize()
        self:SetModel('models/maxofs2d/button_05.mdl')
        self.BaseClass.Initialize(self)
        local phys = self:GetPhysicsObject()
        phys:EnableMotion(false)
        self.PropParrent = {}
	    self.HoldLength = 4
    end
	
	function ENT:AddProp(ent)
        table.insert(self.PropParrent ,ent)
        ent.FadingDoor = true
        ent.PadOwned = self
	end 
    function ENT:Use(activator, caller, type, value)
        if not self:PlayerCanUse(activator) then return end
	
        for k, v in pairs(self.PropParrent) do
            if IsValid(v) then 
                if v.Faded then 
                    v:UnFade()
                    self:SetStatus(0)
                else
                    v:Fade()
                    self:SetStatus(1)
                end 
            end 
        end 
        self:SetNextUse(activator, 1)
    end

    function ENT:OnRemove()
        for k, v in pairs(self.PropParrent) do
            if IsValid(v) and v.Faded == true then 
                v:UnFade()
            end 
        end 
    end 

    function ENT:UseSingle()
        self:SetStatus(1)
        for k, v in pairs(self.PropParrent) do
            if IsValid(v) then 
                v:Fade()
            end 
        end
        timer.Simple( self.HoldLength, function() 
            if !IsValid(self) then return end 
            self:SetStatus(0)
            for k, v in pairs(self.PropParrent) do
                if IsValid(v) then 
                    v:UnFade()
                end 
            end 
        end )
    
    end 

else
    function ENT:Think()
        self:UpdateLever()
    end

    function ENT:UpdateLever()
        self.PosePosition = self.PosePosition or 0
        self.PosePosition = math.Approach(self.PosePosition, self:IsPropsFaded() and 1 or 0, 0.1)
        self:SetPoseParameter("switch", self.PosePosition)
        self:InvalidateBoneCache()
    end
end

function ENT:CanHack()
    return false
end

