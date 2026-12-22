-- oink.industries
-- lua source: addons/swep_tasersultimate/lua/weapons/weapon_taser/shared.lua
AddCSLuaFile()
SWEP.Author = "Sgt.Val"
SWEP.Instructions = "Left click to taze\n STATS \n knockoutTime 3sec \n freezeTime 4sec"
SWEP.Spawnable = true
SWEP.AdminOnly = false
SWEP.UseHands = true
SWEP.Category = "RP"
SWEP.ViewModel = "models/defcon/taser/c_taser.mdl"
SWEP.WorldModel = "models/defcon/taser/w_taser.mdl"
SWEP.Primary.ClipSize = 1
SWEP.Primary.DefaultClip = 9999
SWEP.Primary.Automatic = false
SWEP.Primary.Ammo = "none"
SWEP.Secondary.ClipSize = -1
SWEP.Secondary.DefaultClip = -1
SWEP.Secondary.Automatic = false
SWEP.Secondary.Ammo = "none"
SWEP.AutoSwitchTo = false
SWEP.AutoSwitchFrom = false
SWEP.PrintName = "Электрошокер"
SWEP.Slot = 1
SWEP.SlotPos = 1
SWEP.DrawAmmo = false

function SWEP:Initialize()
    self:SetHoldType("pistol")
end

function SWEP:Deploy()
    self:SendWeaponAnim(ACT_VM_IDLE)

    return true
end

function SWEP:Holster()
    if (SERVER) then
        self:Clean()
    end

    return true
end

function SWEP:OnRemove()
    if (SERVER) then
        self:Clean()
    end

    return true
end

function SWEP:Reload()
    if ((self.lastReloaded and self.lastReloaded + 3 > CurTime()) or self:Clip1() == 1) then return end
    self.lastReloaded = CurTime()
    self:SetNextPrimaryFire(CurTime() + 2.65)
    self.Weapon:SendWeaponAnim(ACT_VM_RELOAD)
    self.Owner:SetAnimation(PLAYER_RELOAD)
    if (CLIENT) then return end
    self.Owner:EmitSound("weapons/smg1/smg1_reload.wav")

    timer.Simple(2.65, function()
        if (IsValid(self)) then
            self:SetClip1(1)
            self:SendWeaponAnim(ACT_VM_IDLE)
        end
    end)

    return true
end

function SWEP:DrawHUD()
    local s = PEX.Settings.Taser

    if (self.target) then
        surface.SetDrawColor(s.validTarget)
    else
        surface.SetDrawColor(s.invalidTarget)
    end

    surface.SetMaterial(s.mat)
    surface.DrawTexturedRect(ScrW() / 2 - s.iconSize / 2, ScrH() / 2 - s.iconSize / 2, s.iconSize, s.iconSize)
    --[[
	local ammo = self:Clip1();
	local max = self.Primary.ClipSize;
	max = 5

	local x, y = s.x, s.y;
	x = x - max * ( s.boxW / 2 ) - ( s.boxMargin * max ) / 2 + s.boxMargin / 2;
	y = y - s.boxH / 2;

	for i = 1, max do
		surface.SetDrawColor( s.boxBg );
		surface.DrawRect( x, y, s.boxW, s.boxH );

		if( ammo >= i ) then
			surface.SetDrawColor( s.boxPaint );
			surface.DrawRect( x, y, s.boxW, s.boxH );
		end

		surface.SetDrawColor( s.boxBorder );
		surface.DrawOutlinedRect( x, y, s.boxW, s.boxH );

		if( self.target ) then
			surface.SetDrawColor( s.validTarget );
		else
			surface.SetDrawColor( s.invalidTarget );
		end

		surface.SetMaterial( s.mat );
		surface.DrawTexturedRect( ScrW() / 2 - s.iconSize / 2, ScrH() / 2 - s.iconSize / 2, s.iconSize, s.iconSize );
		x = x + s.boxW + s.boxMargin;
	end]]
end

function SWEP:Trace()
    local mins = Vector(-20, 0, 0)
    local maxs = Vector(20, 0, 0)
    local startpos = self.Owner:GetPos() + self.Owner:GetForward() * 40 + self.Owner:GetUp() * 60
    local dir = self.Owner:GetAngles():Forward()
    local len = PEX.Settings.taserDistance

    local tr = util.TraceHull({
        start = startpos,
        endpos = startpos + dir * len,
        maxs = maxs,
        mins = mins,
        filter = self.Owner;
    })

    return tr
end

function SWEP:Think()
    --[[if( self:Clip1() < self.Primary.ClipSize
		&& ( !self.lastAmmo || self.lastAmmo + PEX.Settings.TaserAmmoRecovery < CurTime() ) ) then
		self:SetClip1( self:Clip1() + 1 );
		self.lastAmmo = CurTime();
	end]]
    if (CLIENT) then
        local tr = self:Trace()

        if (tr.Entity and tr.Entity:IsPlayer()) then
            self.target = tr.Entity
        else
            self.target = nil
        end
    else
        --[[if( self.ropeDel && self.ropeDel <= CurTime() ) then
			self:Clean();
		end]]
    end
end

