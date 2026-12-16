#!/usr/bin/env bash
# Ubuntu amd64. Only interactive menu option 6 can start a destructive restore.
set -Eeuo pipefail
export LC_ALL=C
unset USBMUXD_SOCKET_ADDRESS
umask 077
USER=${USER:-$(id -un)}
base="$HOME/mac-restore-v9"
prefix="$base/local"
export PATH="$prefix/bin:$prefix/sbin:$PATH"
export PKG_CONFIG_PATH="$prefix/lib/pkgconfig"
export LD_LIBRARY_PATH="$prefix/lib"
export LDFLAGS="-L$prefix/lib -Wl,-rpath,$prefix/lib"
export CPPFLAGS="-I$prefix/include"
export CFLAGS="-O2" CXXFLAGS="-O2"
expected=885503b7f4b06609e9a512f2befd40f59730640a3f1233e3892d60affdd51c95
fail(){ echo "STOP: $*" >&2; exit 1; }
check_platform(){
  [[ $EUID != 0 ]] || fail "Run as the normal live user, without sudo."
  [[ $(uname -m) == x86_64 ]] && grep -q '^ID=ubuntu$' /etc/os-release || fail "Ubuntu amd64 required."
}
usb(){
  command -v lsusb >/dev/null || fail "usbutils missing. Run setup."
  local ids
  ids=$(lsusb | awk 'tolower($6) ~ /^05ac:/ {print tolower($6)}')
  if [[ -z $ids ]]; then echo "No Apple USB device detected."; return 1; fi
  while read -r id; do
    case "$id" in
      05ac:f014) echo "$id Port DFU";;
      05ac:1227) echo "$id DFU";;
      05ac:1881) echo "$id Debug USB (KIS). Step 3 must confirm DFU.";;
      05ac:128[0-3]) echo "$id Recovery";;
      05ac:1905) echo "$id Mac USB / NCM";;
      *) echo "$id Other Apple USB device";;
    esac
  done <<< "$ids"
}
inspect_ipsw(){
  python3 -I - "$1" <<'PYINFO'
import plistlib,sys,zipfile,re
try:
    with zipfile.ZipFile(sys.argv[1]) as z:
        info=z.getinfo("BuildManifest.plist")
        if not 0 < info.file_size <= 64*1024*1024: raise ValueError
        m=plistlib.loads(z.read(info))
        models=m["SupportedProductTypes"]
        if not isinstance(models,list) or not any(x.startswith(("Mac","iMac")) for x in models): raise ValueError
        for key in ("ProductVersion","ProductBuildVersion"):
            v=m[key]
            if not re.fullmatch(r"[a-zA-Z0-9.]{1,32}",v): raise ValueError
            print(key,v)
        print("Models listed:",", ".join(x for x in models if re.fullmatch(r"[A-Za-z0-9,]+",x)))
except Exception:
    sys.exit("Cannot read a supported Mac BuildManifest.plist")
PYINFO
}
hash_file(){
  local path=$1 digest=${MAC_IPSW_SHA256:-} result
  [[ -f $path && -r $path ]] || fail "Provide a readable IPSW path."
  if [[ ${path##*/} == UniversalMac_26.6.2_25G83_Restore.ipsw ]]; then
    digest=$expected
  fi
  [[ $digest =~ ^[a-fA-F0-9]{64}$ ]] || fail "Export MAC_IPSW_SHA256 with a trusted SHA-256 for this build."
  echo "Checking SHA-256. Large files can take several minutes."
  result=$(sha256sum < "$path") || fail "Read error."
  [[ ${result%% *} == "${digest,,}" ]] || fail "SHA-256 mismatch."
  echo "SHA-256 MATCH"
}
setup(){
  check_platform
  mkdir -p "$base/src" "$base/log" "$prefix"
  echo "Setup installs build dependencies on the running Ubuntu system."
  if grep -q '^VERSION_ID="25.04"' /etc/os-release; then
    echo "Ubuntu 25.04 is unsupported. If apt fails, use Ubuntu 24.04 LTS Live."
  fi
  df -h "$base"
  if [[ ! -f $base/apt.ok ]]; then
    sudo apt-get -o Acquire::Retries=4 update
    sudo apt-get -y -o Acquire::Retries=4 --no-remove install --no-install-recommends \
      ca-certificates git usbutils build-essential pkg-config autoconf automake \
      libtool libtool-bin libreadline-dev libusb-1.0-0-dev libcurl4-openssl-dev \
      libssl-dev libzip-dev zlib1g-dev python3 procps util-linux autoconf-archive
    touch "$base/apt.ok"
  fi
  while read -r name rev; do
    local dir="$base/src/$name" log="$base/log/$name.log"
    if [[ -f $base/$name-$rev.ok ]]; then echo "Already built: $name"; continue; fi
    echo "Preparing $name"
    trap 'rc=$?; trap - ERR; echo "Build or download failed: $name (exit $rc)"; if [[ -s $log ]]; then echo "Build log: $log"; tail -n 25 "$log"; fi; exit "$rc"' ERR
    local url="https://github.com/libimobiledevice/$name.git"
    if [[ ! -d $dir/.git ]]; then git init -q "$dir"; fi
    if ! git -C "$dir" cat-file -e "$rev^{commit}" 2>/dev/null; then
      for attempt in 1 2 3; do
        git -C "$dir" -c http.version=HTTP/1.1 fetch --depth=1 --no-tags "$url" "$rev" && break
        sleep 3
      done
    fi
    git -C "$dir" checkout -q --detach "$rev" || fail "Download failed. Rerun setup."
    [[ $(git -C "$dir" rev-parse HEAD) == "$rev" ]] || fail "Revision mismatch"
    opts=()
    case $name in
      libplist|libimobiledevice) opts+=(--without-cython);;
      libirecovery) opts+=(--without-udev);;
      usbmuxd) opts+=(--without-udev --without-systemd);;
    esac
    (
      trap - ERR
      cd "$dir"
      ./autogen.sh --prefix="$prefix" --libdir="$prefix/lib" "${opts[@]}"
      make -j2
      make install
    ) </dev/null >"$log" 2>&1
    touch "$base/$name-$rev.ok"
    echo "Built: $name"
  done <<'REVISIONS'
libplist 5f87f0618b7f05508f990c366d6b4bb4ef3349c5
libimobiledevice-glue 864943c7ad090ca1d90f49d1cd1321a84e9db617
libusbmuxd 9e277ffea2f43d95e1c39af5a181958547b88592
libirecovery d767ca577ad4bc365570a7ef079c8d9a8ab03baa
libtatsu 5d31f587710e30a1de07f47e6b5e47badef6b450
libimobiledevice 844a88b8acaf531c6b80f8163b7a2f7ebb76b200
usbmuxd 78a75a31a6c016782a7aeb82cc14b331a7adbc83
idevicerestore 1e04e19a4d3832cfadd3aaaefdba1531fa212b27
REVISIONS
  trap - ERR
  "$prefix/bin/idevicerestore" -v
  "$prefix/bin/irecovery" --version
  echo "Setup completed."
}
socket_ok(){
  python3 - <<'PY'
import socket, sys
s=socket.socket(socket.AF_UNIX)
s.settimeout(2)
try: s.connect('/var/run/usbmuxd')
except OSError: sys.exit(1)
finally: s.close()
PY
}
check(){
  check_platform
  local exe="$prefix/bin/irecovery" mode
  [[ -x $exe && -x $prefix/bin/idevicerestore ]] || fail "Run setup first."
  "$prefix/bin/idevicerestore" -v
  if ! socket_ok; then
    if pgrep -x usbmuxd >/dev/null; then fail "Existing usbmuxd has no usable socket. No change made."; fi
    local daemon="$prefix/sbin/usbmuxd"
    [[ -x $daemon ]] || daemon="$prefix/bin/usbmuxd"
    [[ -x $daemon ]] || fail "Missing usbmuxd"
    echo "Starting temporary usbmuxd without pairing preflight."
    sudo -v || fail "sudo authentication failed"
    sudo "$daemon" -p -b >/dev/null 2>&1 || { rc=$?; fail "usbmuxd start failed (exit $rc). Check sudo and the USB service."; }
    sleep 2
  fi
  socket_ok || fail "No usbmuxd socket."
  echo "usbmuxd socket reachable. Restore-mode communication is still untested."
  usb || fail "No Apple device."
  [[ $(lsusb | awk 'tolower($6) ~ /^05ac:(1227|f014|1881|128[0-3])$/ {n++} END{print n+0}') == 1 ]] || fail "Expected one DFU or Recovery device."
  sudo -v || fail "sudo authentication failed"
  mode=$(sudo timeout 15 "$exe" -m 2>/dev/null) || { rc=$?; fail "irecovery -m failed (exit $rc, 124 means timeout)."; }
  case "$mode" in
    "Port DFU Mode"|"DFU Mode"|"DFU Mode via Debug USB (KIS)"|"Recovery Mode") echo "irecovery: $mode";;
    *) fail "Unexpected response withheld for privacy.";;
  esac
  detected_mode="$mode"
  echo "Connection check complete."
}
find_ipsw(){
  local path dir pick=1
  local -a paths=() roots=()
  for dir in "$HOME/Desktop" "$HOME/Downloads" "/media/$USER" "/run/media/$USER" /mnt; do
    if [[ -d $dir ]]; then roots+=("$dir"); fi
  done
  echo "Looking for Mac IPSW files on Desktop, in Downloads and on mounted drives..."
  if (( ${#roots[@]} )); then
    while IFS= read -r -d '' path; do
      paths+=("$path")
      printf '%d) %q\n' "${#paths[@]}" "$path"
    done < <(find "${roots[@]}" -type f -iname 'UniversalMac*_Restore.ipsw' -readable -print0 2>/dev/null)
  fi
  if (( ! ${#paths[@]} )); then
    echo "Open your drive in Files, then retry 4. Or enter the full IPSW path."
    echo "Path (Enter to cancel):"
    read -r path || return 1
    [[ -n $path ]] || return 1
  else
    if (( ${#paths[@]} > 1 )); then
      echo "Choose file number:"
      read -r pick || return 1
      [[ $pick =~ ^[1-9][0-9]{0,5}$ ]] && (( pick <= ${#paths[@]} )) || fail "Invalid choice."
    fi
    path=${paths[pick-1]}
  fi
  path=$(realpath -e -- "$path") || fail "Invalid file path."
  [[ -f $path && -r $path && $path == *.ipsw && $path != *[[:cntrl:]]* ]] || fail "Expected a readable .ipsw file."
  file_stamp=$(stat -Lc '%d:%i:%s:%y:%z' -- "$path")
  inspect_ipsw "$path" || fail "Invalid Mac IPSW."
  echo "Check model compatibility and signing before erase."
  if [[ ${1:-} == restore ]]; then hash_file "$path"; fi
  verified_ipsw="$path"
  printf 'Selected file: %s\n' "$path"
  echo "Keep the drive connected."
}
clean_log(){
  sed -u -E 's#(https?://)[^/@ ]+@#\1[hidden]@#g; s/(ECID|UDID|serial([ _-]?number)?|SRNM|iSerial|password|token)[[:space:]:=]+[^[:space:]]+/[hidden]/Ig; s/[a-fA-F0-9]{12,}/[hidden]/g; s/([[:alnum:]]{10,})-[[:alnum:]]{12,}/[hidden]/g'
}
run_step(){
  local step=$1 file rc
  mkdir -p "$base/log" || return 1
  file="$base/log/step-$step.log"
  {
    echo "Step $step | $(date -u '+%F %T UTC') | $(uname -m)"
    if [[ -r /etc/os-release ]]; then grep '^PRETTY_NAME=' /etc/os-release; fi
    df -h "$base" | awk 'NR==2 {print "Available space: " $4}'
  } >"$file"
  bash "$0" "$step" 2>&1 | clean_log | tee -a "$file"
  local -a codes=("${PIPESTATUS[@]}")
  rc=${codes[0]}
  if (( codes[1] || codes[2] )); then echo "Log write failed."; return 1; fi
  echo "Exit code: $rc" >>"$file"
  if (( rc != 0 )); then
    echo "========== PHOTO: STEP $step FAILED =========="
    head -n 3 "$file"
    tail -n +4 "$file" | tail -n 13
    echo "Full step log: $file"
    echo "==========================================="
    read -r -p "Take a photo now. Press Enter for menu. " ignored || true
  fi
  return "$rc"
}
# Restore is intentionally outside the logging pipeline. The upstream tool
# needs interactive stdin AND stdout for its own confirmation prompt.
single_target(){
  local ids
  ids=$(lsusb | awk 'tolower($6) ~ /^05ac:/ {print tolower($6)}')
  case "$ids" in
    05ac:f014|05ac:1227|05ac:1881) target_id="$ids";;
    *) fail "Connect only the intended Mac in Port DFU or DFU. Remove other Apple USB devices.";;
  esac
}
# Preserve the terminal for interactive prompts. No awk in the live data path.
filter_restore(){
  sed -u -E '/(ECID|UDID|serial|SRNM|iSerial|UniqueChipID|UniqueDeviceID|IMEI|ChipNonce|ApNonce|ApChipID|SNUM|password|token)/Id; s/[a-fA-F0-9]{12,}/[hidden]/g; s/[[:alnum:]]{10,}-[[:alnum:]]{12,}/[hidden]/g'
}
test_console(){
  local preview
  preview=$(SHELL=/bin/bash timeout 8 script -qefc 'test -t 0 && test -t 1 && printf "ECID: dummy\nOUTPUT_OK\n"' /dev/null </dev/null 2>&1 |
    filter_restore | tee --output-error=warn /dev/null | tr -d '\r') || fail "Terminal self-test failed. No restore started."
  [[ $preview == OUTPUT_OK ]] || fail "Output test failed. No restore started."
  echo "Terminal and privacy filter: OK"
}
no_other_restore(){
  local r
  if pgrep -x idevicerestore >/dev/null; then fail "Another restore process exists. Do not retry."
  else r=$?; fi
  [[ $r == 1 ]] || fail "Unable to check running processes."
}
restore_mac(){
  local verified_ipsw='' detected_mode='' target_id='' before reply rc
  [[ -t 0 && -t 1 ]] || fail "Use an interactive Ubuntu terminal."
  check_platform
  command -v script >/dev/null || fail "Run step 2 first."
  mkdir -p "$base/log"
  exec 9>"$base/restore.lock"
  flock -n 9 || fail "Restore menu already open."
  no_other_restore
  test_console
  echo "6 - FULL ERASE of the connected Mac. Disconnect every other Apple device."
  echo "Use AC power and a stable internet connection. Do not disconnect during restore."
  single_target
  before=$target_id
  [[ -x $prefix/bin/idevicerestore ]] || fail "Run step 2 first."
  find_ipsw restore || fail "No IPSW selected."
  check
  single_target
  [[ $before == "$target_id" ]] || fail "USB mode changed. Check the target."
  case "$target_id/$detected_mode" in
    "05ac:f014/Port DFU Mode"|"05ac:1227/DFU Mode"|"05ac:1881/DFU Mode via Debug USB (KIS)") ;;
    *) fail "USB and irecovery modes disagree.";;
  esac
  echo "Target: one Apple USB device ($target_id, $detected_mode)."
  echo "USB mode alone cannot identify the model. Confirm the only device is the intended Mac."
  echo "This will ERASE the Mac. Firmware writing may start immediately."
  printf 'Command: sudo %q --logfile=NONE --erase %q\n' "$prefix/bin/idevicerestore" "$verified_ipsw"
  read -r -p "Type ERASE MAC to proceed. Anything else cancels: " reply || return 1
  [[ $reply == 'ERASE MAC' ]] || { echo "Cancelled."; return 0; }
  single_target
  [[ $before == "$target_id" && -r $verified_ipsw ]] || fail "Device or file unavailable."
  [[ $(stat -Lc '%d:%i:%s:%y:%z' -- "$verified_ipsw") == "$file_stamp" ]] || fail "IPSW changed."
  no_other_restore
  socket_ok || fail "usbmuxd disconnected."
  mkdir -p "$base/log"
  local summary="$base/log/step-6.log"
  echo "Restore attempt $(date -u)" > "$summary"
  echo "If prompted, type YES only to confirm erase. Do not unplug either device."
  # util-linux script keeps a terminal for the upstream prompts while filtering
  # identifiers before display. No terminal recording is saved.
  export M4_TOOL="$prefix/bin/idevicerestore" M4_IPSW="$verified_ipsw"
  export SHELL=/bin/bash
  set +e
  script -qefc 'exec sudo "$M4_TOOL" --logfile=NONE --erase "$M4_IPSW"' /dev/null 2>&1 |
    filter_restore | tee --output-error=warn -a "$summary"
  local -a status=("${PIPESTATUS[@]}")
  set -e
  rc=${status[0]}
  echo "Exit: $rc, filter: ${status[1]}, log: ${status[2]}" >> "$summary" || true
  if (( rc || status[1] || status[2] )); then
    tail -n 8 "$summary" || true
    echo "Tool exit $rc / filter ${status[1]} / log ${status[2]}. Do not retry automatically."
    echo "See option 5, log 6. Check the Mac screen first."
    return 1
  fi
  echo "Exit 0. Check for DONE and the Mac setup screen before disconnecting."
}
network_test(){
  command -v python3 >/dev/null || fail "python3 missing"
  timeout 55 python3 -I -u - "${1:-test}" <<'PYNET'
import ssl,socket,datetime,http.client,re,hashlib,os,sys
root="""-----BEGIN CERTIFICATE-----
MIIEuzCCA6OgAwIBAgIBAjANBgkqhkiG9w0BAQUFADBiMQswCQYDVQQGEwJVUzET
MBEGA1UEChMKQXBwbGUgSW5jLjEmMCQGA1UECxMdQXBwbGUgQ2VydGlmaWNhdGlv
biBBdXRob3JpdHkxFjAUBgNVBAMTDUFwcGxlIFJvb3QgQ0EwHhcNMDYwNDI1MjE0
MDM2WhcNMzUwMjA5MjE0MDM2WjBiMQswCQYDVQQGEwJVUzETMBEGA1UEChMKQXBw
bGUgSW5jLjEmMCQGA1UECxMdQXBwbGUgQ2VydGlmaWNhdGlvbiBBdXRob3JpdHkx
FjAUBgNVBAMTDUFwcGxlIFJvb3QgQ0EwggEiMA0GCSqGSIb3DQEBAQUAA4IBDwAw
ggEKAoIBAQDkkakJH5HbHkdQ6wXtXnmELes2oldMVeyLGYne+Uts9QerIjAC6Bg+
+FAJ039BqJj50cpmnCRrEdCju+QbKsMflZ56DKRHi1vUFjczy8QPTc4UadHJGXL1
XQ7Vf1+b8iUDulWPTV0N8WQ1IxVLFVkds5T39pyez1C6wVhQZ48ItCD3y6wsIG9w
tj8BMIy3Q88PnT3zK0koGsj+zrW5DtleHNbLPbU6rfQPDgCSC7EhFi501TwN22IW
q6NxkkdTVcGvL0Gz+PvjcM3mo0xFfh9Ma1CWQYnEdGILEINBhzOKgbEwWOxaBDKM
aLOPHd5lc/9nXmW8Sdh2nzMUZaF3lMktAgMBAAGjggF6MIIBdjAOBgNVHQ8BAf8E
BAMCAQYwDwYDVR0TAQH/BAUwAwEB/zAdBgNVHQ4EFgQUK9BpR5R2Cf70a40uQKb3
R01/CF4wHwYDVR0jBBgwFoAUK9BpR5R2Cf70a40uQKb3R01/CF4wggERBgNVHSAE
ggEIMIIBBDCCAQAGCSqGSIb3Y2QFATCB8jAqBggrBgEFBQcCARYeaHR0cHM6Ly93
d3cuYXBwbGUuY29tL2FwcGxlY2EvMIHDBggrBgEFBQcCAjCBthqBs1JlbGlhbmNl
IG9uIHRoaXMgY2VydGlmaWNhdGUgYnkgYW55IHBhcnR5IGFzc3VtZXMgYWNjZXB0
YW5jZSBvZiB0aGUgdGhlbiBhcHBsaWNhYmxlIHN0YW5kYXJkIHRlcm1zIGFuZCBj
b25kaXRpb25zIG9mIHVzZSwgY2VydGlmaWNhdGUgcG9saWN5IGFuZCBjZXJ0aWZp
Y2F0aW9uIHByYWN0aWNlIHN0YXRlbWVudHMuMA0GCSqGSIb3DQEBBQUAA4IBAQBc
NplMLXi37Yyb3PN3m/J20ncwT8EfhYOFG5k9RzfyqZtAjizUsZAS2L70c5vu0mQP
y3lPNNiiPvl4/2vIB+x9OYOLUyDTOMSxv5pPCmv/K/xZpwUJfBdAVhEedNO3iyM7
R6PVbyTi69G3cN8PReEnyvFteO3ntRcXqNx+IjXKJdXZD9Zr1KIkIxH3oayPc4Fg
xhtbCS+SsvhESPBgOJ4V9T0mZyCKM2r3DYLP3uujL/lTaltkwGMzd/c6ByxW69oP
IQ7aunMZT7XZNn/Bh1XZp5m5MkL72NVxnn6hUrcbvZNCJBIqxw8dtk2cXmPIS4AX
UKqK1drk/NAJBzewdXUh
-----END CERTIFICATE-----"""
if hashlib.sha256(ssl.PEM_cert_to_DER_cert(root)).hexdigest()!="b0b1730ecbc7ff4505142c49f1295e6eda6bcaed7e2c68c5be91b5a11001f024":
    raise SystemExit("Apple root fingerprint mismatch")
if sys.argv[1]=="pem":
    print(root)
    sys.exit(0)
host="gs.apple.com"
print("UTC:",datetime.datetime.now(datetime.timezone.utc).isoformat(timespec="seconds"))
print("Direct TSS test only. No Mac data. No restore.")
if any(os.getenv(k) for k in ("https_proxy","HTTPS_PROXY","ALL_PROXY","all_proxy")):
    print("Proxy environment detected. This direct test ignores it.")
try:
    socket.getaddrinfo(host,443,type=socket.SOCK_STREAM)
    print("DNS: OK")
except socket.gaierror:
    print("DNS failed. Check Wi-Fi or try another network.")
    raise SystemExit(1)
body=b'<?xml version="1.0" encoding="UTF-8"?><plist version="1.0"><dict><key>@HostPlatformInfo</key><string>linux</string></dict></plist>'
def test(name,ctx):
    c=http.client.HTTPSConnection(host,timeout=9,context=ctx)
    try:
        c.request("POST","/TSS/controller?action=2",body,{"User-Agent":"InetURL/1.0","Content-Type":"text/xml; charset=utf-8","Connection":"close"})
        r=c.getresponse()
        m=re.search(rb'\bSTATUS=([0-9-]{1,6})',r.read(4096))
        print(name,"TLS OK, HTTP",r.status,"TSS",m[1].decode() if m else "no status")
        return "reply" if m and r.status==200 else "http"
    except ssl.SSLCertVerificationError as e:
        print(name,"certificate error",e.verify_code,e.verify_message)
        return "trust" if e.verify_code in (19,20,21) else "cert"
    except (OSError,http.client.HTTPException) as e:
        print(name,"failed",type(e).__name__,getattr(e,"errno",None))
        return "network"
    finally: c.close()
a=test("Ubuntu CA:",ssl.create_default_context(cafile="/etc/ssl/certs/ca-certificates.crt"))
b=test("Apple CA:",ssl.create_default_context(cadata=root))
print("Test data is incomplete by design. STATUS 94 is NOT a verdict on this Mac.")
if a=="reply": print("TSS reachable with default trust. Real signing is untested.")
elif a=="trust" and b=="reply": print("TRUST ISSUE: Apple CA works. Use 8 to fix Ubuntu trust.")
elif b=="reply": print("Apple CA reached TSS. Check the first result before restore.")
else: print("No confirmed Apple CA reply. Check time and Wi-Fi, try a hotspot and repeat 7.")
if sys.argv[1]=="probe":
    sys.exit(0 if a=="reply" else 42 if a=="trust" and b=="reply" else 1)
PYNET
}
manage_ca(){
  check_platform
  local ca=/usr/local/share/ca-certificates/mac-restore-apple-root.crt reply rc
  local cert
  command -v update-ca-certificates >/dev/null || fail "Missing ca-certificates. Run step 2."
  cert=$(network_test pem) || fail "Cannot verify Apple root."
  [[ -n $cert && ! -L $ca ]] || fail "Unexpected certificate path or content."
  if [[ $1 == remove ]]; then
    [[ -f $ca ]] || { echo "No certificate installed by this script."; return 0; }
    cmp -s "$ca" <(printf '%s\n' "$cert") || fail "Certificate differs. Not removing it."
    echo "Remove only mac-restore-apple-root.crt from Ubuntu? Type REMOVE or press Enter to cancel."
    read -r reply || return 1
    [[ $reply == REMOVE ]] || { echo "Cancelled."; return 0; }
    sudo rm -- "$ca"
    sudo update-ca-certificates
    echo "Removed the local Apple root file and refreshed Ubuntu trust."
    return 0
  fi
  if network_test probe; then echo "TSS reachable. No change. Next: 1."; return 0
  else rc=$?; fi
  [[ $rc == 42 ]] || fail "No verified trust-only failure. Nothing installed."
  [[ ! -e $ca ]] || fail "Certificate file exists. Nothing overwritten."
  echo "This adds Apple Root CA (2006) to Ubuntu SYSTEM-WIDE trust."
  echo "Use only in Try Ubuntu. Persistent sessions can retain it. Option 9 removes it."
  echo "Type INSTALL to add it or press Enter to cancel."
  read -r reply || return 1
  [[ $reply == INSTALL ]] || { echo "Cancelled."; return 0; }
  printf '%s\n' "$cert" | sudo install -m 0644 -o root -g root /dev/stdin "$ca"
  sudo update-ca-certificates
  echo "Checking Ubuntu trust again..."
  if network_test probe; then echo "Ubuntu TSS TLS OK. Next: 1."
  else fail "TLS test still failed. Do not restore. Option 9 removes the certificate."; fi
}
show_menu(){
  local accent='' danger='' reset=''
  if [[ -t 1 && -z ${NO_COLOR+x} && ${TERM:-dumb} != dumb ]]; then
    accent=$'\033[1;36m'; danger=$'\033[1;31m'; reset=$'\033[0m'
  fi
  cat <<HELP

  ${accent}MAC RESTORE  /  v9 experimental  •  Ubuntu amd64${reset}
  ──────────────────────────────────────────────────
  ${accent}PREPARE${reset}   Work down this list. Stop on any error.
   8   Check Apple signing service / optional CA fix
   1   Identify USB mode
   2   Install dependencies and build tools
   3   Check connection and terminal
   4   Preview local IPSW and supported models

  ${danger}ERASE${reset}     Only after backup and all checks
   6   Verify SHA-256, then ERASE and restore Mac

  ${accent}TOOLS${reset}     5 Logs   7 Network test   9 Remove CA
   0   Exit
HELP
}
menu(){
  local n
  while true; do
    show_menu
    read -r -p "Choose: " n || return 0
    case "$n" in
      0) return 0;;
      6)
        set +e
        ( set -Eeuo pipefail; restore_mac )
        local result=$?
        set -e
        echo "Step 6 exited ($result). No retry. Review the screen first."
        read -r -p "Press Enter to return to menu. " ignored || return 0;;
      5)
        read -r -p "Log for step (1-4, 6-9): " n || return 0
        if [[ $n =~ ^[1-46-9]$ && -f $base/log/step-$n.log ]]; then
          if command -v less >/dev/null; then less "$base/log/step-$n.log"; else more "$base/log/step-$n.log"; fi
        else echo "No log for this step yet."; fi;;
      1|2|3|4|7|8|9)
        if run_step "$n"; then
          case "$n" in
            1) echo "Only for Port DFU, DFU or KIS, continue to 2.";;
            2) echo "Next: 3";;
            3) echo "Only for confirmed DFU (including KIS) or Port DFU, continue to 4.";;
            4) echo "If all checks passed: 6 erases and restores the Mac.";;
            7|8|9) read -r -p "Enter for menu. " ignored || true;;
          esac
        else
          echo "Step $n did not finish. Check the message above before retrying."
        fi;;
      *) echo "Enter a number from 0 to 9.";;
    esac
  done
}
case ${1:-} in
  prep)
    echo "[1/3] Checking USB"
    if command -v lsusb >/dev/null; then
      usb || fail "Check the cable and try again."
    else
      echo "usbutils will be installed during setup."
    fi
    echo "[2/3] Preparing tools"
    trap 'echo "Setup failed. See $base/log/ and retry prep." >&2' ERR
    setup
    trap - ERR
    echo "[3/3] Testing connection"
    check
    ;;
  1|usb) usb;;
  watch) while true; do usb || true; sleep 2; done;;
  hash) hash_file "${2:-}";;
  2|setup) trap 'echo "Setup failed. Check $base/log/ and retry setup." >&2' ERR; setup;;
  3|check) no_other_restore; test_console; check;;
  4|find) find_ipsw;;
  selftest) test_console;;
  7|network) network_test;;
  8) manage_ca add;;
  9) manage_ca remove;;
  ""|menu) menu;;
  -h|--help|help) show_menu;;
  *) show_menu; exit 2;;
esac
