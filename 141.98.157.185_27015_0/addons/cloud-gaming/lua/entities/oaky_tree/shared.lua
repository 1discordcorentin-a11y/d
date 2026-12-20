-- oink.industries
-- lua source: addons/cloud-gaming/lua/entities/oaky_tree/shared.lua
ENT.Type = 'anim'
 
ENT.PrintName = "Oakys Tree"
ENT.Purpose = ""
ENT.Category = "Roast"
ENT.Instructions = "N/A"

ENT.Spawnable = true
ENT.AdminSpawnable = true

ENT.Sayings = {
    "Make like tree and leaf",
    "Hi",
    "Do you require any assistance?"
}
ENT.MessageID = Cloud.Message.Register(Color(20, 245, 20), "Oaky")
