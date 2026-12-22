-- oink.industries
-- lua source: addons/ent_timebomb/lua/entities/ent_timebomb/shared.lua
ENT.Type="anim"
ENT.Base="base_anim"
ENT.PrintName="Бомба"
ENT.Spawnable=true
ENT.AdminOnly=true
ENT.Category="ViperRP Entity"
ENT.Author="ViperPlay [ViperRP]"
ENT.Contact="superviper32423@gmail.com"
ENT.Purpose="Для того что-бы использовать этот предмет поставьте его!"
ENT.Model="models/weapons/w_c4_planted.mdl"

function ENT:SetupDataTables()
    self:NetworkVar( "Int", 0, "StartTime" );
    self:NetworkVar( "Int", 1, "TimeToExplode");
    self:NetworkVar( "Bool", 0, "Started");
end

