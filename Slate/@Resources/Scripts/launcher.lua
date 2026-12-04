-- Slate Launcher: shows only the filled shortcut slots, packed from x=16.
local TILE, X0, SPAN, MAXGAP = 34, 16, 224, 16

-- first two UTF-8 characters: "Explorer" -> "Ex"
local function abbr(s)
  local a = s:match('^[%z\1-\127\194-\244][\128-\191]*') or ''
  local b = s:sub(#a + 1):match('^[%z\1-\127\194-\244][\128-\191]*') or ''
  return a:upper() .. b:lower()
end

function Update()
  local vis = {}
  for i = 1, 6 do
    local n = SKIN:GetVariable('ShortcutName' .. i) or ''
    local p = SKIN:GetVariable('ShortcutPath' .. i) or ''
    if n ~= '' and p ~= '' then vis[#vis + 1] = {i = i, name = n} end
  end
  local gap = #vis > 1 and math.min(MAXGAP, (SPAN - TILE * #vis) / (#vis - 1)) or 0
  local shown = {}
  for k, v in ipairs(vis) do
    local x = math.floor(X0 + (k - 1) * (TILE + gap))
    shown[v.i] = true
    SKIN:Bang('!SetOption', 'MeterTile' .. v.i, 'X', x)
    SKIN:Bang('!SetOption', 'MeterLabel' .. v.i, 'X', x + TILE / 2)
    SKIN:Bang('!SetOption', 'MeterLabel' .. v.i, 'Text', abbr(v.name))
    SKIN:Bang('!ShowMeter', 'MeterTile' .. v.i)
    SKIN:Bang('!ShowMeter', 'MeterLabel' .. v.i)
  end
  for i = 1, 6 do
    if not shown[i] then
      SKIN:Bang('!HideMeter', 'MeterTile' .. i)
      SKIN:Bang('!HideMeter', 'MeterLabel' .. i)
    end
  end
  SKIN:Bang('!UpdateMeter', '*')
  SKIN:Bang('!Redraw')
end
