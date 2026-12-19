#!/usr/bin/env bash
# push-photos.sh: get photos onto the Glass Slipper Gallery tablet.
#
# For each photo it is given, it:
#   1. converts it to JPEG (HEIC/HEIF from iPhones included),
#   2. turns it the right way up (bakes in the EXIF rotation),
#   3. shrinks it so the longest side is at most 1280 px (the tablet's screen),
#   4. copies it to /home/phablet/Pictures/Frame on the tablet with adb.
#
# Made to run in WSL on Windows. It uses the Windows adb.exe through WSL
# interop when it can (Windows already sees the tablet over USB, so no usbipd
# is needed) and falls back to Linux adb. It also works over Wi-Fi with
# --connect.
#
# Needs: ImageMagick with HEIC support. On Ubuntu/WSL:
#   sudo apt install imagemagick libheif-plugin-libde265
# and Android platform-tools (adb) on Windows or Linux.
#
# Run with --help for options.

set -euo pipefail

DEST_DIR="/home/phablet/Pictures/Frame"
MAX_SIDE=1280
QUALITY=85
SERIAL=""
CONNECT=""
OUT_DIR=""
FORCE=0
DRY_RUN=0
ADB_OVERRIDE="${ADB:-}"   # ADB=/path/to/adb in the environment
ADB=()

usage() {
  cat <<'EOF'
Usage: push-photos.sh [options] PATH...

PATH can be photo files or folders (folders are searched recursively).
Photos already on the tablet (same file name) are skipped.

Options:
  -c, --connect IP[:PORT]  Connect to the tablet over Wi-Fi first (port 5555 by default).
  -s, --serial SERIAL      Use this adb device when more than one is connected.
  -o, --out DIR            Only convert, into DIR. Don't touch the tablet.
  -m, --max-side N         Longest side in pixels (default 1280).
  -q, --quality N          JPEG quality, 1-100 (default 85).
  -f, --force              Push even if a photo with the same name is already on the tablet.
  -n, --dry-run            Show what would be converted and pushed, and change nothing.
  -h, --help               Show this help.

Environment:
  ADB=/path/to/adb         Use this adb instead of looking for one.

Examples:
  ./scripts/push-photos.sh ~/Pictures/christmas
  ./scripts/push-photos.sh /mnt/c/Users/me/Pictures/iCloud\ Photos/IMG_1234.HEIC
  ./scripts/push-photos.sh --connect 192.168.1.50 ~/Pictures/new
EOF
}

die()  { echo "push-photos: $*" >&2; exit 1; }
info() { echo "==> $*"; }
warn() { echo "push-photos: warning: $*" >&2; }

# ---- arguments --------------------------------------------------------------

PATHS=()
while [[ $# -gt 0 ]]; do
  case "$1" in
    -c|--connect)  CONNECT="${2:?--connect needs an address}"; shift 2 ;;
    -s|--serial)   SERIAL="${2:?--serial needs a value}"; shift 2 ;;
    -o|--out)      OUT_DIR="${2:?--out needs a folder}"; shift 2 ;;
    -m|--max-side) MAX_SIDE="${2:?--max-side needs a number}"; shift 2 ;;
    -q|--quality)  QUALITY="${2:?--quality needs a number}"; shift 2 ;;
    -f|--force)    FORCE=1; shift ;;
    -n|--dry-run)  DRY_RUN=1; shift ;;
    -h|--help)     usage; exit 0 ;;
    --)            shift; PATHS+=("$@"); break ;;
    -*)            die "unknown option: $1 (see --help)" ;;
    *)             PATHS+=("$1"); shift ;;
  esac
done

