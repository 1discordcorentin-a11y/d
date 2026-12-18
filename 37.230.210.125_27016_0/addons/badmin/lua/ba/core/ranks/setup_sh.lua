-- oink.industries
-- lua source: addons/badmin/lua/ba/core/ranks/setup_sh.lua
-- We'll replace this some day.. maybe
ba.ranks.Create('Root', 10)
	:SetImmunity(10000)
	:SetRoot(true)

ba.ranks.Create('Sudo Root', 9)
	:SetImmunity(9000)
	:SetFlags('uvmasdhwgxzlptj')
	:SetAdmin(true)

ba.ranks.Create('Super Admin', 7)
	:SetImmunity(7000)
	:SetFlags('uvmasdhwgxzlptje')
	:SetAdmin(true)
	--:SetInheritance({'operator', 'stadmin', 'admin', 'moderator', 'helper',  'sponsor', 'sadmind', 'dadmin', 'dmoderator', 'vip', 'user'})

ba.ranks.Create('Operator', 12)
	:SetImmunity(6900)
	:SetFlags('uvmasdhwgxzlje')
	:SetAdmin(true)
	--:SetInheritance({'stadmin', 'admin', 'moderator', 'helper', 'sponsor', 'sadmind', 'dadmin', 'dmoderator', 'vip', 'user'})

ba.ranks.Create('sponsor', 15)
	:SetImmunity(5650)
	:SetFlags('uvmasdhwg')
	:SetAdmin(true)
	:SetBanTime(7776000, '3 месяца!')
	:SetJailTime(5400, '90 минут!')
    --:SetInheritance({'sadmind', 'dadmin', 'dmoderator', 'vip', 'user'})
		
ba.ranks.Create('stadmin', 5)
	:SetImmunity(6500)
	:SetFlags('uvmahgswxzlj')
	:SetAdmin(true)
	:SetBanTime(119776000, 'на doxya!')
	--:SetInheritance({'admin', 'moderator', 'helper', 'sponsor', 'sadmind', 'dadmin', 'dmoderator', 'vip', 'user'})

ba.ranks.Create('admin', 4)
	:SetImmunity(6000)
	:SetFlags('uvmahgsxzl')
	:SetAdmin(true)
	:SetBanTime(119776000, 'на doxya!')
	--:SetInheritance({'moderator', 'helper', 'sponsor', 'sadmind', 'dadmin', 'dmoderator', 'vip', 'user'})

ba.ranks.Create('moderator', 11)
	:SetImmunity(5900)
	:SetFlags('uvmaszg')
	:SetAdmin(true)
	:SetBanTime(7776000, '3 месяца!')
	--:SetInheritance({'helper', 'sadmind', 'dadmin', 'dmoderator', 'vip', 'user'})
	 
ba.ranks.Create('helper', 14)
	:SetImmunity(5700)
	:SetFlags('uvma')
	:SetAdmin(true)
	:SetBanTime(7776000, '3 месяца!')
	--:SetInheritance({'sadmind', 'dadmin', 'dmoderator', 'vip', 'user'})
	
ba.ranks.Create('sadmind', 13)
	:SetImmunity(5600)
	:SetFlags('uvmaw')
	:SetAdmin(true)
	:SetBanTime(3283200, '38 дней!')
	:SetJailTime(5400, '90 минут!')
	--:SetInheritance({'dadmin', 'dmoderator', 'vip', 'user'})
	 
ba.ranks.Create('dadmin', 6)
	:SetImmunity(5500)
	:SetFlags('uvma')
	:SetAdmin(true)
	:SetBanTime(1900800, '22 дня!')
	:SetJailTime(3600, '60 минут!')
	--:SetInheritance({'dmoderator', 'vip', 'user'})

ba.ranks.Create('dmoderator', 3)
	:SetImmunity(5000)
	:SetFlags('uvm')
	:SetAdmin(true)
	:SetJailTime(3600, '60 минут!')
	--:SetInheritance({'vip', 'user'})

ba.ranks.Create('VIP', 2)
	:SetImmunity(0)
	:SetFlags('uv')
	:SetVIP(true)
	--:SetInheritance({'user'})

ba.ranks.Create('User', 1)
	:SetImmunity(0)
	:SetFlags('u')
