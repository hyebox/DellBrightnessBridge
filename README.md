# DellBrightnessBridge

> **AI IMPLEMENTATION CREDIT — CREATED WITH CHATGPT (OPENAI)**  
> The protocol analysis, Windows service design, C# implementation, installer scripts, and CI workflow in this repository were produced with the assistance of ChatGPT, an AI assistant by OpenAI. Hardware experiments, device access, project direction, and real-world verification were provided by the repository owner. This attribution is intentionally prominent.

**Dell Inspiron 7790 AIO — Windows brightness slider to physical backlight bridge**

DellBrightnessBridge is a Windows background service prototype for Dell Inspiron 7790 AIO systems where the Windows brightness slider does not directly control the panel backlight, but the internal Dell controller can be reached through its serial interface.

## Features

- Runs as the Windows service `DellBrightnessBridge`, configured for automatic startup.
- Listens for `root\\wmi:WmiMonitorBrightnessEvent` notifications.
- Polls `WmiMonitorBrightness.CurrentBrightness` every 750 ms as a fallback.
- Converts detected brightness percentages into the Dell controller's UART command.
- Reads the controller's brightness back and logs the result to the Windows Application event log.
- Includes `.cmd` installation and removal scripts; no PowerShell interaction is required from the user.
- Builds a self-contained Windows x64 executable through GitHub Actions.

## Verified hardware protocol

Tested on the target Dell Inspiron 7790 AIO:

| Setting | Value |
|---|---|
| ACPI device | `ACPI\\DELL0501\\0` |
| Serial port | `COM5` |
| Serial format | 9600 baud, 8 data bits, no parity, 1 stop bit |
| Flow control | None |
| Read request | `6A 0C 89` |
| Read response | `04 0C <brightness 0-100> <checksum>` |
| Set frame | `8A 0B <brightness 0-100> <checksum>` |
| Set checksum | `((0x8A + 0x0B + value) & 0xFF) XOR 0xFF` |
| Set acknowledgement | `03 0B F1` |

The controller returned 18% during a read test and successfully accepted a command setting the backlight to 50%.

## Important status / limitation

**The UART command path is hardware-verified; automatic Windows-slider detection is not yet confirmed on every Windows build.**

This first integration version uses the WMI brightness event and WMI polling. Some systems may change the Windows slider without emitting `WmiMonitorBrightnessEvent`, and `WmiMonitorBrightness.CurrentBrightness` may be stale or fixed at zero. If neither WMI source changes when the slider moves, this service will not know the requested percentage. A different Windows brightness notification/integration method will then be required.

A successful service start alone does not prove slider-to-backlight synchronization. Check the Application log for `DellBrightnessBridge` entries.

## Download a build

1. Open the repository's **Actions** tab.
2. Select **Build DellBrightnessBridge (Windows x64)**.
3. Open the latest successful run.
4. Download the `DellBrightnessBridge-win-x64` artifact.

The artifact contains `DellBrightnessBridge.exe`, `Install.cmd`, `Uninstall.cmd`, and this README. Artifacts are retained for 30 days.

## Install

1. Extract the downloaded ZIP to a permanent folder, for example `C:\\Program Files\\DellBrightnessBridge`.
2. Right-click `Install.cmd` and choose **Run as administrator**.
3. Extract/move the folder to its final location before installing; the service runs the EXE from that folder.
4. Move the Windows brightness slider and inspect **Event Viewer → Windows Logs → Application** for `DellBrightnessBridge` entries.

To remove the service, run `Uninstall.cmd` as administrator, then delete the folder.

Close any serial terminal using COM5 before starting the service. The service opens COM5 only while applying a brightness change.

## Build locally

Requires .NET 8 SDK on Windows:

```cmd
dotnet publish src\DellBrightnessBridge\DellBrightnessBridge.csproj -c Release -r win-x64 --self-contained true -p:PublishSingleFile=true -p:IncludeNativeLibrariesForSelfExtract=true -p:EnableCompressionInSingleFile=true -o artifacts\DellBrightnessBridge
```

## Safety scope

This project does not flash or modify BIOS, U-Boot, firmware, display drivers, or controller firmware. It only sends the brightness command to the controller over COM5.

## Credits

**Implementation credit: ChatGPT (OpenAI AI assistant).**  
Project ownership, hardware access, test execution, and device-specific findings: repository owner.
