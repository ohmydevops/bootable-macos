# How I reinstalled macOS without a second Mac

**English** · [فارسی](README.fa.md) · [Türkçe](README.tr.md)

## TL;DR

**I restored my M4 Air over USB-C using Ubuntu and a single 20 GB download.**

I forgot my password and had no recovery key. After I erased my Mac, each connection drop seemed to restart the download. [Apple’s restore method](https://support.apple.com/en-us/108900) required another Mac, so I booted my Windows laptop from an Ubuntu USB stick. I still needed internet for the tools and Apple’s approval.

**Restoring erases everything on your Mac.** If you forgot your password, [try resetting it first](https://support.apple.com/en-us/102633). You may still need your Apple Account to activate the Mac.

## 1. Preparation

You’ll need a desktop or laptop with a 64-bit Intel or AMD processor, internet access and a USB-C cable that supports both charging and data. The restore runs in Ubuntu.

- **Download the Mac restore file.** Choose an `.ipsw` that Apple still signs for your model and save it on a drive Ubuntu can access. On my 13-inch M4 MacBook Air, I used [macOS Tahoe 26.6.2 (25G83) from Apple, 19.8 GB](https://updates.cdn-apple.com/2026SummerFCS/fullrestores/140-75212/A2A24B94-1FC1-45A3-93F7-C51B02AF1F4D/UniversalMac_26.6.2_25G83_Restore.ipsw).
- **Start Ubuntu.** If it’s already installed, sign in. Otherwise start the computer from an [Ubuntu USB stick](https://ubuntu.com/desktop/docs/en/latest/how-to/create-a-bootable-usb-stick/) and choose **Try Ubuntu** to use it without installing it. Connect to the internet.
- In Ubuntu’s **Files** app, open the folder containing the IPSW.

<a id="dfu"></a>

## 2. Connect the Mac and enter DFU mode

Plug both computers into power, disconnect other Apple devices and connect the computers directly over USB-C. On the 2025 Air, use the **USB-C port farther from the magnetic charging port**. [Check the port on other models](https://support.apple.com/en-us/120694).

Put the Mac in **DFU mode** so the computer can reach it before macOS starts. Find the four highlighted keys first.

<img src="docs/keyboard.png" width="660" alt="Left Control, left Option and right Shift in yellow. Touch ID at top right in blue.">

1. Hold the blue power button at the top right until the Mac shuts down, up to 10 seconds. Release it.
2. Tap power once and release. **Immediately hold all four keys together for 10 seconds.**
3. Release the yellow keys. **Keep holding power** for up to 10 more seconds, then release.

**The screen should stay black.** If you see the Apple logo or startup options, check [Apple’s key sequence](https://support.apple.com/en-us/108900) and repeat this step.

<a id="run"></a>

## 3. Start the restore from Ubuntu

I wrote [the restore script](https://raw.githubusercontent.com/ohmydevops/bootable-macos/ae7b1afa5bd949eb1c2a0d9e9e11123743a15cbf/mac-restore.sh) with **Astra 6.3**. Open Terminal with **Ctrl + Alt + T**. Paste **one** of the commands below with **Ctrl + Shift + V**, then press Enter.

**Run directly from GitHub** with `wget` (downloads and runs a temporary copy).

```bash
(
  script=$(mktemp) || exit 1
  trap 'rm -f -- "$script"' EXIT
  wget -O "$script" https://raw.githubusercontent.com/ohmydevops/bootable-macos/ae7b1afa5bd949eb1c2a0d9e9e11123743a15cbf/mac-restore.sh &&
    bash "$script"
)
```

**Run a local copy.** Save [the script](https://raw.githubusercontent.com/ohmydevops/bootable-macos/ae7b1afa5bd949eb1c2a0d9e9e11123743a15cbf/mac-restore.sh) as `mac-restore.sh` in **Downloads** (**Ctrl + S** if you see code). Adjust the path if you saved it elsewhere.

```bash
bash ~/Downloads/mac-restore.sh
```

![The Ubuntu laptop on the left connects directly to the MacBook on the right via USB-C.](docs/setup.png)

- If asked to install tools on Ubuntu, type `y` and press Enter.
- The script checks the connection and finds the installer. If it lists several files, enter the number beside yours. If it finds none, enter the full path.
- **When you see `ERASE MAC`, check the selected file and connected Mac.** Press Enter alone to cancel. To erase the Mac and start the install, type `ERASE MAC` and press Enter. Type `YES` only if prompted again.

Keep power and USB connected until the program finishes and the Mac shows the setup screen. If you see an error, make sure the previous attempt has stopped before running the script again.

<a id="help"></a>

## Common questions

<details>
<summary>How I restored macOS 26.6.2 on my M4 MacBook Air using Ubuntu 25.04</summary>

I booted my MSI Katana 15 from a USB stick, chose **Try Ubuntu** and connected my Mac directly over USB-C. I then ran my script to restore macOS from a local IPSW file.

| Component | What I used |
| --- | --- |
| Mac | 13-inch MacBook Air, M4 (2025) |
| PC | MSI Katana 15 B13VFK |
| Ubuntu Live | `ubuntu-25.04-desktop-amd64.iso` |
| Restore file | `UniversalMac_26.6.2_25G83_Restore.ipsw` · 19,772,231,540 bytes |
| Installed OS | macOS 26.6.2 (build 25G83) |
| USB | Direct USB-C data cable. DFU confirmed via Debug USB (KIS) during troubleshooting |

[Ubuntu 25.04 is no longer supported](https://lists.ubuntu.com/archives/ubuntu-announce/2026-January/000320.html). Choose a supported release for a new attempt. I haven’t tested other models or releases.

</details>

<details>
<summary>What if the restore seems stuck?</summary>

If the error mentions connecting to Apple, check Ubuntu’s clock and internet connection. If the terminal simply goes quiet, leave the cable connected. The restore may still be running.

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
<summary>Run offline tests without a Mac</summary>

From the repository root on Linux, run `bash tests/run.sh`. Requires Bash, Python 3, GNU coreutils and util-linux. The tests use tiny local fixtures and stand-in USB and restore tools.

</details>

## For next time

Once you can sign in again, set up automatic backups with Time Machine. If you use a FileVault recovery key, keep a copy somewhere secure outside your Mac.
