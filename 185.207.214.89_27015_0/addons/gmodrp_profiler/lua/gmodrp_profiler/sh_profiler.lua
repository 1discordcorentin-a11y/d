-- oink.industries
-- lua source: addons/gmodrp_profiler/lua/gmodrp_profiler/sh_profiler.lua
GmodRPProfiler = GmodRPProfiler or {}

local MP = GmodRPProfiler

MP.Version = '1.0.0'

---@param pl Player
---@return boolean
function MP.CanUse(pl)
	return IsValid(pl) and isfunction(pl.IsServerStaff) and pl:IsServerStaff()
end

MP.Cfg = {
	BucketTime   = 0.2,
	MaxBuckets   = 900,
	TopPerBucket = 6,
	SpikeFactor  = 2.2,
	SpikeMinMs   = 22,
	MaxSpikes    = 60,
	SpikeTop     = 12,
	SampleStep   = 12000,
	MinCallMs    = 0.002,
}

MP.CounterInfo = {
	{ key = 'material',  name = 'Material()',               warn = 1,   bad = 5,    hint = 'Создание материала в кадре — кэшируйте в локальную переменную' },
	{ key = 'createfont',name = 'surface.CreateFont()',     warn = 1,   bad = 1,    hint = 'Пересоздание шрифта в кадре даёт фриз' },
	{ key = 'start3d2d', name = 'cam.Start3D2D()',          warn = 12,  bad = 40,   hint = 'Каждый 3D2D — смена матрицы и пачка draw call' },
	{ key = 'halo',      name = 'halo.Add()',               warn = 2,   bad = 8,    hint = 'Ореолы рендерят сцену повторно' },
	{ key = 'rtcopy',    name = 'Копии экрана в RT',        warn = 1,   bad = 4,    hint = 'UpdateScreenEffect/Refract/CopyRenderTarget — полноэкранное копирование' },
	{ key = 'renderview',name = 'render.RenderView()',      warn = 1,   bad = 3,    hint = 'Каждый вызов — ещё одна отрисовка сцены' },
	{ key = 'trace',     name = 'util.Trace*()',            warn = 40,  bad = 150,  hint = 'Трейсы в кадре: кэшируйте результат' },
	{ key = 'dlight',    name = 'DynamicLight()',           warn = 4,   bad = 12,   hint = 'Динамический свет пересчитывает освещение' },
	{ key = 'csmodel',   name = 'ClientsideModel()',        warn = 1,   bad = 3,    hint = 'Создание модели в кадре — утечка и фриз' },
	{ key = 'vguicreate',name = 'vgui.Create()',            warn = 1,   bad = 3,    hint = 'Создание панелей в кадре — утечка панелей' },
	{ key = 'roundedbox',name = 'draw.RoundedBox()',        warn = 120, bad = 400,  hint = 'Каждый скруглённый бокс — несколько полигонов' },
	{ key = 'fileio',    name = 'Файловый I/O',             warn = 1,   bad = 3,    hint = 'Чтение с диска в кадре даёт стабильный фриз' },
	{ key = 'netstart',  name = 'net.Start()',              warn = 3,   bad = 10,   hint = 'Частые сетевые сообщения с клиента' },
	{ key = 'runstring', name = 'RunString/CompileString',  warn = 1,   bad = 2,    hint = 'Компиляция Lua в кадре' },
}

