-- oink.industries
-- lua source: addons/_reports/lua/autorun/sh_config.lua
freports = freports or {}

freports.config = {}

freports.config.debug = false

freports.config.command = "/report"

freports.config.adm_stats_cmd = "adm_stats"

freports.config.reps_stats_cmd = "reps_stats"

freports.config.reputation_cd = 180

freports.config.add_report_to_statistic_cd = 10

freports.config.maxp_rep_log = 15

freports.config.reputation_reward = 7500

freports.config.reputation_dereward = 2500

freports.config.WhoCanReceiveReports = {
  ['*'] = true,
  ['superadmin'] = true,
  ["ojmhspxwsazlui"] = true,
  ['superadmin-d'] = true,
  ['root'] = true,
  ['droot'] = true,
  ['thenotorious'] = true,
  ['sudoroot'] = true,
  ['spectator'] = true,
  ['gl.curator'] = true,
  ['stcurator'] = true,
  ['gladmin'] = true,
  ['support'] = true,
  ['operator'] = true,
  ['stadmin'] = true,
  ['sadmin'] = true,
  ['admin'] = true,
  ['sponsor'] = true,
  ['stmoder'] = true,
  ['curator'] = true,
  ['moder'] = true,
  ['dsadmin'] = true,
  ['helper'] = true,
  ['dadmin'] = true,
  ['dmoderator'] = true,
}

freports.config.BRanks = {
  ["superadmin"] = {"superadmin", Color(255, 100, 200)},
  ["NaborRoot"] = {"NaborRoot", Color(255, 100, 200)},
  ["Root"] = {"Root", Color(255, 100, 200)},
  ["Sudoroot"] = {"Sudoroot", Color(255, 100, 200)},
  ["Spectator"] = {"Spectator", Color(255, 100, 200)},
  ["GL.Curator"] = {"GL.Curator", Color(255, 100, 200)},
  ["StCurator"] = {"StCurator", Color(255, 100, 200)},
  ["GlobalAdmin"] = {"GlobalAdmin", Color(255, 100, 200)},
  ["Operator"] = {"Operator", Color(255, 100, 200)},
  ["Support"] = {"Support", Color(255, 100, 200)},
  ["StAdmin"] = {"StAdmin", Color(255, 100, 200)},
    ["admin"] = {"admin", Color(255, 100, 200)},
  ["StModer"] = {"StModer", Color(255, 100, 200)},
  ["moder"] = {"moder", Color(255, 100, 200)},
  ["Helper"] = {"Helper", Color(255, 100, 200)},
  ["SuperAdmin"] = {"SuperAdmin", Color(255, 100, 200)},
  ["Sponsor"] = {"Sponsor", Color(255, 100, 200)},
  ["Curator"] = {"Curator", Color(255, 100, 200)},
  ["DSAdmin"] = {"DSAdmin", Color(255, 100, 200)},
  ["DAdmin"] = {"DAdmin", Color(255, 100, 200)},
  ["DModerator"] = {"DModerator", Color(255, 100, 200)},
  ["superadmin_d"] = {"superadminD", Color(255, 100, 200)},
  ['Supervisor'] = {'Super', Color(255,100,100)},
  ['Spectator'] = {'Super', Color(255,100,100)}
}

