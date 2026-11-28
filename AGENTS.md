# AGENTS.md — Aurora R7 WMI & ACPI Guide

Safety and maintenance instructions for AI agents working in this documentation repository.

## 1. Strict Privacy & Security Rules (CRITICAL)

- **Never** commit raw ACPI dumps (`.rw`, `.dat`, `.aml`, `.dsl`) or full SMBIOS/NVRAM exports to this repository.
- Always verify that any ASL snippets added to `dsdt_wmax_reference.asl` or `README.md` contain **zero** `MSDM` Windows OEM product keys, `SLIC` certificates, motherboard serial numbers, or hardware-specific UUIDs.
- **Never** add instructions recommending `Clear_OCFailSafeFlag` (`0x0F`) or `Set_OCUIBIOSControl` (`0x0E`), as they reset custom BIOS NVRAM / `setup_var` overclocking settings.

## 2. Protocol Accuracy & Verification

- Keep `README.md` and `awr7_verification.PS1` synchronized with the verified **DELL SHADOWCAT** (`ACPI\PNP0C14\AWCC_0`) protocol:
  - Fans: `0x32` CPU_FAN, `0x36` TOP_FAN, `0x3A` FRONT_FAN
  - AIO PUMP_FAN status: `0x00006407` (`OpCode 0x07`, `TargetId 0x64`)
  - Manual PWM unlock: `0x00000201`; BIOS Auto restore: `0x00000101`
- Keep `OpCode 0x08` and `0x09` explicitly blocked in `awr7_verification.PS1` (`HRESULT 0x80041001`).
- Maintain `N/A` fallback handling in `awr7_verification.PS1` when `Win32_PhysicalMemory` returns `null` or `<= 0` for `ConfiguredClockSpeed` or `ConfiguredVoltage`.
- Companion desktop application repo: <https://github.com/utumkodur/AWR7Plus>.
