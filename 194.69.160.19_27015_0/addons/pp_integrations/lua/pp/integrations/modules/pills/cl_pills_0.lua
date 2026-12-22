-- oink.industries
-- lua source: addons/pp_integrations/lua/pp/integrations/modules/pills/cl_pills.lua
local P=PP.Pills
local function denied()
    notification.AddLegacy("Vous n'avez pas accès aux transformations.",NOTIFY_ERROR,4)
end
function P.InstallMenu()
    if not P.Ready() or not spawnmenu or not isfunction(spawnmenu.GetContentType) then return false end
    local original=spawnmenu.GetContentType("pill")
    if not isfunction(original) or original==P.ContentGuard then return false end
    P.ContentGuard=function(container,data)
        local icon=original(container,data)
        if not IsValid(icon) then return icon end
        local click,menu,think,paint=icon.DoClick,icon.OpenMenu,icon.Think,icon.PaintOver
        icon.DoClick=function(self,...)
            if not P.CanUse(LocalPlayer()) then denied() return end
            if click then return click(self,...) end
        end
        icon.OpenMenu=function(self,...)
            if not P.CanUse(LocalPlayer()) then denied() return end
            if menu then return menu(self,...) end
        end
        icon.PaintOver=function(self,...)
            if self.PPPillsAllowed~=true and paint then return paint(self,...) end
        end
        icon.Think=function(self,...)
            if think then think(self,...) end
            if (self.PPNextPermission or 0)>RealTime() then return end
            self.PPNextPermission=RealTime()+.25
            local allowed=P.CanUse(LocalPlayer())
            self.PPPillsAllowed=allowed
            self:SetEnabled(allowed)
            self:SetAlpha(allowed and 255 or 90)
            self:SetTooltip(allowed and data.printName or "Accès aux transformations requis")
        end
        icon.PPPillsAllowed=P.CanUse(LocalPlayer())
        icon:SetEnabled(icon.PPPillsAllowed)
        return icon
    end
    spawnmenu.AddContentType("pill",P.ContentGuard)
    return true
end
for _,event in ipairs({"Initialize","InitPostEntity","OnReloaded","SAM.Loaded","OnSpawnMenuOpen"}) do
    hook.Add(event,"PP.Pills.Menu",function() P.InstallMenu() end)
end
timer.Simple(0,P.InstallMenu)

