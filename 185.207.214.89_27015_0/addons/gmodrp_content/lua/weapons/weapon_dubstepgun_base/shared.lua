-- oink.industries
-- lua source: addons/gmodrp_content/lua/weapons/weapon_dubstepgun_base/shared.lua
/*============================================================================================

    DubstepGun Addon-recoded: Created By Auzlex

    Under the copyright (C) protection of DMCA.

    My Terms are simply are:

    You can edit and learn the code freely however you shall not claim or be proud for any
    additional modificaitons to the current script, doing so i will have to take serious action of
    punching your face in or simply hunting you and your scripted modified version of this mod like a raccoon in the woods.

    Anyways you will not learn anything from just looking and copying bits of code, I suggest you
    attemp to make a addon/mod that is 100% made by you and that you can be proud of it without the
    shame of using someone else code, in other words learn by building up your skill.

    You shall not:

        - Re-upload to another site or workshop even spamming the description of who oringally made it and a link to the orignal addon.
        - Claim that you made any bit of this script.

    Final and last statement JUST DONT STEAL ANYTHING, and thank you for your great time for reading all
    of this.

============================================================================================*/

if SERVER then
    AddCSLuaFile("shared.lua");
end

SWEP.Weight = 10
SWEP.AutoSwitchTo = false
SWEP.AutoSwitchFrom = false
SWEP.FiresUnderwater = false
SWEP.Base = "weapon_base"
SWEP.BounceWeaponIcon = false
SWEP.Spawnable	= false

SWEP.SkinType = 0
SWEP.MusicString = "sound/weapons/dubstepgun/songs/classical.mp3"
SWEP.MusicDullString = "weapons/dubstepgun/songs/dullsounds/classicaln_loop.wav"
SWEP.MaterialString = ""
SWEP.WeaponID = nil
SWEP.IsPlayingSong = false

if ( CLIENT ) then

    SWEP.PrintName = "Dubstepgun base"
    SWEP.Author = "Auzlex"
    SWEP.Instructions = "Wait what? how did you get this this is not to be found!"
    SWEP.Contact = "bluevortexdev@gmail.com"
    SWEP.Purpose = "Wait what? how did you get this this is not to be found!"

    SWEP.Category = "Other"
    SWEP.Slot = 4
    SWEP.SlotPos = 4
    SWEP.DrawAmmo = false
    SWEP.DrawCrosshair = true
    SWEP.Icon = "noicon"

end

local BarColor = {
    [0] = Color(190, 0, 0), -- Over 0% -> Red
    [5] = Color(255, 255, 0), -- Over 25 % -> Yellow
    [10] = Color(0, 255, 0), -- Over 50% -> Green
    [15] = Color(100, 255, 100) -- Over 50% -> Green
}

function GetBarColor(p)
    local barcolor = Color(0,0,0)

    for i,v in pairs(BarColor) do
        if p > i then
            barcolor = v
        end
    end

    return barcolor
end

SWEP.WElements = {
    ["dubstepgun"] = { type = "Model", model = "models/mark2580/sr4/dubstepgun.mdl", bone = "ValveBiped.Bip01_R_Hand", rel = "", pos = Vector(0.842, -3.415, 1.97), angle = Angle(-164.805, 176.494, 0), size = Vector(1, 1, 1), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = SWEP.SkinType, bodygroup = {} }
}
SWEP.VElements = { //-2.845
    ["firstperson_dubstepgun"] = { type = "Model", model = "models/mark2580/sr4/dubstepgun.mdl", bone = "base", rel = "", pos = Vector(-4.561, 7.835, -1.481), angle = Angle(90, -90, 0), size = Vector(1, 1, 1), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = SWEP.SkinType, bodygroup = {} },
    ["hud"] = { type = "Quad", bone = "base", rel = "firstperson_dubstepgun", pos = Vector(18.766, -5.689, 10.895), angle = Angle(86.945, 6.793, 1.986), size = 0.174,
    draw_func = function()

        local w, h = 25, 50

        --draw.RoundedBox( 0, -13, -27, w, h, Color( 40, 40, 40, 30 ) )

        local bars = 25
        local ffttable = {}
        local FFTTableSmooth = {}

        if IsValid( ClientStation ) then

            ClientStation:FFT( ffttable, bars )

            for k=1, bars do

                FFTTableSmooth[k] = 0

            end

            for k=1, bars do

                if ffttable[k] == nil then ffttable[k] = 0 end

                FFTTableSmooth[k] = Lerp( 20 * FrameTime(), FFTTableSmooth[k], ffttable[k] * 100 )

                local barcolor = GetBarColor(k * 1)
                draw.RoundedBox( 0,  (( k * 2.5 )/2)-14, 20, 1, -FFTTableSmooth[k], barcolor )

            end

        end

    end
    }
}


