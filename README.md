# NawDev A54 Samsung Feature Port

An unofficial Samsung system-feature port for the Galaxy A54 (`SM-A546E` / `a54x`). It packages Samsung system applications, AI/photo and video components, supporting libraries, system overlays, and Samsung boot/shutdown assets from a user-supplied source archive. It is repacked for KernelSU + NoMount and maintained under the NawDev display name.

> **Experimental — not device-validated.** Strict installer checks reduce avoidable mistakes, but do not prove that every Samsung APK, library, overlay, or framework resource is compatible with every A54 firmware. Keep a working recovery/ADB route and a full backup. Do not install on a daily-use device unless you accept the risk.

## Repository contents

- `build.ps1` — portable PowerShell repack builder.
- `NOTICE.md` — provenance and redistribution notes.
- `README.md` — build, install, verification, and rollback instructions.

The original Zenith ZIP and its Samsung binaries are **not included**. This repository does not redistribute proprietary Samsung components or the upstream payload. Supply a copy you are authorized to use locally.

## Requirements

- Galaxy A54, model `SM-A546E` (including `/DS`) or matching A54 identifiers (`a54x` / `a54xnsxx`).
- Android 15 / API 35.
- KernelSU installation environment.
- Active NoMount metamodule at `/data/adb/modules/nomount`, declaring `metamodule=true`, with a responding `nm version` command.
- At least 900 MiB free on `/data`.

This builder does not unlock the bootloader, install root or NoMount, patch the kernel, or change firmware.

## Build

1. Clone this repository.
2. Obtain the original `Zenith Tweaks 2.0` ZIP from a source you are authorized to use. Do not extract it.
3. Open PowerShell in the cloned repository and run:

```powershell
Set-ExecutionPolicy -Scope Process Bypass
.\build.ps1 -SourceZip "C:\path\to\Zenith Tweaks 2.0.zip"
```

The output is `dist\NawDev_A54_Samsung_Feature_Port_1.0.0_KSU_NoMount.zip`.

The builder removes legacy Magisk recovery metadata, replaces module metadata with the NawDev identity, adds KernelSU/device/API/NoMount/duplicate-install/free-space checks, removes the known redundant `.apk.bak` overlay copy, and verifies SHA-256 equality for every retained original payload entry. The payload supplies Samsung system apps and supporting system components; it is not a generic performance-tuning or debloating module.

A successful PC build validates archive structure and payload integrity only. It is not a successful phone installation test.

## Install

1. Keep the original ZIP and a copy of the generated module on your PC.
2. Confirm KernelSU and NoMount are already installed and working.
3. In KernelSU Manager, open **Modules** → **Install from storage**.
4. Select `NawDev_A54_Samsung_Feature_Port_1.0.0_KSU_NoMount.zip`.
5. Read every preflight line. If any check fails, stop; do not force installation.
6. After installation, inspect KernelSU and NoMount logs before rebooting. A successful ZIP copy is not proof of runtime compatibility.

The installer refuses non-A54 devices, non-API-35 builds, missing/disabled/non-responsive NoMount, insufficient storage, and an existing copy under either the new module ID or the legacy Zenith module ID.

## Rollback

If Android still boots, open KernelSU Manager → Modules → **NawDev A54 Samsung Feature Port** → Disable. Reboot only when safe. Alternatively, with working root ADB:

```sh
su -c 'touch /data/adb/modules/a54_samsung_feature_port/disable'
```

If the device cannot boot, use your established recovery/ADB method to remove only:

```text
/data/adb/modules/a54_samsung_feature_port
```

Do **not** remove `/data/adb/modules/nomount` as part of this module's rollback.

## Limitations

- Not tested on a handset as part of this release.
- Firmware-specific Samsung component compatibility is not guaranteed.
- Payload is not included; build locally from an authorized source ZIP.
- Not affiliated with Samsung, KernelSU, NoMount, or the original Zenith authors.

