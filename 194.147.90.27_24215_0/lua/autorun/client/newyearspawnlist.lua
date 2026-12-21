-- oink.industries
-- lua source: lua/autorun/client/newyearspawnlist.lua
hook.Add("PopulatePropMenu","ClassicBox_NewYear",function()
local newyear={}

local function AddModel(path)
table.insert(newyear,{
type="model",
model=path
})
end


 if file.Exists("models/zerochain/props_christmas/snowballswep/zck_w_snowballswep.mdl","GAME")then
 AddModel("models/zerochain/props_christmas/snowballswep/zck_w_snowballswep.mdl")
end

 AddModel("models/christmas_ball/christmas_ball.mdl")
AddModel("models/christmas_ball2/christmas_ball2.mdl")
AddModel("models/christmas_ball3/christmas_ball3.mdl")
AddModel("models/coldfusion/sleigh/sleigh.mdl")
AddModel("models/frost/christmasmug.mdl")
AddModel("models/gift/christmas_gift.mdl")
AddModel("models/gift/christmas_gift_2.mdl")
AddModel("models/gift/christmas_gift_3.mdl")
AddModel("models/griim/christmas/reindeer_1.mdl")
AddModel("models/griim/christmas/reindeer_2.mdl")
AddModel("models/griim/christmas/reindeer_3.mdl")
AddModel("models/griim/christmas/sled.mdl")
AddModel("models/griim/foodpack/candycane.mdl")
AddModel("models/mark2580/sims4/trees/sims4_xmas_tree.mdl")
AddModel("models/mld/xmasstocking.mdl")
AddModel("models/unconid/xmas/snowman_u.mdl")
AddModel("models/unconid/xmas/snowman_u_big.mdl")
AddModel("models/xmas/hat.mdl")

spawnmenu.AddPropCategory("ClassicNewYear","Новый год",newyear,"icon16/snowman.png")
end)
