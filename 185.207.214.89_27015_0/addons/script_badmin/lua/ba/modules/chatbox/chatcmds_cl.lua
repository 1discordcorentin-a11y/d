-- oink.industries
-- lua source: addons/script_badmin/lua/ba/modules/chatbox/chatcmds_cl.lua
local AC = chat.ac

-- Команды ядра (cmd.Add / rp.AddCommand), для которых показывать подсказки.
-- Аргументы и алиасы подтягиваются из самого реестра, тут только список имён.
AC.RPCommands = {
	'ooc',
	'me',
	'do',
	'looc',
	'advert',
	'pm',
	're',
	'whisper',
	'yell',
	'broadcast',
	'darknet',
	'group',
	'gang',
}

-- Команды, которых нет в клиентском реестре: заведены в серверных файлах
-- или своей системой. Описываются вручную.
--
-- AC.Register('имя', {
--     Flag    = 'm',                     -- флаг доступа badmin, без него команда видна всем
--     Help    = 'что делает и пример',
--     Aliases = {'алиас'},
--     Args    = {{'player', 'target'}, {'time', 'time', true}, {'string', 'reason'}},
--     Visible = function(pl) return true end,   -- своя проверка доступа вместо флага
-- })
--
-- Типы аргументов: player, time, rank, number, word, string.
-- Третьим элементом true — аргумент необязательный.

-- _reports: ловится хуком PlayerSay, в реестре команд его нет
AC.Register('report', {
	Help = 'Отправляет жалобу администрации. Пример: /report (сообщение)',
	Args = {{'string', 'message'}},
})

-- gmodrpbot: наказания за спец. донат привилегию
AC.Register('warn', {
	Flag = 'm',
	Help = 'Выдаёт варн игроку. Пример: /warn (ник) (причина)',
	Args = {{'player', 'target'}, {'string', 'reason'}},
})

AC.Register('unwarn', {
	Flag = 'm',
	Help = 'Снимает варн с игрока. Пример: /unwarn (ник) (причина)',
	Args = {{'player', 'target'}, {'string', 'reason'}},
})

AC.Register('warns', {
	Flag = 'm',
	Help = 'Показывает количество варнов у игрока. Пример: /warns (ник)',
	Args = {{'player', 'target'}},
})

AC.Register('pred', {
	Flag = 'm',
	Help = 'Выдаёт пред игроку. Пример: /pred (ник) (причина)',
	Args = {{'player', 'target'}, {'string', 'reason'}},
})

AC.Register('unpred', {
	Flag = 'm',
	Help = 'Снимает пред с игрока. Пример: /unpred (ник) (причина)',
	Args = {{'player', 'target'}, {'string', 'reason'}},
})

AC.Register('preds', {
	Flag = 'm',
	Help = 'Показывает количество предов у игрока. Пример: /preds (ник)',
	Args = {{'player', 'target'}},
})

AC.Register('buyback', {
	Flag = 'm',
	Help = 'Автоматически выкупает спец. донат привилегию игрока. Пример: /buyback (ник)',
	Args = {{'player', 'target'}},
})

AC.Register('bonus', {
	Flag = 'u',
	Help = 'Открывает меню бонусов',
})

AC.Register('eventmenu', {
	Help = 'Открывает меню организатора ивентов',
	Visible = function(pl) return eventmenu and eventmenu.CanOrganize(pl) end,
})

AC.Register('event', {
	Help = 'Открывает меню участия в ивенте',
})

