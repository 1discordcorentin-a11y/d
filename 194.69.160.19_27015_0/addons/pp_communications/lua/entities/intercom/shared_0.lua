-- oink.industries
-- lua source: addons/pp_communications/lua/entities/intercom/shared.lua
AddCSLuaFile()

if SERVER then
    include("server.lua")
    AddCSLuaFile("client.lua")
else
    include("client.lua")
end

ENT.Base = "base_gmodentity"
ENT.Type = "anim"
ENT.PrintName = "Intercom"
ENT.Category = "Projet Patate"
ENT.Author = ""
ENT.Spawnable = true
ENT.RenderGroup = RENDERGROUP_BOTH

function ENT:SetupDataTables()
    self:NetworkVar("Entity", 1, "IntercomUser")
    self:NetworkVar("Bool", 1, "IntercomUsing")
end
