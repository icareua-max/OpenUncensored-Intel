#!/bin/sh
# OpenUncensored for Intel Macs (x86_64): install or update.
#
#   curl -fsSL https://raw.githubusercontent.com/icareua-max/OpenUncensored-Intel/main/install.sh | sh
#
# Unofficial Intel build of OpenUncensored Desktop 0.1.81 (MIT): the official app code
# (app.asar from the v0.1.81 release, unchanged) packaged with the official Electron 45.0.0
# x86_64 binaries and the official @openai/codex 0.163.0 x86_64 CLI.
#
# Downloads the latest release from github.com/icareua-max/OpenUncensored-Intel, checks its
# SHA-256 against the one GitHub publishes for the release asset, puts "OpenUncensored.app"
# in /Applications (or ~/Applications when /Applications is not writable), clears the
# download flag (the app is ad-hoc signed, like the official build) and opens it.
set -eu

REPO="icareua-max/OpenUncensored-Intel"
APP="OpenUncensored.app"

say() { printf '%s\n' "$*"; }
die() { say "Error: $*" >&2; exit 1; }

[ "$(uname -s)" = "Darwin" ] || die "this script installs the Mac app."
if [ "$(uname -m)" != "x86_64" ]; then
  die "this build is for Intel Macs (x86_64). On Apple Silicon use the official installer: curl -fsSL https://openuncensored.com/install.sh | sh"
fi
command -v curl >/dev/null 2>&1 || die "this needs curl."

say "Finding the latest OpenUncensored Intel release..."
release=$(curl -fsSL -H "Accept: application/vnd.github+json" "https://api.github.com/repos/$REPO/releases/latest") \
  || die "could not reach GitHub."

# JSON is parsed with JavaScript for Automation, which every Mac has.
fields=$(osascript -l JavaScript -e '
function run(argv) {
  const r = JSON.parse(argv[0]);
  const a = (r.assets || []).find((x) => /-mac-x64\.zip$/.test(x.name));
  if (!a) return "";
  return [r.tag_name, a.browser_download_url, (a.digest || "").replace(/^sha256:/, "")].join(" ");
}' "$release") || die "could not read the release."
[ -n "$fields" ] || die "the latest release has no Intel Mac download."
set -- $fields
version=${1%-intel}
url=$2
sha=${3:-}
[ -n "$sha" ] || die "the release lists no checksum for the Intel download."

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
say "Downloading OpenUncensored $version (Intel build)..."
curl -fL --progress-bar -o "$tmp/app.zip" "$url" || die "download failed."
got=$(shasum -a 256 "$tmp/app.zip" | cut -d" " -f1)
[ "$got" = "$sha" ] || die "the download does not match its published checksum. Nothing was installed."
/usr/bin/ditto -x -k "$tmp/app.zip" "$tmp/out" || die "could not unpack the download."
[ -d "$tmp/out/$APP" ] || die "the download has no app in it."

dest="/Applications"
if [ ! -w "$dest" ]; then
  dest="$HOME/Applications"
  mkdir -p "$dest"
fi

if pgrep -f "/$APP/Contents/MacOS/" >/dev/null 2>&1; then
  say "Closing the running copy..."
  osascript -e 'quit app "OpenUncensored"' >/dev/null 2>&1 || true
  sleep 2
fi

# Copy next to the target first, then swap, so a failed copy leaves the old app in place.
staged="$dest/.$APP.new"
rm -rf "$staged"
/usr/bin/ditto "$tmp/out/$APP" "$staged" || die "could not copy the app to $dest."
rm -rf "$dest/$APP"
mv "$staged" "$dest/$APP" || die "could not install the app to $dest."
/usr/bin/xattr -dr com.apple.quarantine "$dest/$APP" 2>/dev/null || true

say "Installed OpenUncensored $version (Intel build) in $dest. To update, run this installer again."
open "$dest/$APP"
