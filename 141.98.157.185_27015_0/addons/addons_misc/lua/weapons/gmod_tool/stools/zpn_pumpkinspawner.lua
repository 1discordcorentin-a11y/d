-- oink.industries
-- lua source: addons/addons_misc/lua/weapons/gmod_tool/stools/zpn_pumpkinspawner.lua
/*
    Addon id: 5d8b797b-05d3-45b1-9efb-d4bfab61cce1
    Version: v3.4.5 (stable)
*/

AddCSLuaFile()
include("sh_zpn_config_main.lua")
AddCSLuaFile("sh_zpn_config_main.lua")
TOOL.Category = "Zeros PumpkinNight"
TOOL.Name = "#PumpkinSpawner"
TOOL.Command = nil
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 03c78d3f69b10b5977526611a49a348ef2457a417cd5bb6708e294318ffc3cfc

if (CLIENT) then
	language.Add("tool.zpn_pumpkinspawner.name", "Custom Pumpkin SpawnTool")
	language.Add("tool.zpn_pumpkinspawner.desc", "LeftClick: Creates a Pumpkin Spawnpoint. \nRightClick: Removes a Pumpkin Spawnpoint.")
	language.Add("tool.zpn_pumpkinspawner.0", "LeftClick: Creates a Pumpkin Spawnpoint.")
end

function TOOL:LeftClick(trace)
	local trEnt = trace.Entity
	if trEnt:IsPlayer() then return false end
	if (CLIENT) then return end
	if zclib.Player.IsAdmin(self:GetOwner()) == false then return end

	if trEnt:IsWorld() then
		if trace.Hit and trace.HitPos and zclib.util.InDistance(trace.HitPos, self:GetOwner():GetPos(), 1000) then
			zclib.Notify(self:GetOwner(), "Pumpkin Spawn added!", 0)
			zpn.PumpkinSpawner.AddPos(trace.HitPos)
			zpn.PumpkinSpawner.ShowAll(self:GetOwner())
		end

		return true
	else
		return false
	end
end

function TOOL:RightClick(trace)
	if (trace.Entity:IsPlayer()) then return false end
	if (CLIENT) then return end
	if zclib.Player.IsAdmin(self:GetOwner()) == false then return end
	if trace.Hit and trace.HitPos then
		if zclib.util.InDistance(trace.HitPos, self:GetOwner():GetPos(), 1000) then
			zclib.Notify(self:GetOwner(), "Pumpkin Spawn removed!", 0)
			zpn.PumpkinSpawner.RemoveSpawnPos(trace.HitPos, self:GetOwner())
		end

		return true
	else
		return false
	end
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561198089950198
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561198089950198
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- ae2092e42d0f8cc7b57977412630d61495d5a70609f1d357a937c0156cd2b2f1

function TOOL:Deploy()
	if SERVER and zclib.Player.IsAdmin(self:GetOwner()) then
		zpn.PumpkinSpawner.ShowAll(self:GetOwner())
	end
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561198089950198

function TOOL:Holster()
	if SERVER and zclib.Player.IsAdmin(self:GetOwner()) then
		zpn.PumpkinSpawner.HideAll(self:GetOwner())
	end
end

