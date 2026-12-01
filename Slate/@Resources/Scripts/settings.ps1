# Slate settings - location, world clocks, accent color.
# Opened from the clock context menu ("Slate settings"). Runs only while the window is open, so it costs
# nothing the rest of the time. Writes @Resources\variables.inc (kept across updates by updater.ps1) and
# refreshes only the skins that use the changed values.
param([switch]$NoUI)

$ErrorActionPreference = 'Stop'
$rm = 'C:\Program Files\Rainmeter\Rainmeter.exe'
$varsInc = [IO.Path]::GetFullPath((Join-Path $PSScriptRoot '..\variables.inc'))
$inv = [cultureinfo]::InvariantCulture

# ---------- variables.inc (UTF-16 once deployed, UTF-8 in the repo: keep whatever it is) ----------

function Read-Vars {
    $b = [IO.File]::ReadAllBytes($varsInc)
    $script:utf16 = $b.Length -ge 2 -and $b[0] -eq 0xFF -and $b[1] -eq 0xFE
    $enc = if ($script:utf16) { [Text.Encoding]::Unicode } else { [Text.UTF8Encoding]::new($false) }
    $script:text = $enc.GetString($b).TrimStart([char]0xFEFF)
    $map = @{}
    foreach ($m in [regex]::Matches($script:text, '(?m)^([A-Za-z0-9_]+)=([^\r\n]*)')) {
        $map[$m.Groups[1].Value] = $m.Groups[2].Value
    }
    $map
}

function Write-Vars([hashtable]$new) {
    $t = $script:text
    foreach ($k in $new.Keys) {
        $line = "$k=$($new[$k])"
        if ($t -match "(?m)^$k=") {
            $t = [regex]::Replace($t, "(?m)^$k=[^\r\n]*", [Text.RegularExpressions.MatchEvaluator]{ param($m) $line })
        } else {
            $t = $t.TrimEnd() + "`n$line`n"
        }
    }
    $enc = if ($script:utf16) { [Text.Encoding]::Unicode } else { [Text.UTF8Encoding]::new($false) }
    [IO.File]::WriteAllText($varsInc, $t, $enc)
}

# ---------- parsing / formatting ----------

# '#6EB9AC', '6EB9AC', '#6eb' or '110,185,172' -> @(r,g,b), else $null
function ConvertTo-Rgb([string]$s) {
    $s = $s.Trim()
    if ($s -match '^#?([0-9a-fA-F]{3})$') { $s = ($Matches[1].ToCharArray() | ForEach-Object { "$_$_" }) -join '' }
    if ($s -match '^#?([0-9a-fA-F]{6})$') {
        $h = $Matches[1]
        return @(0, 2, 4 | ForEach-Object { [Convert]::ToInt32($h.Substring($_, 2), 16) })
    }
    if ($s -match '^(\d{1,3})\s*,\s*(\d{1,3})\s*,\s*(\d{1,3})$') {
        $v = @([int]$Matches[1], [int]$Matches[2], [int]$Matches[3])
        if (($v | Where-Object { $_ -gt 255 }).Count -eq 0) { return $v }
    }
    $null
}

# '5.5', '-8', '+5:30' -> hours as double, else $null
function ConvertTo-Offset([string]$s) {
    $s = $s.Trim().Replace(',', '.')
    if ($s -match '^([+-]?)(\d{1,2}):(\d{2})$') {
        $v = [int]$Matches[2] + [int]$Matches[3] / 60
        if ($Matches[1] -eq '-') { $v = -$v }
        return $v
    }
    $d = 0.0
    if ([double]::TryParse($s, [Globalization.NumberStyles]::Float, $inv, [ref]$d) -and $d -ge -12 -and $d -le 14) { return $d }
    $null
}

function Format-Num([double]$d, [string]$fmt) { $d.ToString($fmt, $inv) }

function Format-UtcLabel([double]$h) {
    $sign = if ($h -lt 0) { '-' } else { '+' }
    $abs = [Math]::Abs($h)
    $hh = [int][Math]::Floor($abs)
    $mm = [int][Math]::Round(($abs - $hh) * 60)
    if ($mm -eq 0) { "UTC$sign$hh" } else { "UTC$sign${hh}:{0:00}" -f $mm }
}

# ---------- place lookup (Open-Meteo geocoding: free, no key) ----------

function Find-Place([string]$q) {
    $u = 'https://geocoding-api.open-meteo.com/v1/search?count=6&language=en&format=json&name=' + [uri]::EscapeDataString($q)
    $r = Invoke-RestMethod -Uri $u -TimeoutSec 10
    if (-not $r.results) { return @() }
    @($r.results)
}

