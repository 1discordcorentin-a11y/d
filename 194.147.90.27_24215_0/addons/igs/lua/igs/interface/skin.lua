-- oink.industries
-- lua source: addons/igs/lua/igs/interface/skin.lua






IGS.S=IGS.S||{}

IGS.S.COLORS={
FRAME_HEADER=classicbox.enums.color_base,
ACTIVITY_BG=classicbox.enums.color_base,
TAB_BAR=classicbox.enums.color_base,

PASSIVE_SELECTIONS=classicbox.enums.color_scoreboard,
INNER_SELECTIONS=classicbox.enums.color_scoreboard,

SOFT_LINE=Color(255,122,0),
HARD_LINE=color_black,

HIGHLIGHTING=Color(255,122,0),
HIGHLIGHT_INACTIVE=Color(160,160,160),

TEXT_HARD=color_white,
TEXT_SOFT=Color(200,200,200),
TEXT_ON_HIGHLIGHT=color_white,

LOG_SUCCESS=Color(76,217,100),
LOG_ERROR=Color(220,30,70),
LOG_NORMAL=color_white,

ICON=color_white,
}

IGS.col=IGS.S.COLORS
local rndx=classicbox.rndx


IGS.S.Panel=function(s,w,h,lL,tL,rL,bL)
rndx.Draw(0,0,0,w,h,IGS.col.PASSIVE_SELECTIONS)

surface.SetDrawColor(IGS.col.HARD_LINE)

if lL then surface.DrawLine(0,0,0,h)end
 if tL then surface.DrawLine(0,0,w,0)end
 if rL then surface.DrawLine(w,0,w,h)end
 if bL then surface.DrawLine(0,h - 1,w,h - 1)end
end


IGS.S.RoundedPanel=function(s,w,h)
rndx.Draw(4,0,0,w,h,IGS.col.INNER_SELECTIONS)
rndx.DrawOutlined(4,0,0,w,h,IGS.col.HARD_LINE,1)

return true
end


IGS.S.Frame=function(s,w,h)
rndx.Draw(0,0,0,w,h,IGS.col.ACTIVITY_BG)


local th=s:GetTitleHeight()
rndx.Draw(0,0,0,w,th,IGS.col.FRAME_HEADER)
surface.SetDrawColor(IGS.col.HARD_LINE)
surface.DrawLine(0,th - 1,w,th - 1)

end


IGS.S.TablePanel=function(s,w,h)
if s.header_tall then
 IGS.S.Panel(s,w,s.header_tall)
end
end


IGS.S.Outline=function(s,w,h)
surface.SetDrawColor(IGS.col.HARD_LINE)


surface.DrawLine(0,h,0,0)
surface.DrawLine(0,0,w,0)
surface.DrawLine(w - 1,0,w - 1,h)
surface.DrawLine(w,h - 1,0,h - 1)
end
