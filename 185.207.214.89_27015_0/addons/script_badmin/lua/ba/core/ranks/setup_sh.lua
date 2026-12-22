-- oink.industries
-- lua source: addons/script_badmin/lua/ba/core/ranks/setup_sh.lua
// o - slay
// j - clock
// c - remove rating/delete rating
// m - Принять жалобу/Отклонить жалобу/adminmode/freeze/мут/teleport/АдминЗона/unown/denyvote
// z - АдминМод в рп профе
// s - family sharing
// p - spectate/ban
// h - kick
// x - perma/unban
// l - screen grab
// w - rating logs
// s - protect/sethealth/setarmor/
// a - setjob/unwant/unarrest/arrest/unwarrant/freezeprops/


--ba.ranks.Create('*', 29)
--    :SetImmunity(20000)
--    :SetRoot(true)
--   :SetFlags('*_')

ba.ranks.Create('superadmin', 28)
    :SetImmunity(28)
    :SetFlags('*_')
    :SetRoot(true)

ba.ranks.Create('globalelite', 27)
    :SetImmunity(27)
    :SetAdmin(true)
    :SetVIP(true)
    :SetFlags("ojmhspxwsazluiy")

ba.ranks.Create('superadmin-d', 26)
    :SetImmunity(26)
    :SetFlags("ojmhspxwsazluiy")
    :SetAdmin(true)
    :SetVIP(true)

ba.ranks.Create('root', 25)
    :SetImmunity(25)
    :SetAdmin(true)
    :SetFlags("ojmhspxwsazliudiy")

ba.ranks.Create('droot', 24)
    :SetImmunity(24)
    :SetAdmin(true)
    :SetVIP(true)
    :SetFlags("ojmhspxwsazluiy")

ba.ranks.Create('thenotorious', 23)
    :SetImmunity(23)
    :SetAdmin(true)
    :SetVIP(true)
    :SetFlags("ojmhspxwsazluiy")

ba.ranks.Create('sudoroot', 22)
    :SetImmunity(22)
    :SetAdmin(true)
    :SetVIP(true)
    :SetFlags("ojmhspxwsazluiy")

ba.ranks.Create('spectator', 21)
    :SetImmunity(21)
    :SetAdmin(true)
    :SetVIP(true)
    :SetFlags("ojmhspxwsazluiy")

ba.ranks.Create('gl.curator', 20)
    :SetImmunity(20)
    :SetAdmin(true)
    :SetVIP(true)
    :SetFlags("ojmhspxwsazluiy")

ba.ranks.Create('stcurator', 19)
    :SetImmunity(19)
    :SetAdmin(true)
    :SetVIP(true)
    :SetFlags("ojmhszpxwsaluy")

ba.ranks.Create('gladmin', 18)
    :SetImmunity(18)
    :SetAdmin(true)
    :SetVIP(true)
    :SetFlags("ojmhspxwsaluy")

ba.ranks.Create('support', 17)
    :SetImmunity(17)
    :SetAdmin(true)
    :SetVIP(true)
    :SetFlags("ojmhpsauxy")

ba.ranks.Create('operator', 16)
    :SetImmunity(16)
    :SetAdmin(true)
    :SetMaxBan( 180 * 86400, "180d" )
    :SetVIP(true)
    :SetFlags("ojmhpsauxy")

ba.ranks.Create('stadmin', 15)
    :SetImmunity(15)
    :SetAdmin(true)
    :SetMaxBan( 90 * 86400, "90d" )
    :SetVIP(true)
    :SetFlags("ojmhpsauxy")

ba.ranks.Create('sadmin', 14)
    :SetImmunity(14)
    :SetAdmin(true)
    :SetMaxBan( 3 * 3600, "3h" )
    :SetVIP(true)
    :SetFlags("ojmhpsau")

ba.ranks.Create('admin', 13)
    :SetImmunity(13)
    :SetFlags("ojmhpsau")
    :SetMaxBan( 30 * 86400, "30d" )
    :SetAdmin(true)
    :SetVIP(true)

ba.ranks.Create('sponsor', 12)
    :SetImmunity(10)
    :SetFlags("ojmhpau")
    :SetMaxBan( 2 * 3600, "2h" )
    :SetAdmin(true)
    :SetVIP(true)

ba.ranks.Create('stmoder', 11)
    :SetImmunity(12)
    :SetFlags("ojmhpau")
    :SetMaxBan( 15 * 3600, "15h" )
    :SetAdmin(true)
    :SetVIP(true)

ba.ranks.Create('curator', 10)
    :SetImmunity(8)
    :SetFlags("ojmhpau")
    :SetMaxBan( 2 * 3600, "2h" )
    :SetAdmin(true)
    :SetVIP(true)

ba.ranks.Create('moder', 9)
    :SetImmunity(11)
    :SetFlags("ojmhpau")
    :SetAdmin(true)
    :SetMaxBan( 9 * 3600, "9h" )
    :SetVIP(true)

ba.ranks.Create('dsadmin', 8)
    :SetImmunity(7)
    :SetFlags("ojmhpau")
    :SetMaxBan( 1 * 3600, "1h" )
    :SetAdmin(true)
    :SetVIP(true)

ba.ranks.Create('helper', 7)
    :SetImmunity(9)
    :SetFlags("ojmhpau")
    :SetAdmin(true)
    :SetMaxBan( 4 * 3600, "4h" )
    :SetVIP(true)

ba.ranks.Create('dadmin', 6)
    :SetImmunity(6)
    :SetFlags("ojmhpau")
    :SetAdmin(true)
    :SetMaxBan( 1 * 3600, "1h" )
    :SetVIP(true)

ba.ranks.Create('dmoderator', 5)
    :SetImmunity(5)
    :SetFlags("ojmhamup")
    :SetAdmin(true)
    :SetVIP(true)
    :SetMaxBan( 1 * 3600, "1h" )

ba.ranks.Create('qmenu+', 4)
    :SetImmunity(4)
    :SetFlags('ui')
    :SetVIP(true)

ba.ranks.Create('qmenu', 3)
    :SetImmunity(3)
    :SetFlags('ud')
    :SetVIP(true)

ba.ranks.Create("vip", 2)
    :SetImmunity(1)
    :SetFlags('u')
    :SetVIP(true)

ba.ranks.Create('User', 1)
    :SetImmunity(0)
    :SetFlags('u')

ba.ranks.Create("youtuber", 30)
    :SetImmunity(1)
    :SetFlags("u")
    :SetVIP(true)

