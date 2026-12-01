; ================================================================
; Slate - configuracao do usuario
; Edite a vontade; depois: botao direito no skin > Refresh skin
; (ou rode deploy.ps1 de novo). Ou use: botao direito no relogio grande > Slate settings
; ================================================================

[Variables]
SlateVersion=3.0.0
SlateRepo=marcelofrau/slate-rainmeter
; --- Clima (Open-Meteo - gratis, sem API key) ---
Latitude=41.6488
Longitude=-0.8891
LocationName=Zaragoza
UnitTemp=C

; --- World Clock (two zones; TZ = UTC offset in hours, DST = 1 to add local daylight saving) ---
WorldCity1=India
WorldSub1=IST
WorldTZ1=5.5
WorldDST1=0
WorldCity2=Portland
WorldTZ2=-8
WorldSub2=PT
WorldDST2=1

; --- Cores (R,G,B,A - paleta Retro-Futurista / Cyber-Sage) ---
AccentColor=110,185,172
AccentFill=110,185,172,42
CardColor=26,28,34,210
CardStroke=255,255,255,9
CardBevel=255,255,255,20
GraphBorder=255,255,255,36
TextPrimary=242,245,250,255
TextSecondary=195,202,214,235
TextFaint=155,164,178,200
BarTrack=255,255,255,54

; --- Fontes estaticas nativas (C:\Windows\Fonts - retro-futurista) ---
; Oxanium: geometrica quadrada sci-fi; Geist Mono: valores/metricas
FontMain=Oxanium
FontMedium=Oxanium Medium
FontBold=Oxanium SemiBold
FontClock=Oxanium Medium
FontMono=Geist Mono Medium

; --- Hardware ---
GPUTotalMB=12282

; --- Visualizer (VU Meter Bar) ---
; VizBands: numero de colunas (ex: 16, 24, 32, 48). Se mudar, rode deploy.ps1
VizBands=32
VizBarW=8
VizBarGap=3
VizHeight=72
VizPeakHold=1
VizSensitivity=42
