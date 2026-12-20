-- oink.industries
-- lua source: addons/fishing_mod_2673488164/lua/fishing_mod/catch/cores.lua
fishingmod.AddCatch{
  friendly = "Техно-сфера",
  type = "fishing_mod_catch_cores", -- Оставляем старый ID, чтобы не сломать инвентари
  rareness = 2500,
  yank = 0,
  mindepth = 400,
  maxdepth = 20000,
  expgain = 80,
  levelrequired = 20,
  remove_on_release = false,
  value = 100,
  bait = {
    "models/props_junk/PropaneCanister001a.mdl", -- Гарантированная модель баллона (исправляет ERROR в меню)
  }
}

local ENT = {}

ENT.Type = "anim"
ENT.Base = "fishing_mod_base"

function ENT:SetupDataTables()
  self:DTVar("Int", 0, "Core")
end

if SERVER then
  
  function ENT:Initialize()
    -- Используем стандартную модель Роллер-мины из HL2
    self:SetModel("models/roller.mdl")
    self:PhysicsInit(SOLID_VPHYSICS)
    self:SetMoveType(MOVETYPE_VPHYSICS)
    self:SetSolid(SOLID_VPHYSICS)
    self:SetCollisionGroup(COLLISION_GROUP_INTERACTIVE)
    
    -- ИСПРАВЛЕНО: Теперь используем объект Color() вместо цифр
    self:SetColor(Color(255, 255, 255, 255))
    
    self.dt.Core = math.random(0,3)
  end
  
  function ENT:Think()
    -- Просто поддерживаем работу энтити
    self:NextThink(CurTime() + 1)
    return true
  end

  function ENT:OnRemove()
    -- Код очистки (теперь тут нет лишних энтити, так что пусто)
  end
  
else
  -- Звуки механизмов Альянса (вместо Portal)
  ENT.Sounds = {
    "npc/roller/mine_active_loop1.wav",
    "npc/roller/mine_ticking1.wav",
    "npc/roller/mine_chirp_answer1.wav",
    "npc/scanner/scanner_scan1.wav",
    "npc/scanner/scanner_scan4.wav"
  }
  
  function ENT:Initialize()
    self.LastSound = CurTime() + 2
  end
  
  function ENT:Think()
    if (self.LastSound <= CurTime()) then
      local curSound = table.Random(self.Sounds)
      self:EmitSound(curSound, 70, math.random(95, 110))
      
      -- Пауза между звуками от 7 до 15 секунд
      self.LastSound = CurTime() + math.random(7, 15)
    end
  end
  
  function ENT:Draw()
    -- Рисуем модель сферы нормально и без ошибок цвета
    self:DrawModel()
  end
  
end

scripted_ents.Register(ENT, "fishing_mod_catch_cores", true)
