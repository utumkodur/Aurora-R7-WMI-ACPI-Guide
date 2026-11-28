#Requires -RunAsAdministrator
<#
.SYNOPSIS
    Alienware Aurora R7 (DELL SHADOWCAT) - Full Hardware & WMI Verification Script (v7.2)
.DESCRIPTION
    100% Driverless verification suite testing:
    1. WMI Interface & System Topology (OpCode 0x01, 0x02, 0x03)
    2. Thermal Sensors (OpCode 0x04: Zones 0x01, 0x03, 0x06)
    3. Fan RPM & PWM Telemetry (OpCode 0x05, 0x06: CPU_FAN 0x32, TOP_FAN 0x36, FRONT_FAN 0x3A)
    4. AIO Pump Status Detection (OpCode 0x07, TargetId 0x64 -> 0x00006407: ON=0x1 / OFF=0xFFFFFFFF)
    5. Driverless SMBIOS RAM Telemetry (Win32_PhysicalMemory)
    6. Safe Cold-Boot Manual PWM Mode Test & Clean Auto Mode Restore (SetThermalControl2)

    Best practice: reuse one CimSession and cached AWCC instance; dispose CimMethodResult objects.
    Recreate CimSession on system resume (_WAK) in long-running/background apps.
#>

$ErrorActionPreference = 'Stop'

Write-Host "==================================================================" -ForegroundColor Cyan
Write-Host " Alienware Aurora R7 - Full Hardware Verification Suite (v7.2)" -ForegroundColor Cyan
Write-Host "==================================================================" -ForegroundColor Cyan

