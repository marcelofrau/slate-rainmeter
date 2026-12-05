; ================================================================
; Slate - Disk card body, shared by Disk, Disk2, Disk3 and Disk4.
; Each stub sets Drive (from Disk1..Disk4 in variables.inc) and includes this file.
; ================================================================

[Rainmeter]
DefaultAlwaysOnTop=-2
Update=1000
AccurateText=1
SkinWidth=256
SkinHeight=(64 + 64 * #CardModeDisk#)
BackgroundMode=2
SolidColor=0,0,0,1

; ---------- Measures ----------
; 1) Espaco do disco (atualiza a cada 30s - espaco em disco nao muda todo segundo)
ContextTitle=Slate settings...
ContextAction=[!CommandMeasure MeasureSettings "Run" "Slate\Clock"]
ContextTitle2=Lock / unlock layout
ContextAction2=[!CommandMeasure MeasureLayoutLock "Run" "Slate\Clock"]

[MeasureDiskUsed]
Measure=FreeDiskSpace
Drive=#Drive#
InvertMeasure=1
UpdateDivider=30

[MeasureDiskTotal]
Measure=FreeDiskSpace
Drive=#Drive#
Total=1
UpdateDivider=30

[MeasureDiskFree]
Measure=FreeDiskSpace
Drive=#Drive#
UpdateDivider=30

[MeasureDiskSpacePercent]
Measure=Calc
Formula=Round(MeasureDiskUsed / Max(MeasureDiskTotal, 1) * 100)
MinValue=0
MaxValue=100
UpdateDivider=30

[MeasureDiskUsedGB]
Measure=Calc
Formula=MeasureDiskUsed / 1073741824
UpdateDivider=30

[MeasureDiskTotalGB]
Measure=Calc
Formula=MeasureDiskTotal / 1073741824
UpdateDivider=30

[MeasureDiskFreeGB]
Measure=Calc
Formula=MeasureDiskFree / 1073741824
UpdateDivider=30

; 2) Atividade de I/O deste disco (UsageMonitor, instancia LogicalDisk "C:", "D:"...)

[MeasureDiskIdleRaw]
Measure=Plugin
Plugin=UsageMonitor
Category=LogicalDisk
Counter=% Idle Time
Name=#Drive#
Index=0

[MeasureDiskActive]
Measure=Calc
Formula=Clamp(100 - MeasureDiskIdleRaw, 0, 100)
MinValue=0
MaxValue=100

[MeasureDiskGraph]
Measure=Calc
Formula=MeasureDiskActive
MinValue=0
MaxValue=100

[MeasureDiskPeak]
Measure=Calc
Formula=100

[MeasureDiskRead]
Measure=Plugin
Plugin=UsageMonitor
Category=LogicalDisk
Counter=Disk Read Bytes/sec
Name=#Drive#
Index=0

[MeasureDiskWrite]
Measure=Plugin
Plugin=UsageMonitor
Category=LogicalDisk
Counter=Disk Write Bytes/sec
Name=#Drive#
Index=0

[MeasureDiskReadNum]
Measure=Calc
Formula=MeasureDiskRead

[MeasureDiskWriteNum]
Measure=Calc
Formula=MeasureDiskWrite

[MeasureAutoScale]
Measure=Script
ScriptFile=#@#Scripts\autoscale.lua

[MeasureLoop]
Measure=Calc
Formula=((MeasureLoop + 2) % 240)

; ---------- Meters ----------