SWEP.AdminOnly	= false
SWEP.UseHands 	= true
SWEP.ViewModel = "models/weapons/c_rpg.mdl"
SWEP.WorldModel = "models/weapons/w_rocket_launcher.mdl"
SWEP.ShowWorldModel = false
SWEP.ShowViewModel = true
SWEP.HoldType = "rpg"

SWEP.PreventEffectSpam = false
SWEP.PreventEffectSpam2 = false
SWEP.AllowBounce = false

SWEP.ViewModelBoneMods = {
    ["ValveBiped.Bip01_R_Hand"] = { scale = Vector(1, 1, 1), pos = Vector(-22, -10, -4), angle = Angle( 90, 0, 40) }
}

SWEP.Primary.Damage = 0
SWEP.Primary.TakeAmmo = 0
SWEP.Primary.ClipSize = -1
SWEP.Primary.Ammo = "none"
SWEP.Primary.DefaultClip = 0

SWEP.Secondary.Damage = 0
SWEP.Secondary.TakeAmmo = 0
SWEP.Secondary.ClipSize = -1
SWEP.Secondary.Ammo = "none"
SWEP.Secondary.DefaultClip = 0

SWEP.DisableDullMusic = false;
SWEP.HasInitialized = false;
SWEP.LastOwner = NULL;

--[[

    Swep Functions

]]--

