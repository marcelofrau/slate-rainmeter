; ================================================================
; Slate - weather units (included by Weather and WeatherDetails, before their WebParser)
; UnitTemp: auto | C | F          UnitWind: auto | kmh | mph | ms | kn
; auto follows the Windows "Measurement system" (Settings > Time & language > Region),
; stored in HKCU\Control Panel\International\iMeasure: 0 = metric, 1 = U.S.
; Read once per skin load; a Registry measure costs nothing.
; ================================================================

[MeasureRegionUS]
Measure=Registry
RegHKey=HKEY_CURRENT_USER
RegKey=Control Panel\International
RegValue=iMeasure
UpdateDivider=-1

; Open-Meteo temperature_unit: fahrenheit | celsius. Anything but C or F counts as auto.
[MeasureTempUnit]
Measure=String
String=#UnitTemp#:[MeasureRegionUS]
DynamicVariables=1
UpdateDivider=-1
RegExpSubstitute=1
Substitute="(?i)^c:.*$":"celsius","(?i)^f:.*$":"fahrenheit","^(?!celsius$|fahrenheit$).*:1$":"fahrenheit","^(?!celsius$|fahrenheit$).*$":"celsius"

[MeasureTempLabel]
Measure=String
String=[MeasureTempUnit]
DynamicVariables=1
UpdateDivider=-1
RegExpSubstitute=1
Substitute="^fahrenheit$":"F","^celsius$":"C"

; Open-Meteo wind_speed_unit: kmh | mph | ms | kn. Anything else counts as auto.
[MeasureWindUnit]
Measure=String
String=#UnitWind#:[MeasureRegionUS]
DynamicVariables=1
UpdateDivider=-1
RegExpSubstitute=1
Substitute="^(kmh|mph|ms|kn):.*$":"\1","^(?!(kmh|mph|ms|kn)$).*:1$":"mph","^(?!(kmh|mph|ms|kn)$).*$":"kmh"

[MeasureWindLabel]
Measure=String
String=[MeasureWindUnit]
DynamicVariables=1
UpdateDivider=-1
RegExpSubstitute=1
Substitute="^kmh$":"km/h","^ms$":"m/s"
