-- oink.industries
-- lua source: addons/gmodrp_content/lua/effects/dubstep_wub_beam/init.lua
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

EFFECT.Mat = Material( "trails/laser" )//Material( "effects/beam001_blu_dx80" ) effects/laser_tracer
EFFECT.Mat2 = Material( "trails/plasma" )//Material( "effects/beam001_blu" )

--[[---------------------------------------------------------
   Init( data table )
-----------------------------------------------------------]]
function EFFECT:Init( data )

    self.Position = data:GetStart()
    self.WeaponEnt = data:GetEntity()

    if !IsValid( self.WeaponEnt ) then return end
    if !IsValid( self.WeaponEnt:GetOwner() ) then return end

    self.WeaponEntO = self.WeaponEnt:GetOwner()
    self.Attachment = data:GetAttachment()

    -- Keep the start and end pos - we're going to interpolate between them
    self.StartPos = self:GetTracerShootPos( self.Position, self.WeaponEnt, self.Attachment )
    self.StartPosTemp = self.StartPos
    self.EndPos = data:GetOrigin()

    self.Alpha = 255

end

--[[---------------------------------------------------------
   THINK
-----------------------------------------------------------]]
function EFFECT:Think()

    if !IsValid( self.WeaponEnt ) then return false end
    if !IsValid( self.WeaponEnt:GetOwner() ) then return false end

    if self.Alpha then

        self.Alpha = self.Alpha - FrameTime() * 548

    end


    if self.StartPos == nil then self.StartPos = Vector() end
    if self.EndPos == nil then self.EndPos = Vector() end
    if self.Alpha == nil then return false end//newaly added

    self:SetRenderBoundsWS( self.StartPos, self.EndPos )

    if (self.Alpha < 0) then return false end
    return true

end


--[[---------------------------------------------------------
   Draw the effect
-----------------------------------------------------------]]
function EFFECT:Render( )

    if !IsValid( self.WeaponEnt ) then return end

    if ( self.Alpha < 1 ) then return end


    local col = Color(70*math.sin(RealTime()*3)+180, 120*math.sin(RealTime()/3)+180, 50*math.cos(RealTime()+3)+180 )//Color( 160, 160, 255 ) // 255 160, 255
    --local col2 = Color( 220, 60, 190 )
    --local col = Color( 60, 20, 220 )

    self.Length = (self.StartPos - self.EndPos):Length()


    local texcoord = math.Rand( 0, 1 )
    local width = 15

    render.SetMaterial( self.Mat2 )

    for i=1, 6 do
        render.DrawBeam( self.StartPos, self.EndPos, width/2, texcoord, texcoord + self.Length / 128, Color( col.r,col.g,col.b, self.Alpha ) )
    end

     render.SetMaterial( self.Mat )

    for i=1, 6 do
        render.DrawBeam( self.StartPos, self.EndPos, width, texcoord, texcoord + self.Length / 128, Color( col.r,col.g,col.b, self.Alpha ) )
    end

end