# 1. Connect to WMI AWCCWmiMethodFunction via a reusable CimSession
$session = New-CimSession
try {
    $wmax = Get-CimInstance -CimSession $session -Namespace root\WMI -ClassName AWCCWmiMethodFunction -Filter "InstanceName LIKE '%AWCC%'" -ErrorAction SilentlyContinue
    if (-not $wmax) {
        Write-Host "[FAIL] AWCCWmiMethodFunction not found! Make sure you run as Administrator." -ForegroundColor Red
        exit 1
    }
    Write-Host "[OK]   Connected to WMI Instance: $($wmax.InstanceName)" -ForegroundColor Green

    function Invoke-AWCCMethod([string]$MethodName, [hashtable]$Arguments) {
        $res = Invoke-CimMethod -CimSession $script:session -InputObject $script:wmax -MethodName $MethodName -Arguments $Arguments
        try {
            return [uint32]$res.argr
        }
        finally {
            # Deterministically dispose CimMethodResult to prevent WmiPrvSE.exe memory growth.
            if ($res -is [IDisposable]) { $res.Dispose() }
        }
    }

    function Invoke-AWThermalRead([byte]$OpCode, [byte]$TargetId) {
        if ($OpCode -eq 0x08 -or $OpCode -eq 0x09) {
            throw "Forbidden OpCode 0x08/0x09 (triggers WMI Generic Failure)."
        }
        [uint32]$arg2 = ([uint32]$TargetId -shl 8) -bor [uint32]$OpCode
        return Invoke-AWCCMethod -MethodName 'GetThermalInfo2' -Arguments @{ arg2 = $arg2 }
    }

    function Set-AWFanMode([ValidateSet('Auto','Manual')][string]$Mode) {
        [uint32]$arg2 = if ($Mode -eq 'Manual') { 0x00000201 } else { 0x00000101 }
        return Invoke-AWCCMethod -MethodName 'SetThermalControl2' -Arguments @{ arg2 = $arg2 }
    }

    function Set-AWFanPWM([byte]$FanId, [ValidateRange(0,100)][byte]$Percent) {
        [uint32]$arg2 = ([uint32]$Percent -shl 16) -bor ([uint32]$FanId -shl 8) -bor 0x02
        return Invoke-AWCCMethod -MethodName 'SetThermalControl2' -Arguments @{ arg2 = $arg2 }
    }

# 2. System Topology & Device Enumeration
Write-Host "`n--- 1. System Topology & Enumeration ---" -ForegroundColor Yellow
$topo = Invoke-AWThermalRead -OpCode 0x02 -TargetId 0x00
Write-Host ("Topology (OpCode 0x02, Id 0x00) : 0x{0:X} (Expected: 0x10303 -> 3 Fans, 3 Sensors)" -f $topo)

for ($i = 0; $i -le 5; $i++) {
    $dev = Invoke-AWThermalRead -OpCode 0x03 -TargetId ([byte]$i)
    Write-Host ("Enum Index {0} (OpCode 0x03)       : 0x{1:X}" -f $i, $dev)
}

# 3. Thermal Sensors
Write-Host "`n--- 2. Motherboard Thermal Sensors (OpCode 0x04) ---" -ForegroundColor Yellow
$sensors = @(
    @{ Id = 0x01; Name = "CPU / Ambient Zone 1" },
    @{ Id = 0x03; Name = "Chassis / Ambient Zone 2" },
    @{ Id = 0x06; Name = "GPU / System Zone" }
)
foreach ($s in $sensors) {
    $temp = Invoke-AWThermalRead -OpCode 0x04 -TargetId $s.Id
    Write-Host ("Sensor 0x{0:X2} ({1,-24}) : {2} °C" -f $s.Id, $s.Name, $temp)
}

# 4. Fan RPM & PWM Telemetry
Write-Host "`n--- 3. PWM Fan Channels Telemetry (OpCode 0x05 & 0x06) ---" -ForegroundColor Yellow
$fans = @(
    @{ Id = 0x32; Name = "CPU_FAN" },
    @{ Id = 0x36; Name = "TOP_FAN" },
    @{ Id = 0x3A; Name = "FRONT_FAN" }
)
foreach ($f in $fans) {
    $rpm = Invoke-AWThermalRead -OpCode 0x05 -TargetId $f.Id
    $pwm = Invoke-AWThermalRead -OpCode 0x06 -TargetId $f.Id
    $rpmText = if ($rpm -eq 0xFFFFFFFF) { "N/A (0xFFFFFFFF)" } else { "$rpm RPM" }
    Write-Host ("Channel 0x{0:X2} ({1,-9}) : {2,-18} | PWM: {3}%" -f $f.Id, $f.Name, $rpmText, $pwm)
}

    # 5. AIO Pump Status Verification (NEW in v7.1)
    Write-Host "`n--- 4. AIO Pump Status Verification (OpCode 0x07, TargetId 0x64) ---" -ForegroundColor Yellow
    $pumpRaw = Invoke-AWThermalRead -OpCode 0x07 -TargetId 0x64
    $pumpState = switch ($pumpRaw) {
        0x1        { "ON (Active / Detected)" }
        0xFFFFFFFF { "OFF (Not Detected / Stopped)" }
        default    { "UNKNOWN (0x{0:X})" -f $pumpRaw }
    }
    $pumpColor = if ($pumpRaw -eq 0x1) { "Green" } else { "DarkYellow" }
    Write-Host ("PUMP_FAN (0x00006407)   : 0x{0:X} -> {1}" -f $pumpRaw, $pumpState) -ForegroundColor $pumpColor

    # 6. Driverless SMBIOS RAM Telemetry
    Write-Host "`n--- 5. Driverless SMBIOS Memory Telemetry (Win32_PhysicalMemory) ---" -ForegroundColor Yellow
    $dimms = Get-CimInstance -CimSession $session -ClassName Win32_PhysicalMemory
    foreach ($d in $dimms) {
        $capGB = [Math]::Round($d.Capacity / 1GB, 1)
        $speedText = if ($null -ne $d.ConfiguredClockSpeed -and [double]$d.ConfiguredClockSpeed -gt 0) { "$($d.ConfiguredClockSpeed) MT/s" } else { "N/A" }
        $voltageText = if ($null -ne $d.ConfiguredVoltage -and [double]$d.ConfiguredVoltage -gt 0) { "$($d.ConfiguredVoltage) mV" } else { "N/A" }
        $partText = if ($d.PartNumber) { $d.PartNumber.Trim() } else { "N/A" }
        Write-Host ("{0,-10} | {1,4} GB | {2,9} | {3,7} | {4}" -f $d.DeviceLocator, $capGB, $speedText, $voltageText, $partText)
    }

    # 7. Safe PWM Control Round-Trip Test (50% Manual -> Auto Restore)
    Write-Host "`n--- 6. Safe Manual PWM Control Test (50% -> Restore Auto) ---" -ForegroundColor Yellow
    try {
        Write-Host "Pre-loading 50% PWM to 0x32, 0x36, 0x3A before unlocking Manual Mode..."
        foreach ($f in $fans) {
            $ret = Set-AWFanPWM -FanId $f.Id -Percent 50
            Write-Host ("  Set PWM 50% on 0x{0:X2} ({1}) -> argr: 0x{2:X}" -f $f.Id, $f.Name, $ret)
        }

        $modeRet = Set-AWFanMode -Mode 'Manual'
        Write-Host ("Unlock Manual Mode (0x00000201) -> argr: 0x{0:X}" -f $modeRet)
        Start-Sleep -Seconds 2

        foreach ($f in $fans) {
            $rpm = Invoke-AWThermalRead -OpCode 0x05 -TargetId $f.Id
            $pwm = Invoke-AWThermalRead -OpCode 0x06 -TargetId $f.Id
            $rpmText = if ($rpm -eq 0xFFFFFFFF) { "N/A" } else { "$rpm RPM" }
            Write-Host ("  Verify 0x{0:X2} ({1,-9}) -> {2,-10} | PWM Readback: {3}%" -f $f.Id, $f.Name, $rpmText, $pwm)
        }
    }
    finally {
        $autoRet = Set-AWFanMode -Mode 'Auto'
        Write-Host ("Restored BIOS Auto Mode (0x00000101) -> argr: 0x{0:X}" -f $autoRet) -ForegroundColor Green
    }

    Write-Host "`n[DONE] Verification v7.2 completed successfully." -ForegroundColor Cyan
}
finally {
    if ($session) { Remove-CimSession -CimSession $session }
}
