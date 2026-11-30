#!/bin/bash
# BeePi extension installer
#   - startemu with Hatari profiles, Atari800, Altirra, return to ARAnyM
#   - Hatari profiles: ste (4 MB), tt, falcon (generated from the local hatari.cfg)
#   - works with BeePi for RPi 5 (console) and RPi 3/4/400 (X11, JIT)
#   - emu-switch (switch emulator from Linux / via SSH)
#
# Usage:  sudo ./install.sh             everything
#         sudo ./install.sh --no-altirra   without Altirra (no long build)
#
# Originals are saved to /h/.system/backup-ext-<date>/
# Undo:   sudo ./uninstall.sh

set -u
VERSION=$(cat "$(dirname "$0")/VERSION" 2>/dev/null || echo dev)

# Upstream sources are built unmodified at these tested commits.
# Override e.g. with: sudo ATARI800_COMMIT=master ./install.sh
ATARI800_REPO=https://github.com/atari800/atari800.git
ATARI800_COMMIT=${ATARI800_COMMIT:-98cc2dc749867c9c7317a0271ba062a6c797f886}
ALTIRRA_REPO=https://github.com/ilmenit/AltirraSDL.git
ALTIRRA_COMMIT=${ALTIRRA_COMMIT:-1d2cdc8cda9710766d7b9a860fcd8227a6434ec4}

# fetch exactly one commit of a repository into a directory
fetch_commit() {	# repo commit dir
	rm -rf "$3" && mkdir -p "$3" && git -C "$3" init -q &&
	git -C "$3" fetch -q --depth 1 "$1" "$2" && git -C "$3" checkout -q FETCH_HEAD
}
HERE=$(cd "$(dirname "$0")" && pwd)
SYS=/h/.system
WITH_ALTIRRA=1
for a in "$@"; do
	case $a in
		--no-altirra) WITH_ALTIRRA=0 ;;
		*) echo "Unknown option: $a"; exit 1 ;;
	esac
done

say() { echo; echo "=== $*"; }

if [ "$EUID" -ne 0 ]; then echo "Please run with sudo."; exit 1; fi
if [ ! -f "$SYS/startemu.sh" ]; then echo "$SYS/startemu.sh not found - is this a BeePi?"; exit 1; fi

# --- Backup ------------------------------------------------------------------
# Only the first installation saves BeePi's originals. A re-run (update via
# git pull) must not back up our own files, or uninstall would restore those.
PREV=$(cat "$SYS/.ext-last-backup" 2>/dev/null)
if [ -n "$PREV" ] && [ -d "$PREV" ]; then
	say "Update: BeePi's originals are already saved in $PREV"
else
	BK="$SYS/backup-ext-$(date +%Y%m%d-%H%M%S)"
	say "Saving originals to $BK"
	mkdir -p "$BK"
	for f in startemu.sh start_hatari.sh; do
		[ -f "$SYS/$f" ] && cp -a "$SYS/$f" "$BK/"
	done
	echo "$BK" > "$SYS/.ext-last-backup"
fi

# --- Scripts and profiles ----------------------------------------------------
say "Installing startemu, start scripts and Hatari profiles"
install -m 755 "$HERE/files/startemu.sh"       "$SYS/startemu.sh"
install -m 755 "$HERE/files/start_hatari.sh"   "$SYS/start_hatari.sh"
install -m 755 "$HERE/files/start_atari800.sh" "$SYS/start_atari800.sh"
install -m 755 "$HERE/files/start_altirra.sh"  "$SYS/start_altirra.sh"
python3 "$HERE/files/make-hatari-profiles.py" "$SYS/hatari"
install -m 755 "$HERE/files/emu-switch"      /usr/local/bin/emu-switch
rm -f /usr/local/bin/beepi-switch   # old name before 0.9.1
[ -e /usr/bin/startemu ] || ln -s "$SYS/startemu.sh" /usr/bin/startemu

# --- Atari-side switch program ----------------------------------------------
if [ -d /h/Developments/SYS_change/aranym ]; then
	install -m 644 "$HERE"/atari/go-8bit.gfa "$HERE"/atari/go-8bit.lst /h/Developments/SYS_change/aranym/
	install -m 744 "$HERE"/atari/go-8bit.prg /h/Developments/SYS_change/aranym/
	echo "GO-8BIT.PRG -> H:\\Developments\\SYS_change\\aranym\\"
fi

# --- Folder for the user's 8-bit files (visible in ARAnyM as H:\Atari-8.bit) -
A8=/h/Atari-8.bit
mkdir -p "$A8/Games" "$A8/Demos" "$A8/Cartridges" "$A8/System"
[ -f "$A8/README.TXT" ] || install -m 644 "$HERE/atari/README-ATARI-8.BIT.TXT" "$A8/README.TXT"
echo "Folder for your ATRs, XEXs and ROMs: H:\\Atari-8.bit\\"