function Format-Place($p) {
    (@($p.name, $p.admin1, $p.country) | Where-Object { $_ }) -join ', '
}

# Offset of the zone's standard time and whether it observes DST. shortcut: Rainmeter applies DST with the
# machine's local rules, so a zone with different DST dates is off by an hour for a few weeks a year.
function Get-ZoneInfo([string]$id) {
    try {
        $z = [TimeZoneInfo]::FindSystemTimeZoneById($id)
        @{ Offset = $z.BaseUtcOffset.TotalHours; Dst = $z.SupportsDaylightSavingTime }
    } catch { $null }
}

if ($NoUI) { return }

# ---------- UI ----------

Add-Type -AssemblyName System.Windows.Forms, System.Drawing
[Windows.Forms.Application]::EnableVisualStyles()
try { [Windows.Forms.Application]::SetHighDpiMode('PerMonitorV2') | Out-Null } catch {}
# Fonts follow the monitor DPI by themselves; positions and sizes are scaled by hand with the same factor.
$gdi = [Drawing.Graphics]::FromHwnd([IntPtr]::Zero); $dpiScale = $gdi.DpiX / 96; $gdi.Dispose()
function Scale([int]$v) { [int][Math]::Round($v * $dpiScale) }

$bg = [Drawing.Color]::FromArgb(26, 28, 34)
$fieldBg = [Drawing.Color]::FromArgb(42, 45, 54)
$fg = [Drawing.Color]::FromArgb(230, 234, 242)
$dim = [Drawing.Color]::FromArgb(155, 164, 178)

$cur = Read-Vars
$accRgb = ConvertTo-Rgb $cur['AccentColor']
if (-not $accRgb) { $accRgb = @(110, 185, 172) }
$accAlpha = if ($cur['AccentFill'] -match ',(\d+)$') { $Matches[1] } else { '42' }

$form = New-Object Windows.Forms.Form
$form.Text = 'Slate settings'
$form.ClientSize = New-Object Drawing.Size((Scale 500), (Scale 430))
$form.StartPosition = 'CenterScreen'
$form.FormBorderStyle = 'FixedDialog'
$form.MaximizeBox = $false
$form.BackColor = $bg
$form.ForeColor = $fg
$form.Font = New-Object Drawing.Font('Segoe UI', 9)

function New-Ctl([string]$type, [int]$x, [int]$y, [int]$w, [int]$h, [string]$text) {
    $c = New-Object "Windows.Forms.$type"
    $c.SetBounds((Scale $x), (Scale $y), (Scale $w), (Scale $h))
    if ($text) { $c.Text = $text }
    if ($type -eq 'TextBox') { $c.BackColor = $fieldBg; $c.ForeColor = $fg; $c.BorderStyle = 'FixedSingle' }
    if ($type -eq 'Button') { $c.FlatStyle = 'Flat'; $c.BackColor = $fieldBg; $c.FlatAppearance.BorderColor = $dim }
    if ($type -eq 'Label') { $c.ForeColor = $fg; $c.TextAlign = 'MiddleLeft' }
    $form.Controls.Add($c)
    $c
}

function New-Header([string]$text, [int]$y) {
    $l = New-Ctl Label 16 $y 468 20 $text
    $l.ForeColor = $dim
    $l.Font = New-Object Drawing.Font('Segoe UI Semibold', 9)
}

# Location
New-Header 'LOCATION  (weather, sunrise / sunset)' 10
New-Ctl Label 16 34 80 24 'Search city' | Out-Null
$tbSearch = New-Ctl TextBox 100 34 290 24 ''
$btnFind = New-Ctl Button 398 33 86 26 'Find'
New-Ctl Label 16 66 80 24 'Name' | Out-Null
$tbName = New-Ctl TextBox 100 66 150 24 $cur['LocationName']
New-Ctl Label 258 66 28 24 'Lat' | Out-Null
$tbLat = New-Ctl TextBox 288 66 76 24 $cur['Latitude']
New-Ctl Label 370 66 40 24 'Lon' | Out-Null
$tbLon = New-Ctl TextBox 412 66 72 24 $cur['Longitude']

