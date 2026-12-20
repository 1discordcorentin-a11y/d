-- oink.industries
-- lua source: addons/addons_misc/lua/entities/breakable_shield/shared.lua
ENT.Type = "anim";
ENT.Base = "base_anim";
ENT.PrintName = "Police Shield";
ENT.Author = "Drover";
ENT.Spawnable = true;
ENT.Category = "Breakable Shield";
ENT.AutomaticFrameAdvance = true;
ENT.RenderGroup 		= RENDERGROUP_BOTH;

function ENT:SetupDataTables()
	self:NetworkVar("Int", 0, "ShieldHealth");
end

/* 
---------------------------------------------------------------------------------------------------------------------------------------------
				Config
---------------------------------------------------------------------------------------------------------------------------------------------
*/


/*


AddEntity("Police Shield", {
        ent = "police_shield",
        model = "models/drover/w_shield.mdl", 
        price = 500,
        max = 2,
        cmd = "buyshieldpolice",
        allowed = {TEAM_POLICE}
}) 


*/
