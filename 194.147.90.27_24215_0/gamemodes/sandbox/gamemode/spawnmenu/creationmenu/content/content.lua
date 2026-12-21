-- oink.industries
-- lua source: gamemodes/sandbox/gamemode/spawnmenu/creationmenu/content/content.lua

include("contenticon.lua")
include("postprocessicon.lua")

include("contentcontainer.lua")
include("contentsidebar.lua")

include("contenttypes/custom.lua")
include("contenttypes/npcs.lua")
include("contenttypes/weapons.lua")
include("contenttypes/entities.lua")
include("contenttypes/postprocess.lua")
include("contenttypes/vehicles.lua")
include("contenttypes/saves.lua")
include("contenttypes/dupes.lua")

include("contenttypes/gameprops.lua")
include("contenttypes/addonprops.lua")

local PANEL={}

AccessorFunc(PANEL,"m_pSelectedPanel","SelectedPanel")

function PANEL:Init()

self:SetPaintBackground(false)

self.CategoryTable={}

self.HorizontalDivider=vgui.Create("DHorizontalDivider",self)
self.HorizontalDivider:Dock(FILL)
self.HorizontalDivider:SetLeftWidth(192)
self.HorizontalDivider:SetLeftMin(100)
self.HorizontalDivider:SetRightMin(100)
self.HorizontalDivider:SetDividerWidth(6)
self.HorizontalDivider:SetCookieName("SpawnMenuCreationMenuDiv")

if ScrW()>=1024 then
 self.HorizontalDivider:SetLeftMin(192)
self.HorizontalDivider:SetRightMin(400)
end

 self.ContentNavBar=vgui.Create("ContentSidebar",self.HorizontalDivider)
self.HorizontalDivider:SetLeft(self.ContentNavBar)

end

function PANEL:EnableModify()
self.ContentNavBar:EnableModify()
end

function PANEL:EnableSearch(...)
self.ContentNavBar:EnableSearch(...)
end

function PANEL:CallPopulateHook(HookName)

hook.Call(HookName,GAMEMODE,self,self.ContentNavBar.Tree,self.OldSpawnlists)

end

function PANEL:SwitchPanel(panel)

if IsValid(self.SelectedPanel)then
 self.SelectedPanel:SetVisible(false)
self.SelectedPanel=nil
 end

 self.SelectedPanel=panel

 if!IsValid(panel)then return end

 self.HorizontalDivider:SetRight(self.SelectedPanel)
self.HorizontalDivider:InvalidateLayout(true)

self.SelectedPanel:SetVisible(true)
self:InvalidateParent()

end

function PANEL:OnSizeChanged()
self.HorizontalDivider:LoadCookies()
end

local function BuildCategorizedList(listName,nameOverrides)

local categorised={}

for k,v in pairs(list.Get(listName))do

 if listName=="Weapon"&&!v.Spawnable then continue end


 if!v.Category then v.Category=v.category end

 local categoryName=v.Category


 if nameOverrides then categoryName=nameOverrides[ categoryName]||categoryName end

 local Category=language.GetPhrase(categoryName||"#spawnmenu.category.other")
if!isstring(Category)then Category=tostring(Category)end
 categorised[ Category]=categorised[ Category]||{}

v.SpawnName=k
 if!v.PrintName then v.PrintName=v.Name end

 table.insert(categorised[ Category],v)

end

 return categorised

end

local function AddCategory(tree,catName,options)

local node=tree:AddNode(catName,list.GetEntry("ContentCategoryIcons",catName)||options.CategoryIcon)
tree.Categories[ catName]=node


 node.DoPopulate=function(self)


if self.PropPanel then return end


 self.PropPanel=vgui.Create("ContentContainer",tree.ContentPanel)
self.PropPanel:SetVisible(false)
self.PropPanel:SetTriggerSpawnlistChange(false)
self.PropPanel.SubCategories={}



local items=BuildCategorizedList(tree.ContentListName,options.TranslateNames)[ catName]