function Select-Place($results) {
    if ($results.Count -eq 1) { return $results[0] }
    $dlg = New-Object Windows.Forms.Form
    $dlg.Text = 'Pick a place'; $dlg.ClientSize = New-Object Drawing.Size((Scale 420), (Scale 190))
    $dlg.StartPosition = 'CenterParent'; $dlg.FormBorderStyle = 'FixedDialog'; $dlg.MaximizeBox = $false; $dlg.MinimizeBox = $false
    $dlg.BackColor = $bg; $dlg.ForeColor = $fg
    $lb = New-Object Windows.Forms.ListBox
    $lb.SetBounds((Scale 10), (Scale 10), (Scale 400), (Scale 130)); $lb.BackColor = $fieldBg; $lb.ForeColor = $fg
    foreach ($p in $results) { $lb.Items.Add("$(Format-Place $p)  [$($p.timezone)]") | Out-Null }
    $lb.SelectedIndex = 0
    $ok = New-Object Windows.Forms.Button
    $ok.SetBounds((Scale 310), (Scale 150), (Scale 100), (Scale 28)); $ok.Text = 'Use this'; $ok.DialogResult = 'OK'
    $ok.FlatStyle = 'Flat'; $ok.BackColor = $fieldBg
    $dlg.Controls.AddRange(@($lb, $ok)); $dlg.AcceptButton = $ok
    $lb.Add_DoubleClick({ $dlg.DialogResult = 'OK' })
    $res = if ($dlg.ShowDialog($form) -eq 'OK') { $results[$lb.SelectedIndex] } else { $null }
    $dlg.Dispose()
    $res
}

# Returns the chosen place or $null (also reports lookup failures to the user)
function Search-Place([string]$q) {
    if (-not $q.Trim()) { return $null }
    $form.Cursor = 'WaitCursor'
    try { $res = @(Find-Place $q.Trim()) }
    catch { [Windows.Forms.MessageBox]::Show("Lookup failed: $($_.Exception.Message)", 'Slate settings') | Out-Null; return $null }
    finally { $form.Cursor = 'Default' }
    if ($res.Count -eq 0) { [Windows.Forms.MessageBox]::Show("No place found for '$q'.", 'Slate settings') | Out-Null; return $null }
    Select-Place $res
}

$btnFind.Add_Click({
    $p = Search-Place $tbSearch.Text
    if ($p) {
        $tbName.Text = [string]$p.name
        $tbLat.Text = Format-Num ([double]$p.latitude) '0.####'
        $tbLon.Text = Format-Num ([double]$p.longitude) '0.####'
    }
})

# World clocks
New-Header 'WORLD CLOCKS' 104
$world = @()
for ($i = 1; $i -le 2; $i++) {
    $y = 128 + ($i - 1) * 70
    New-Ctl Label 16 $y 80 24 "City $i" | Out-Null
    $row = [pscustomobject]@{
        City  = New-Ctl TextBox 100 $y 150 24 $cur["WorldCity$i"]
        Label = New-Ctl TextBox 306 $y 84 24 $cur["WorldSub$i"]
        Find  = New-Ctl Button 398 ($y - 1) 86 26 'Find zone'
        Off   = New-Ctl TextBox 100 ($y + 32) 70 24 $cur["WorldTZ$i"]
        Dst   = New-Ctl CheckBox 186 ($y + 32) 298 24 'Add daylight saving (machine rules)'
    }
    New-Ctl Label 258 $y 46 24 'Label' | Out-Null
    New-Ctl Label 16 ($y + 32) 80 24 'UTC offset' | Out-Null
    $row.Dst.Checked = ($cur["WorldDST$i"] -eq '1')
    $row.Find.Tag = $row
    $row.Find.Add_Click({
        $r = $this.Tag
        $p = Search-Place $r.City.Text
        if (-not $p) { return }
        $z = Get-ZoneInfo ([string]$p.timezone)
        if (-not $z) { [Windows.Forms.MessageBox]::Show("Unknown time zone '$($p.timezone)'.", 'Slate settings') | Out-Null; return }
        $r.City.Text = [string]$p.name
        $r.Off.Text = Format-Num $z.Offset '0.##'
        $r.Label.Text = Format-UtcLabel $z.Offset
        $r.Dst.Checked = [bool]$z.Dst
    })
    $world += $row
}

