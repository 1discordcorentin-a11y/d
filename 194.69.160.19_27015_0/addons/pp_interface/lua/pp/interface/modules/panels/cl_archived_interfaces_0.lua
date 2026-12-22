-- oink.industries
-- lua source: addons/pp_interface/lua/pp/interface/modules/panels/cl_archived_interfaces.lua
local UI=PP.UI
local S=UI.Scale
function UI.LayoutArchivedChat(panel,cfg,safe)
    if not IsValid(panel) then return end
    cfg=cfg or {} safe=S(tonumber(safe) or 22)
    local w=math.min(math.max(S(280),S(tonumber(cfg.Width) or 520)),ScrW()-safe*2)
    local bottom=math.max(safe,S(tonumber(cfg.BottomClearance) or 240))
    local h=math.min(math.max(S(96),S(tonumber(cfg.Height) or 250)),math.max(S(96),ScrH()-bottom-safe))
    panel:SetSize(w,h) panel:SetPos(safe,math.max(safe,ScrH()-h-bottom))
    panel:InvalidateLayout(true)
end
function UI.ArchivedChat(state,options)
    local panel=UI.Create("DPanel")
    local scroll=UI.Scroll(panel) panel.PPMessages=scroll
    panel.PPRows={}
    panel.Paint=function(p,w,h)
        if not options.enabled() then return end
        local alpha=p.PP_ChatInputOpen and 190 or CurTime()<state.visibleUntil and 90 or 0
        if alpha<=0 then return end
        UI.Surface(0,0,w,h,"background",alpha)
        UI.Text("Communications","micro",S(12),S(8),UI.Color("secondary",math.min(alpha+50,255)))
    end
    panel.PerformLayout=function(p,w,h)
        scroll:SetPos(S(10),S(30)) scroll:SetSize(w-S(20),math.max(S(20),h-S(78)))
        if IsValid(p.PPChatEntry) then
            p.PPChatEntry:SetPos(S(10),h-S(40)) p.PPChatEntry:SetSize(w-S(20),S(30))
        end
    end
    local last,count
    panel.Think=function(p)
        scroll:SetVisible(options.enabled() and (p.PP_ChatInputOpen==true or CurTime()<state.visibleUntil))
        local list=state.messages or {}
        if last==list[#list] and count==#list then return end
        last,count=list[#list],#list
        scroll:Clear() p.PPRows={}
        for _,message in ipairs(list) do
            local row=UI.Create("DPanel",scroll) row:Dock(TOP) row:DockMargin(0,0,0,S(8))
            row.PPMessage=message p.PPRows[#p.PPRows+1]=row
            local function layout(self,w)
                local prefix,ph=UI.Wrap(tostring(message.prefix or ""),"micro",math.max(1,w-S(8)))
                local body,bh=UI.Wrap(tostring(message.text or ""),"caption",math.max(1,w-S(8)))
                self.PPLines={prefix=prefix,ph=ph,body=body,bh=bh}
                self:SetTall(#prefix*ph+#body*bh+S(4))
            end
            row.PerformLayout=layout
            row.Paint=function(self,w)
                if not options.enabled() then return end
                local cfg=options.config() or {}
                local alpha=p.PP_ChatInputOpen and 255 or math.Clamp((message.time+(cfg.FadeDelay or 9)-CurTime())/1.5,0,1)*220
                if alpha<=0 then return end
                if not self.PPLines then layout(self,w) end
                local l,y=self.PPLines,0
                local tint=message.color or UI.Color("secondary")
                for _,line in ipairs(l.prefix) do
                    UI.Text(line,"micro",S(4),y,Color(tint.r,tint.g,tint.b,alpha)) y=y+l.ph
                end
                y=y+S(4)
                for _,line in ipairs(l.body) do UI.Text(line,"caption",S(4),y,UI.Color("text",alpha)) y=y+l.bh end
            end
        end

        local tail=p.PPRows[#p.PPRows]
        timer.Simple(0,function()
            if IsValid(p) and IsValid(tail) then scroll:InvalidateLayout(true) scroll:ScrollToChild(tail) end
        end)
    end
    return panel
end
function UI.ArchivedChatEntry(panel)
    local entry=UI.Entry(panel,"Message au canal général…")
    panel.PPChatEntry=entry panel:InvalidateLayout(true)
    return entry
end
function UI.ArchivedScoreRow(parent,provider,config)
    local row=UI.Create("DPanel",parent) row:Dock(TOP) row:DockMargin(0,0,0,S(6))
    row:SetTall(S(58))
    local function layout(self,w)
        local data=self.PPData
        if not data then self.PPLines=nil self:SetTall(S(36)) return end
        local meta={}
        if config.ShowTeam and data.team and data.team~="" then meta[#meta+1]=data.team end
        meta[#meta+1]="Élim. "..tostring(data.frags or 0)
        meta[#meta+1]="Morts "..tostring(data.deaths or 0)
        if config.ShowPing then meta[#meta+1]="Ping "..tostring(data.ping or 0) end
        if config.ShowSteamID then meta[#meta+1]=tostring(data.steamid or "") end
        local names,nh=UI.Wrap(tostring(data.name or ""),"body",math.max(1,w-S(24)))
        local details,dh=UI.Wrap(table.concat(meta,"  ·  "),"micro",math.max(1,w-S(24)))
        self.PPLines={names=names,nh=nh,details=details,dh=dh}
        self:SetTall(S(22)+#names*nh+#details*dh)
    end
    row.PerformLayout=layout
    row.Think=function(p)
        if CurTime()<(p.PPNext or 0) then return end
        p.PPNext=CurTime()+.25 p.PPData=provider()
        layout(p,p:GetWide())
    end
    row.Paint=function(p,w,h)
        UI.Surface(0,0,w,h,p:IsHovered() and "hover" or "raised",p:IsHovered() and 180 or 90)
        local l=p.PPLines if not l then return end
        local y=S(8)
        for _,line in ipairs(l.names) do UI.Text(line,"body",S(12),y) y=y+l.nh end
        y=y+S(5)
        for _,line in ipairs(l.details) do UI.Text(line,"micro",S(12),y,"secondary") y=y+l.dh end
    end
    row:Think()
    return row
end
function UI.ArchivedScoreboard(config,description)
    config=config or {}
    local frame=UI.Create("DFrame")
    frame:SetSize(math.min(S(tonumber(config.Width) or 920),ScrW()-S(40)),math.min(S(tonumber(config.Height) or 620),ScrH()-S(40)))
    frame:Center() frame:SetTitle("") frame:ShowCloseButton(false) frame:SetDraggable(false) frame:SetSizable(false)
    local scroll=UI.Scroll(frame) frame.PPScroll=scroll
    local function header(w)
        local titles,th=UI.Wrap(config.Title or "Opérateurs","title",math.max(1,w-S(40)))
        local lines,lh=UI.Wrap(description(),"caption",math.max(1,w-S(40)))
        return titles,th,lines,lh
    end
    frame.PerformLayout=function(p,w,h)
        local titles,th,lines,lh=header(w)
        local top=S(36)+#titles*th+#lines*lh
        scroll:SetPos(S(20),top) scroll:SetSize(w-S(40),math.max(S(20),h-top-S(20)))
    end
    frame.Paint=function(p,w,h)
        UI.Blur(p) UI.Surface(0,0,w,h,"background",235)
        local titles,th,lines,lh=header(w) local y=S(16)
        for _,line in ipairs(titles) do UI.Text(line,"title",S(20),y) y=y+th end
        y=y+S(8)
        for _,line in ipairs(lines) do UI.Text(line,"caption",S(20),y,"secondary") y=y+lh end
    end
    frame:InvalidateLayout(true)
    return frame,scroll
end