[[ ${#PATHS[@]} -gt 0 ]] || { usage >&2; exit 1; }
[[ "$MAX_SIDE" =~ ^[0-9]+$ ]] || die "--max-side must be a number"
[[ "$QUALITY" =~ ^[0-9]+$ && "$QUALITY" -ge 1 && "$QUALITY" -le 100 ]] || die "--quality must be 1-100"
if [[ -n "$CONNECT" && "$CONNECT" != *:* ]]; then CONNECT="$CONNECT:5555"; fi

# ---- ImageMagick ------------------------------------------------------------

if command -v magick >/dev/null 2>&1; then
  IM=(magick)
elif command -v convert >/dev/null 2>&1; then
  IM=(convert)
else
  die "ImageMagick isn't installed. In WSL: sudo apt install imagemagick libheif-plugin-libde265"
fi

HEIC_OK=0
if "${IM[@]}" -list format 2>/dev/null | grep -qE '^ *HEIC'; then HEIC_OK=1; fi

# ---- collect photos ---------------------------------------------------------

is_photo() {
  case "${1,,}" in
    *.jpg|*.jpeg|*.png|*.heic|*.heif|*.webp|*.bmp|*.gif|*.tif|*.tiff) return 0 ;;
    *) return 1 ;;
  esac
}

SOURCES=()
for p in "${PATHS[@]}"; do
  if [[ -d "$p" ]]; then
    while IFS= read -r -d '' f; do
      is_photo "$f" && SOURCES+=("$f")
    done < <(find "$p" -type f -print0 | sort -z)
  elif [[ -f "$p" ]]; then
    if is_photo "$p"; then SOURCES+=("$p"); else warn "not a photo, skipping: $p"; fi
  else
    warn "not found, skipping: $p"
  fi
done

[[ ${#SOURCES[@]} -gt 0 ]] || die "no photos found"
info "Found ${#SOURCES[@]} photo(s)"

# ---- adb --------------------------------------------------------------------

# Lists devices in the "device" state for the given adb.
adb_devices() { "$@" devices 2>/dev/null | tr -d '\r' | awk 'NR>1 && $2=="device" {print $1}'; }

USING_WINDOWS_ADB=0

find_adb() {
  local candidates=() c
  if [[ -n "$ADB_OVERRIDE" ]]; then candidates+=("$ADB_OVERRIDE"); fi
  # Windows adb.exe through WSL interop first: Windows already sees USB devices.
  if command -v adb.exe >/dev/null 2>&1; then candidates+=("$(command -v adb.exe)"); fi
  for c in /mnt/c/platform-tools/adb.exe \
           "/mnt/c/Program Files/platform-tools/adb.exe" \
           /mnt/c/Android/platform-tools/adb.exe \
           /mnt/c/Users/*/platform-tools/adb.exe \
           /mnt/c/Users/*/Downloads/platform-tools/adb.exe \
           /mnt/c/Users/*/AppData/Local/Android/Sdk/platform-tools/adb.exe; do
    [[ -x "$c" ]] && candidates+=("$c")
  done
  if command -v adb >/dev/null 2>&1; then candidates+=("$(command -v adb)"); fi
  [[ ${#candidates[@]} -gt 0 ]] || die "no adb found. Install Android platform-tools on Windows and add it to PATH, or set ADB=/path/to/adb.exe"

  # With --connect, connect with the first adb and use it.
  if [[ -n "$CONNECT" ]]; then
    ADB=("${candidates[0]}")
    info "Connecting to $CONNECT over Wi-Fi with ${ADB[0]}"
    local out
    out="$("${ADB[@]}" connect "$CONNECT" 2>&1 | tr -d '\r')" || true
    echo "$out"
    grep -q "connected to" <<<"$out" || die "couldn't connect to $CONNECT over Wi-Fi. Is the tablet on the same network with adb over Wi-Fi turned on?"
    SERIAL="$CONNECT"
    return
  fi

  # Otherwise use the first adb that sees a device (the wanted one, if --serial).
  for c in "${candidates[@]}"; do
    local devs
    devs="$(adb_devices "$c" || true)"
    if [[ -n "$SERIAL" ]]; then
      grep -qxF "$SERIAL" <<<"$devs" && { ADB=("$c"); return; }
    elif [[ -n "$devs" ]]; then
      ADB=("$c"); return
    fi
  done
  die "no tablet found by adb (tried: ${candidates[*]}).
  Check: the tablet is on and plugged in, Developer mode is on (Settings > About on Ubuntu Touch),
  and 'adb.exe devices' in PowerShell lists it. For Wi-Fi, use --connect IP."
}

if [[ -z "$OUT_DIR" ]]; then
  find_adb
  [[ "${ADB[0]}" == *.exe ]] && USING_WINDOWS_ADB=1
  if [[ -n "$SERIAL" ]]; then
    ADB+=(-s "$SERIAL")
  elif [[ $(adb_devices "${ADB[@]}" | wc -l) -gt 1 ]]; then
    die "more than one device is connected; pick one with --serial:
$(adb_devices "${ADB[@]}")"
  fi
  info "Using $([[ $USING_WINDOWS_ADB == 1 ]] && echo 'Windows' || echo 'Linux') adb: ${ADB[*]}"
  "${ADB[@]}" get-state >/dev/null 2>&1 || die "the tablet isn't ready for adb (unauthorized or offline?)"
fi

# Runs a shell command on the tablet.
tablet() { "${ADB[@]}" shell "$@" | tr -d '\r'; }

# ---- work folder ------------------------------------------------------------

# Windows adb.exe needs Windows paths, and reads Windows folders fastest, so
# stage converted files in the Windows temp folder when using it.
make_workdir() {
  if [[ -n "$OUT_DIR" ]]; then
    mkdir -p "$OUT_DIR"; WORK="$(cd "$OUT_DIR" && pwd)"; KEEP_WORK=1; return
  fi
  KEEP_WORK=0
  if [[ $USING_WINDOWS_ADB == 1 ]]; then
    local wintemp
    # cd away from the Linux folder so cmd.exe doesn't warn about a UNC path.
    wintemp="$( (cd /mnt/c 2>/dev/null || true; cmd.exe /c 'echo %TEMP%' 2>/dev/null) | tr -d '\r')" || true
    if [[ -n "$wintemp" ]] && wintemp="$(wslpath -u "$wintemp" 2>/dev/null)" && [[ -d "$wintemp" ]]; then
      WORK="$(mktemp -d "$wintemp/push-photos.XXXXXX")"; return
    fi
  fi
  WORK="$(mktemp -d)"
}

# Path as the chosen adb wants it.
adb_path() {
  if [[ $USING_WINDOWS_ADB == 1 ]]; then wslpath -w "$1"; else echo "$1"; fi
}

# ---- what's already on the tablet -------------------------------------------

declare -A ON_TABLET=()
if [[ -z "$OUT_DIR" ]]; then
  if [[ $DRY_RUN == 0 ]]; then tablet mkdir -p "$DEST_DIR" >/dev/null; fi
  while IFS= read -r name; do
    [[ -n "$name" ]] && ON_TABLET["$name"]=1
  done < <(tablet ls -1 "$DEST_DIR" 2>/dev/null || true)
  info "${#ON_TABLET[@]} photo(s) already on the tablet in $DEST_DIR"
fi

# ---- plan names -------------------------------------------------------------

# Target name: same base name, .jpg. Two sources with the same base name
# (IMG_0001.HEIC in two folders) get -2, -3 ... added.
declare -A TAKEN=()
TODO_SRC=(); TODO_NAME=()
skipped=0
for src in "${SOURCES[@]}"; do
  base="$(basename "$src")"; base="${base%.*}"
  name="$base.jpg"; n=2
  while [[ -n "${TAKEN[$name]:-}" ]]; do name="$base-$n.jpg"; n=$((n+1)); done
  TAKEN["$name"]=1
  if [[ $FORCE == 0 && -n "${ON_TABLET[$name]:-}" ]]; then
    skipped=$((skipped+1)); continue
  fi
  TODO_SRC+=("$src"); TODO_NAME+=("$name")
done

if [[ $skipped -gt 0 ]]; then info "Skipping $skipped photo(s) already on the tablet (use --force to replace them)"; fi
if [[ ${#TODO_SRC[@]} -eq 0 ]]; then info "Nothing new to push."; exit 0; fi

if [[ $DRY_RUN == 1 ]]; then
  info "Dry run: would convert and push ${#TODO_SRC[@]} photo(s):"
  for i in "${!TODO_SRC[@]}"; do echo "  ${TODO_SRC[$i]}  ->  ${TODO_NAME[$i]}"; done
  exit 0
fi

# ---- convert ----------------------------------------------------------------

make_workdir
cleanup() { if [[ ${KEEP_WORK:-1} == 0 && -n "${WORK:-}" ]]; then rm -rf "$WORK"; fi; }
trap cleanup EXIT

info "Converting ${#TODO_SRC[@]} photo(s) (longest side ${MAX_SIDE}px, quality $QUALITY)"
CONVERTED=(); failed=0
for i in "${!TODO_SRC[@]}"; do
  src="${TODO_SRC[$i]}"; out="$WORK/${TODO_NAME[$i]}"
  case "${src,,}" in
    *.heic|*.heif)
      if [[ $HEIC_OK == 0 ]]; then
        warn "can't read HEIC: ImageMagick has no HEIC support. Run: sudo apt install imagemagick libheif-plugin-libde265"
        failed=$((failed+1)); continue
      fi
      # libheif already applies the HEIC rotation when decoding, so don't
      # rotate again from EXIF. Reset the tag so nothing else rotates it.
      orient=(-orient TopLeft) ;;
    *) orient=(-auto-orient) ;;
  esac
  # [0] takes the first frame of GIFs and multi-image files.
  if "${IM[@]}" "${src}[0]" "${orient[@]}" -resize "${MAX_SIDE}x${MAX_SIDE}>" \
       -colorspace sRGB -strip -quality "$QUALITY" "$out" 2>"$WORK/.err"; then
    CONVERTED+=("$out")
    printf '  [%d/%d] %s\n' "$((i+1))" "${#TODO_SRC[@]}" "${TODO_NAME[$i]}"
  else
    warn "couldn't convert $src: $(head -c 300 "$WORK/.err")"
    if [[ "${src,,}" == *.hei[cf] ]] && grep -qi "no decoding plugin\|unsupported\|decoder" "$WORK/.err"; then
      warn "HEIC needs the HEVC decoder: sudo apt install libheif-plugin-libde265"
    fi
    rm -f "$out"; failed=$((failed+1))
  fi
done
rm -f "$WORK/.err"

if [[ -n "$OUT_DIR" ]]; then
  info "Done: ${#CONVERTED[@]} photo(s) in $WORK, $failed failed."
  exit $(( failed > 0 ))
fi

# ---- push -------------------------------------------------------------------

pushed=0
if [[ ${#CONVERTED[@]} -gt 0 ]]; then
  info "Pushing ${#CONVERTED[@]} photo(s) to $DEST_DIR"
  # In batches, to stay under the Windows command-line length limit.
  batch=()
  for f in "${CONVERTED[@]}"; do
    batch+=("$(adb_path "$f")")
    if [[ ${#batch[@]} -ge 40 ]]; then
      "${ADB[@]}" push "${batch[@]}" "$DEST_DIR/" | tr -d '\r' | tail -1
      pushed=$((pushed+${#batch[@]})); batch=()
    fi
  done
  if [[ ${#batch[@]} -gt 0 ]]; then
    "${ADB[@]}" push "${batch[@]}" "$DEST_DIR/" | tr -d '\r' | tail -1
    pushed=$((pushed+${#batch[@]}))
  fi
fi

# Check every photo arrived.
declare -A NOW=()
while IFS= read -r name; do [[ -n "$name" ]] && NOW["$name"]=1; done < <(tablet ls -1 "$DEST_DIR" 2>/dev/null || true)
missing=0
for f in "${CONVERTED[@]}"; do
  name="$(basename "$f")"
  if [[ -z "${NOW[$name]:-}" ]]; then warn "not on the tablet after the push: $name"; missing=$((missing+1)); fi
done
pushed=$((pushed-missing)); failed=$((failed+missing))

info "Done: pushed $pushed, skipped $skipped, failed $failed. The tablet now has ${#NOW[@]} photo(s)."
if [[ $pushed -gt 0 ]]; then info "The frame adds new photos once it has shown the current ones."; fi
exit $(( failed > 0 ))
