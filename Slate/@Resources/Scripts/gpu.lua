-- GPU backend for NVIDIA, AMD and Intel.
--   nvsmi: NVIDIA only, polls the driver's nvidia-smi (exact load and VRAM).
--   perf : any GPU, reads the Windows "GPU Engine" / "GPU Adapter Memory" counters through typeperf
--          (async, via the RunCommand measure MeasureGPUPerf). Locales where typeperf does not know
--          the English counter names fall back to fetch_gpu.ps1 (CIM, locale independent) automatically.
-- The adapter name, VRAM size, vendor and LUID come from HKLM\SOFTWARE\Microsoft\DirectX (no admin needed).
local NVSMI = 'C:\\Windows\\System32\\nvidia-smi.exe'

local VENDORS = { [0x10DE] = 'NVIDIA', [0x1002] = 'AMD', [0x8086] = 'Intel' }

local backend = 'nvsmi'
local perfSource = 'typeperf'
local targetLuid = nil     -- 'XXXXXXXX_XXXXXXXX' (hex, upper case) of the adapter picked from the registry
local tick, lastUsage = 0, 0

local function run(command)
  local ok, process = pcall(io.popen, command, 'r')
  if not ok or not process then return '' end
  local text = process:read('*a') or ''
  process:close()
  return text
end

-- shortcut: tonumber('0x...') overflows on a 32-bit unsigned long; parse hex by hand (exact up to 2^53).
local function hex(text)
  local n = 0
  for digit in text:gsub('^0[xX]', ''):gmatch('%x') do n = n * 16 + tonumber(digit, 16) end
  return n
end

-- Picks the adapter with the most dedicated VRAM (the discrete card on iGPU + dGPU machines).
local function pickAdapter()
  local best, cur = nil, nil
  local function flush()
    if cur and cur.desc and not cur.desc:find('Basic Render') and not cur.desc:find('Remote')
       and (not best or (cur.vram or 0) > (best.vram or 0)) then
      best = cur
    end
  end
  for line in run('reg query "HKLM\\SOFTWARE\\Microsoft\\DirectX" /s 2>nul'):gmatch('[^\r\n]+') do
    if line:find('^HKEY_') then
      flush()
      cur = {}
    elseif cur then
      local key, value = line:match('^%s+(%S+)%s+REG_%u+%s+(.-)%s*$')
      if key == 'Description' then cur.desc = value
      elseif key == 'DedicatedVideoMemory' then cur.vram = hex(value)
      elseif key == 'VendorId' then cur.vendor = hex(value)
      elseif key == 'AdapterLuid' then cur.luid = hex(value) end
    end
  end
  flush()
  return best
end

local function parseNvsmi(text)
  local line = text:match('[^\r\n]+')
  if not line then return nil end
  local name, usage, used, total = line:match('^%s*([^,]+),%s*(%d+),%s*(%d+),%s*(%d+)%s*$')
  if not usage then return nil end
  return name:match('^%s*(.-)%s*$'), tonumber(usage), tonumber(used), tonumber(total)
end

function Initialize()
  local fallback = (tonumber(SKIN:GetVariable('GPUTotalMB', '0')) or 0) * 1048576
  local adapter = pickAdapter()
  local hasNvsmi = io.open(NVSMI, 'rb')
  if hasNvsmi then hasNvsmi:close() end

  local vendor = adapter and adapter.vendor
  if hasNvsmi and (not adapter or vendor == 0x10DE) then
    backend = 'nvsmi'
    vendor = 0x10DE
    SKIN:Bang('!EnableMeasure', 'MeasureGPUNvidia')
    SKIN:Bang('!SetVariable', 'GPUPollAction', '[!CommandMeasure MeasureGPUNvidia "Run"]')
  else
    backend = 'perf'
    SKIN:Bang('!EnableMeasure', 'MeasureGPUPerf')
    SKIN:Bang('!SetVariable', 'GPUPollAction', '[!CommandMeasure MeasureGPUPerf "Run"]')
    if adapter and adapter.luid then
      targetLuid = string.format('%08X_%08X', math.floor(adapter.luid / 4294967296), adapter.luid % 4294967296)
    end
  end

  local total = (adapter and adapter.vram and adapter.vram > 0) and adapter.vram or fallback
  SKIN:Bang('!SetVariable', 'GPUName', adapter and adapter.desc or (backend == 'nvsmi' and 'NVIDIA GPU' or 'GPU'))
  SKIN:Bang('!SetVariable', 'GPUIcon', VENDORS[vendor] or 'RAM')
  SKIN:Bang('!SetVariable', 'GPUVRAMUsedBytes', '0')
  SKIN:Bang('!SetVariable', 'GPUVRAMTotalBytes', string.format('%.0f', total))
end

function Update()
  return lastUsage
end

