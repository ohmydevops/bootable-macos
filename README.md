# Restoring a MacBook Air M4 from Ubuntu Live

**English** · [راهنمای کامل فارسی](README.fa.md)

## TL;DR

I erased my Mac after forgetting my password. Every time my connection dropped, the installer seemed to restart the download. I downloaded the **IPSW** (macOS and firmware archive) once, booted a second laptop into Ubuntu Live and **installed macOS 26.6.2 on my M4 Air** over a USB-C data cable.

- **Option 6 erases the entire Mac.** Apple signing still requires internet.
- The [original script](archive/m4-prep-v8.sh) completed the restore. The [general-purpose script](mac-restore.sh) is experimental.

[Enter DFU](#dfu) · [Run the script](#run) · [Troubleshooting](#help)

![Ubuntu Live reads a local IPSW and connects directly to the black-screen Mac. Apple signing still requires internet.](docs/setup.svg)

> [!CAUTION]
> **Option 6 erases the entire target Mac.** I had already erased mine. If you only forgot your password, start with [Apple's password reset instructions](https://support.apple.com/en-us/102633). Back up anything you need before considering erase. This procedure cannot recover files or bypass Activation Lock. You may still need the linked Apple Account.

## What actually worked

<details>
<summary>Tested hardware, software and differences between scripts</summary>

| One completed restore | Configuration |
| --- | --- |
| Target | 13-inch MacBook Air, M4 (2025) |
| Host | MSI Katana 15 B13VFK, booted into Try Ubuntu |
| Live image | `ubuntu-25.04-desktop-amd64.iso` |
| Local archive | `UniversalMac_26.6.2_25G83_Restore.ipsw` · 19,772,231,540 bytes |
| Result | macOS 26.6.2 (25G83) installed with [v8](archive/m4-prep-v8.sh) |
| USB | Direct USB-C data cable. DFU confirmed via Debug USB (KIS) during troubleshooting |

[Ubuntu 25.04 reached end of life](https://lists.ubuntu.com/archives/ubuntu-announce/2026-January/000320.html). Its package repositories may fail. Prefer a supported Ubuntu amd64 live image for a new attempt. Other Ubuntu releases, Mac models and builds have no confirmed restore here. Apple may stop signing an older build.

**[The general-purpose script](mac-restore.sh) is experimental.** It adds a grouped color menu, previews other Mac archives and requires a checksum before erase. Its manifest reader was checked against the real 25G83 archive. Menu and restore paths were simulated with stand-in tools, including cancellation, signing failure, multiple devices and concurrent runs. No physical restore has been performed with this script. The archived v8 checks the original name and size in the menu and leaves hashing to the user.

</details>

## Before you connect

Apple's [official procedure](https://support.apple.com/en-us/108900) uses another Mac. This independent Linux workflow uses [idevicerestore](https://github.com/libimobiledevice/idevicerestore) to perform the restore and [libirecovery](https://github.com/libimobiledevice/libirecovery) to query USB mode. Review the script before running it. It installs packages and runs locally built tools with elevated privileges.

- Use AC power on both laptops, MagSafe on the Air, and a direct USB-C cable supporting data and charging. Disconnect other Apple devices. Leave the Mac's other USB ports empty.
- Obtain a compatible, currently signed IPSW from Apple. Keep it on a mounted drive with room for a file larger than 19 GB. Open the drive in Ubuntu Files and keep it mounted. Firmware is excluded from this repository.
- Keep internet access for package downloads and **TSS**, Apple's service for authorizing the firmware for a particular device. A local file saves the large download. Signing and activation can still require a connection.

<a id="dfu"></a>

## Enter DFU on this Air

**DFU** means Device Firmware Update. It lets the host communicate with the Mac before macOS starts. A black screen alone also occurs when powered off, so verify over USB.

![Left edge facing you, use the USB-C port farthest from MagSafe. Highlighted keys are left Control, left Option, right Shift and power.](docs/dfu.svg)

1. Face the Mac's left edge. On the 2025 Air use the rightmost USB-C port, farther from MagSafe. [Check the port for other models](https://support.apple.com/en-us/120694).
2. With the cable connected, hold Touch ID (power) for up to 10 seconds until off. Release it.
3. Tap and release power. Immediately hold **left Control + left Option + right Shift + power** together for about 10 seconds.
4. Release the three modifiers. Keep holding power for up to 10 more seconds, then release. The display stays black. Check options 1 and 3 below.

<details>
<summary>USB IDs and what they mean</summary>

| USB ID | Meaning and next check |
| --- | --- |
| `05ac:1905` | Mac USB networking. The cable carried data, but this was Startup Options in my case. |
| `05ac:f014` | Port DFU, an intermediate mode. Require `Port DFU Mode` in step 3. |
| `05ac:1227` | Standard DFU. Confirm with step 3. |
| `05ac:1881` | Debug USB (KIS). Continue only if step 3 reports `DFU Mode via Debug USB (KIS)`. |
| `05ac:1280–1283` | Recovery. Stop here. The erase flow expects DFU or Port DFU. |

</details>

<a id="run"></a>

## Run the experimental script in Try Ubuntu

Save [mac-restore.sh](https://raw.githubusercontent.com/ohmydevops/bootable-macos/main/mac-restore.sh) in Downloads. Run as the normal live user. Set `NO_COLOR=1` to disable colors.

```bash
cd ~/Downloads
bash mac-restore.sh selftest
bash mac-restore.sh
```

**SHA-256** is a fingerprint for comparing file contents. For `UniversalMac_26.6.2_25G83_Restore.ipsw`, the script uses the digest I verified during my restore.

```text
885503b7f4b06609e9a512f2befd40f59730640a3f1233e3892d60affdd51c95
```

For another build, set `export MAC_IPSW_SHA256='…'` with its 64 hexadecimal digits from a trusted independent source **before launching**. A matching digest alone cannot establish compatibility or signing. The script does not identify the exact model automatically.

| Order | Menu action |
| --- | --- |
| **8** | Probe TSS without device details. If Ubuntu rejects the certificate but the embedded [Apple root](https://www.apple.com/certificateauthority/) works, `INSTALL` adds that root **system-wide** in Ubuntu. Optional, use only in a disposable live session. Press Enter to decline. |
| **1** | Check USB mode. If `lsusb` is missing, run 2 and repeat 1. |
| **2** | Install build dependencies via apt and build pinned tools in `~/mac-restore-v9`. |
| **3** | Test terminal output, the USB service and device mode. Can start `usbmuxd`, the USB communication service. |
| **4** | Preview the IPSW's internal manifest. Verify the build and your model. If several files appear, check the selection again in 6. |
| **6** | **Full erase**. Re-select the file, verify its hash and review the target. Type `ERASE MAC` only if ready to lose all data. Writing can start immediately. If prompted by the tool, `YES` also confirms erasure. |

Stop on any failed check. Keep power and USB connected through completion. Check the tool output and the Mac setup screen before unplugging. Never automatically repeat a failed erase.

<a id="help"></a>

<details>
<summary>Troubleshooting signing, terminal output and logs</summary>

- **TSS error** — My diagnostic probe hit certificate error 19 with Ubuntu trust. The Apple root worked. Option 7 runs the probe alone. HTTP 200 with TSS 94 means the deliberately incomplete request got a response, without proving that Apple will sign the build. Option 9 removes this version's added root with `REMOVE`. A persistent session can retain trust changes.
- **Missing output** — An early logger used `log` as an awk variable and failed. v8 moved the restore into an interactive terminal and added a terminal self-test. A display error cannot tell you whether the restore process stopped.
- **Diagnostics** — Option 5 shows logs. Review them for serial numbers, ECIDs (device identifiers), paths and account details before sharing. Filtering is best effort. Option 0 exits.

</details>

[License](LICENSE) · Firmware and third-party tools remain subject to their own terms.
