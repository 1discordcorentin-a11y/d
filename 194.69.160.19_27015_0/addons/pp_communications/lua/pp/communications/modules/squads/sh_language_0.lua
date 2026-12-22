-- oink.industries
-- lua source: addons/pp_communications/lua/pp/communications/modules/squads/sh_language.lua
SquadSystem.Languages = {}

function SquadSystem:L(key)
    local language = SquadSystem.Languages[SquadSystem.Config.Language] or SquadSystem.Languages["en"] or {}

    return language[key] or (SquadSystem.Languages["en"] and SquadSystem.Languages["en"][key]) or "TRADUCTION MANQUANTE"
end

SquadSystem.Languages["en"] = {
    CREATOR_Title = "CREATE NEW SQUAD",
    CREATOR_Placeholder = "Squad name",
    CREATOR_Hint = "You can then invite members via the squad action wheel by looking at them and opening the wheel, or using the command !invitesquad <NAME>!",
    CREATOR_Success = "Your squad has been successfully created.",
    CREATOR_PublicSquad = "Public Squad",
    INVITE_Title = "NEW SQUAD INVITATION",
    INVITE_SubTitle = "JOIN",
    INVITE_Err_AlreadyOpenInvitation = " already has an open invite and not decided yet!",
    INVITE_SuccessfullyJoined = "You have joined the squad ",
    INVITE_Successfull = " has been successfully invited.",
    ADMINISTRATION_KickPlayer = "Kick out of squad",
    ADMINISTRATION_ChangePos = "Change position",
    ACTIONWHEEL_Leave = "Leave squad",
    ACTIONWHEEL_Comms = "Communications",
    ACTIONWHEEL_Cmds = "Commands",
    ACTIONWHEEL_ToggleNametags = "Toggle nametags",
    ACTIONWHEEL_Invite = "Invite targeted player",
    PING_Normal = "PING",
    PING_Enemy = "ENEMY",
    BROADCASTS_PlayerJoined = " has joined the squad.",
    BROADCASTS_PlayerLeft = " has left the squad.",
    BROADCASTS_PositionChange = " is now a ",
    BROADCASTS_SquadRemoved = "Your squad has been removed.",
    BROADCASTS_XPReward = "You got XP for being a member of a squad.",
    ERROR_PlayerNotFound = "Player not found!",
    ERROR_AlreadyInSquad = "You are already part of this Squad.",
    ERROR_AlreadyInASquad = "You are already part of an active Squad. In order to join a new Squad, please leave the current one.",
    PUBLIC_Title = "PUBLIC SQUADS",

}

SquadSystem.Languages["de"] = {
    CREATOR_Title = "SQUAD ERSTELLEN",
    CREATOR_Placeholder = "Squad Name",
    CREATOR_Hint = "Du kannst Mitglieder über das Squadaktionsrad hinzufügen indem du auf die Personen guckst oder den Command !invitesquad <NAME> verwendest!",
    CREATOR_Success = "Dein Squad wurde erfolgreich erstellt.",
    CREATOR_PublicSquad = "Öffentlicher Squad",
    INVITE_Title = "NEUE SQUAD EINLADUNG",
    INVITE_SubTitle = "BEITRETEN",
    INVITE_Err_AlreadyOpenInvitation = " hat bereits eine offene Einladung und sich noch nicht entschieden!",
    INVITE_SuccessfullyJoined = "Du bist dem Squad beigetreten: ",
    INVITE_Successfull = " wurde erfolgreich eingeladen.",
    ADMINISTRATION_KickPlayer = "Aus dem Squad werfen",
    ADMINISTRATION_ChangePos = "Position ändern",
    ACTIONWHEEL_Leave = "Squad verlassen",
    ACTIONWHEEL_Comms = "Kommunikation",
    ACTIONWHEEL_Cmds = "Befehle",
    ACTIONWHEEL_ToggleNametags = "Nametags umschalten",
    ACTIONWHEEL_Invite = "Einladen des makierten Ziels",
    PING_Normal = "PING",
    PING_Enemy = "GEGNER",
    BROADCASTS_PlayerJoined = " ist dem Squad beigetreten.",
    BROADCASTS_PlayerLeft = " hat den Squad verlassen.",
    BROADCASTS_PositionChange = " ist jetzt ein ",
    BROADCASTS_SquadRemoved = "Dein Squad wurde gelöscht.",
    BROADCASTS_XPReward = "Du hast XP dafür bekommen, dass du Mitglied eines Squads bist.",
    ERROR_PlayerNotFound = "Spieler nicht gefunden!",
    ERROR_AlreadyInSquad = "Du bist bereits Teil dieses Squads.",
    ERROR_AlreadyInASquad = "Du bist bereits Teil eines aktiven Squads. Um einem neuen Squad beizutreten, verlasse bitte den aktuellen Squad.",
    PUBLIC_Title = "ÖFFENTLICHE SQUADS",
}

