#!/usr/bin/env bash
# Linux, Bash, GNU coreutils, util-linux and Python 3. No root or hardware required.
set -eu
cd "$(dirname "$0")/.."
bash -n mac-restore.sh
python3 -I tests/manifest.py
tmp=$(mktemp -d)
trap 'rm -rf -- "$tmp"' EXIT
cp mac-restore.sh "$tmp/original.sh"
cd "$tmp"
export HOME="$tmp/home" USER=test PATH="$tmp/fake:/usr/bin:/bin"
unset MAC_IPSW_SHA256 PG BASH_ENV
mkdir -p "$HOME/Desktop/My Passport" "$HOME/mac-restore-v9/local/bin" fake
bin="$HOME/mac-restore-v9/local/bin"
f="$HOME/Desktop/My Passport/UniversalMac_mock_Restore.ipsw"
echo fixture > "$f"
export MAC_IPSW_SHA256=$(sha256sum < "$f" | cut -d" " -f1)
printf '#!/bin/bash\ncat >/dev/null\necho ManifestPreview\n' > fake/python3
sed -e '/^setup(){/a\  echo MOCK_SETUP; exit 42' -e '/^check_platform(){/a\  return 0' -e '/^socket_ok(){/a\  return 0' \
  -e 's@"/media/$USER" "/run/media/$USER" /mnt@"$HOME/fixtures"@' original.sh > test.sh
cat >fake/lsusb <<'EOF'
#!/bin/bash
printf "Bus 001 Device 006: ID 05ac:%s Apple test\n" "$USB"
if [[ $USB == multi ]]; then echo "Bus 001 Device 007: ID 05ac:1227 test"; fi
EOF
cat >fake/pgrep <<'EOF'
#!/bin/bash
exit "${PG:-1}"
EOF
cat >fake/sudo <<'EOF'
#!/bin/bash
if [[ $1 == -v ]]; then exit 0; fi
if [[ $1 == timeout && $2 == 15 ]]; then shift 2; fi
case "$1" in
  "$HOME/mac-restore-v9/local/bin/irecovery"|"$HOME/mac-restore-v9/local/bin/idevicerestore") exec "$@" ;;
  *) exit 99 ;;
esac
EOF
cat >"$bin/irecovery" <<'EOF'
#!/bin/bash
[[ $1 == -m ]] || exit 1
case $USB in
f014) echo "Port DFU Mode";;
1881) echo "DFU Mode via Debug USB (KIS)";;
*) echo "DFU Mode";;
esac
EOF
cat >"$bin/idevicerestore" <<'EOF'
#!/bin/bash
[[ $1 == -v ]] && { echo "version test"; exit 0; }
[[ -t 0 && -t 1 && $# == 3 && $1 == --logfile=NONE && $2 == --erase && -r $3 ]] || exit 77
echo "MOCK START"
echo "ECID: example-secret"
echo "Serial: example-secret"
if [[ $USB == f014 ]]; then echo "Unable to send TSS request"; exit 1; fi
echo 'Type YES to proceed'
read -r ans || exit 9
[[ $ans == YES ]] || exit 10
echo DONE
EOF
chmod +x fake/* "$bin"/*
export SHELL=/bin/bash
run_flow(){
  { sleep 0.4; printf '%s\n' "$1"; sleep 0.8; printf 'YES\n'; sleep .4; } | timeout 9 script -qefc 'bash test.sh' /dev/null > "out-$USB" || true
  grep -E 'MOCK START|MOCK_SETUP|STOP:|Terminal and|DFU Mode|exit [0-9]|DONE|Cancelled|TSS request|failed|not found' "out-$USB" || true
  if grep -q example-secret "out-$USB"; then exit 5; fi
}
bash test.sh hash "$f" | grep -q 'SHA-256 MATCH'
if MAC_IPSW_SHA256=$(printf '%064d' 0) bash test.sh hash "$f"; then exit 14; fi
unset MAC_IPSW_SHA256
bash test.sh hash "$f" | grep -q 'SHA-256:'
if bash test.sh 6 >/dev/null; then exit 15; fi
export USB=1881
run_flow 'ERASE MAC'
grep -q DONE "out-$USB" || { cat "out-$USB"; exit 11; }
grep -q DONE "$HOME/mac-restore-v9/log/restore.log"
! grep -q example-secret "$HOME/mac-restore-v9/log/restore.log" || exit 12
USB=f014
run_flow 'ERASE MAC'
grep -q 'Tool exit 1' "out-$USB"
USB=1227
run_flow 'ERASE MAC'
grep -q DONE "out-$USB"
run_flow 'cancel'
grep -q Cancelled "out-$USB"
if grep -q 'MOCK START' "out-$USB"; then exit 6; fi
USB=multi
run_flow 'ERASE MAC'
grep -q 'Connect only' "out-$USB"
grep -q 'MOCK START' "out-$USB" && exit 16
bash test.sh selftest
USB=1881
bash test.sh check > checks
bash test.sh find >> checks
grep -q 'Terminal and privacy filter: OK' checks
grep -q 'DFU Mode via Debug USB (KIS)' checks
grep -q 'ManifestPreview' checks
export PG=0
run_flow 'ERASE MAC'
grep -q 'Another restore process exists' "out-$USB"
if grep -q 'MOCK START' "out-$USB"; then exit 13; fi
unset PG
mv "$bin/irecovery" "$bin/irecovery.disabled"
run_flow 'n'
grep -q Cancelled "out-$USB"
if grep -Eq 'MOCK_SETUP|MOCK START' "out-$USB"; then exit 17; fi
run_flow 'y'
grep -q 'Setup failed' "out-$USB"
if grep -q 'MOCK START' "out-$USB"; then exit 18; fi
echo ALL_TESTS_PASSED
