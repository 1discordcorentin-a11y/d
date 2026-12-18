-- oink.industries
-- lua source: gamemodes/darkrp/entities/weapons/weaponchecker.lua
AddCSLuaFile()

SWEP.Base = 'weapon_rp_base'

if CLIENT then
	SWEP.PrintName 		= 'Обыск'
	SWEP.Slot 			= 3
	SWEP.SlotPos 		= 0
	SWEP.Instructions 	= ''
end

SWEP.ViewModel 		= Model('models/weapons/v_hands.mdl')
SWEP.ViewModelFOV 	= 62

SWEP.Spawnable = true
SWEP.Category = 'RP'

SWEP.Primary.Delay = 2

local ebalka = {'med_kit', 'weapon_fists', 'weapon_bugbait', 'sent_messure', 'sent_tablet', 'weapon_ciga_blat', 'weapon_ciga_cheap', 'weapon_ciga_pachka_cheap', 'weapon_ciga_pachka_blat', 'weapon_ciga_pachka', 'weapon_ciga', 'gmod_camera', 'weapon_medkit', 'weapon_fidget', 'climb_swep', 'weapon_vape', 'arrest_baton', 'handcuffs', 'gmod_robwepmar', 'weaponchecker', 'weapon_radio', 'weapon_taser', 'moneychecker'}
local mocha = {'weapon_c4', 'lockpick', 'weapon_shield', 'swb_knife', 'keypad_cracker', 'weapon_hegrenade', 'unarrest_baton', 'stun_baton'}

function SWEP:PrimaryAttack()
	self:SetNextPrimaryFire(CurTime() + self.Primary.Delay)
	self:EmitSound('npc/combine_soldier/gear5.wav', 50, 100)
	if CLIENT then return end

	local ent = self.Owner:GetEyeTrace().Entity

	if (not IsValid(ent)) or (not ent:IsPlayer()) or (self.Owner:GetPos():Distance(ent:GetPos()) > self.HitDistance) then return end
	if ent:IsPlayer() then
		local pl = ent
		local BlackWep = {}
		BlackWep.Wep = {}
		BlackWep.Vshatatb = {}
		BlackWep.HasLic = pl:HasLicense()
		BlackWep.Pl = pl
		local HasWep = pl:GetWeapons()
		local check = table.HasValue
	
		if pl:GetNWBool('isHandcuffed') then 
			for k, v in pairs(pl.HandcuffedWeapons) do
				if not check(ebalka, v[1]) then
					if not check(rp.cfg.DefaultWeapons, v[1]) then

						if check(mocha, v[1]) then
							BlackWep.Vshatatb[#BlackWep.Vshatatb + 1] = v[1]
						end 

						BlackWep.Wep[#BlackWep.Wep + 1] = v[1]
					end
				end
			end 
		else
			for k, v in pairs(HasWep) do
				if not check(ebalka, v:GetClass()) then
					if not check(rp.cfg.DefaultWeapons, v:GetClass()) then

						if check(mocha, v:GetClass()) then
							BlackWep.Vshatatb[#BlackWep.Vshatatb + 1] = v:GetClass()
						end 

						BlackWep.Wep[#BlackWep.Wep + 1] = v:GetClass()
					end
				end
			end 
		end

		net.Start('WeaponChecker')
		net.WriteTable(BlackWep)
		net.Send(self.Owner)

		hook.Call('PlayerCheckWep', nil, self.Owner, pl)
	end 

	hook.Call('PlayerWeaponChecker', nil, self.Owner, pl)
end

if SERVER then 
	util.AddNetworkString('WeaponChecker')
else
	net.Receive('WeaponChecker', function(len)	
		local Tb = net.ReadTable()

		if #Tb.Wep >= 1 then
			chat.AddText(rp.col.White, 'Найденные предметы у ', Tb.Pl:GetTeamColor(), Tb.Pl:Nick(), rp.col.White, ':')
			if Tb.HasLic then chat.AddText(rp.col.Green, '- Имеется лицензия!') end
			for k, v in pairs(Tb.Wep) do
 				if v == 'weapon_crowbar' then chat.AddText(rp.col.Yellow, ('- Монтировка')) end
				if v == 'weapon_rpg' then chat.AddText(rp.col.Yellow, ('- РПГ')) end 
				if weapons.Get(v) then
					chat.AddText(rp.col.Yellow, ('- ' .. weapons.Get(v).PrintName))
				end
			end
		end

		if #Tb.Vshatatb >= 1 then
			chat.AddText(rp.col.White, 'Нелегальные предметы:')
			for k, v in pairs(Tb.Vshatatb) do
				if weapons.Get(v) then 
					chat.AddText(rp.col.Red, ('- ' .. weapons.Get(v).PrintName))
				end
			end
		end

 		if #Tb.Wep == 0 and #Tb.Vshatatb == 0 and Tb.HasLic then 
			chat.AddText(rp.col.White, 'Найденные предметы у ', Tb.Pl:GetTeamColor(), Tb.Pl:Nick(), rp.col.White, ':')
			chat.AddText(rp.col.Green, '- Имеется лицензия!')
		end

		if #Tb.Wep == 0 and #Tb.Vshatatb == 0 and not Tb.HasLic then chat.AddText(rp.col.Red, 'Ничего не найдено!') end
	end)
end