# --- X11 images (RPi 3/4/400) ------------------------------------------------
# xdotool gives the Altirra window input focus, and page flipping is
# switched off - async flips fail on vc4 and stall SDL programs in fullscreen
if grep -qs app2start /etc/xdg/openbox/autostart; then
	say "X11 tweaks for the Raspberry Pi 3/4/400"
	apt-get install -y xdotool unclutter-xfixes
	# hide the idle mouse pointer: a visible pointer over the picture
	# halves Altirra's frame rate with VSync
	AS=/h/.system/autostart
	if [ -f $AS ] && ! grep -q unclutter $AS; then
		cp -n $AS /h/.system/autostart.orig
		sed -i 's|^app2start$|unclutter --timeout 1 \&\napp2start|' $AS
	fi
	# own file: 99-v3d.conf is regenerated at every boot (rp1_test.sh);
	# sorted after it, so 99-v3d's Driver line remains the first match
	install -m 644 "$HERE/files/99-zz-beepi-noflip.conf" /etc/X11/xorg.conf.d/
fi

# --- Atari800 ----------------------------------------------------------------
say "Atari800"
if command -v atari800 >/dev/null; then
	echo "already installed: $(command -v atari800)"
else
	apt-get update
	if ! apt-get install -y atari800; then
		echo "No package available - building Atari800 from source"
		# SDL 1.2 build: faster on the Pi 4 than SDL2 (no VSync under X11, though)
		apt-get install -y git build-essential autoconf automake libsdl1.2-dev libpng-dev zlib1g-dev libreadline-dev
		fetch_commit "$ATARI800_REPO" "$ATARI800_COMMIT" /tmp/atari800-src &&
		# the git version appends -Werror, which breaks on harmless warnings
		( cd /tmp/atari800-src && sed -i 's/^CFLAGS="\$CFLAGS -Werror"$//' configure.ac &&
		  ./autogen.sh && ./configure --target=default --with-video=sdl --with-sound=sdl --without-opengl &&
		  make -j4 && make install ) ||
		echo "!!! Atari800 build failed - see messages above"
		rm -rf /tmp/atari800-src
	fi
fi
mkdir -p "$SYS/atari800"

# --- AltirraSDL --------------------------------------------------------------
if [ $WITH_ALTIRRA = 1 ]; then
	say "AltirraSDL (build from source - about 1 hour on a Pi 4/400)"
	apt-get install -y git build-essential cmake pkg-config ninja-build \
		libx11-dev libxext-dev libxcursor-dev libxi-dev libxfixes-dev libxrandr-dev \
		libxss-dev libxtst-dev libasound2-dev libpulse-dev libgl-dev libegl-dev \
		libgles-dev libdrm-dev libgbm-dev libudev-dev libxkbcommon-dev
	SRC=/opt/AltirraSDL
	BIN="$SRC/build/linux-release/src/AltirraSDL/AltirraSDL"
	if [ "$(git -C "$SRC" rev-parse HEAD 2>/dev/null)" != "$ALTIRRA_COMMIT" ] || [ ! -x "$BIN" ]; then
		fetch_commit "$ALTIRRA_REPO" "$ALTIRRA_COMMIT" "$SRC"
	else
		echo "AltirraSDL ${ALTIRRA_COMMIT:0:7} is already built - only re-linking the starter"
	fi
	# No MP4 recording (saves a very long FFmpeg/x264 build on the Pi).
	# 32-bit ARM needs libatomic for 64-bit atomics; 3 jobs keep 4 GB RAM safe.
	CMARGS="-DALTIRRA_ENABLE_FFMPEG_RECORDING=OFF"
	case $(uname -m) in armv6l|armv7l) CMARGS="$CMARGS -DCMAKE_CXX_STANDARD_LIBRARIES=-latomic" ;; esac
	if [ -x "$BIN" ] || ( cd "$SRC" && ./build.sh --jobs 3 --cmake "$CMARGS" ); then
		if [ -x "$BIN" ]; then
			printf '#!/bin/bash\nexec "%s" "$@"\n' "$BIN" > /usr/local/bin/altirra
			chmod 755 /usr/local/bin/altirra
			echo "Altirra installed: /usr/local/bin/altirra"
		else
			echo "!!! Build finished but $BIN was not found"
		fi
	else
		echo "!!! Altirra build failed - everything else still works."
		echo "    Please keep the messages above for troubleshooting."
	fi
else
	say "Skipping Altirra (--no-altirra)"
fi


echo "$VERSION" > "$SYS/.ext-version"
say "Done - A8 Expansion Pack $VERSION"
cat <<'T'
Switch emulator (from Linux or via SSH):
  sudo emu-switch hatari ste      Hatari STE 4 MB
  sudo emu-switch hatari tt       Hatari TT030
  sudo emu-switch hatari falcon   Hatari Falcon030
  sudo emu-switch atari800
  sudo emu-switch altirra
  sudo emu-switch home            back to ARAnyM
Quitting Hatari/Atari800/Altirra also returns to ARAnyM.
If you are at the Linux console: sudo startemu
T
