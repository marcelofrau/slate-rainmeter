-- Slate Countdown: up to 3 dates from CountdownDate1..3 / CountdownName1..3.
-- Dates are parsed once in Initialize; Update only recomputes day counts.
local events = {}
local lastKey = nil

local function set(meter, opt, val)
  SKIN:Bang('!SetOption', meter, opt, val)
end

function Initialize()
  events = {}
  for i = 1, 3 do
    local y, m, d = (SKIN:GetVariable('CountdownDate' .. i) or ''):match('^%s*(%d%d%d%d)-(%d%d?)-(%d%d?)%s*$')
    if y then
      local name = SKIN:GetVariable('CountdownName' .. i) or ''
      -- noon avoids DST edge cases when dividing by 86400
      events[#events + 1] = {
        t = os.time({year = tonumber(y), month = tonumber(m), day = tonumber(d), hour = 12}),
        name = name ~= '' and name or ('Event ' .. i),
      }
    end
  end
end

function Update()
  local now = os.date('*t')
  local today = os.time({year = now.year, month = now.month, day = now.day, hour = 12})
  local rows = {}
  for _, e in ipairs(events) do
    local days = math.floor((e.t - today) / 86400 + 0.5)
    if days >= 0 then rows[#rows + 1] = {name = e.name, days = days} end
  end
  table.sort(rows, function(a, b) return a.days < b.days end)

  local key = #rows
  for _, r in ipairs(rows) do key = key .. '|' .. r.name .. r.days end
  if key == lastKey then return end
  lastKey = key

  if #rows == 0 then
    set('MeterName1', 'Text', 'Add dates in Slate settings > Extras')
    set('MeterName1', 'FontColor', SKIN:ReplaceVariables('#TextFaint#'))
    set('MeterName1', 'W', '224')
    SKIN:Bang('!ShowMeter', 'MeterName1')
    for i = 1, 3 do
      SKIN:Bang('!HideMeter', 'MeterDays' .. i)
      SKIN:Bang('!HideMeter', 'MeterBar' .. i)
      if i > 1 then SKIN:Bang('!HideMeter', 'MeterName' .. i) end
    end
  else
    local track = SKIN:ReplaceVariables('#BarTrack#')
    for i = 1, 3 do
      local r = rows[i]
      if r then
        local color = SKIN:ReplaceVariables(i == 1 and '#AccentColor#,255' or '#TextSecondary#')
        local w = math.max(2, math.min(224, 224 * r.days / 365))
        set('MeterName' .. i, 'Text', r.name)
        set('MeterName' .. i, 'W', '150')
        set('MeterName' .. i, 'FontColor', SKIN:ReplaceVariables('#TextPrimary#'))
        set('MeterDays' .. i, 'Text', r.days == 0 and 'today' or (r.days == 1 and '1 day' or (r.days .. ' days')))
        set('MeterDays' .. i, 'FontColor', color)
        set('MeterBar' .. i, 'Shape', 'Rectangle 0,0,224,2,1 | StrokeWidth 0 | Fill Color ' .. track)
        set('MeterBar' .. i, 'Shape2', string.format('Rectangle 0,0,%d,2,1 | StrokeWidth 0 | Fill Color %s', w, color))
        SKIN:Bang('!ShowMeter', 'MeterName' .. i)
        SKIN:Bang('!ShowMeter', 'MeterDays' .. i)
        SKIN:Bang('!ShowMeter', 'MeterBar' .. i)
      else
        SKIN:Bang('!HideMeter', 'MeterName' .. i)
        SKIN:Bang('!HideMeter', 'MeterDays' .. i)
        SKIN:Bang('!HideMeter', 'MeterBar' .. i)
      end
    end
  end
  SKIN:Bang('!UpdateMeter', '*')
  SKIN:Bang('!Redraw')
end
