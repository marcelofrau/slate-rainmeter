# Slate guided installer (EN / PT / ES). Double-click Install-Slate.cmd to run it.
# Runs on Windows PowerShell 5.1 and PowerShell 7. Saved as UTF-8 WITH BOM on purpose: 5.1 needs it for accents.
param(
    [string]$Lang = '',
    [switch]$NoDeploy   # test mode: detect and install prerequisites, skip copying skins
)

$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'
try { [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12 } catch {}
try { [Console]::OutputEncoding = New-Object Text.UTF8Encoding($false) } catch {}

$root = $PSScriptRoot
$log = Join-Path $env:TEMP 'slate-install.log'
$script:changed = $false   # a program or font was installed: Rainmeter must restart to see it

$S = @{
    en = @{
        intro = 'This installer checks what Slate needs, installs anything missing and sets up your desktop. It takes about 2 minutes. Press Enter to accept the suggested answer.'
        yn = '[Y/n]'
        st_rm = 'Rainmeter (the app that shows the widgets)'
        st_ps = 'PowerShell 7 (the widgets use it to read data)'
        st_font = 'Fonts (Oxanium and Geist Mono)'
        st_dep = 'Putting Slate on your desktop'
        found = '{0}: found.'
        missing = '{0}: NOT installed.'
        ask_inst = 'Install {0} now?'
        uac = 'Windows may ask for permission. Click Yes.'
        winget_fail = 'The automatic install did not work.'
        manual = 'I opened the download page for {0}. Install it, then come back to this window and press Enter.'
        hint_rm = 'Download "Rainmeter-x.x.exe" and run it. Keep the default options.'
        hint_ps = 'Download the file ending in "win-x64.msi" (under Assets) and run it. Keep the default options.'
        still = '{0} still not found. Try again.'
        abort = 'Cannot continue without {0}.'
        font_have = 'Fonts: already installed.'
        font_get = 'Downloading font {0}...'
        font_done = 'Fonts installed (for your user only, no admin needed).'
        font_fail = 'Could not download {0}. Check your internet and run this installer again; the widgets will look wrong until then.'
        restarting = 'Restarting Rainmeter so it sees the new programs and fonts...'
        starting = 'Starting Rainmeter...'
        deploying = 'Copying the skins and arranging the widgets (a few seconds)...'
        deploy_fail = 'Slate setup failed. The message above says why.'
        onedrive = 'Your skins live inside OneDrive. I marked them "always keep on this device" so they do not vanish after a reboot.'
        done = 'All done! Slate is on your desktop.'
        tips = @(
            'Right-click the big clock > "Slate settings..." to set your city, world clocks and accent color.',
            'Widgets in the wrong place? Right-click the big clock > "Realign widgets".',
            'To update later: Slate shows a small pill on the clock card when a new version exists.',
            'Problems? See docs\TROUBLESHOOTING.md'
        )
        err = 'Something went wrong: {0}'
        err_help = 'Need help? Open an issue at https://github.com/marcelofrau/slate-rainmeter/issues and attach this file: {0}'
    }
    pt = @{
        intro = 'Este instalador verifica o que o Slate precisa, instala o que faltar e configura sua área de trabalho. Leva uns 2 minutos. É só apertar Enter para aceitar a resposta sugerida.'
        yn = '[S/n]'
        st_rm = 'Rainmeter (o app que mostra os widgets)'
        st_ps = 'PowerShell 7 (os widgets usam para ler os dados)'
        st_font = 'Fontes (Oxanium e Geist Mono)'
        st_dep = 'Colocando o Slate na sua área de trabalho'
        found = '{0}: encontrado.'
        missing = '{0}: NÃO está instalado.'
        ask_inst = 'Instalar {0} agora?'
        uac = 'O Windows pode pedir permissão. Clique em Sim.'
        winget_fail = 'A instalação automática não funcionou.'
        manual = 'Abri a página de download de {0}. Instale, volte para esta janela e aperte Enter.'
        hint_rm = 'Baixe o "Rainmeter-x.x.exe" e execute. Deixe as opções padrão.'
        hint_ps = 'Baixe o arquivo que termina em "win-x64.msi" (em Assets) e execute. Deixe as opções padrão.'
        still = '{0} ainda não foi encontrado. Tente de novo.'
        abort = 'Não dá para continuar sem {0}.'
        font_have = 'Fontes: já instaladas.'
        font_get = 'Baixando a fonte {0}...'
        font_done = 'Fontes instaladas (só para o seu usuário, sem precisar de administrador).'
        font_fail = 'Não consegui baixar {0}. Verifique sua internet e rode este instalador de novo; os widgets ficam estranhos até lá.'
        restarting = 'Reiniciando o Rainmeter para ele enxergar os programas e fontes novos...'
        starting = 'Iniciando o Rainmeter...'
        deploying = 'Copiando as skins e organizando os widgets (alguns segundos)...'
        deploy_fail = 'A configuração do Slate falhou. A mensagem acima explica o motivo.'
        onedrive = 'Suas skins estão dentro do OneDrive. Marquei como "sempre manter neste dispositivo" para não sumirem após reiniciar.'
        done = 'Pronto! O Slate está na sua área de trabalho.'
        tips = @(
            'Clique com o botão direito no relógio grande > "Slate settings..." para definir cidade, relógios mundiais e cor de destaque.',
            'Widgets fora do lugar? Botão direito no relógio grande > "Realign widgets".',
            'Para atualizar depois: o Slate mostra uma pílula no relógio quando existe versão nova.',
            'Problemas? Veja docs\TROUBLESHOOTING.md'
        )
        err = 'Algo deu errado: {0}'
        err_help = 'Precisa de ajuda? Abra uma issue em https://github.com/marcelofrau/slate-rainmeter/issues e anexe este arquivo: {0}'
    }
    es = @{
        intro = 'Este instalador comprueba lo que Slate necesita, instala lo que falte y configura tu escritorio. Tarda unos 2 minutos. Solo pulsa Enter para aceptar la respuesta sugerida.'
        yn = '[S/n]'
        st_rm = 'Rainmeter (la app que muestra los widgets)'
        st_ps = 'PowerShell 7 (los widgets lo usan para leer datos)'
        st_font = 'Fuentes (Oxanium y Geist Mono)'
        st_dep = 'Poniendo Slate en tu escritorio'
        found = '{0}: encontrado.'
        missing = '{0}: NO está instalado.'
        ask_inst = '¿Instalar {0} ahora?'
        uac = 'Windows puede pedir permiso. Pulsa Sí.'
        winget_fail = 'La instalación automática no funcionó.'
        manual = 'Abrí la página de descarga de {0}. Instálalo, vuelve a esta ventana y pulsa Enter.'
        hint_rm = 'Descarga "Rainmeter-x.x.exe" y ejecútalo. Deja las opciones por defecto.'
        hint_ps = 'Descarga el archivo que termina en "win-x64.msi" (en Assets) y ejecútalo. Deja las opciones por defecto.'
        still = '{0} sigue sin aparecer. Inténtalo de nuevo.'
        abort = 'No se puede continuar sin {0}.'
        font_have = 'Fuentes: ya instaladas.'
        font_get = 'Descargando la fuente {0}...'
        font_done = 'Fuentes instaladas (solo para tu usuario, sin necesitar administrador).'
        font_fail = 'No pude descargar {0}. Revisa tu internet y ejecuta este instalador otra vez; los widgets se verán mal hasta entonces.'
        restarting = 'Reiniciando Rainmeter para que vea los programas y fuentes nuevos...'
        starting = 'Iniciando Rainmeter...'
        deploying = 'Copiando las skins y ordenando los widgets (unos segundos)...'
        deploy_fail = 'La configuración de Slate falló. El mensaje de arriba explica el motivo.'
        onedrive = 'Tus skins están dentro de OneDrive. Las marqué como "mantener siempre en este dispositivo" para que no desaparezcan al reiniciar.'
        done = '¡Listo! Slate está en tu escritorio.'
        tips = @(
            'Clic derecho en el reloj grande > "Slate settings..." para elegir tu ciudad, relojes mundiales y color de acento.',
            '¿Widgets mal colocados? Clic derecho en el reloj grande > "Realign widgets".',
            'Para actualizar más adelante: Slate muestra una píldora en el reloj cuando hay versión nueva.',
            '¿Problemas? Mira docs\TROUBLESHOOTING.md'
        )
        err = 'Algo salió mal: {0}'
        err_help = '¿Necesitas ayuda? Abre un issue en https://github.com/marcelofrau/slate-rainmeter/issues y adjunta este archivo: {0}'
    }
}

function T([string]$k) {
    $v = $S[$script:L][$k]
    if ($args.Count) { $v = $v -f $args }
    $v
}
function Say($m)  { Write-Host "  $m" }
function Ok($m)   { Write-Host "  [OK] $m" -ForegroundColor Green }
function Warn($m) { Write-Host "  [!] $m" -ForegroundColor Yellow }
function Step([int]$n, [string]$m) { Write-Host ''; Write-Host "[$n/4] $m" -ForegroundColor Cyan }
function Ask([string]$q) {
    $r = (Read-Host "  $q $(T 'yn')").Trim().ToLower()
    $r -eq '' -or $r -match '^(y|yes|s|si|sí|sim)$'
}
function Update-SessionPath {
    $env:Path = [Environment]::GetEnvironmentVariable('Path', 'Machine') + ';' + [Environment]::GetEnvironmentVariable('Path', 'User')
}

function Find-Rainmeter {
    $c = @("$env:ProgramFiles\Rainmeter\Rainmeter.exe", "${env:ProgramFiles(x86)}\Rainmeter\Rainmeter.exe", "$env:LOCALAPPDATA\Programs\Rainmeter\Rainmeter.exe")
    $p = Get-Process Rainmeter -ErrorAction SilentlyContinue | Select-Object -First 1
    if ($p -and $p.Path) { $c = @($p.Path) + $c }
    $c | Where-Object { $_ -and (Test-Path $_) } | Select-Object -First 1
}
function Find-Pwsh {
    $c = @()
    $g = Get-Command pwsh.exe -ErrorAction SilentlyContinue | Select-Object -First 1
    if ($g) { $c += $g.Source }
    $c += "$env:ProgramFiles\PowerShell\7\pwsh.exe"
    foreach ($x in $c) {
        if (Test-Path $x) {
            try { if ([int](& $x -NoProfile -Command '$PSVersionTable.PSVersion.Major') -ge 7) { return $x } } catch {}
        }
    }
}

# Find a tool; if missing, offer winget, else open the download page and wait for the user.
function Confirm-Tool([string]$name, [scriptblock]$find, [string]$wingetId, [string]$url, [string]$hint) {
    $p = & $find
    if ($p) { Ok (T 'found' $name); return $p }
    Warn (T 'missing' $name)
    if (Get-Command winget -ErrorAction SilentlyContinue) {
        if (Ask (T 'ask_inst' $name)) {
            Say (T 'uac')
            & winget install --id $wingetId -e --accept-package-agreements --accept-source-agreements | Out-Host
            Update-SessionPath
            $p = & $find
            if ($p) { $script:changed = $true; Ok (T 'found' $name); return $p }
            Warn (T 'winget_fail')
        }
    }
    Start-Process $url
    for ($i = 0; $i -lt 5; $i++) {
        Say $hint
        Read-Host "  $(T 'manual' $name)" | Out-Null
        Update-SessionPath
        $p = & $find
        if ($p) { $script:changed = $true; Ok (T 'found' $name); return $p }
        Warn (T 'still' $name)
    }
    throw (T 'abort' $name)
}

function Wait-RainmeterIni {
    $ini = Join-Path $env:APPDATA 'Rainmeter\Rainmeter.ini'
    for ($i = 0; $i -lt 30 -and -not (Test-Path $ini); $i++) { Start-Sleep 1 }
}

try {
    try { Start-Transcript -Path $log -Force | Out-Null } catch {}

    # --- Language: first thing the user sees ---
    Write-Host ''
    Write-Host '  ====  S L A T E  ====' -ForegroundColor Cyan
    Write-Host ''
    if ($Lang -notin 'en', 'pt', 'es') {
        $def = switch ((Get-UICulture).TwoLetterISOLanguageName) { 'pt' { 2 } 'es' { 3 } default { 1 } }
        Write-Host '  1) English'
        Write-Host '  2) Português'
        Write-Host '  3) Español'
        $a = Read-Host "  Language / Idioma / Idioma [$def]"
        if ($a -notin '1', '2', '3') { $a = $def }
        $Lang = @('en', 'pt', 'es')[[int]$a - 1]
    }
    $script:L = $Lang
    Write-Host ''
    Say (T 'intro')

    # --- 1. Rainmeter ---
    Step 1 (T 'st_rm')
    $rm = Confirm-Tool 'Rainmeter' { Find-Rainmeter } 'Rainmeter.Rainmeter' 'https://www.rainmeter.net/' (T 'hint_rm')

    # --- 2. PowerShell 7 (skins call pwsh.exe) ---
    Step 2 (T 'st_ps')
    $pwsh = Confirm-Tool 'PowerShell 7' { Find-Pwsh } 'Microsoft.PowerShell' 'https://github.com/PowerShell/PowerShell/releases/latest' (T 'hint_ps')

    # --- 3. Fonts (static TTFs: the skins ask for "Oxanium Medium", "Geist Mono Medium", ...) ---
    Step 3 (T 'st_font')
    $oxa = 'https://raw.githubusercontent.com/sevmeyer/oxanium/HEAD/fonts/ttf/'
    $fonts = @(
        @{ n = 'Oxanium';           f = 'Oxanium-Regular.ttf';  u = $oxa + 'Oxanium-Regular.ttf' },
        @{ n = 'Oxanium Medium';    f = 'Oxanium-Medium.ttf';   u = $oxa + 'Oxanium-Medium.ttf' },
        @{ n = 'Oxanium SemiBold';  f = 'Oxanium-SemiBold.ttf'; u = $oxa + 'Oxanium-SemiBold.ttf' },
        @{ n = 'Geist Mono Medium'; f = 'GeistMono-Medium.ttf'; u = 'https://raw.githubusercontent.com/vercel/geist-font/HEAD/packages/next/dist/fonts/geist-mono/GeistMono-Medium.ttf' }
    )
    Add-Type -AssemblyName System.Drawing
    $families = @((New-Object System.Drawing.Text.InstalledFontCollection).Families | ForEach-Object { $_.Name })
    $userFonts = Join-Path $env:LOCALAPPDATA 'Microsoft\Windows\Fonts'
    $missingFonts = @($fonts | Where-Object {
        -not (($families -contains $_.n) -or (Test-Path (Join-Path $env:windir "Fonts\$($_.f)")) -or (Test-Path (Join-Path $userFonts $_.f)))
    })
    if (-not $missingFonts) {
        Ok (T 'font_have')
    } else {
        New-Item -ItemType Directory -Force $userFonts | Out-Null
        $regKey = 'HKCU:\Software\Microsoft\Windows NT\CurrentVersion\Fonts'
        if (-not (Test-Path $regKey)) { New-Item $regKey -Force | Out-Null }
        Add-Type -Namespace Slate -Name Gdi -MemberDefinition @'
[System.Runtime.InteropServices.DllImport("gdi32.dll", CharSet = System.Runtime.InteropServices.CharSet.Unicode)] public static extern int AddFontResource(string f);
[System.Runtime.InteropServices.DllImport("user32.dll")] public static extern bool PostMessage(System.IntPtr h, uint m, System.IntPtr w, System.IntPtr l);
'@
        $any = $false
        foreach ($f in $missingFonts) {
            Say (T 'font_get' $f.n)
            $dest = Join-Path $userFonts $f.f
            try {
                Invoke-WebRequest $f.u -OutFile $dest -UseBasicParsing
                New-ItemProperty -Path $regKey -Name "$($f.n) (TrueType)" -Value $dest -PropertyType String -Force | Out-Null
                [Slate.Gdi]::AddFontResource($dest) | Out-Null
                $any = $true
            } catch { Warn (T 'font_fail' $f.n) }
        }
        if ($any) {
            [Slate.Gdi]::PostMessage([IntPtr]0xFFFF, 0x1D, [IntPtr]::Zero, [IntPtr]::Zero) | Out-Null   # WM_FONTCHANGE
            $script:changed = $true
            Ok (T 'font_done')
        }
    }

    # --- 4. Deploy ---
    Step 4 (T 'st_dep')
    $running = Get-Process Rainmeter -ErrorAction SilentlyContinue
    if ($script:changed -and $running -and -not $NoDeploy) {
        # A new Rainmeter process inherits the refreshed PATH (pwsh) and sees the new fonts.
        Say (T 'restarting')
        & $rm '!Quit'
        $running | Wait-Process -Timeout 15 -ErrorAction SilentlyContinue
        $running = $null
    }
    if (-not $running -and -not $NoDeploy) {
        Say (T 'starting')
        Start-Process $rm
        Wait-RainmeterIni
    }
    if (-not $NoDeploy) {
        Say (T 'deploying')
        & $pwsh -NoProfile -ExecutionPolicy Bypass -File (Join-Path $root 'deploy.ps1') | Out-Host
        if ($LASTEXITCODE -ne 0) { throw (T 'deploy_fail') }

        # Files On-Demand turns skins into cloud placeholders and Rainmeter then drops them at boot
        $ini = Join-Path $env:APPDATA 'Rainmeter\Rainmeter.ini'
        $sp = if (Test-Path $ini) { (Get-Content $ini | Where-Object { $_ -match '^SkinPath=' } | Select-Object -First 1) -replace '^SkinPath=', '' } else { '' }
        if (-not $sp) { $sp = "$env:USERPROFILE\Documents\Rainmeter\Skins" }
        if ($sp -match 'OneDrive') {
            & attrib.exe +P -U "$($sp.TrimEnd('\'))\Slate\*" /S /D | Out-Null
            Warn (T 'onedrive')
        }
    }

    Write-Host ''
    Write-Host "  $(T 'done')" -ForegroundColor Green
    Write-Host ''
    foreach ($t in $S[$script:L].tips) { Say "- $t" }
    Write-Host ''
    try { Stop-Transcript | Out-Null } catch {}
    exit 0
}
catch {
    Write-Host ''
    if (-not $script:L) { $script:L = 'en' }
    Write-Host "  $(T 'err' $_.Exception.Message)" -ForegroundColor Red
    Write-Host "  $(T 'err_help' $log)"
    try { Stop-Transcript | Out-Null } catch {}
    exit 1
}