-- FinishAction of MeasureGPUNvidia.
function ReadNvidia()
  local text = SKIN:GetMeasure('MeasureGPUNvidia'):GetStringValue() or ''
  local ok, name, usage, used, total = pcall(parseNvsmi, text)
  if not ok or not name then return end
  lastUsage = usage
  SKIN:Bang('!SetVariable', 'GPUName', name)
  SKIN:Bang('!SetVariable', 'GPUVRAMUsedBytes', string.format('%.0f', used * 1048576))
  SKIN:Bang('!SetVariable', 'GPUVRAMTotalBytes', string.format('%.0f', total * 1048576))
  SKIN:Bang('!UpdateMeasure', 'MeasureGPU')
end

-- Parsers return { engine = {[luid] = {[engtype] = percent}}, mem = {[luid] = bytes}, count = n }.
local function newSample() return { engine = {}, mem = {}, count = 0 } end

local function addEngine(sample, luid, engtype, value)
  luid = luid:upper():gsub('^0X', ''):gsub('_0X', '_')
  sample.engine[luid] = sample.engine[luid] or {}
  sample.engine[luid][engtype] = (sample.engine[luid][engtype] or 0) + value
  sample.count = sample.count + 1
end

local function addMem(sample, luid, value)
  luid = luid:upper():gsub('^0X', ''):gsub('_0X', '_')
  sample.mem[luid] = value
  sample.count = sample.count + 1
end

-- typeperf CSV: line 1 = quoted counter paths, line 2 = quoted values (decimal comma on some locales).
local function parseTypeperf(text)
  local sample = newSample()
  local header, row
  for line in text:gmatch('[^\r\n]+') do
    if line:find('^"%(PDH%-CSV') then header = line
    elseif header and not row and line:find('^"') then row = line end
  end
  if not header or not row then return sample end
  local names, values = {}, {}
  for field in header:gmatch('"([^"]*)"') do names[#names + 1] = field end
  for field in row:gmatch('"([^"]*)"') do values[#values + 1] = field end
  for i = 2, #names do
    local value = tonumber((tostring(values[i] or ''):gsub(',', '.')))
    if value then
      local luid, engtype = names[i]:match('luid_(0x%x+_0x%x+)_phys_%d+_eng_%d+_engtype_([%w_]+)')
      if luid then
        addEngine(sample, luid, engtype, value)
      else
        luid = names[i]:match('GPU Adapter Memory%(luid_(0x%x+_0x%x+)_phys_%d+%)')
        if luid then addMem(sample, luid, value) end
      end
    end
  end
  return sample
end

-- fetch_gpu.ps1 output: "E <luid> <engtype> <percent>" and "M <luid> <dedicatedBytes>".
local function parseCim(text)
  local sample = newSample()
  for line in text:gmatch('[^\r\n]+') do
    local luid, engtype, value = line:match('^E (%S+) (%S+) (%S+)$')
    if luid then
      addEngine(sample, luid, engtype, tonumber(value) or 0)
    else
      luid, value = line:match('^M (%S+) (%S+)$')
      if luid then addMem(sample, luid, tonumber(value) or 0) end
    end
  end
  return sample
end

local function apply(sample)
  local luid = targetLuid
  if not luid or (not sample.mem[luid] and not sample.engine[luid]) then
    -- registry LUID missing or stale: take the adapter holding the most VRAM
    luid = nil
    local top = -1
    for l, bytes in pairs(sample.mem) do
      if bytes > top then luid, top = l, bytes end
    end
  end
  local usage = 0
  for _, percent in pairs(sample.engine[luid] or {}) do
    if percent > usage then usage = percent end
  end
  lastUsage = math.min(100, usage)
  SKIN:Bang('!SetVariable', 'GPUVRAMUsedBytes', string.format('%.0f', sample.mem[luid] or 0))
end

-- FinishAction of MeasureGPUPerf (typeperf) and MeasureGPUCim (fetch_gpu.ps1).
function ReadPerf()
  local source = perfSource == 'typeperf' and 'MeasureGPUPerf' or 'MeasureGPUCim'
  local text = SKIN:GetMeasure(source):GetStringValue() or ''
  local sample = (perfSource == 'typeperf' and parseTypeperf or parseCim)(text)
  if sample.count == 0 and perfSource == 'typeperf' then
    -- typeperf could not resolve the English counter names (localized Windows): switch to CIM for good.
    perfSource = 'cim'
    SKIN:Bang('!DisableMeasure', 'MeasureGPUPerf')
    SKIN:Bang('!EnableMeasure', 'MeasureGPUCim')
    SKIN:Bang('!SetVariable', 'GPUPollAction', '[!CommandMeasure MeasureGPUCim "Run"]')
    return
  end
  if sample.count > 0 then apply(sample) end
end
