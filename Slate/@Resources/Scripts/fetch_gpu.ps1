# GPU counters through CIM (locale independent). Used by gpu.lua when typeperf cannot resolve the counter names.
# Output, one per line: "E <luid> <engtype> <percent>" and "M <luid> <dedicatedBytes>".
$ErrorActionPreference = 'SilentlyContinue'
$inv = [cultureinfo]::InvariantCulture

Get-CimInstance Win32_PerfFormattedData_GPUPerformanceCounters_GPUEngine -Property Name, UtilizationPercentage | ForEach-Object {
    if ($_.Name -match 'luid_(0x[0-9a-fA-F]+_0x[0-9a-fA-F]+)_phys_\d+_eng_\d+_engtype_(\w+)') {
        'E {0} {1} {2}' -f $Matches[1], $Matches[2], ([double]$_.UtilizationPercentage).ToString($inv)
    }
}
Get-CimInstance Win32_PerfFormattedData_GPUPerformanceCounters_GPUAdapterMemory -Property Name, DedicatedUsage | ForEach-Object {
    if ($_.Name -match 'luid_(0x[0-9a-fA-F]+_0x[0-9a-fA-F]+)_phys_\d+') {
        'M {0} {1}' -f $Matches[1], ([double]$_.DedicatedUsage).ToString('F0', $inv)
    }
}
