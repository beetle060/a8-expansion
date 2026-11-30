#!/bin/bash
# Undo the A8 Expansion Pack: restores startemu.sh and
# start_hatari.sh from the last backup. Atari800 and Altirra stay installed
# (remove with: apt remove atari800 / rm -r /opt/AltirraSDL /usr/local/bin/altirra)
SYS=/h/.system
if [ "$EUID" -ne 0 ]; then echo "Please run with sudo."; exit 1; fi
BK=$(cat "$SYS/.ext-last-backup" 2>/dev/null)
if [ -z "$BK" ] || [ ! -d "$BK" ]; then echo "No backup found."; exit 1; fi
echo "Restoring from $BK"
for f in startemu.sh start_hatari.sh; do
	[ -f "$BK/$f" ] && cp -a "$BK/$f" "$SYS/$f"
done
rm -f "$SYS/start_atari800.sh" "$SYS/start_altirra.sh" /usr/local/bin/emu-switch /usr/local/bin/beepi-switch
for p in ste tt falcon; do rm -f "$SYS/hatari/$p.cfg"; done
for e in atari800 altirra; do
	if [ -f "$SYS/flags/$e" ]; then rm -f "$SYS/flags/$e"; if [ -f "$SYS/start_jit.sh" ]; then : > "$SYS/flags/jit"; else : > "$SYS/flags/std"; fi; fi
done
[ -f "$SYS/flags/hatari" ] && : > "$SYS/flags/hatari"
[ -f /h/.system/autostart.orig ] && cp /h/.system/autostart.orig /h/.system/autostart
rm -f /etc/X11/xorg.conf.d/99-zz-beepi-noflip.conf
rm -f "$SYS/.ext-last-backup" "$SYS/.ext-version"
echo "Done. Restart with: sudo reboot"