function SWEP:BeginWeaponSetUp()

    if self.HasInitialized then
        return
    end

    if !IsValid( self.Owner ) then
        MsgN( "An error occured when deplying the dubstep gun, self.owner does not exist!" )
        return
    end

    -- say we have initialized
    self.HasInitialized = true;

    if CLIENT then

        if ( game.SinglePlayer() ) then
            self.WeaponID = tostring( "singleplayer_game" );
        else
            self.WeaponID = tostring( self.Owner:SteamID() );
        end

    end

    if SERVER then

        if ( game.SinglePlayer() ) then
            self.WeaponID = tostring( "singleplayer_game" );
        else
            self.WeaponID = tostring( self.Owner:SteamID() );
        end

        print("server," .. self.WeaponID)

        self.Owner:SetNWString( "dubstepgun.id", self.WeaponID )
        self.Owner:SetNWString( "dubstepgun.song", self.MusicString )

        util.AddNetworkString( "dubstepgun.network.trigger.id=" .. self.WeaponID )
        util.AddNetworkString( "dubstepgun.network.fire.id=" .. self.WeaponID )
        util.AddNetworkString( "dubstepgun.network.fire.treb.id=" .. self.WeaponID )

        net.Receive( "dubstepgun.network.fire.id=" .. self.WeaponID, function( Length, Ply )

            if !IsValid( self.Owner ) then self:EndMusic() return end //or !IsValid( self.Weapon )
            if self.PreventEffectSpam == true then return end

            self.PreventEffectSpam = true
            self.AllowBounce = true

            timer.Simple( 0.3, function() self.PreventEffectSpam = false end )
            timer.Simple( 0.45, function() self.AllowBounce = false end )

            if IsValid( Ply ) then

                if Ply:Alive() then

                    local tr = self.Owner:GetEyeTrace()

                    local effectdata = EffectData()
                    effectdata:SetOrigin( tr.HitPos )
                    util.Effect( "dubstep_wub_effect", effectdata, true, true )

                    local effectdata = EffectData()
                    effectdata:SetOrigin( tr.HitPos )
                    effectdata:SetStart( self.Owner:GetShootPos() )
                    effectdata:SetScale( 5 )
                    effectdata:SetAttachment( 1 )
                    effectdata:SetEntity( self.Weapon )
                    util.Effect( "dubstep_wub_beam", effectdata, true, true )

                    util.BlastDamage( self.Weapon, self.Owner, tr.HitPos, 250, 150 )

                end

            end

        end )

        net.Receive( "dubstepgun.network.fire.treb.id=" .. self.WeaponID, function( Length, Ply )

            if !IsValid( self ) then return end
            if !IsValid( self.Owner ) or !IsValid( self.Weapon ) then return end
            if self.PreventEffectSpam2 == true then return end

            self.PreventEffectSpam2 = true
            //self.AllowBounce = true

            timer.Simple( 0.3, function() self.PreventEffectSpam2 = false end )
            //timer.Simple( 0.45, function() self.AllowBounce = false end )

            if IsValid( Ply ) then

                if Ply:Alive() and Ply == self.Owner then

                local tr = self.Owner:GetEyeTrace()

                //local righthand = self.Owner:LookupAttachment("0")
                local posang = self.Owner:GetAttachment(1)

                local effectdata = EffectData()
                effectdata:SetOrigin( posang.Pos + posang.Ang:Right()*2 )//posang.Pos + posang.Ang:Forward()*10 + posang.Ang:Up()*9.5 + posang.Ang:Right() * 5 )
                effectdata:SetEntity( self.Weapon )
                effectdata:SetNormal( tr.HitNormal )
                util.Effect( "dubstep_wub_treb_effect", effectdata, true, true )


                --[[local effectdata = EffectData()
                effectdata:SetOrigin( tr.HitPos )
                effectdata:SetStart( self.Owner:GetShootPos() )
                effectdata:SetScale( 5 )
                effectdata:SetAttachment( 1 )
                effectdata:SetEntity( self.Weapon )
                util.Effect( "dubstep_wub_beam", effectdata, true, true )]]

                //util.BlastDamage( self.Weapon, self.Owner, tr.HitPos, 250, 150 )

                end

            end

        end )

    end

end

function SWEP:Initialize()

    self:SetWeaponHoldType( self.HoldType )

    if CLIENT then

        // Create a new table for every weapon instance
        self.VElements = table.FullCopy( self.VElements )
        self.WElements = table.FullCopy( self.WElements )
        self.ViewModelBoneMods = table.FullCopy( self.ViewModelBoneMods )

        self:CreateModels(self.VElements) // create viewmodels
        self:CreateModels(self.WElements) // create worldmodels

        // init view model bone build function
        if IsValid(self.Owner) then
            local vm = self.Owner:GetViewModel()
            if IsValid(vm) then
                self:ResetBonePositions(vm)

                // Init viewmodel visibility
                if (self.ShowViewModel == nil or self.ShowViewModel) then
                    vm:SetColor(Color(255,255,255,255))
                else
                    // we set the alpha to 1 instead of 0 because else ViewModelDrawn stops being called
                    vm:SetColor(Color(255,255,255,1))
                    // ^ stopped working in GMod 13 because you have to do Entity:SetRenderMode(1) for translucency to kick in
                    // however for some reason the view model resets to render mode 0 every frame so we just apply a debug material to prevent it from drawing
                    vm:SetMaterial("Debug/hsv")
                end
            end
        end

    end

    return true
end

--[[

    Music SWEP functions

]]--

function SWEP:BeginMusic()

    if self.WeaponID == nil then return false end

    if not self.IsPlayingSong then

        if SERVER then

            --umsg.Start( self.WeaponID, self.Owner )
            --umsg.Bool( true ) -- true to play the set song, false to stop music
            --umsg.String( self.MusicString )
            --umsg.Entity( self.Owner )
            --umsg.Bool( false )
            --umsg.End()

            net.Start( "dubstepgun.network.trigger.id=" .. self.WeaponID )
            net.WriteBool( true ) 					-- tells the client side from the server that we wish to set and play the song being sent
            net.WriteString( self.MusicString ) 	-- the desired music string to be played/set
            net.WriteEntity( self.Owner ) 			-- old write entity used to send the owner the weapon still needed just in case i change the net.send
            net.WriteBool( false )					-- boolean used to determine if the music string is URL, this is used because It was hard to determine if something is a URL in lua and dont have the time to make a function for that now
            --net.Send( self.Owner ) 					-- send this net only to the owner of the weapon this may be change in the future
            net.Broadcast() -- send to all clients

            self.Owner:SetNWBool("dubstepgun.isplaying", true) -- set a network boolean that yes this player is playing

        end

        self.IsPlayingSong = true

    end

