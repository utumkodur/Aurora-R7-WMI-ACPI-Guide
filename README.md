# Alienware Aurora R7 – Complete Hardware Control, WMI & ACPI Reverse-Engineering Guide (v7.4)
**Author:** utumkodur  
**Target Hardware:** Dell / Alienware Aurora R7 (Desktop, Kaby Lake / Z370 chipset, Motherboard ID: `DELL SHADOWCAT`)  
**WMI Instance:** `root\WMI` -> Class `AWCCWmiMethodFunction` -> Instance `ACPI\PNP0C14\AWCC_0`  
**Architecture:** **100% Driverless** (uses built-in Windows `wmiacpi.sys` and native SMBIOS/CIM APIs — zero `WinRing0`, `HwAcc`, or `InpOutx64` kernel drivers required).  
**Purpose:** Direct hardware control of RGB lighting (`Set24BitsLEDColor` & `LEDBrightness`), full-range `0–100%` PWM fans (`SetThermalControl2`), thermal/RPM telemetry & AIO pump status detection (`GetThermalInfo2`), and driverless SMBIOS memory telemetry (`Win32_PhysicalMemory`) without Dell Alienware Command Center (AWCC).

> **Independent project:** This guide is an independent, community-maintained reverse-engineering reference. It is **not affiliated with, endorsed by, or connected to Dell Inc. or Alienware**. Dell, Alienware, AWCC and all related trademarks are the property of their respective owners. Use at your own risk.

## Companion Projects & Reference Implementations

The following independent projects build directly on the hardware behavior documented in this guide:

