-- oink.industries
-- lua source: addons/script_cinema/lua/entities/cinema_prop/shared.lua
ENT.Base = 'cinema_base'
ENT.PrintName = 'Cinema Prop'
ENT.Spawnable = true

function ENT:CanManage(ply)
    local owner = self:Getowning_ent()

    if not IsValid(owner) and self.CPPIGetOwner then
        owner = self:CPPIGetOwner()
    end

    return owner == ply
end
