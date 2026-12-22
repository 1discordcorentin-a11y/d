-- oink.industries
-- lua source: addons/gmodrp_arena_effects/lua/mae/list/sh_auras.lua
MAE.List.Auras = {}

local function createAura( id, class )
  MAE.List.Auras[id] = function( client )
    if not IsValid( client ) then
      return
    end

    local ent do
      ent = ents.CreateClientside( class )
      ent.FollowModel = true
      ent.Upright = true
      ent:SetModel( client:GetModel() )
      ent:SetPos( client:GetPos() )
      ent:SetParent( client )
      ent:Spawn()
      ent:ApplyIdlePose()
    end

    return { ent }
  end
end

createAura( 'cursed_aura', 'pcf_fumo_cursed_aura' )
createAura( 'electro_aura_p', 'pcf_fumo_electro_aura_p' )
createAura( 'fire_aura', 'pcf_fumo_fire_aura' )
createAura( 'green_aura', 'pcf_fumo_green_aura' )
createAura( 'golden_energy', 'pcf_fumo_golden_aura' )
createAura( 'heal_buff', 'pcf_fumo_heal_buff' )