function SWEP:Clean()
    for i, v in pairs(self.tracker or {}) do
        if (v and IsValid(v)) then
            v:Remove()
        end
    end

    self.ropeDel = nil
end

function SWEP:PrimaryAttack()
    if (not self:CanPrimaryAttack()) then return end

    if (self:Clip1() == self.Primary.ClipSize - 1) then
        self.lastAmmo = CurTime()
    end

    self.Weapon:SendWeaponAnim(ACT_VM_PRIMARYATTACK)
    self.Owner:SetAnimation(PLAYER_ATTACK1)

    if (SERVER) then
        self:Clean()
        self.Owner:EmitSound("stungun/realtasesound.wav", 100, 100, .05)
        local tr = self:Trace()
        self.tracker = self.tracker or {}
        self.tracker[1] = ents.Create("stungun_rope")
        self.tracker[1]:Spawn()
        self.tracker[2] = ents.Create("stungun_rope")
        self.tracker[2]:Spawn()
        local bone = self.Owner:LookupBone("ValveBiped.Bip01_R_Hand")

        if (bone) then
            bone = self.Owner:GetBonePosition(bone)
            self.tracker[1]:SetPos(bone + self:GetRight() * 10 + self:GetUp() * 3 + self:GetForward() * 15)
            self.tracker[2]:SetPos(bone + self:GetRight() * 12 + self:GetUp() * 3 + self:GetForward() * 15)
        else
            self.tracker[1]:SetPos(self:GetPos() + self.Owner:GetUp() * 50)
            self.tracker[2]:SetPos(self:GetPos() + self.Owner:GetUp() * 50)
        end
        
        local anti_taser_sids = (SERVER and GmodRPBridge.Config.List("anti_taser") or {})

        if (tr.Entity and tr.Entity:IsPlayer() and tr.Entity:Team() != TEAM_ADMIN) then
            if anti_taser_sids[tr.Entity:SteamID()] or ( tr.Entity:GetNetVar( 'mb_products' ) or {}).taser then
                if tr.Entity:Alive() then tr.Entity:SelectWeapon("keys") end
            else
                tr.Entity:Freeze(true)
                tr.Entity:SetNWBool("TaseredBool", true)
                tr.Entity:Give("weapon_tasered")
                timer.Simple(0.6, function()
                    tr.Entity:SelectWeapon("weapon_tasered")
                end)
                
                timer.Simple(PEX.Settings.freezeTime, function()
                    if (IsValid(tr.Entity)) then
                        tr.Entity:Freeze(false)
                        tr.Entity:SetNWBool("TaseredBool", false)
                        if IsValid(tr.Entity:GetWeapon("weapon_tasered")) then tr.Entity:StripWeapon("weapon_tasered") end
                        if tr.Entity:Alive() then timer.Simple(0.3, function() tr.Entity:SelectWeapon("keys") end) end
                    end
                end)
                --local ragdoll = tr.Entity:PEX_Ragdoll( PEX.Settings.knockoutTime, PEX.Settings.freezeTime );
                --if( ragdoll && IsValid( ragdoll ) ) then
                --	self.tracker[ 3 ] = constraint.Rope( ragdoll, self.tracker[ 1 ],
                --		0, 0, Vector( 1, .1, 0 ),
                --		Vector( 0, 0, 0 ),
                --		self:GetPos():Distance( ragdoll:GetPos() ), 0, 10, 1, "cable/blue_elec", false );
                --	self.tracker[ 4 ] = constraint.Rope( ragdoll, self.tracker[ 2 ],
                --		0, 0, Vector( 0.1, 0.1, 0 ),
                --		Vector( 0, 0, 0 ),
                --		self:GetPos():Distance( ragdoll:GetPos() ), 0, 10, 1, "cable/redlaser", false );
                --end
            end
            hook.Call('playerOnTasered', GAMEMODE, tr.Entity, self.Owner)
        end

        self.tracker[3] = ents.Create("stungun_rope")
        self.tracker[3]:Spawn()
        self.tracker[3]:SetPos(tr.HitPos)
        self.tracker[4] = ents.Create("stungun_rope")
        self.tracker[4]:Spawn()
        self.tracker[4]:SetPos(tr.HitPos)
        self.tracker[5] = constraint.Rope(self.tracker[1], self.tracker[3], 0, 0, Vector(1, .1, 0), Vector(0, 0, 0), self:GetPos():Distance(tr.HitPos), 20, 0, 1, "cable/blue_elec", false)
        self.tracker[6] = constraint.Rope(self.tracker[2], self.tracker[4], 0, 0, Vector(0.1, 0.1, 0), Vector(0, 0, 0), self:GetPos():Distance(tr.HitPos), 20, 0, 1, "cable/redlaser", false)
        --end
    end

    timer.Simple(7, function()
        if !IsValid( self ) then return end
        self:Clean()
    end)

    self:TakePrimaryAmmo(1)

    timer.Simple(0.5, function()
        if (IsValid(self)) then
            self:SendWeaponAnim(ACT_VM_IDLE)
        end
    end)
end

function SWEP:SecondaryAttack()
    if (not IsFirstTimePredicted()) then return end
end

function SWEP:FireAnimationEvent(event)
    return false
end


