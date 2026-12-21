-- oink.industries
-- lua source: lua/autorun/client/classicboxspawnlists.lua
hook.Add("PopulatePropMenu","ClassicBox_Spawnlists",function()
local function AddSimpleCategory(filepath,path,tab)
tab=tab||{}

for _,filename in ipairs(file.Find(filepath .. "*.mdl",path))do
 table.insert(tab,{
type="model",
model=filepath .. filename
})
end

 return tab
 end


 spawnmenu.AddPropCategory("ClassicBox_Food","Еда",AddSimpleCategory("models/foodnhouseholditems/","WORKSHOP"),"icon16/burrito.png")
spawnmenu.AddPropCategory("ClassicBox_Buildings","Здания",AddSimpleCategory("models/houses/","WORKSHOP"),"icon16/building.png")


local sweps={}

AddSimpleCategory("models/barn/","WORKSHOP",sweps)
AddSimpleCategory("models/decoration/","WORKSHOP",sweps)
AddSimpleCategory("models/military/","WORKSHOP",sweps)
AddSimpleCategory("models/props/","WORKSHOP",sweps)

spawnmenu.AddPropCategory("ClassicBox_BuildingsParts","Здания (части)",sweps,"icon16/brick.png")


local sweps={}

AddSimpleCategory("models/failure/mk6/","WORKSHOP",sweps)
AddSimpleCategory("models/items/ammocrates/","WORKSHOP",sweps)
AddSimpleCategory("models/items/","WORKSHOP",sweps)
AddSimpleCategory("models/weapons/","WORKSHOP",sweps)

spawnmenu.AddPropCategory("ClassicBox_SWEPs","Оружие",sweps,"icon16/gun.png")


local furniture={}

local function AddCategory(name,path)
table.insert(furniture,{
type="header",
text=name
})

for _,filename in ipairs(file.Find(path .. "*.mdl","WORKSHOP"))do
 table.insert(furniture,{
type="model",
model=path .. filename
})
end
 end

 AddCategory("Спальня","models/furniturepack3/bedroom/")
AddCategory("Гостинная","models/furniturepack3/livingroom/")
AddCategory("Кухня","models/furniturepack3/kitchen/")
AddCategory("Туалет","models/furniturepack3/bathroom/")
AddCategory("Столы","models/furniturepack3/desks/")
AddCategory("Кофейные столики","models/furniturepack3/coffee_tables/")
AddCategory("Стулья","models/furniturepack3/chairs/")
AddCategory("Диваны","models/furniturepack3/couches/")
AddCategory("Картины","models/furniturepack3/pictures/")

spawnmenu.AddPropCategory("ClassicBox_Furniture","Мебель",furniture,"icon16/house.png")
end)
