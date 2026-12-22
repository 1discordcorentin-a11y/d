-- oink.industries
-- lua source: addons/pp_communications/lua/pp/communications/modules/squads/cl_menu.lua
local UI=_G.PP.UI
SquadSystem.Creator=SquadSystem.Creator or {}

function SquadSystem.Creator:Open()
    local actor=SquadSystem:GetRequestActor(LocalPlayer())
    if not actor then return false end
    if IsValid(SquadSystem.CreatorMenu) then SquadSystem.CreatorMenu:Remove() end
    local frame
    frame=UI.SquadCreator({
        title=SquadSystem:L("CREATOR_Title"),
        nameLabel=SquadSystem:L("CREATOR_Placeholder"),
        placeholder=SquadSystem:L("CREATOR_Placeholder"),
        publicLabel=SquadSystem:L("CREATOR_PublicSquad"),
        submit=function(title,isPublic)

            if #title<=3 or #title>=20 then return false,"Le nom de l’escouade est trop court ou trop long." end
            if SquadSystem.CreatorMenu~=frame or not SquadSystem:BeginRequest("SquadSystem.RequestCreateSquad",actor) then return false,"Cette sélection n’est plus active." end
            net.WriteString(title) net.WriteBool(isPublic)
            net.SendToServer()
            return true
        end
    })
    SquadSystem.CreatorMenu=frame
end

function SquadSystem:InviteFrame(inviter,nonce,actor)
    if not nonce or nonce<=0 or not self:IsRequestActor(LocalPlayer(),actor) then return end
    if not IsValid(inviter) then return end
    local squad=inviter:GetSquad()
    if not squad then
        ErrorNoHaltWithStack("Impossible de trouver l'escouade dans le cache.")
        return
    end
    if IsValid(self.inviteFrame) then

        if self.inviteFrame.CancelSilently then self.inviteFrame:CancelSilently()
        else self.inviteFrame:Remove() end
    end
    local members={}
    for _,member in ipairs(squad:GetMembers()) do
        if IsValid(member) then members[#members+1]=self:GetPlayerDisplayName(member) end
    end
    table.sort(members)
    local expires=CurTime()+60
    local frame
    frame=UI.SquadInvitation({
        title=self:L("INVITE_Title"),acceptLabel=self:L("INVITE_SubTitle"),
        squad=squad:GetTitle(),inviter=self:GetPlayerDisplayName(inviter),members=members,
        remaining=function() return expires-CurTime() end,
        valid=function() return self:IsRequestActor(LocalPlayer(),actor) and self.inviteFrame==frame and IsValid(inviter) and inviter:GetSquad()==squad end,
        reply=function(accepted)
            if self.inviteFrame~=frame or self.InviteNonce~=nonce or not self:BeginRequest("SquadSystem.InviteDecision",actor) then return end
            net.WriteBool(accepted) net.WriteUInt(nonce,32) net.SendToServer()
        end
    })
    self.inviteFrame=frame self.InviteNonce=nonce self.InviteActor=actor
end

function SquadSystem:OpenList()
    local actor=self:GetRequestActor(LocalPlayer())
    if not actor then return false end
    if IsValid(self.list) then self.list:Remove() end
    local frame
    frame=UI.PublicSquadBrowser({
        title=self:L("PUBLIC_Title"),joinLabel=self:L("INVITE_SubTitle"),
        rows=function()
            local ply=LocalPlayer()
            if not IsValid(ply) then return {} end
            local current=ply:GetSquad()
            local entries={}
            for _,squad in pairs(self.Cache) do
                if not squad:IsPublic() then continue end
                local members = squad:GetMembers()
                local owner = squad:GetOwner(members)
                if not IsValid(owner) then continue end
                local count = #members
                entries[#entries+1]={id=squad:GetID(),name=squad:GetTitle(),current=current==squad,
                    detail=self:GetPlayerDisplayName(owner).." · "..count.." membre"..(count>1 and "s" or "")}
            end
            table.sort(entries,function(a,b) return string.lower(a.name)<string.lower(b.name) end)
            return entries
        end,
        join=function(id)
            if self.list~=frame or not self:IsRequestActor(LocalPlayer(),actor) then return false,"Cette sélection n’est plus active." end
            local ply=LocalPlayer()
            local squad=self.Cache[id]
            if not IsValid(ply) or not squad or not squad:IsPublic() or not IsValid(squad:GetOwner()) then
                return false,"Cette escouade n’est plus disponible."
            end
            if ply:GetSquad()==squad then return false,self:L("ERROR_AlreadyInSquad") end
            if ply:GetSquad() then return false,self:L("ERROR_AlreadyInASquad") end
            self:RequestJoinPublic(squad:GetID(),actor)
            return true
        end
    })
    self.list=frame
end

