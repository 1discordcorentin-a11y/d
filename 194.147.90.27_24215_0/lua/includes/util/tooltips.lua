-- oink.industries
-- lua source: lua/includes/util/tooltips.lua

local Tooltip=nil






function RemoveTooltip()

if!IsValid(Tooltip)then return true end


 if Tooltip.Close then Tooltip:Close()else Tooltip:Remove()end
 Tooltip=nil

 return true

end




function FindTooltip(panel)


while IsValid(panel)do

 if panel.strTooltipText||panel.pnlTooltipPanel||panel.pnlTooltipPanelOverride then
 return panel.strTooltipText,panel.pnlTooltipPanel,panel,panel.pnlTooltipPanelOverride
 end

 panel=panel:GetParent()

end

end





function ChangeTooltip(panel)

RemoveTooltip()

local Text,ContentPanel,PositionPanel,PanelOverride=FindTooltip(panel)
if!Text&&!IsValid(ContentPanel)&&!PanelOverride then return end

 Tooltip=vgui.Create(PanelOverride||"DTooltip")

if Text then

 Tooltip:SetText(Text)

elseif IsValid(ContentPanel)then

 Tooltip:SetContents(ContentPanel,false)

end

 Tooltip:OpenForPanel(PositionPanel)


end





function EndTooltip(panel)







RemoveTooltip()

end
