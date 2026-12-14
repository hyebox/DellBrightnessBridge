# DellBrightnessBridge

> **AUTHORSHIP / CREDIT**
>
> **This project was designed and implemented with ChatGPT (OpenAI AI assistant).** The protocol analysis, Windows service implementation, installer scripts, and CI build workflow were prepared by ChatGPT in collaboration with the device owner. Hardware testing and confirmation of the UART commands were performed by the device owner.

A Windows background service prototype for Dell Inspiron 7790 AIO systems whose physical backlight is controlled by the Dell AIO UART controller.

## Features
- Runs in the background as the `DellBrightnessBridge` Windows service.
- Watches `root\\wmi:WmiMonitorBrightnessEvent` for Windows brightness changes.
- Polls `WmiMonitorBrightness.CurrentBrightness` every 750 ms as a fallback.
- Sends detected brightness percentages to the Dell controller over COM5.
- Reads the controller back and logs whether the requested level was applied.
- Includes administrator-friendly `.cmd` install and uninstall scripts.
- Builds a self-contained Windows x64 executable using GitHub Actions.

## Verified hardware protocol
- Target: Dell Inspiron 7790 AIO
- ACPI device: `ACPI\\DELL0501\\0`
- Serial port: `COM5`, 9600 baud, 8 data bits, no parity, 1 stop bit, no flow control
- Read request: `6A 0C 89`
- Read response: `04 0C <brightness 0-100> <checksum>`
- Set frame: `8A 0B <brightness 0-100> <checksum>`
- Set checksum: `((0x8A + 0x0B + value) & 0xFF) XOR 0xFF`
- Expected acknowledgement: `03 0B F1`

The device owner verified that the controller returned 18% for a read request and accepted a command setting brightness to 50%.

## Build and download
Open the repository's **Actions** tab, select **Build Dell Brightness Bridge**, and run the workflow (or use the latest successful run). Download the `DellBrightnessBridge-win-x64` artifact and extract it on the target PC.

## Install
1. Extract the ZIP to a permanent folder (for example `C:\\Program Files\\DellBrightnessBridge`).
2. Right-click `Install.cmd` and select **Run as administrator**.
3. Move the folder to its permanent location before installing; the service executable runs from that folder.
4. Change the Windows brightness slider and inspect **Event Viewer → Windows Logs → Application** for `DellBrightnessBridge` events.

To remove the service, run `Uninstall.cmd` as administrator, then delete the folder.

## Important limitation — slider integration is not yet confirmed
The UART protocol for setting and reading the physical backlight has been tested successfully. However, this first service build's Windows-side input is still experimental. Windows may move the brightness slider without emitting `WmiMonitorBrightnessEvent`, and `WmiMonitorBrightness.CurrentBrightness` may be stale or fixed at zero. If neither source follows slider movement, the service cannot know the new slider percentage; another Windows brightness/display integration method will be required. A running service alone does **not** prove that slider-to-backlight bridging works.

The service opens COM5 only while applying a change. Close any serial terminal before testing. This project does not modify BIOS, firmware, bootloader, or display drivers.

## Project authorship
**Implementation credit: ChatGPT (OpenAI AI assistant), with hardware protocol testing by the device owner.**
