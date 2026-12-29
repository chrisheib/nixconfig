# Scan the whole feeder into one PDF, keep it locally and copy it to paperless.
# Wrapped by modules/brother-scanner.nix, which provides the shebang and PATH.

local_dir="$HOME/Documents/scan"
remote_host="minischiff"
remote_dir="/home/schiff/docker/paperless/consume"
# Pages with a smaller share of dark pixels than this are considered blank.
blank_threshold="0.0005"

notify() {
  echo "$1: $2"
  notify-send --app-name=quickscan --icon=scanner "$1" "$2" || true
}

fail() {
  notify "Quickscan failed" "$1" >&2
  exit 1
}

exec 9>"${XDG_RUNTIME_DIR:-/tmp}/quickscan.lock"
flock --nonblock 9 || fail "A scan is already running."

work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT

device=$(scanimage --formatted-device-list='%d%n' | grep -m1 '^brother5:') ||
  fail "No Brother scanner found. Is it plugged in and open?"

# Source names differ between models, so ask the driver for the duplex one.
source_name=$(scanimage --device-name="$device" --help |
  sed -n 's/^ *--source //p' |
  sed 's/ \[[^]]*\]$//' |
  tr '|' '\n' |
  grep -i -m1 'duplex') || fail "The scanner reports no duplex source."

notify "Quickscan" "Scanning..."
scanimage --device-name="$device" \
  --source="$source_name" \
  --mode="True Gray" \
  --resolution=300 \
  -x 210 -y 297 \
  --format=jpeg \
  --batch="$work/page%03d.jpg" ||
  fail "Scanning failed. Is there paper in the feeder?"

pages=()
for page in "$work"/page*.jpg; do
  [ -e "$page" ] || continue
  # The border is cut off first, as scan edges often contain shadows.
  ink=$(magick "$page" -shave 3%x3% -threshold 65% -format '%[fx:1-mean]' info:)
  if awk -v ink="$ink" -v min="$blank_threshold" 'BEGIN { exit !(ink >= min) }'; then
    pages+=("$page")
  fi
done
[ "${#pages[@]}" -gt 0 ] || fail "All scanned pages are blank."

mkdir -p "$local_dir"
name="scan_$(date +%Y-%m-%d_%H-%M-%S).pdf"
img2pdf --imgsize 300dpix300dpi --output "$work/$name" "${pages[@]}"
mv "$work/$name" "$local_dir/$name"

# Upload under a temporary name so paperless never reads a half-written file.
ssh_opts=(-o BatchMode=yes -o ConnectTimeout=10)
# The remote paths are meant to be expanded locally.
# shellcheck disable=SC2029
if scp "${ssh_opts[@]}" "$local_dir/$name" "$remote_host:$remote_dir/$name.part" &&
  ssh "${ssh_opts[@]}" "$remote_host" "mv '$remote_dir/$name.part' '$remote_dir/$name'"; then
  notify "Quickscan done" "$name (${#pages[@]} pages) sent to paperless."
else
  fail "Upload to $remote_host failed. The scan is saved in $local_dir/$name"
fi