SquadSystem.Languages["ru"] = {
    CREATOR_Title = "СОЗДАТЬ НОВЫЙ ОТРЯД",
    CREATOR_Placeholder = "Название отряда",
    CREATOR_Hint = "Вы можете пригласить участников через колесо взаимодействия отряда, смотря на них и открывая колесо или используя комманду !invitesquad <НАЗВАНИЕ>!",
    CREATOR_Success = "Ваш отряд был успешно создан.",
    CREATOR_PublicSquad = "Общественный отряд",
    INVITE_Title = "НОВОЕ ПРИГЛАШЕНИЕ В ОТРЯД",
    INVITE_SubTitle = "ВСТУПИТЬ",
    INVITE_Err_AlreadyOpenInvitation = " меню вступления игрока открыто, он принимает решение!",
    INVITE_SuccessfullyJoined = "Вы вступили в отряд ",
    INVITE_Successfull = " был успешно приглашен.",
    ADMINISTRATION_KickPlayer = "Исключить из отряда",
    ADMINISTRATION_ChangePos = "Поменять позицию",
    ACTIONWHEEL_Leave = "Покинуть отряд",
    ACTIONWHEEL_Comms = "Связь",
    ACTIONWHEEL_Cmds = "Комманды",
    ACTIONWHEEL_ToggleNametags = "Отображение ников",
    ACTIONWHEEL_Invite = "Пригласить выбранного игрока",
    PING_Normal = "ПИНГ",
    PING_Enemy = "ВРАГ",
    BROADCASTS_PlayerJoined = " вступил в отряд.",
    BROADCASTS_PlayerLeft = " покинул отряд.",
    BROADCASTS_PositionChange = " теперь",
    BROADCASTS_SquadRemoved = "Ваш отряд был удален.",
    BROADCASTS_XPReward = "You got XP for being a member of a squad.",
    ERROR_PlayerNotFound = "Игрок не найден!",
    ERROR_AlreadyInSquad = "Вы уже состоите в этом отряде",
    ERROR_AlreadyInASquad = "Вы уже состоите в активном отряде. Чтобы вступить в новый отряд, пожалуйста, покиньте текущий.",
    PUBLIC_Title = "общественные отряды",
}

SquadSystem.Languages["fr"] = {
    CREATOR_Title = "CRÉER UNE ESCOUADE",
    CREATOR_Placeholder = "Nom de l'escouade",
    CREATOR_Hint = "Invitez ensuite des membres depuis la roue d'actions en les visant, ou avec la commande !inviterescouade <NOM>.",
    CREATOR_Success = "Votre escouade a bien été créée.",
    CREATOR_PublicSquad = "Escouade publique",
    INVITE_Title = "NOUVELLE INVITATION D'ESCOUADE",
    INVITE_SubTitle = "REJOINDRE",
    INVITE_Err_AlreadyOpenInvitation = " a déjà une invitation en attente.",
    INVITE_SuccessfullyJoined = "Vous avez rejoint l'escouade ",
    INVITE_Successfull = " a bien été invité.",
    ADMINISTRATION_KickPlayer = "Exclure de l'escouade",
    ADMINISTRATION_ChangePos = "Changer le rôle",
    ACTIONWHEEL_Leave = "Quitter l'escouade",
    ACTIONWHEEL_Comms = "Communications",
    ACTIONWHEEL_Cmds = "Ordres",
    ACTIONWHEEL_ToggleNametags = "Afficher les noms des membres",
    ACTIONWHEEL_Invite = "Inviter le joueur visé",
    PING_Normal = "BALISE",
    PING_Enemy = "ENNEMI",
    BROADCASTS_PlayerJoined = " a rejoint l'escouade.",
    BROADCASTS_PlayerLeft = " a quitté l'escouade.",
    BROADCASTS_PositionChange = " occupe désormais le rôle ",
    BROADCASTS_SquadRemoved = "Votre escouade a été supprimée.",
    BROADCASTS_XPReward = "Vous avez reçu de l'expérience en tant que membre d'une escouade.",
    ERROR_PlayerNotFound = "Joueur introuvable.",
    ERROR_AlreadyInSquad = "Vous faites déjà partie de cette escouade.",
    ERROR_AlreadyInASquad = "Vous faites déjà partie d'une escouade active. Quittez-la avant d'en rejoindre une autre.",
    PUBLIC_Title = "ESCOUADES PUBLIQUES",
}

