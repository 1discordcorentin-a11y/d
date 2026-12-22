-- oink.industries
-- lua source: addons/bank_vault/lua/entities/br_vault/shared.lua
ENT.Base = "base_gmodentity";
ENT.Type = "anim";

ENT.PrintName		= "Банк";
ENT.Category 		= "JustRP Entity";
ENT.Author			= "JustPlay";

ENT.Contact    		= "";
ENT.Purpose 		= "";
ENT.Instructions 	= "" ;

ENT.Spawnable			= true;
ENT.AdminSpawnable		= true;

--Moved it here instead of 'init.lua' and 'cl_init.lua'.
--Since my script uses job info in both client and server files it should be stored here. Moving code below to 'br_config.lua' will not work.

--Robber teams, who can rob vault.
BR_RobberJobs = {"Глава мафії", "Мафія", "Элитная Мафия (VIP)", "Злодій", "Глава мафії", "Злодій (VIP)", "Хакер (VIP)"}
--Police teams, who get payment.
BR_PoliceJobs = {}

local function init( ) // add police teams
   /* for job in pairs( GAMEMODE.CivilProtection ) do
        if !RPExtraTeams[ job ] then continue end
        table.insert( BR_PoliceJobs, RPExtraTeams[ job ].name )
    end*/
end
if DarkRP then
    init( )
else
    hook.Add("DarkRPFinishedLoading", "BR_Valut", init)
end