end

function SWEP:EndMusic()

    if self.WeaponID == nil then return false end

    if self.IsPlayingSong then

        if SERVER then

            -- umsg.Start( self.WeaponID, self.Owner )
            -- umsg.Bool( false ) -- true to play the set song, false to stop music
            -- umsg.String( self.MusicString )
            -- umsg.Entity( self.Owner )
            -- umsg.Bool( false )
            -- umsg.End()

            net.Start( "dubstepgun.network.trigger.id=" .. self.WeaponID )
            net.WriteBool( false ) -- tells the client side from the server that we wish to set and play the song being sent
            net.WriteString( self.MusicString ) -- the desired music string to be played/set
            net.WriteEntity( self.Owner ) 		-- old write entity used to send the owner the weapon still needed just in case i change the net.send
            net.WriteBool( false )				-- boolean used to determine if the music string is URL, this is used because It was hard to determine if something is a URL in lua and dont have the time to make a function for that now
            --net.Send( self.Owner ) -- send this net only to the owner of the weapon this may be change in the future
            net.Broadcast() -- send to all clients

            self.Owner:SetNWBool("dubstepgun.isplaying", false) -- set a network boolean that yes this player is NOT playing

            self.Owner:EmitSound( "weapons/dubstepgun/dubstep_shutdown2.wav", 100, 100 )

            self.AllowBounce = false

        end

        self.IsPlayingSong = false

    end

end

--[[

    The Dull music playing while holding swep functions

]]--

function SWEP:BeginDullMusic()

    if(self.DisableDullMusic == true) then return end;

    if !self.DullMusicSound then

        self.DullMusicSound = CreateSound( self.Owner, Sound( self.MusicDullString ) )
        self.DullMusicSound:Play()

    end

end

function SWEP:EndDullMusic()

    if(self.DisableDullMusic == true) then return end;

    if self.DullMusicSound then

        if self.DullMusicSound:IsPlaying() then

            self.DullMusicSound:Stop()
            self.DullMusicSound = nil

        end

    end

end

--[[

    More Swep Functions

]]--

function SWEP:PrimaryAttack()

    self:BeginMusic()
    self:EndDullMusic()


    self.Weapon:SetNextPrimaryFire(CurTime()+1);
    self.Weapon:SetNextSecondaryFire(CurTime()+1);

    return true
end


function SWEP:SecondaryAttack()

    self:EndMusic()
    self:BeginDullMusic()

    self.Weapon:SetNextSecondaryFire(CurTime()+1);
    self.Weapon:SetNextPrimaryFire(CurTime()+1);

    return true
end

function SWEP:Reload()
    return false
end

function SWEP:Deploy()

    self:BeginWeaponSetUp()

    if IsValid( self.Weapon ) and IsValid( self.Owner ) and self.Owner:Alive() then

        self.Weapon:SendWeaponAnim(ACT_VM_DRAW);

        if SERVER then

            self:BeginDullMusic()

        end

    end

    return true
end

function SWEP:Holster()

    if IsValid( self.Owner ) then //and self.Owner:Alive()

        self:EndMusic()

        if SERVER then

            self:EndDullMusic()

        end

    end

    if CLIENT and IsValid(self.Owner) then
        local vm = self.Owner:GetViewModel()
        if IsValid(vm) then
            self:ResetBonePositions(vm)
        end
    end

    return true
end

