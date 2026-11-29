#!/bin/bash
# startemu - BeePi emulator manager, extended version
#
# Based on startemu.sh by Philippe (BeePi 3). Extended with:
#   - Hatari profiles (content of the "hatari" flag = profile name, e.g. "falcon")
#   - Atari800 and Altirra as additional targets
#   - Return to ARAnyM when a guest emulator (Hatari, Atari800, Altirra)
#     quits without a new target having been chosen
#   - Crash guard: endless quick restarts drop to the Linux console
#
# Flags in /h/.system/flags (exactly one emulator flag is active):
#   std        ARAnyM standard
#   mmu        ARAnyM with MMU   (BeePi for RPi 5)
#   jit        ARAnyM with JIT   (BeePi for RPi 3/4)
#   hatari     Hatari; file content = profile (ste, tt, falcon, ...),
#              empty = hatari.cfg (original behaviour)
#   atari800   Atari800
#   altirra    AltirraSDL
# Control flags: hatari_temp, linux, reboot, shutdown (as in the original)
#
# Emulators without access to /h/.system (Hatari, Altirra) can write
# request files into the root of H: (= /h/):
#   STD, MMU, JIT, LINUX, REBOOT, SHUTDOWN   (original BeePi)
#   HATARI (content = profile), ATARI800, ALTIRRA   (new)
#
# Switching from the Linux side: beepi-switch <target> [profile]

SYS=/h/.system
FLAGS=$SYS/flags
EMUS="std mmu jit hatari atari800 altirra"

# Older BeePi images (RPi 3/4) run the emulators inside X11: the start script
# is copied to /usr/bin/app2start, which the Openbox autostart executes.
if grep -qs app2start /etc/xdg/openbox/autostart; then X11=1; else X11=0; fi

# ARAnyM mode to return to: JIT on RPi 3/4 images, standard on RPi 5
if [ -f "$SYS/start_jit.sh" ]; then HOME_TARGET=jit; else HOME_TARGET=std; fi

run() {
	if [ $X11 = 1 ]; then
		cp "$1" /usr/bin/app2start
		chmod +x /usr/bin/app2start
		startx
	else
		"$1"
	fi
}
QUICK=5          # a run shorter than this (seconds) counts as a crash
MAXQUICK=5       # this many crashes in a row -> Linux console

set_target() {
	for e in $EMUS; do rm -f "$FLAGS/$e"; done
	printf '%s' "$2" > "$FLAGS/$1"
}

current_target() {
	for e in $EMUS; do
		if [ -f "$FLAGS/$e" ]; then echo "$e"; return; fi
	done
	echo $HOME_TARGET
}

clean_name() {
	tr -dc 'a-zA-Z0-9_-' < "$1" 2>/dev/null | tr 'A-Z' 'a-z'
}

# Requests written to H:\ by emulators. Returns 0 if a new target was set.
collect_requests() {
	local r=1
	[ -f /h/LINUX ]    && mv -f /h/LINUX    "$FLAGS/linux"
	[ -f /h/REBOOT ]   && mv -f /h/REBOOT   "$FLAGS/reboot"
	[ -f /h/SHUTDOWN ] && mv -f /h/SHUTDOWN "$FLAGS/shutdown"
	if [ -f /h/MMU ];      then rm -f /h/MMU;      set_target mmu; r=0; fi
	if [ -f /h/JIT ];      then rm -f /h/JIT;      set_target jit; r=0; fi
	if [ -f /h/STD ];      then rm -f /h/STD;      set_target std; r=0; fi
	if [ -f /h/HATARI ];   then p=$(clean_name /h/HATARI); rm -f /h/HATARI; set_target hatari "$p"; r=0; fi
	if [ -f /h/ATARI800 ]; then rm -f /h/ATARI800; set_target atari800; r=0; fi
	if [ -f /h/ALTIRRA ];  then rm -f /h/ALTIRRA;  set_target altirra;  r=0; fi
	return $r
}

discard_requests() {
	rm -f /h/LINUX /h/REBOOT /h/SHUTDOWN /h/MMU /h/JIT /h/STD /h/HATARI /h/ATARI800 /h/ALTIRRA
}

# Leftovers from an earlier session must not trigger anything
discard_requests
quick=0

while [ ! -f "$FLAGS/shutdown" ]; do

	if [ -f "$FLAGS/hatari_temp" ]; then
		run "$SYS/start_hatari_temp.sh" > /dev/null 2>&1
		clear
		discard_requests
		rm -f "$FLAGS/hatari_temp"
		continue
	fi

	target=$(current_target)
	before=$(cat "$FLAGS/$target" 2>/dev/null)
	t0=$(date +%s)

	case $target in
		std)      run "$SYS/start_std.sh" ;;
		mmu)      run "$SYS/start_mmu.sh" ;;
		jit)      run "$SYS/start_jit.sh" ;;
		hatari)   run "$SYS/start_hatari.sh" ;;
		atari800) run "$SYS/start_atari800.sh" ;;
		altirra)  run "$SYS/start_altirra.sh" ;;
	esac > /dev/null 2>&1
	clear

	runtime=$(( $(date +%s) - t0 ))

	if collect_requests; then
		quick=0
	elif [ "$(current_target)" != "$target" ] || [ "$(cat "$FLAGS/$target" 2>/dev/null)" != "$before" ]; then
		# Target changed from outside (beepi-switch, gpiokeys, ARAnyM programs)
		quick=0
	else
		# Emulator ended without a new choice
		case $target in
			hatari|atari800|altirra)
				set_target $HOME_TARGET
				quick=0
				;;
			*)
				if [ $runtime -lt $QUICK ]; then
					quick=$((quick + 1))
					if [ $target != std ] && [ $quick -ge 3 ]; then
						set_target std
						quick=0
					fi
				else
					quick=0
				fi
				;;
		esac
	fi

	if [ $quick -ge $MAXQUICK ]; then
		echo "BeePi: emulator keeps crashing - stopping at the Linux console."
		echo "Restart with: startemu"
		exit 1
	fi

	if [ -f "$FLAGS/linux" ]; then
		rm -f "$FLAGS/linux"
		exit 0
	fi

	if [ -f "$FLAGS/reboot" ]; then
		rm -f "$FLAGS/reboot"
		reboot
		exit 0
	fi

done

clear
rm -f "$FLAGS/shutdown"
shutdown -P now

exit 0