# Accent color
New-Header 'ACCENT COLOR' 262
$presets = '6EB9AC', '4FC3F7', '6E9BFF', 'A98BFF', 'E879C9', 'FF7A90', 'F2564B', 'FF9F5A', 'FFC857', 'B5E36B', '5FD38D', '3CCBC0', 'C3CAD6', 'F2F5FA'
$tbHex = New-Ctl TextBox 100 330 120 24 ('#{0:X2}{1:X2}{2:X2}' -f $accRgb[0], $accRgb[1], $accRgb[2])
$preview = New-Ctl Panel 232 330 28 24 ''
$preview.BorderStyle = 'FixedSingle'
$hint = New-Ctl Label 270 330 214 24 '#RRGGBB or R,G,B'
$hint.ForeColor = $dim
New-Ctl Label 16 330 80 24 'Color' | Out-Null
function Update-Preview {
    $c = ConvertTo-Rgb $tbHex.Text
    if ($c) { $preview.BackColor = [Drawing.Color]::FromArgb($c[0], $c[1], $c[2]) }
}
$tbHex.Add_TextChanged({ Update-Preview })
Update-Preview
for ($k = 0; $k -lt $presets.Count; $k++) {
    $b = New-Ctl Button (16 + $k * 34) 288 28 28 ''
    $b.BackColor = [Drawing.ColorTranslator]::FromHtml('#' + $presets[$k])
    $b.FlatAppearance.BorderColor = $dim
    $b.Tag = '#' + $presets[$k]
    $b.Add_Click({ $tbHex.Text = $this.Tag })
}

# Apply / close
$status = New-Ctl Label 16 392 270 24 ''
$status.ForeColor = $dim
$btnApply = New-Ctl Button 294 390 92 28 'Apply'
$btnClose = New-Ctl Button 392 390 92 28 'Close'
$btnClose.Add_Click({ $form.Close() })

$btnApply.Add_Click({
    $err = @()
    $c = ConvertTo-Rgb $tbHex.Text
    if (-not $c) { $err += 'Accent color: use #RRGGBB or R,G,B.' }
    $lat = 0.0; $lon = 0.0
    $okLat = [double]::TryParse($tbLat.Text.Replace(',', '.'), [Globalization.NumberStyles]::Float, $inv, [ref]$lat) -and [Math]::Abs($lat) -le 90
    $okLon = [double]::TryParse($tbLon.Text.Replace(',', '.'), [Globalization.NumberStyles]::Float, $inv, [ref]$lon) -and [Math]::Abs($lon) -le 180
    if (-not $okLat -or -not $okLon) { $err += 'Location: latitude (-90..90) and longitude (-180..180) must be numbers.' }
    if (-not $tbName.Text.Trim()) { $err += 'Location: name is empty.' }
    $offs = @()
    for ($i = 0; $i -lt 2; $i++) {
        $o = ConvertTo-Offset $world[$i].Off.Text
        if ($null -eq $o) { $err += "World clock $($i + 1): offset must be like 5.5, -8 or +5:30 (range -12..14)." }
        if (-not $world[$i].City.Text.Trim()) { $err += "World clock $($i + 1): city is empty." }
        $offs += $o
    }
    if ($err.Count) { [Windows.Forms.MessageBox]::Show(($err -join "`n"), 'Slate settings') | Out-Null; return }

    $new = [ordered]@{
        Latitude = Format-Num $lat '0.####'; Longitude = Format-Num $lon '0.####'; LocationName = $tbName.Text.Trim()
        AccentColor = "$($c[0]),$($c[1]),$($c[2])"; AccentFill = "$($c[0]),$($c[1]),$($c[2]),$accAlpha"
    }
    for ($i = 0; $i -lt 2; $i++) {
        $n = $i + 1; $r = $world[$i]
        $label = $r.Label.Text.Trim(); if (-not $label) { $label = Format-UtcLabel $offs[$i] }
        $new["WorldCity$n"] = $r.City.Text.Trim()
        $new["WorldSub$n"] = $label
        $new["WorldTZ$n"] = Format-Num $offs[$i] '0.##'
        $new["WorldDST$n"] = if ($r.Dst.Checked) { '1' } else { '0' }
    }

    $old = Read-Vars
    $changed = @($new.Keys | Where-Object { $old[$_] -ne $new[$_] })
    if (-not $changed) { $status.Text = 'Nothing changed.'; return }
    Write-Vars ([hashtable]$new)

    if ($changed -contains 'AccentColor') {
        & $rm '!RefreshApp'
    } else {
        if ($changed | Where-Object { $_ -match '^(Latitude|Longitude|LocationName)$' }) {
            'Slate\Weather', 'Slate\WeatherDetails', 'Slate\SunMoon' | ForEach-Object { & $rm '!Refresh' $_ }
        }
        if ($changed | Where-Object { $_ -match '^World' }) { & $rm '!Refresh' 'Slate\WorldClock' }
    }
    $status.Text = "Applied ($($changed.Count) changed)."
})

[void]$form.ShowDialog()
