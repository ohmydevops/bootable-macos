# Restoring a MacBook Air M4 without a second Mac

**English** · [فارسی](README.fa.md)

## TL;DR

I lost access to my Mac, and my internet kept dropping during the reinstall. With no second Mac around, I downloaded the restore file once and **reinstalled macOS from my Windows laptop running Ubuntu Live** over a USB-C data cable.

## Why I tried Linux

I’d forgotten my login password and had no recovery key. When I couldn’t reset the password, I erased the Mac. The installer gave me no clear download progress. After every interruption, it looked like I was starting over.

[Apple’s restore method](https://support.apple.com/en-us/108900) uses another Mac. I wondered if Linux could send the same file over USB. It worked on my 13-inch M4 Air. I still needed internet for the tools and Apple’s approval, but the 20 GB download was already on disk.

![Illustration of the Ubuntu PC building tools on the left and the connected Mac with a black screen on the right](docs/setup.png)

*Illustration of the setup. Your terminal may look different.*

**Before you start:** If you only forgot your password, [try resetting it first](https://support.apple.com/en-us/102633). **Restoring erases all data.** Back up first. Activation Lock still applies. I used an earlier script. The current [script](mac-restore.sh) has only completed simulated restores.

## 1. Prepare the PC

- Boot a 64-bit Intel or AMD PC from an [Ubuntu USB stick](https://ubuntu.com/tutorials/try-ubuntu-before-you-install). Choose **Try Ubuntu** to leave Windows installed. Connect to Wi-Fi.
- Download Apple’s **IPSW** (the restore file) for your Mac and a build Apple still signs. Open its drive in Ubuntu’s **Files** app.
- Save [mac-restore.sh](https://raw.githubusercontent.com/ohmydevops/bootable-macos/main/mac-restore.sh) in **Downloads**. Review it first. It installs packages and runs tools with administrator access.

<a id="dfu"></a>

## 2. Connect the Mac and enter DFU

Plug both laptops into power. Use MagSafe on the Air. Disconnect other Apple devices. Connect a USB-C data and charging cable directly to the **USB-C port farther from MagSafe** on the 2025 Air. [Other models may use a different port](https://support.apple.com/en-us/120694).

**DFU** lets the PC talk to the Mac before macOS starts. Find the four highlighted keys on the Mac first.

<img src="docs/keyboard.png" width="660" alt="Left Control, left Option and right Shift in yellow. Touch ID at top right in blue.">

1. Hold the blue **Touch ID** button until the Mac turns off (up to 10 seconds). Release it.
2. Tap Touch ID once and release. **Immediately hold all four** keys together for about 10 seconds.
3. Release the three yellow keys. Hold only Touch ID for up to 10 more seconds, then release.

The screen should stay black. If you see the Apple logo or Options, stop. Check the port and [Apple’s key sequence](https://support.apple.com/en-us/108900).

<a id="run"></a>

## 3. Run the script

On the Ubuntu PC, press **Ctrl + Alt + T** to open Terminal and run this command.

```bash
bash ~/Downloads/mac-restore.sh
```

If tools are missing, type `y` to approve installation on the PC. The script tests the terminal, checks the Mac’s USB mode and looks for the IPSW. If it finds several files, choose one by number. If it finds none, enter the full path.

**Pause before erasing.** Make sure only the intended Mac is connected. Review the build and supported models. The script cannot identify the exact Mac automatically. Press Enter to cancel if unsure.

Type `ERASE MAC` to erase and reinstall. Writing may start immediately. If the restore tool asks for a second confirmation, type `YES`.

Keep both laptops powered and connected until the tool finishes and the Mac shows the setup screen. Check the log before retrying a failed restore.

<a id="help"></a>

## More help

<details>
<summary>Troubleshooting signing, terminal output and logs</summary>

- **Apple signing** — Run `bash ~/Downloads/mac-restore.sh network` to test connectivity. Check the clock and network if it fails. A reply does not guarantee signing.
- **Missing output** — Check whether `idevicerestore` is still running before retrying.
- **Diagnostics** — Find the restore log at `~/mac-restore-v9/log/restore.log`. Review it for serial numbers, ECIDs (device identifiers), paths and account details before sharing. Filtering is best effort.

</details>

<details>
<summary>USB IDs and what they mean</summary>

| USB ID | Meaning and next check |
| --- | --- |
| `05ac:1905` | Mac USB networking. The cable carried data, but this was Startup Options in my case. |
| `05ac:f014` | Port DFU, an intermediate mode. Require `Port DFU Mode`. |
| `05ac:1227` | Standard DFU. The script checks this automatically. |
| `05ac:1881` | Debug USB (KIS). Continue only if the script reports `DFU Mode via Debug USB (KIS)`. |
| `05ac:1280–1283` | Recovery. Stop here. The erase flow expects DFU or Port DFU. |

</details>

<details>
<summary>How are the version and download checked?</summary>

The script compares the filename with the version and build inside the IPSW. If the file was renamed, use the internal details. For an optional integrity check, export `MAC_IPSW_SHA256` with a trusted reference digest before launching. Without it, hashing is skipped. Cancel and check the download if the hashes differ.

</details>

<details>
<summary>Tested hardware and software</summary>

| One completed restore | Configuration |
| --- | --- |
| Target | 13-inch MacBook Air, M4 (2025) |
| Host | MSI Katana 15 B13VFK, booted into Try Ubuntu |
| Live image | `ubuntu-25.04-desktop-amd64.iso` |
| Local archive | `UniversalMac_26.6.2_25G83_Restore.ipsw` · 19,772,231,540 bytes |
| Result | macOS 26.6.2 (25G83) installed successfully |
| USB | Direct USB-C data cable. DFU confirmed via Debug USB (KIS) during troubleshooting |

[Ubuntu 25.04 reached end of life](https://lists.ubuntu.com/archives/ubuntu-announce/2026-January/000320.html). Its package repositories may fail. Prefer a supported Ubuntu amd64 live image for a new attempt. Other Ubuntu releases, Mac models and builds have no confirmed restore here. Apple may stop signing an older build.

</details>

<details>
<summary>Run offline tests without a Mac</summary>

From the repository root on Linux, run `bash tests/run.sh`. Requires Bash, Python 3, GNU coreutils and util-linux. The tests use tiny local fixtures and stand-in USB and restore tools.

</details>
