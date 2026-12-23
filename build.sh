#!/usr/bin/env bash
# Builds the five apps from what's on GitHub, for any PC of the last ten years, and packs them for
# waycollection-bin. Nothing of whoever builds it is in them: they're built in /var/tmp, and paths
# inside them are cut off.
#
#   ./build.sh VERSION
set -euo pipefail
version=$1 here=$(cd "$(dirname "$0")" && pwd) work=/var/tmp/waycollection-build
mkdir -p "$work"; cd "$work"
for app in waykit Wayplorer Wayemail Wayview Waydrop Wayplayer; do
    if [ -d "$app" ]; then git -C "$app" fetch -q --depth 1 origin main && git -C "$app" reset -q --hard FETCH_HEAD
    else git clone -q --depth 1 "https://github.com/waycollection/$app.git"; fi
done
cut="-ffile-prefix-map=$HOME=/build -ffile-prefix-map=$work=/build"
export RUSTFLAGS="-C link-arg=-fuse-ld=mold -C target-cpu=x86-64-v2 --remap-path-prefix=$HOME=/build --remap-path-prefix=$work=/build"
export CFLAGS="-O2 -march=x86-64-v2 $cut" CXXFLAGS="-O2 -march=x86-64-v2 $cut" CARGO_TARGET_DIR=$work/target CARGO_INCREMENTAL=0 RUSTC_WRAPPER=
build() { (cd "$1" && nice -n 10 cargo build --release --locked -p "$2" -j "${JOBS:-6}"); }
build Wayplayer wayplayer; build Wayview wayview; build Waydrop waydrop; build Wayplorer wayplorer; build Wayemail wayemail

tree=$work/tree/waycollection-$version; rm -rf "$work/tree"; mkdir -p "$tree"
put() { install -Dm"$1" "$2" "$tree/usr/$3"; }
for app in wayview waydrop wayplayer wayplorer wayemail; do put 755 "target/release/$app" "bin/$app"; done
put 755 "$here/waycollection-defaults" bin/waycollection-defaults
put 644 Wayview/data/wayview.desktop share/applications/wayview.desktop
put 644 Wayview/data/wayview.svg share/icons/hicolor/scalable/apps/wayview.svg
put 644 Wayplayer/data/wayplayer.desktop share/applications/wayplayer.desktop
put 644 Wayplayer/data/wayplayer.svg share/icons/hicolor/scalable/apps/wayplayer.svg
put 644 Waydrop/data/waydrop.desktop share/applications/waydrop.desktop
put 644 Waydrop/data/waydrop.svg share/icons/hicolor/scalable/apps/waydrop.svg
put 644 Wayemail/data/wayemail.desktop share/applications/wayemail.desktop
for size in 64 256 512; do put 644 "Wayemail/assets/icon-$size.png" "share/icons/hicolor/${size}x$size/apps/wayemail.png"; done
put 644 Wayplorer/data/io.github.wayplorer.Wayplorer.desktop share/applications/io.github.wayplorer.Wayplorer.desktop
for name in io.github.wayplorer.Wayplorer org.freedesktop.impl.portal.desktop.wayplorer; do put 644 "Wayplorer/data/$name.service" "share/dbus-1/services/$name.service"; done
put 644 Wayplorer/data/wayplorer.portal share/xdg-desktop-portal/portals/wayplorer.portal
for app in Wayplorer Wayemail Wayview Waydrop Wayplayer waykit; do
    put 644 "$app/LICENSE" "share/licenses/waycollection-bin/$app/LICENSE"
    [ ! -f "$app/NOTICE" ] || put 644 "$app/NOTICE" "share/licenses/waycollection-bin/$app/NOTICE"
    echo "$app $(git -C "$app" rev-parse HEAD)"
done | tee "$work/commits"
put 644 "$work/commits" share/doc/waycollection-bin/commits
if grep -rlaE "$HOME|$(id -un)" "$tree"; then echo "Those have your name or folders in them" >&2; exit 1; fi
tar -C "$work/tree" --owner=0 --group=0 --sort=name -cf - "waycollection-$version" | zstd -q -19 -T0 -f -o "$here/waycollection-$version-x86_64.tar.zst"
sha256sum "$here/waycollection-$version-x86_64.tar.zst"
