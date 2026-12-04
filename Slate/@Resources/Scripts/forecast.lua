-- Weekday names from the API's YYYY-MM-DD dates (os.date is English: C locale).
function Day(i)
  local m = SKIN:GetMeasure('MeasureDate' .. i)
  local y, mo, d = (m and m:GetStringValue() or ''):match('(%d+)-(%d+)-(%d+)')
  if not y then return '' end
  return os.date('%a', os.time{year = y, month = mo, day = d, hour = 12})
end