* **AWR7+ (`AWR7Plus`)** — [https://github.com/utumkodur/AWR7Plus](https://github.com/utumkodur/AWR7Plus) — A 100% driverless desktop hardware control utility with a GUI for PWM fan control, thermal/RAM telemetry, RGB lighting, and automatic restoration of BIOS Auto fan mode on exit.
* **AWR7 NVRAM Hardware Mod Guide (`AWR7_NVME_HW_MOD`)** — [https://github.com/utumkodur/AWR7_NVME_HW_MOD](https://github.com/utumkodur/AWR7_NVME_HW_MOD) — Verified UEFI NVRAM (`setup_var.efi`) offset map, IFR reference dump, and UEFI Shell (`.nsh`) scripts for unlocking CPU overclocking, power limits (PL1/PL2), VRM loadlines, and system tweaks on Dell/Alienware Aurora R7 (`DELL SHADOWCAT`). Its custom NVRAM settings conflict with the WMI overclocking methods `Clear_OCFailSafeFlag` (`Arg1 == 0x0F`) and `Set_OCUIBIOSControl` (`Arg1 == 0x0E`); do not invoke either method when using those settings (see Sections 2 and 5).

---

## 1. Critical Operational & Safety Constraints (AI Context Rules)
1. **100% Driverless Architecture:** `GetThermalInfo2`, `SetThermalControl2`, `Set24BitsLEDColor`, and `LEDBrightness` execute natively on `ACPI\PNP0C14\AWCC_0` via Windows' built-in `wmiacpi.sys` driver. Do **not** bundle or require third-party `Ring0` kernel drivers (`WinRing0`, `HwAcc`, `InpOutx64`).
2. **Cold-Boot Manual Mode Unlock (`0x00000201` vs. `0x00000101`):**
   * After a cold boot or reboot, the Nuvoton NCT679x Super I/O registers (`0x80`–`0x82`) default to BIOS SmartFan / Thermal Cruise mode (`0x00000101`).
   * Sending `SetThermalControl2` with **`arg2 = 0x00000201`** (`OpCode = 0x01`, `AC02 = 0x02`) sets bitmask `0xE0` in Super I/O registers `0x80`–`0x82`, switching all 3 fan channels into **Manual PWM Mode (`0–100%`)**.
   * Sending `SetThermalControl2` with **`arg2 = 0x00000101`** (`OpCode = 0x01`, `AC02 = 0x01`) clears bitmask `0xE0` (`Reg & 0x1F`) in Super I/O registers `0x80`–`0x82`, cleanly returning all 3 channels to **BIOS Auto Mode** on application exit.
3. **Avoiding Start-Up Fan Spin-Up Spikes:** Super I/O target PWM registers (`0x36`–`0x38`) retain their last written duty cycle across Auto/Manual switches until power loss. Always write your initial target PWM (`OpCode = 0x02`) **before** sending the Manual Mode unlock (`0x00000201`) so the fans transition smoothly without briefly jumping to a previous session's high duty cycle.
4. **Process Conflict Warning (`alien-fan.gui` / AWCC):** Never run custom WMI fan control tools simultaneously with `alien-fan.gui` or AWCC—both write to `AWCCWmiMethodFunction` and will overwrite each other's PWM values.
5. **Forbidden WMI Subfunctions:** Do **not** invoke `GetThermalInfo2` with `OpCode = 0x08` or `0x09`—both trigger a WMI `Generic failure` (`HRESULT 0x80041001`).
6. **WMI/CIM Session Reuse & Overhead Control:** Although WMI (`wmiacpi.sys`) has slightly higher per-call latency than direct `Ring0` port I/O, reusing a single persistent `CimSession` and a cached `AWCC_0` `CimInstance`—while deterministically disposing `CimMethodResult` / parameter objects—keeps continuous background polling near ~0% CPU and prevents `WmiPrvSE.exe` memory growth. Recreate the `CimSession` on system resume (`_WAK`) to avoid stale session state after power transitions.

---

## 2. ACPI Dump Overview (`.rw` File Structure & Security)
If you extract the ACPI tables using **RWEverything** (`ACPI Table -> Save All`), the resulting `.rw` dump contains the complete low-level hardware map of the motherboard:

* **`MSDM` Table (CRITICAL – DO NOT SHARE):** Contains your unique, factory-embedded 25-character Windows OEM product key in plain text/hex. **Always strip the `MSDM` section before sharing your `.rw` dump publicly.**
* **`SLIC` Table:** Legacy OEM Activation 2.1 certificate (`ALWARE ALIENWRE WINDOWS` / `DELL SHADOWCAT`).
* **`DSDT` Table:** Main device definitions, including:
  * `AMW1` (`_UID = "AWCC"`, GUID `{A70591CE-A997-11DA-B012-B622A1EF5492}`): The WMI interface exposed to Windows (`root\WMI`, class `AWCCWmiMethodFunction`, instance `ACPI\PNP0C14\AWCC_0`) backed by the `WMAX` ASL dispatcher.
  * `SIO1` (`PNP0C02`): The LPC Super I/O controller (**Nuvoton NCT679x** family, config ports `0x2E`/`0x2F`, I/O base addresses `0x0A00` / `0x0A40`).
  * `I2C1` (`0xF00A9000` MMIO): Intel Serial I/O I2C controller driving the onboard AlienFX LED controller (slave addresses `0x60` / `0x61`).
  * `PWRB` (`PNP0C0C`) & `SLPB` (`PNP0C0E`): ACPI Power Button and Sleep Button devices, plus GPE `_L0B` (`GPIO 0xFDAD0458`) handling LED state restoration (`LEDI`) on wake/power events.
* **`SSDT` Tables (`PtidDevc`, `Ther_Rvp`):** Thermal zone definitions (`TZ00`, `TZ01`), virtual fan devices (`FAN0`–`FAN4`), and motherboard thermistor definitions.

### Exposed WMI Methods (`AWCCWmiMethodFunction` on Aurora R7)
Unlike newer Alienware desktops (Aurora R9–R16) that use `AMW1` with `Thermal_Information(arg1, byte[100])`, the Aurora R7 exposes **18 verified methods** on `ACPI\PNP0C14\AWCC_0` (`AMW1`, GUID `{A70591CE-A997-11DA-B012-B622A1EF5492}`). `WmiMethodId` is the `Arg1` selector dispatched by `WMAX`; it is **not** the packed `arg2` `OpCode` used by `GetThermalInfo2` / `SetThermalControl2` (see Section 3).

| `WmiMethodId` (`Arg1`) | Method name | `arg2` input type | `argr` output type |
| :--- | :--- | :--- | :--- |
| `0x01` | `HDMISourceSelection` | `UInt32 arg2` | `UInt32 argr` |
| `0x02` | `HDMIStatus` | *none* | `UInt32 argr` |
| `0x03` | `LEDBrightness` | `UInt8[8] arg2` | `UInt32 argr` |
| `0x04` | `SetLEDColor` | `UInt8[8] arg2` | `UInt32 argr` |
| `0x05` | `GetHDMICableStatus` | *none* | `UInt32 argr` |
| `0x06` | `GetCalderaCableStatus` | *none* | `UInt32 argr` |
| `0x07` | `GetCalderaReport` | `UInt8 arg2` | `UInt32 argr` |
| `0x08` | `CalderaActionRequest` | `UInt8 arg2` | `UInt32 argr` |
| `0x09` | `GetThermalInfo` | `UInt32 arg2` | `UInt32 argr` |
| `0x0A` | `SetThermalControl` | `UInt32 arg2` | `UInt32 argr` |
| `0x0B` | `SetDeepSleepControlSetting` | `UInt32 arg2` | `UInt32 argr` |
| `0x0C` | `GetDeepSleepControlSetting` | *none* | `UInt32 argr` |
| `0x0D` | `Return_OverclockingReport` | *none* | `UInt32 argr` |
| `0x0E` | `Set_OCUIBIOSControl` — *Do not invoke if using custom NVRAM OC* | `UInt32 arg2` | `UInt32 argr` |
| `0x0F` | `Clear_OCFailSafeFlag` — *Do not invoke if using custom NVRAM OC* | *none* | `UInt32 argr` |
| `0x10` | `GetThermalInfo2` | `UInt32 arg2` | `UInt32 argr` |
| `0x11` | `SetThermalControl2` | `UInt32 arg2` | `UInt32 argr` |
| `0x12` | `Set24BitsLEDColor` | `UInt8[8] arg2` | `UInt32 argr` |

> **C++ COM WMI (`IWbemServices::ExecMethod`):** The `UInt8[8]` inputs for `0x03`, `0x04` and `0x12` must be passed as a `VT_UI1` `SAFEARRAY` (`SafeArrayCreateVector(VT_UI1, 0, 8)`). In PowerShell, pass the same payload as a `[byte[]]` (see Section 6).

---

## 3. PWM Fan Control, Pump Status & Telemetry (Verified WMI & Super I/O Protocol)
Both `GetThermalInfo2` and `SetThermalControl2` accept a **single packed `UInt32` input (`arg2`)** and return a **`UInt32` status/value (`argr`)**.

### Bit-Packing Formulas
* **Read (`GetThermalInfo2`):**
  ```powershell
  [uint32]$arg2 = ([uint32]$TargetId -shl 8) -bor [uint32]$OpCode
  ```
* **Write (`SetThermalControl2`):**
  ```powershell
  [uint32]$arg2 = ([uint32]$PwmPercent -shl 16) -bor ([uint32]$TargetId -shl 8) -bor [uint32]$OpCode
  ```

### Verified `OpCode` Reference (`GetThermalInfo2` / `SetThermalControl2`)

| Method | `OpCode` | Byte Layout (`arg2`) | Verified Return (`argr`) & Behavior |
| :--- | :---: | :--- | :--- |
| `GetThermalInfo2` | **`0x01`** | `(Index << 8) \| 0x01` | `CPUK` capability check: **`0x2` when `CPUK == 1`** (AIO pump-capable config), **`0x1` otherwise** (independent of `Index`). |
| `GetThermalInfo2` | **`0x02`** | `(Index << 8) \| 0x02` | Index `0x00` -> `0x10303` (System topology: **3 fans** + **3 thermal sensors**, `CPUK == 1`; `0x303` when `CPUK == 0`). |
| `GetThermalInfo2` | **`0x03`** | `(Index << 8) \| 0x03` | Device enumeration (`0..6`): `0`->`0x0132` (`CPU_FAN`, `0x32` when `CPUK == 0`), `1`->`0x36` (`TOP_FAN`), `2`->`0x3A` (`FRONT_FAN`), `3`->`0x0101`, `4`->`0x0103`, `5`->`0x0106`, `6`->`0x0164` (**`PUMP_FAN`**, present only when `CPUK == 1`; returns `0x0` when `CPUK == 0`). |
| `GetThermalInfo2` | **`0x04`** | `(SensorId << 8) \| 0x04` | **Temperature in °C** (valid for `0x01`, `0x03`, `0x06`; returns `0xFFFFFFFF` for fan IDs). |
| `GetThermalInfo2` | **`0x05`** | `(FanId << 8) \| 0x05` | **Fan speed in RPM** (valid for `0x32`, `0x36`, `0x3A`; returns `0xFFFFFFFF` for sensor IDs). |
| `GetThermalInfo2` | **`0x06`** | `(FanId << 8) \| 0x06` | **Current Fan PWM %** (`0–100`; valid for `0x32`, `0x36`, `0x3A`; returns `0xFFFFFFFF` for sensor IDs). |
| `GetThermalInfo2` | **`0x07`** | `(TargetId << 8) \| 0x07` | **AIO Pump Status (`ON/OFF`)** when `TargetId = 0x64` (`arg2 = 0x00006407`):<br>• **`0x1`** = Pump detected / running (**ON**, requires `CPUK == 1`).<br>• **`0xFFFFFFFF`** = Pump not detected / stopped (**OFF / N/A**).<br>• Other `TargetId` values return `0xFFFFFFFF` or `0x0`. |
| `GetThermalInfo2` | **`0x08`–`0x09`** | *Do not use* | Factory hardcoded RPM ceiling constants (`5300`, `4400`, `1590` RPM); throws WMI `Generic failure` (`0x80041001`). |
| `SetThermalControl2` | **`0x01`** | `(Mode << 8) \| 0x01` | **Control Mode Switch (`AC02`):**<br>• `0x00000201` (`Mode = 2`) -> **Manual PWM Mode** (`Reg \| 0xE0` on `0x80`–`0x82`, `argr = 0x1`).<br>• `0x00000101` (`Mode = 1`) -> **BIOS Auto Mode** (`Reg & 0x1F` on `0x80`–`0x82`, `argr = 0x1`). |
| `SetThermalControl2` | **`0x02`** | `(PWM << 16) \| (FanId << 8) \| 0x02` | **Set Fan PWM % (`0–100`)**. Scales `(PWM * 255) / 100` into Super I/O registers `0x36`–`0x38` (`argr = 0x0` = success). |

> **`CPUK` / enumeration notes:** `CPUK == 1` marks the AIO liquid-cooler configuration. `OpCode 0x01` returns `0x2` (else `0x1`); `OpCode 0x03` index `0` returns `0x0132` (else `0x32`); index `6` returns `0x0164` (`PUMP_FAN`) only when `CPUK == 1`, and `0x0` on `CPUK == 0` systems. Enumerate `0..6` but treat index `6 == 0x0` as **`N/A`**, not as an error. `awr7_verification.PS1` derives `CPUK` from the `OpCode 0x01` return value.

> **`WMAX` dispatch (`Arg1`) vs. packed `arg2` `OpCode`:** On the Aurora R7 desktop `WMAX`, `Arg1 == 0x10` is `GetThermalInfo2` and `Arg1 == 0x0F` is `Clear_OCFailSafeFlag`. These are WMI method selectors, **not** the `arg2` `OpCode` values in the table above. Notebook ACPI tables that use `Arg1 == 0x13` for fan-to-sensor mapping are a different firmware layout and must not be used as a reference here. `Clear_OCFailSafeFlag` (`Arg1 == 0x0F`, CMOS `0x65`) is documented only for identification — **do not invoke it**, since it can reset custom BIOS NVRAM / `setup_var` overclocking settings.

### Fan Channel IDs, Super I/O Registers (`NCT679x`) & Benchmarks
Inside `DSDT` (`WMAX`), the ASL helper `RWIO(Index, Data, Mode)` communicates with the Nuvoton NCT679x Super I/O over indexed I/O ports `0x0A05`/`0x0A06` (`Mode = 2` read, `Mode = 3` write):

| Channel ID | Header | Mode Register | Tachometer Registers & Formula | Target PWM Register | Idle Baseline | At `75%` Test |
| :---: | :--- | :---: | :--- | :---: | :--- | :--- |
| **`0x32`** | **`CPU_FAN`** | `0x80` (`\| 0xE0`) | `0x2C` (MSB) / `0x2D` (LSB)<br>`RPM = 1350000 / ((Reg2D << 8) \| Reg2C)` | `0x36` (`0–255`) | ~1400–1813 RPM (`32%`) | `argr: 0x0`, PWM reads `74%` |
| **`0x36`** | **`TOP_FAN`** | `0x82` (`\| 0xE0`) | `0x30` (MSB) / `0x31` (LSB)<br>`RPM = 1350000 / ((Reg31 << 8) \| Reg30)` | `0x38` (`0–255`) | ~547 RPM (`21%`) | **1511 RPM** (`74%`, `argr: 0x0`) |
| **`0x3A`** | **`FRONT_FAN`** | `0x81` (`\| 0xE0`) | `0x2E` (MSB) / `0x2F` (LSB)<br>`RPM = 1350000 / ((Reg2F << 8) \| Reg2E)` | `0x37` (`0–255`) | ~806 RPM (`30%`) | **1535 RPM** (`74%`, `argr: 0x0`) |

> **Hardware Note on `PUMP_FAN` (`TargetId = 0x64`):** The Aurora R7 motherboard features a dedicated physical **`PUMP_FAN`** header for Dell/AIO liquid coolers. It runs autonomously via hardware at a constant **100% duty cycle** (no PWM speed adjustment or exact RPM counter in Super I/O), **but its binary ON/OFF operational state can be monitored via `GetThermalInfo2` with `OpCode = 0x07` and `TargetId = 0x64` (`arg2 = 0x00006407`)**, returning `0x1` when active (ON) and `0xFFFFFFFF` when disconnected/stopped (OFF).

> **Hardware Note on SATA PWM Hubs (`CPU_FAN`):** When connecting a SATA-powered PWM fan hub to `CPU_FAN` (`0x32`) with mixed fan models/RPMs (e.g., 2000 RPM Master + 1800 RPM case fans), tachometric signal crosstalk or ground ripple from the SATA rail may cause erratic RPM readings in monitoring tools (`1000–4000 RPM` fluctuations). PWM speed control remains unaffected. To obtain clean RPM telemetry, bypass the hub's tachometer trace by wiring the *Master* fan's Sense pin (Pin 3) directly to `CPU_FAN` Pin 3.

---

## 4. Motherboard Thermal Sensors & Driverless RAM Telemetry

### Direct WMI Thermal Sensors (`GetThermalInfo2` with `OpCode = 0x04`)

| Sensor ID | Description | Super I/O Register (`RWIO`) | Typical Idle Reading |
| :---: | :--- | :---: | :--- |
| **`0x01`** | CPU / Ambient Zone 1 | `0x28` | `32–33 °C` (`0x20`–`0x21`) |
| **`0x03`** | Chassis / Ambient Zone 2 | `0x2B` | `31 °C` (`0x1F`) |
| **`0x06`** | GPU / System Zone | `0x180` (Bank 1) | `31 °C` (`0x1F`) |

### Driverless RAM Telemetry (`Win32_PhysicalMemory` vs. `MemoryOCControl`)
* **Recommended Driverless Source (`Win32_PhysicalMemory`):** Querying `root\cimv2` -> `Win32_PhysicalMemory` retrieves active DIMM speed (`ConfiguredClockSpeed` in MT/s), configured voltage (`ConfiguredVoltage` in mV), capacity, slot locator (`DeviceLocator`), and part number directly from SMBIOS Type 17 tables without requiring `Ring0` kernel drivers.
* **Custom/Flashed SPD Note:** Modules with custom or flashed SPD profiles may report `0` or `null` for `ConfiguredVoltage` / `ConfiguredClockSpeed`; handle these as `N/A` (as done in `awr7_verification.PS1` and `AWR7+`).
* **Limitation of `MemoryOCControl` (`GNVS`):** The WMI method `MemoryOCControl` (`[uint32]$arg2 = ([uint32]$FieldIndex -shl 16) -bor 0x04`) reads static ACPI `GNVS` fields (`MRCK`, `RTO0`, `VOL0`, `TCL0`, `RCD0`, `TRP0`, `RAS0`) rather than live CPU IMC registers. On modules with custom/flashed SPD XMP profiles (e.g., via Thaiphoon Burner) or UEFI `setup_var` overrides, BIOS does not populate `GNVS`, causing `MemoryOCControl` to return `0` or JEDEC defaults (`2666`). Live primary/secondary DRAM timings (`tCL`, `tRCD`, `tRP`, `tRAS`) cannot be read without a `Ring0` kernel driver (MCHBAR MMIO) and are intentionally omitted in 100% driverless tools.
* **Disabled EC Thermistors (`SSDT` `PtidDevc`):** On Aurora R7 desktops, `H_EC` is disabled (`ECAV = 0`, `_STA = 0`), so EC thermistor definitions (`DIMM0_hotspot_U4C1`, `NGFF_slot_RT6G1`, etc.) are inactive. NVMe SSD temperatures can be queried from user-mode via Windows Storage API (`IOCTL_STORAGE_QUERY_PROPERTY`).

---

## 5. RGB Lighting Control, Smooth Fades & CMOS Persistence
Unlike newer Alienware desktops (Aurora R9+) that use a dedicated USB controller for AlienFX, the **Aurora R7 controls all chassis LEDs exclusively via ACPI/WMI** (translating calls to `I2C1` commands at `0xF00A9000` and saving state to Extended CMOS ports `0x72`/`0x73`). Note that the firmware provides **no readback method** (`GetLEDColor` does not exist), so applications should store active colors/brightness in a local JSON config file and restore them on startup.

* **WMI Namespace / Class / Instance:** `root\WMI` -> `AWCCWmiMethodFunction` (`ACPI\PNP0C14\AWCC_0`)
* **Method Names:** `Set24BitsLEDColor`, `LEDBrightness` (both require Administrator privileges and an exact `byte[8]` input buffer)

### Color Input Buffer Layout (`Set24BitsLEDColor` — `byte[8]` array)

| Byte Index | Field | Valid Values | Notes |
| :---: | :--- | :--- | :--- |
| **`buf[0]`** | **Zone Bitmask** | `0x01` – `0x07` | Bitwise mask (`0x01`=Alienhead, `0x02`=Left, `0x04`=Right, `0x07`=All) |
| **`buf[1..3]`** | Reserved | `0x00` | Always `0x00` |
| **`buf[4]`** | **Blue (`B`)** | `0` – `255` (`0x00`–`0xFF`) | Blue channel intensity (**BGR order**) |
| **`buf[5]`** | **Green (`G`)** | `0` – `255` (`0x00`–`0xFF`) | Green channel intensity |
| **`buf[6]`** | **Red (`R`)** | `0` – `255` (`0x00`–`0xFF`) | Red channel intensity |
| **`buf[7]`** | **CMOS Latch (`SAVF`)** | `0x00` or `0xFF` | **`0x00`** = Persist color to Extended CMOS (`SAVF=1`).<br>**`0xFF`** = Volatile update (`SAVF=0`, skips CMOS write — **use for intermediate animation/fade frames**). |

### Hardware Master Brightness Control (`LEDBrightness` — `byte[8]` array)
Inside `DSDT` (`WMAX` `OpCode = 0x03` -> `SETB`), the firmware reads a step index from **`buf[4]`** (`OAE4`) and writes a mapped PWM value to I2C register **`0x0412`** (`IBRI`) and Extended CMOS `0x9F` + `0x8E` (automatically restored by GPE `_L0B` / `LEDI` on wake):

| Byte Index | Field | Valid Values | Notes |
| :---: | :--- | :--- | :--- |
| **`buf[0..3]`** | Reserved | `0x00` | Always `0x00` |
| **`buf[4]`** | **Step Index** | `0, 1, 3, 4, 6, 7, 9, 10, 12, 13, 15` | **Strict lookup table** (`SETB`). Any unlisted index (e.g., `2, 5, 8, 11, 14`) falls through to `Default` and forces **`0xFF` (100%)**. |
| **`buf[5..7]`** | Reserved | `0x00` | Always `0x00` |

#### Verified `LEDBrightness` Step Mapping (`SETB` Lookup Table)

| Step Index (`buf[4]`) | Mapped I2C PWM (`0x0412`) | Approximate Brightness | Behavior Notes |
| :---: | :---: | :---: | :--- |
| **`0`** | `0x01` | ~0.4% (Minimum) | Leaves a faint glow (matches original AWCC minimum slider behavior). |
| **`1`** | `0x1A` | ~10% | Smooth low-level illumination. |
| **`3`** | `0x33` | ~20% | — |
| **`4`** | `0x4D` | ~30% | — |
| **`6`** | `0x66` | ~40% | — |
| **`7`** | `0x80` | ~50% | — |
| **`9`** | `0x99` | ~60% | — |
| **`10`** | `0xB3` | ~70% | — |
| **`12`** | `0xCC` | ~80% | — |
| **`13`** | `0xE6` | ~90% | — |
| **`15`** | `0xFF` | 100% (Maximum) | Default state if `LEDBrightness` has not been called. |

> **Hardware Best Practices for Color Accuracy, Smooth Fades & Full Shutdown:**
> * **Gamma 2.2 Color Correction:** The onboard I2C LED controller drives channels using linear PWM (`0–255`), whereas human brightness perception is non-linear. Sending raw sRGB values causes mixed hues (such as orange or purple) to appear overly bright or pastel. Always apply a **Gamma 2.2** curve (`C_out = round(255 * (C_in / 255)^2.2)`) to each RGB channel before packing into `Set24BitsLEDColor`.
> * **Hardware Brightness vs. Software Smooth Fades:** The I2C register `0x0412` (`LEDBrightness`) applies coarse 11-step hardware current/PWM scaling with no built-in hardware ramp—stepping it rapidly on complex colors (such as Gamma-corrected orange) causes visible stepping and color shift as low minor channels quantize to zero. Use `LEDBrightness` strictly as a static **Master Brightness** slider, and implement all **smooth fades, breathing, or color transitions** via 256-step software RGB interpolation in `Set24BitsLEDColor` (25–35 ms intervals, `buf[7] = 0xFF` for intermediate frames, `buf[7] = 0x00` on the final frame).
> * **True LED Shutdown (On/Off Toggle):** Because `LEDBrightness` step `0` maps to `0x01` rather than `0x00`, turning the LEDs completely off requires sending black (`R = 0, G = 0, B = 0`) via `Set24BitsLEDColor` for the target zone bitmask.

### Chassis Zone Bitmask, I2C Registers & CMOS Map
* **`0x01` (`1`):** Power Button (**Alienhead**) — I2C slave `0x60`/`0x61`, registers `0x040B` (`B`), `0x040C` (`G`), `0x040D` (`R`), Extended CMOS `0x85`–`0x87`
* **`0x02` (`2`):** Left Side Panel (**Left Side**) — I2C registers `0x0402`–`0x0404`, Extended CMOS `0x88`–`0x8A`
* **`0x04` (`4`):** Right Side Panel (**Right Side**) — I2C registers `0x0405`–`0x0410`, Extended CMOS `0x8B`–`0x8D`
* **Warning on OC CMOS Cells:** On Aurora R7 desktop `WMAX`, `Arg1 == 0x10` selects `GetThermalInfo2` and `Arg1 == 0x0F` selects `Clear_OCFailSafeFlag` (CMOS `0x65`); `Arg1 == 0x0E` selects `Set_OCUIBIOSControl` (CMOS `0x66`). These are `Arg1` method selectors, not `arg2` `OpCode` values — notebook ACPI tables that use `Arg1 == 0x13` for fan-to-sensor mapping do not apply here. Do **not** invoke `Clear_OCFailSafeFlag` or `Set_OCUIBIOSControl` if you use custom NVRAM / `setup_var` CPU overclocking settings, as they may reset your custom BIOS OC variables.

---

## 6. Reference PowerShell Implementation (100% Driverless)
```powershell
#Requires -RunAsAdministrator

# Reuse one CimSession and a cached AWCC instance for low-overhead polling.
# Recreate the CimSession on system resume (_WAK) to avoid stale state.
$session = New-CimSession
try {
    $wmax = Get-CimInstance -CimSession $session -Namespace root\WMI -ClassName AWCCWmiMethodFunction -Filter "InstanceName LIKE '%AWCC%'"
    if (-not $wmax) { throw "AWCCWmiMethodFunction not found. Run as Administrator." }

    function Invoke-AWCCMethod([string]$MethodName, [hashtable]$Arguments) {
        $result = Invoke-CimMethod -CimSession $session -InputObject $script:wmax -MethodName $MethodName -Arguments $Arguments
        try {
            return $result
        }
        finally {
            # Deterministically dispose CimMethodResult to prevent WmiPrvSE.exe growth in long-running loops.
            if ($result -is [IDisposable]) { $result.Dispose() }
        }
    }

    function Get-AWThermalInfo([byte]$OpCode, [byte]$TargetId) {
        if ($OpCode -eq 0x08 -or $OpCode -eq 0x09) { throw "Forbidden OpCode 0x08/0x09." }
        [uint32]$arg = ([uint32]$TargetId -shl 8) -bor [uint32]$OpCode
        $res = Invoke-CimMethod -CimSession $session -InputObject $wmax -MethodName 'GetThermalInfo2' -Arguments @{ arg2 = $arg }
        try { return [uint32]$res.argr } finally { if ($res -is [IDisposable]) { $res.Dispose() } }
    }

    function Get-AWPumpStatus {
        # TargetId = 0x64 (100), OpCode = 0x07 -> arg2 = 0x00006407
        # Returns $true if PUMP_FAN reports ON (0x1), $false if OFF (0xFFFFFFFF)
        $res = Get-AWThermalInfo -OpCode 0x07 -TargetId 0x64
        return ($res -eq 0x1)
    }

    function Set-AWFanMode([ValidateSet('Auto','Manual')][string]$Mode) {
        # 0x00000201 = Manual PWM (Reg | 0xE0 on 0x80-0x82)
        # 0x00000101 = BIOS Auto  (Reg & 0x1F on 0x80-0x82)
        [uint32]$arg = if ($Mode -eq 'Manual') { 0x00000201 } else { 0x00000101 }
        $res = Invoke-CimMethod -CimSession $session -InputObject $wmax -MethodName 'SetThermalControl2' -Arguments @{ arg2 = $arg }
        try { return [uint32]$res.argr } finally { if ($res -is [IDisposable]) { $res.Dispose() } }
    }

    function Set-AWFanPWM([byte]$FanId, [ValidateRange(0,100)][byte]$Percent) {
        [uint32]$arg = ([uint32]$Percent -shl 16) -bor ([uint32]$FanId -shl 8) -bor 0x02
        $res = Invoke-CimMethod -CimSession $session -InputObject $wmax -MethodName 'SetThermalControl2' -Arguments @{ arg2 = $arg }
        try { return [uint32]$res.argr } finally { if ($res -is [IDisposable]) { $res.Dispose() } } # 0 = Success
    }

    function ConvertTo-GammaByte([byte]$Val, [double]$Gamma = 2.2) {
        if ($Val -eq 0) { return [byte]0 }
        $corr = [Math]::Round(255.0 * [Math]::Pow(([double]$Val / 255.0), $Gamma))
        return [byte][Math]::Min(255, [Math]::Max(0, $corr))
    }

    function Set-AuroraLED {
        param(
            [byte]$Mask,
            [byte]$R, [byte]$G, [byte]$B,
            [bool]$ApplyGamma = $true,
            [bool]$PersistCmos = $true
        )
        if ($ApplyGamma) {
            $R = ConvertTo-GammaByte $R
            $G = ConvertTo-GammaByte $G
            $B = ConvertTo-GammaByte $B
        }
        # Buffer layout: [ZoneMask, 0, 0, 0, Blue, Green, Red, Latch (0x00=CMOS, 0xFF=Volatile)]
        [byte]$latch = if ($PersistCmos) { 0x00 } else { 0xFF }
        $buf = [byte[]]@($Mask, 0x00, 0x00, 0x00, $B, $G, $R, $latch)
        $res = Invoke-CimMethod -CimSession $session -InputObject $wmax -MethodName 'Set24BitsLEDColor' -Arguments @{ arg2 = $buf }
        if ($res -is [IDisposable]) { $res.Dispose() }
    }

    function Set-AuroraLEDBrightness([ValidateSet(0,1,3,4,6,7,9,10,12,13,15)][byte]$Step) {
        # Buffer layout: [0, 0, 0, 0, StepIndex, 0, 0, 0] (reads buf[4] / OAE4)
        $buf = [byte[]]@(0x00, 0x00, 0x00, 0x00, $Step, 0x00, 0x00, 0x00)
        $res = Invoke-CimMethod -CimSession $session -InputObject $wmax -MethodName 'LEDBrightness' -Arguments @{ arg2 = $buf }
        if ($res -is [IDisposable]) { $res.Dispose() }
    }

    function Get-DriverlessRamTelemetry {
        return Get-CimInstance -CimSession $session -ClassName Win32_PhysicalMemory | Select-Object DeviceLocator,
            @{N='CapacityGB';E={[Math]::Round($_.Capacity / 1GB, 1)}},
            ConfiguredClockSpeed, ConfiguredVoltage, PartNumber
    }

    # Recommended Cold-Boot Safe Startup Sequence:
    # 1. Pre-load initial PWM values into Super I/O (0x36-0x38) before unlocking Manual Mode
    Set-AWFanPWM -FanId 0x32 -Percent 30 | Out-Null
    Set-AWFanPWM -FanId 0x36 -Percent 30 | Out-Null
    Set-AWFanPWM -FanId 0x3A -Percent 30 | Out-Null
    # 2. Switch Super I/O (0x80-0x82) to Manual PWM Mode (0-100%)
    Set-AWFanMode -Mode 'Manual' | Out-Null
    # 3. Check AIO Pump status (ON/OFF):
    # $pumpOn = Get-AWPumpStatus
    # 4. On script/app exit, restore BIOS Auto:
    # Set-AWFanMode -Mode 'Auto' | Out-Null
}
finally {
    if ($session) { Remove-CimSession -CimSession $session }
}
```

---

## 7. Decompiling ACPI Tables for Further Inspection
A sanitized ASL excerpt of the key AWCC/WMI methods is included as [`dsdt_wmax_reference.asl`](dsdt_wmax_reference.asl) (`AMW1`, `WMAX`, `RWIO`, `SETB`, `LEDI`) for quick reference.

To inspect the human-readable ASL source code of your `.rw` dump:
1. Open your `.rw` file in **RWEverything**, go to **ACPI Table -> DSDT**, and click **Save Binary** (save as `dsdt.aml`).
2. Download **Intel ACPICA (`iasl.exe`)** and run:
   ```cmd
   iasl -d dsdt.aml
   ```
3. Open the generated `dsdt.dsl` file in any text editor to inspect the exact ASL methods (`WMAX`, `AMW1`, `SIO1`, `RWIO`).

---

## Acknowledgments
Special thanks to **T-Troll**, author of [alien-tools](https://github.com/T-Troll/alien-tools) and [rwdec](https://github.com/T-Troll/rwdec), for prior community research on Alienware WMI/ACPI interfaces and for verifying the complete 18-method `AMW1` MOF method ID table (`0x01`–`0x12`) documented in Section 2. This guide builds on that shared reverse-engineering work.