[MeterCard]
Meter=Shape
MeterStyle=Card4x2Style
Hidden=(1 - #CardModeDisk#)

[MeterCardSlim]
Meter=Shape
MeterStyle=Card4x1Style
Hidden=#CardModeDisk#

[MeterIcon]
Meter=Image
MeterStyle=HeaderIconStyle
ImageName=#@#Images\Icons\Drive_4.png
LeftMouseUpAction=["#Drive#\"]
ToolTipText=[MeasureDiskFreeGB:0] GB free on #Drive#
DynamicVariables=1

[MeterTitle]
Meter=String
MeterStyle=BoldStyle
X=60
Y=7
StringAlign=LeftTop
Text=Disk #Drive#

[MeterSpace]
Meter=String
MeterStyle=RightPrimaryStyle
FontSize=8
X=240
Y=9
StringAlign=RightTop
DynamicVariables=1
Text=[MeasureDiskUsedGB:0] / [MeasureDiskTotalGB:0] GB ([MeasureDiskSpacePercent:0]%)

; --- Barra de espaco logo abaixo do titulo/GB (proxima a %) ---
[MeterSpaceBar]
Meter=Shape
X=60
Y=27
Shape=Rectangle 0,0.5,180,1,0.5,0.5 | StrokeWidth 0 | Fill Color #BarTrack#
Shape2=Rectangle 0,0,(180 * Clamp([MeasureDiskSpacePercent],0,100) / 100),2,1,1 | StrokeWidth 0 | Fill Color #AccentDisk#,255
DynamicVariables=1

[MeterReadVal]
Meter=String
MeterStyle=SecondaryStyle
FontFace=#FontMono#
FontSize=8
MeasureName=MeasureDiskReadNum
X=60
Y=48
StringAlign=LeftBottom
AutoScale=1
NumOfDecimals=1
Text=R %1B/s
InlinePattern=^R
InlineSetting=Color | #AccentDisk#,255

[MeterWriteVal]
Meter=String
MeterStyle=RightSecondaryStyle
FontSize=8
MeasureName=MeasureDiskWriteNum
X=240
Y=48
StringAlign=RightBottom
AutoScale=1
NumOfDecimals=1
Text=W %1B/s
InlinePattern=^W
InlineSetting=Color | #TextFaint#

; --- Graph Zone (236x64 at X=10, Y=54) ---
[MeterGraphZone]
Meter=Shape
Hidden=(1 - #CardModeDisk#)
Shape=Rectangle 10,54,236,64,4,4 | StrokeWidth 0 | Fill Color 255,255,255,255

[MeterGrid]
Meter=Image
Hidden=(1 - #CardModeDisk#)
Container=MeterGraphZone
ImageName=#@#Images\MonoGrid_480x64_8x8.png
X=(10 - [MeasureLoop])
Y=54
W=480
H=64
ImageTint=255,255,255,32
DynamicVariables=1

[MeterHist]
Meter=Histogram
Hidden=(1 - #CardModeDisk#)
Container=MeterGraphZone
MeasureName=MeasureDiskGraph
X=0
Y=54
W=128
H=64
PrimaryColor=#AccentDiskFill#
AntiAlias=1
TransformationMatrix=2;0;0;1;0;0

[MeterLine]
Meter=Line
Hidden=(1 - #CardModeDisk#)
Container=MeterGraphZone
MeasureName=MeasureDiskGraph
X=0
Y=54
W=128
H=64
LineColor=#AccentDisk#,255
LineWidth=1
AntiAlias=1
TransformationMatrix=2;0;0;1;0;0
TransformStroke=Fixed

[MeterGraphBorder]
Meter=Shape
Hidden=(1 - #CardModeDisk#)
X=10
Y=54
Shape=Rectangle 0,0,236,64,4,4 | Fill Color 0,0,0,0 | StrokeWidth 1 | Stroke Color #GraphBorder#

[MeterGraphTitle]
Meter=String
Hidden=(1 - #CardModeDisk#)
Container=MeterGraphZone
MeterStyle=GraphTitleStyle
MeasureName=MeasureDiskActive
X=16
Y=112
W=130
NumOfDecimals=0
Text=Active %1%

[MeterGraphPeak]
Meter=String
Hidden=(1 - #CardModeDisk#)
Container=MeterGraphZone
MeterStyle=GraphPeakStyle
MeasureName=MeasureDiskPeak
X=240
Y=60
W=106
NumOfDecimals=0
Text=%1 %
