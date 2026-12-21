-- oink.industries
-- lua source: lua/prepreinit/luajit_cl.lua
if not jit or not jit.opt or not jit.opt.start then return end

local is64Bit = jit.arch == "x64"

-- Compile hot loops sooner without eagerly compiling uncommon exits.
-- Keep the machine-code budget lower on clients with a 32-bit address space.
jit.opt.start(
	"3",
	"hotloop=40",
	"hotexit=12",
	is64Bit and "maxtrace=8192" or "maxtrace=4096",
	is64Bit and "maxmcode=16384" or "maxmcode=8192"
)