function SWEP:OwnerChanged()
    print( "Owner changed!", self:GetOwner() )

    -- get the new owner of the weapon
    local newOwner = self:GetOwner();

    if !IsValid( newOwner ) and IsValid( self.LastOwner ) then

        -- clearly something has happened so lets stop playing the music

        -- stop the dull music
        if SERVER then

            self:EndDullMusic()

            -- only send if we are playing
            if self.IsPlayingSong then

                -- manually invoke an override stop playing music
                net.Start( "dubstepgun.network.trigger.id=" .. self.WeaponID )
                net.WriteBool( false ) -- tells the client side from the server that we wish to set and play the song being sent
                net.WriteString( self.MusicString ) -- the desired music string to be played/set
                net.WriteEntity( self.LastOwner ) 		-- old write entity used to send the owner the weapon still needed just in case i change the net.send
                net.WriteBool( false )				-- boolean used to determine if the music string is URL, this is used because It was hard to determine if something is a URL in lua and dont have the time to make a function for that now
                net.Send( self.LastOwner ) -- send this net only to the owner of the weapon this may be change in the future

                self.Owner:SetNWBool("dubstepgun.isplaying", false) -- set a network boolean that yes this player is NOT playing

                self.LastOwner:EmitSound( "weapons/dubstepgun/dubstep_shutdown2.wav", 100, 100 )

                self.AllowBounce = false
                self.IsPlayingSong = false

            end

        end

        -- reset last owner
        self.LastOwner = NULL;

        return -- halt code progression
    end

    -- verify if its not the last owner and its valid
    if self.LastOwner != newOwner and IsValid( newOwner ) then

        self.LastOwner = newOwner

    end

end

function SWEP:OnDrop()

    --MsgN( "Dropped Weapon" )
    --MsgN( self.Owner )

    --self:Holster()
end

function SWEP:OnRemove()
    self:Holster()
end

function SWEP:Think()

    if CLIENT then return end

    if !IsValid( self.Owner ) or !IsValid( self.Weapon ) then return end

    if IsValid( self.Owner ) then

        for k, v in ipairs( ents.GetAll() ) do

            if IsValid( v ) then

                if string.match( string.lower( v:GetClass() ), "prop_physics" ) and self.AllowBounce == true then

                    if v:GetPos():Distance( self.Owner:GetPos() ) < 3000 then

                        local v_physics = v:GetPhysicsObject()

                        if IsValid( v_physics ) then

                            v:Activate()
                            v:SetMoveType( MOVETYPE_VPHYSICS )
                            v_physics:Wake()
                            v_physics:ApplyForceCenter( Vector( 0, 0, 20 ) * v_physics:GetMass() )

                        end

                    end

                elseif string.match( string.lower( v:GetClass() ), "prop_vehicle" ) and self.AllowBounce == true then

                    if v:GetPos():Distance( self.Owner:GetPos() ) < 3000 then

                        local v_physics = v:GetPhysicsObject()

                        if IsValid( v_physics ) then

                            v:Activate()
                            v:SetMoveType( MOVETYPE_VPHYSICS )
                            v_physics:Wake()
                            v_physics:ApplyForceCenter( Vector( 0, 0, 20 ) * v_physics:GetMass() )

                        end

                    end

                end

            end

        end

    end

end

