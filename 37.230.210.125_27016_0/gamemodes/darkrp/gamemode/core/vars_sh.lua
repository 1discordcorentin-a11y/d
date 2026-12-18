-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/core/vars_sh.lua
-- Economy vars
nw.Register'fpsfix':Write(net.WriteUInt, 32):Read(net.ReadUInt, 32):SetGlobal()
nw.Register'propuse':Write(net.WriteUInt, 32):Read(net.ReadUInt, 32):SetLocalPlayer()

nw.Register 'MAYOR_Money'
	:Write(net.WriteUInt, 32)
	:Read(net.ReadUInt, 32)
	:SetGlobal()

nw.Register 'MAYOR_EcoTax'
	:Write(net.WriteUInt, 32)
	:Read(net.ReadUInt, 32)
	:SetGlobal()

nw.Register 'MAYOR_EcoPoints'
	:Write(net.WriteUInt, 32)
	:Read(net.ReadUInt, 32)
	:SetGlobal()
	




nw.Register 'MAYOR_CurrentRobber'
	:Write(net.WriteString)
	:Read(net.ReadString)
	:SetGlobal()

nw.Register 'MAYOR_Purshased'
	:Write(net.WriteTable)
	:Read(net.ReadTable)
	:SetGlobal()

nw.Register 'MAYOR_Protect'
	:Write(net.WriteUInt, 32)
	:Read(net.ReadUInt, 32)
	:SetGlobal()

-- Global vars
nw.Register 'TheLaws'
	:Write(net.WriteString)
	:Read(net.ReadString)
	:SetGlobal()

nw.Register 'lockdown'
	:Write(net.WriteBool)
	:Read(net.ReadBool)
	:SetGlobal()

nw.Register 'lockdown_reason'
	:Write(net.WriteString)
	:Read(net.ReadString)
	:SetGlobal()

nw.Register 'lockdown_started'
	:Write(net.WriteUInt, 32)
	:Read(net.ReadUInt, 32)
	:SetGlobal()
	

nw.Register 'mayorGrace'
	:Write(net.WriteUInt, 32)
	:Read(net.ReadUInt, 32)
	:SetGlobal()


-- Player Vars

nw.Register 'Slots'
	:Write(net.WriteTable)
	:Read(net.ReadTable)
	:SetPlayer()

nw.Register 'HasGunlicense'
	:Write(net.WriteBool)
	:Read(net.ReadBool)
	:SetPlayer()

nw.Register 'Name'
	:Write(net.WriteString)
	:Read(net.ReadString)
	:SetPlayer()

nw.Register 'Money'
	:Write(net.WriteUInt, 32)
	:Read(net.ReadUInt, 32)
	:SetLocalPlayer()

nw.Register 'Energy'
	:Write(net.WriteUInt, 32)
	:Read(net.ReadUInt, 32)
	:SetLocalPlayer()

nw.Register 'job'
	:Write(net.WriteString)
	:Read(net.ReadString)
	:SetPlayer()


nw.Register'DisguiseTeam'
    :Write(net.WriteUInt, 6)
    :Read(net.ReadUInt, 6)
    :SetPlayer()

nw.Register'DisguiseTime'
    :Write(net.WriteUInt, 32)
    :Read(net.ReadUInt, 32)
    :SetLocalPlayer()


nw.Register 'Hat'
	:Write(net.WriteUInt, 6)
	:Read(net.ReadUInt, 6)
	:SetPlayer()

nw.Register 'HatData'
	:Write(function(v)
		net.WriteUInt(#v, 6)
		for k, v in ipairs(v) do
			net.WriteString(v)
		end
	end)
	:Read(function()
		local tbl 	= {}
		for i = 1, net.ReadUInt(6) do
			tbl[i] = net.ReadString()
		end
		return tbl
	end)
	:SetLocalPlayer()

nw.Register 'ShareProps'
	:Write(net.WriteTable)
	:Read(net.ReadTable)
	:SetLocalPlayer()

nw.Register 'PropIsOwned'
	:Write(net.WriteBool)
	:Read(net.ReadBool)
	:Filter(function(self)
		return self:CPPIGetOwner()
	end)
	:SetNoSync()

nw.Register 'IsWanted'
	:Write(net.WriteBool)
	:Read(net.ReadBool)
	:SetPlayer()
	
nw.Register 'IsWarranted'
	:Write(net.WriteBool)
	:Read(net.ReadBool)
	:SetPlayer()

nw.Register 'WantedReason'
	:Write(net.WriteString)
	:Read(net.ReadString)
	:SetLocalPlayer()

nw.Register 'ArrestedInfo'
	:Write(function(v)
		net.WriteUInt(v.Release, 32)
	end)
	:Read(function()
		return {
			Release = net.ReadUInt(32)
		}
	end)
	:SetLocalPlayer()

nw.Register 'Credits'
	:Write(net.WriteUInt, 32)
	:Read(net.ReadUInt, 32)
	:SetLocalPlayer()

nw.Register 'Upgrades'
	:Write(function(v)
		net.WriteUInt(#v, 8)
		for k, upgid in ipairs(v) do
			net.WriteUInt(upgid, 8)
		end
	end)
	:Read(function()
		local ret = {}
		for i = 1, net.ReadUInt(8) do
			local obj = rp.shop.Get(net.ReadUInt(8))
			ret[obj:GetUID()] = true
		end
		return ret
	end)
	:SetLocalPlayer()

nw.Register 'DoorID'
	:Write(net.WriteUInt, 32)
	:Read(net.ReadUInt, 32)
	
nw.Register 'Prilavok'
	:Write(net.WriteTable)
	:Read(net.ReadTable)

-- Показная донатная привилегия ботов-аккаунтов (smallscripts/botprofs_ranks_sv.lua):
-- ID ранга badmin, читает только табло. Прав не даёт.
nw.Register 'EventerTag':Write(net.WriteBool):Read(net.ReadBool):SetPlayer()

nw.Register 'DonateRank'
	:Write(net.WriteUInt, 4)
	:Read(net.ReadUInt, 4)
	:SetPlayer()

