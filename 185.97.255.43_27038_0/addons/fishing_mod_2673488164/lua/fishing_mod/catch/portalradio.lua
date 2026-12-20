-- oink.industries
-- lua source: addons/fishing_mod_2673488164/lua/fishing_mod/catch/portalradio.lua
fishingmod.AddCatch{
  friendly = "Музыкальный кактус", -- То, что видят игроки. Можешь переименовать хоть в "Странный куст"
  type = "fishing_mod_catch_portalradio", -- Внутренний ID. Оставляем старым, чтобы ничего не сломать!
  rareness = 1000, 
  yank = 100, 
  mindepth = 100, 
  maxdepth = 20000,
  expgain = 25,
  levelrequired = 2,
  remove_on_release = false,
  value = 50,
  bait = {
    "models/props_radiostation/radio_antenna01_stay.mdl",
  },
}

local ENT = {}

ENT.Type = "anim"
ENT.Base = "fishing_mod_base"

if SERVER then
  function ENT:Initialize()
    -- Стандартная модель кактуса из Half-Life 2
    self:SetModel("models/props_lab/cactus.mdl")
    self:PhysicsInit(SOLID_VPHYSICS)
    self:SetMoveType(MOVETYPE_VPHYSICS)
    self:SetSolid(SOLID_VPHYSICS)
    self.shot = false
    -- Стандартный музыкальный трек из игры, чтобы не было ошибок со звуком
    self.sound = CreateSound(self, "music/radio1.mp3")
    self.sound:SetSoundLevel(100)
    self.sound:Play()
  end

  -- Стандартные звуки искр вместо звуков из Portal
  ENT.DeathSounds = {
    "ambient/energy/spark1.wav",
    "ambient/energy/spark2.wav",
    "ambient/energy/spark3.wav"
  }
  
  function ENT:Think()
    if self.shot == true then
      for key, entity in pairs(ents.FindInSphere(self:GetPos(), 15)) do
        -- Оставил механику "починки" гаечным ключом (wrench), вдруг у вас есть такой инструмент
        if entity:GetModel() and string.find(entity:GetModel():lower(), "wrench") then
            local effectdata = EffectData()
            effectdata:SetOrigin( self:GetPos() + (self:GetUp() * 5) )
            effectdata:SetMagnitude( 4 )
            effectdata:SetScale( 1 )
            effectdata:SetRadius( 1 ) 
            util.Effect( "Sparks", effectdata )
            entity:Remove()
            self.shot = false
            self.sound = CreateSound(self, "music/radio1.mp3")
            self.sound:SetSoundLevel(100)
            self.sound:Play()
        end
      end
    end
  end

  function ENT:OnTakeDamage()
    if not self.shot then
      self:EmitSound(table.Random(self.DeathSounds),70,100)
    end
    self.shot = true
    self.sound:Stop()
  end

  function ENT:OnRemove()
    self.sound:Stop()
    if not self.shot then
      self:EmitSound(table.Random(self.DeathSounds),50,100)
    end
  end
end

-- Этот регистратор тоже не трогаем, он связывает энтити с базой мода
scripted_ents.Register(ENT, "fishing_mod_catch_portalradio", true)