if CLIENT then

    SWEP.vRenderOrder = nil
    function SWEP:ViewModelDrawn()

        local vm = self.Owner:GetViewModel()
        if !IsValid(vm) then return end



        if (!self.VElements) then return end

        self:UpdateBonePositions(vm)

        if (!self.vRenderOrder) then

            // we build a render order because sprites need to be drawn after models
            self.vRenderOrder = {}

            for k, v in pairs( self.VElements ) do
                if (v.type == "Model") then
                    table.insert(self.vRenderOrder, 1, k)
                elseif (v.type == "Sprite" or v.type == "Quad") then
                    table.insert(self.vRenderOrder, k)
                end
            end

        end

        for k, name in ipairs( self.vRenderOrder ) do

            local v = self.VElements[name]
            if (!v) then self.vRenderOrder = nil break end
            if (v.hide) then continue end

            local model = v.modelEnt
            local sprite = v.spriteMaterial

            if (!v.bone) then continue end

            local pos, ang = self:GetBoneOrientation( self.VElements, v, vm )

            if (!pos) then continue end

            if (v.type == "Model" and IsValid(model)) then

                model:SetPos(pos + ang:Forward() * v.pos.x + ang:Right() * v.pos.y + ang:Up() * v.pos.z )
                ang:RotateAroundAxis(ang:Up(), v.angle.y)
                ang:RotateAroundAxis(ang:Right(), v.angle.p)
                ang:RotateAroundAxis(ang:Forward(), v.angle.r)

                model:SetAngles(ang)
                //model:SetModelScale(v.size)
                local matrix = Matrix()
                matrix:Scale(v.size)
                model:EnableMatrix( "RenderMultiply", matrix )

                if (v.material == "") then
                    model:SetMaterial("")
                elseif (model:GetMaterial() != v.material) then
                    model:SetMaterial( v.material )
                end

                if (v.skin and v.skin != model:GetSkin()) then
                    model:SetSkin(v.skin)
                end

                if (v.bodygroup) then
                    for k, v in pairs( v.bodygroup ) do
                        if (model:GetBodygroup(k) != v) then
                            model:SetBodygroup(k, v)
                        end
                    end
                end

                if (v.surpresslightning) then
                    render.SuppressEngineLighting(true)
                end

                render.SetColorModulation(v.color.r/255, v.color.g/255, v.color.b/255)
                render.SetBlend(v.color.a/255)
                model:DrawModel()
                render.SetBlend(1)
                render.SetColorModulation(1, 1, 1)

                if (v.surpresslightning) then
                    render.SuppressEngineLighting(false)
                end

            elseif (v.type == "Sprite" and sprite) then

                local drawpos = pos + ang:Forward() * v.pos.x + ang:Right() * v.pos.y + ang:Up() * v.pos.z
                render.SetMaterial(sprite)
                render.DrawSprite(drawpos, v.size.x, v.size.y, v.color)

            elseif (v.type == "Quad" and v.draw_func) then

                local drawpos = pos + ang:Forward() * v.pos.x + ang:Right() * v.pos.y + ang:Up() * v.pos.z
                ang:RotateAroundAxis(ang:Up(), v.angle.y)
                ang:RotateAroundAxis(ang:Right(), v.angle.p)
                ang:RotateAroundAxis(ang:Forward(), v.angle.r)

                cam.Start3D2D(drawpos, ang, v.size)
                    v.draw_func( self )
                cam.End3D2D()

            end

        end

    end

    SWEP.wRenderOrder = nil
    function SWEP:DrawWorldModel()

        if (self.ShowWorldModel == nil or self.ShowWorldModel) then
            self:DrawModel()
        end

        if (!self.WElements) then return end

        if (!self.wRenderOrder) then

            self.wRenderOrder = {}

            for k, v in pairs( self.WElements ) do
                if (v.type == "Model") then
                    table.insert(self.wRenderOrder, 1, k)
                elseif (v.type == "Sprite" or v.type == "Quad") then
                    table.insert(self.wRenderOrder, k)
                end
            end

        end

        if (IsValid(self.Owner)) then
            bone_ent = self.Owner
        else
            // when the weapon is dropped
            bone_ent = self
        end

        for k, name in pairs( self.wRenderOrder ) do

            local v = self.WElements[name]
            if (!v) then self.wRenderOrder = nil break end
            if (v.hide) then continue end

            local pos, ang

            if (v.bone) then
                pos, ang = self:GetBoneOrientation( self.WElements, v, bone_ent )
            else
                pos, ang = self:GetBoneOrientation( self.WElements, v, bone_ent, "ValveBiped.Bip01_R_Hand" )
            end

            if (!pos) then continue end

            local model = v.modelEnt
            local sprite = v.spriteMaterial

            if (v.type == "Model" and IsValid(model)) then

                model:SetPos(pos + ang:Forward() * v.pos.x + ang:Right() * v.pos.y + ang:Up() * v.pos.z )
                ang:RotateAroundAxis(ang:Up(), v.angle.y)
                ang:RotateAroundAxis(ang:Right(), v.angle.p)
                ang:RotateAroundAxis(ang:Forward(), v.angle.r)

                model:SetAngles(ang)
                //model:SetModelScale(v.size)
                local matrix = Matrix()
                matrix:Scale(v.size)
                model:EnableMatrix( "RenderMultiply", matrix )

                if (v.material == "") then
                    model:SetMaterial("")
                elseif (model:GetMaterial() != v.material) then
                    model:SetMaterial( v.material )
                end

                if (v.skin and v.skin != model:GetSkin()) then
                    model:SetSkin(v.skin)
                end

                if (v.bodygroup) then
                    for k, v in pairs( v.bodygroup ) do
                        if (model:GetBodygroup(k) != v) then
                            model:SetBodygroup(k, v)
                        end
                    end
                end

                if (v.surpresslightning) then
                    render.SuppressEngineLighting(true)
                end

                render.SetColorModulation(v.color.r/255, v.color.g/255, v.color.b/255)
                render.SetBlend(v.color.a/255)
                model:DrawModel()
                render.SetBlend(1)
                render.SetColorModulation(1, 1, 1)

                if (v.surpresslightning) then
                    render.SuppressEngineLighting(false)
                end

            elseif (v.type == "Sprite" and sprite) then

                local drawpos = pos + ang:Forward() * v.pos.x + ang:Right() * v.pos.y + ang:Up() * v.pos.z
                render.SetMaterial(sprite)
                render.DrawSprite(drawpos, v.size.x, v.size.y, v.color)

            elseif (v.type == "Quad" and v.draw_func) then

                local drawpos = pos + ang:Forward() * v.pos.x + ang:Right() * v.pos.y + ang:Up() * v.pos.z
                ang:RotateAroundAxis(ang:Up(), v.angle.y)
                ang:RotateAroundAxis(ang:Right(), v.angle.p)
                ang:RotateAroundAxis(ang:Forward(), v.angle.r)

                cam.Start3D2D(drawpos, ang, v.size)
                    v.draw_func( self )
                cam.End3D2D()

            end

        end

    end

    function SWEP:GetBoneOrientation( basetab, tab, ent, bone_override )

        local bone, pos, ang
        if (tab.rel and tab.rel != "") then

            local v = basetab[tab.rel]

            if (!v) then return end

            // Technically, if there exists an element with the same name as a bone
            // you can get in an infinite loop. Let's just hope nobody's that stupid.
            pos, ang = self:GetBoneOrientation( basetab, v, ent )

            if (!pos) then return end

            pos = pos + ang:Forward() * v.pos.x + ang:Right() * v.pos.y + ang:Up() * v.pos.z
            ang:RotateAroundAxis(ang:Up(), v.angle.y)
            ang:RotateAroundAxis(ang:Right(), v.angle.p)
            ang:RotateAroundAxis(ang:Forward(), v.angle.r)

        else

            bone = ent:LookupBone(bone_override or tab.bone)

            if (!bone) then return end

            pos, ang = Vector(0,0,0), Angle(0,0,0)
            local m = ent:GetBoneMatrix(bone)
            if (m) then
                pos, ang = m:GetTranslation(), m:GetAngles()
            end

            if (IsValid(self.Owner) and self.Owner:IsPlayer() and
                ent == self.Owner:GetViewModel() and self.ViewModelFlip) then
                ang.r = -ang.r // Fixes mirrored models
            end

        end

        return pos, ang
    end

    function SWEP:CreateModels( tab )

        if (!tab) then return end

        // Create the clientside models here because Garry says we can't do it in the render hook
        for k, v in pairs( tab ) do
            if (v.type == "Model" and v.model and v.model != "" and (!IsValid(v.modelEnt) or v.createdModel != v.model) and
                    string.find(v.model, ".mdl") and file.Exists (v.model, "GAME") ) then

                v.modelEnt = ClientsideModel(v.model, RENDER_GROUP_VIEW_MODEL_OPAQUE)
                if (IsValid(v.modelEnt)) then
                    v.modelEnt:SetPos(self:GetPos())
                    v.modelEnt:SetAngles(self:GetAngles())
                    v.modelEnt:SetParent(self)
                    v.modelEnt:SetNoDraw(true)
                    v.createdModel = v.model
                else
                    v.modelEnt = nil
                end

            elseif (v.type == "Sprite" and v.sprite and v.sprite != "" and (!v.spriteMaterial or v.createdSprite != v.sprite)
                and file.Exists ("materials/"..v.sprite..".vmt", "GAME")) then

                local name = v.sprite.."-"
                local params = { ["$basetexture"] = v.sprite }
                // make sure we create a unique name based on the selected options
                local tocheck = { "nocull", "additive", "vertexalpha", "vertexcolor", "ignorez" }
                for i, j in pairs( tocheck ) do
                    if (v[j]) then
                        params["$"..j] = 1
                        name = name.."1"
                    else
                        name = name.."0"
                    end
                end

                v.createdSprite = v.sprite
                v.spriteMaterial = CreateMaterial(name,"UnlitGeneric",params)

            end
        end

    end

    local allbones
    local hasGarryFixedBoneScalingYet = false

    function SWEP:UpdateBonePositions(vm)

        if self.ViewModelBoneMods then

            if (!vm:GetBoneCount()) then return end

            // !! WORKAROUND !! //
            // We need to check all model names :/
            local loopthrough = self.ViewModelBoneMods
            if (!hasGarryFixedBoneScalingYet) then
                allbones = {}
                for i=0, vm:GetBoneCount() do
                    local bonename = vm:GetBoneName(i)
                    if (self.ViewModelBoneMods[bonename]) then
                        allbones[bonename] = self.ViewModelBoneMods[bonename]
                    else
                        allbones[bonename] = {
                            scale = Vector(1,1,1),
                            pos = Vector(0,0,0),
                            angle = Angle(0,0,0)
                        }
                    end
                end

                loopthrough = allbones
            end
            // !! ----------- !! //

            for k, v in pairs( loopthrough ) do
                local bone = vm:LookupBone(k)
                if (!bone) then continue end

                // !! WORKAROUND !! //
                local s = Vector(v.scale.x,v.scale.y,v.scale.z)
                local p = Vector(v.pos.x,v.pos.y,v.pos.z)
                local ms = Vector(1,1,1)
                if (!hasGarryFixedBoneScalingYet) then
                    local cur = vm:GetBoneParent(bone)
                    while(cur >= 0) do
                        local pscale = loopthrough[vm:GetBoneName(cur)].scale
                        ms = ms * pscale
                        cur = vm:GetBoneParent(cur)
                    end
                end

                s = s * ms
                // !! ----------- !! //

                if vm:GetManipulateBoneScale(bone) != s then
                    vm:ManipulateBoneScale( bone, s )
                end
                if vm:GetManipulateBoneAngles(bone) != v.angle then
                    vm:ManipulateBoneAngles( bone, v.angle )
                end
                if vm:GetManipulateBonePosition(bone) != p then
                    vm:ManipulateBonePosition( bone, p )
                end
            end
        else
            self:ResetBonePositions(vm)
        end

    end

    function SWEP:ResetBonePositions(vm)

        if (!vm:GetBoneCount()) then return end
        for i=0, vm:GetBoneCount() do
            vm:ManipulateBoneScale( i, Vector(1, 1, 1) )
            vm:ManipulateBoneAngles( i, Angle(0, 0, 0) )
            vm:ManipulateBonePosition( i, Vector(0, 0, 0) )
        end

    end

    /**************************
        Global utility code
    **************************/

    // Fully copies the table, meaning all tables inside this table are copied too and so on (normal table.Copy copies only their reference).
    // Does not copy entities of course, only copies their reference.
    // WARNING: do not use on tables that contain themselves somewhere down the line or you'll get an infinite loop
    function table.FullCopy( tab )

        if (!tab) then return nil end

        local res = {}
        for k, v in pairs( tab ) do
            if (type(v) == "table") then
                res[k] = table.FullCopy(v) // recursion ho!
            elseif (type(v) == "Vector") then
                res[k] = Vector(v.x, v.y, v.z)
            elseif (type(v) == "Angle") then
                res[k] = Angle(v.p, v.y, v.r)
            else
                res[k] = v
            end
        end

        return res

    end

end