local subCats={}
for k,v in pairs(items)do
 local subCat=language.GetPhrase(v.SubCategory||"")
subCats[ subCat]=subCats[ subCat]||{}
table.insert(subCats[ subCat],{item=v,sortName=(v[ options.SortName]&&language.GetPhrase(v[ options.SortName])||v.SpawnName)})
end

 for subCatName,itemList in SortedPairs(subCats)do

 local subCatItems={}

if subCatName!=""then
 local header=vgui.Create("ContentHeader")
header:SetText(subCatName)
self.PropPanel:Add(header)

table.insert(subCatItems,header)
end

 for _,item in SortedPairsByMemberValue(itemList,"sortName")do
 local icon=tree.CreateIconFunc(item.item,self.PropPanel)

if icon then table.insert(subCatItems,icon)end
 end

 self.PropPanel.SubCategories[ subCatName]=subCatItems

 end

 end


 node.DoClick=function(self)

self:DoPopulate()
tree.ContentPanel:SwitchPanel(self.PropPanel)

end

 return node

end




function PANEL:PopulateFromList(listName,tree,options)


tree.Categories={}
tree.ContentPanel=self
 tree.ContentListName=listName
 tree.CreateIconFunc=options.CreateIconFunc


 local categorised=BuildCategorizedList(listName,options.TranslateNames)


for catName,items in SortedPairs(categorised)do
 AddCategory(tree,catName,options)
end


 tree.RefreshContent=function(self,item,spawnname)

local newCategory=language.GetPhrase(item.Category||"#spawnmenu.category.other")


for cat,catPnl in pairs(self.Categories)do
 if!IsValid(catPnl.PropPanel)||!catPnl.PropPanel.SubCategories then continue end

 for subCatName,icons in pairs(catPnl.PropPanel.SubCategories)do
 for id,icon in pairs(icons)do
 if icon:GetName()!="ContentIcon"then continue end

 if icon:GetSpawnName()==spawnname then
 icon:Remove()
table.remove(icons,id)
break
 end
 end


 if subCatName!=""&&#icons==1&&icons[ 1]:GetName()=="ContentHeader"then
 icons[ 1]:Remove()
table.remove(icons,1)
catPnl.PropPanel.SubCategories[ subCatName]=nil
 end
 end


 end


 if IsValid(self.Categories[ newCategory])then


 local propPnl=self.Categories[ newCategory].PropPanel
 if IsValid(propPnl)then

 local subCat=language.GetPhrase(item.SubCategory||"")

if!propPnl.SubCategories[ subCat]then
 propPnl.SubCategories[ subCat]={}
if subCat!=""then
 local header=vgui.Create("ContentHeader")
header:SetText(subCat)
propPnl:Add(header)
table.insert(propPnl.SubCategories[ subCat],header)
end
 end


 local icon=self.CreateIconFunc(item,propPnl)
if icon then table.insert(propPnl.SubCategories[ subCat],icon)end


 icon:MoveToAfter(propPnl.SubCategories[ subCat][#propPnl.SubCategories[ subCat]])

end
 else
 AddCategory(self,newCategory,options)
end

 end


 local FirstNode=tree:Root():GetChildNode(0)
if IsValid(FirstNode)then
 FirstNode:InternalDoClick()
end

end

vgui.Register("SpawnmenuContentPanel",PANEL,"DPanel")

local function CreateContentPanel()

local ctrl=vgui.Create("SpawnmenuContentPanel")

ctrl.OldSpawnlists=ctrl.ContentNavBar.Tree:AddNode("#spawnmenu.category.browse","icon16/cog.png")

ctrl:EnableModify()
hook.Call("PopulatePropMenu",GAMEMODE)
ctrl:CallPopulateHook("PopulateContent")

ctrl.OldSpawnlists:MoveToFront()
ctrl.OldSpawnlists:SetExpanded(true)

return ctrl

end

spawnmenu.AddCreationTab("#spawnmenu.content_tab",CreateContentPanel,"icon16/application_view_tile.png",-10)
