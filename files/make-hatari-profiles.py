#!/usr/bin/env python3
"""Create the Hatari profiles ste/tt/falcon from this BeePi's own hatari.cfg.

Generating them on the target keeps all local settings (paths, keyboard,
joysticks, H: drive) and fits whatever Hatari version the image ships.
Usage: make-hatari-profiles.py /h/.system/hatari
"""
import re
import sys

# No VSync and no mode switch: the ST runs at 50 Hz, a 60 Hz screen with VSync
# slows it down (Pi 4 / X11). Keeping the desktop mode also keeps a 50 Hz PAL
# mode if one is set up in /h/.system/autostart.
SCREEN = {"bUseVsync": "FALSE", "bKeepResolution": "TRUE"}

PROFILES = {
    "ste": {  # STE, 8 MHz, 4 MB, colour monitor
        "System": {"nModelType": "2", "nCpuLevel": "0", "nCpuFreq": "8", "bBlitter": "TRUE",
                   "nDSPType": "0", "bAddressSpace24": "TRUE", "n_FPUType": "0", "bMMU": "FALSE"},
        "Memory": {"nMemorySize": "4096", "nTTRamSize": "0"},
        "Screen": {"nMonitorType": "1", "bUseExtVdiResolutions": "FALSE", **SCREEN},
    },
    "tt": {  # TT030, 32 MHz, 68882, 10 MB ST-RAM + 64 MB TT-RAM, VGA
        "System": {"nModelType": "4", "nCpuLevel": "3", "nCpuFreq": "32", "bBlitter": "FALSE",
                   "nDSPType": "0", "bAddressSpace24": "FALSE", "n_FPUType": "68882", "bMMU": "FALSE"},
        "Memory": {"nMemorySize": "10240", "nTTRamSize": "65536"},
        "Screen": {"nMonitorType": "2", "bUseExtVdiResolutions": "FALSE", **SCREEN,
                   "nFrameSkips": "5"},  # 5 = automatic frameskip (030 emulation is CPU-bound on a Pi 4)
    },
    "falcon": {  # Falcon030, 16 MHz, DSP, 14 MB + 64 MB TT-RAM, VGA
        "System": {"nModelType": "5", "nCpuLevel": "3", "nCpuFreq": "16", "bBlitter": "TRUE",
                   "nDSPType": "2", "bAddressSpace24": "FALSE", "n_FPUType": "68882", "bMMU": "FALSE"},
        "Memory": {"nMemorySize": "14336", "nTTRamSize": "65536"},
        "Screen": {"nMonitorType": "2", "bUseExtVdiResolutions": "FALSE", **SCREEN,
                   "nFrameSkips": "5"},  # 5 = automatic frameskip (030 emulation is CPU-bound on a Pi 4)
    },
}


def build(base_lines, changes):
    todo = {sec: dict(vals) for sec, vals in changes.items()}
    out, sec = [], None

    def flush(section):
        # keys the base file does not have yet go to the end of their section
        for k, v in todo.pop(section, {}).items():
            out.append(f"{k} = {v}")

    for line in base_lines:
        m = re.match(r"^\[(.+)\]\s*$", line)
        if m:
            if sec in todo:
                while out and out[-1].strip() == "":
                    out.pop()
                flush(sec)
                out.append("")
            sec = m.group(1)
            out.append(line)
            continue
        if sec in todo and "=" in line:
            key = line.split("=", 1)[0].strip()
            if key in todo[sec]:
                line = f"{key} = {todo[sec].pop(key)}"
        out.append(line)
    if sec in todo:
        flush(sec)
    for section, vals in todo.items():  # sections missing entirely
        out += ["", f"[{section}]"] + [f"{k} = {v}" for k, v in vals.items()]
    return "\n".join(out) + "\n"


def main():
    folder = sys.argv[1] if len(sys.argv) > 1 else "/h/.system/hatari"
    with open(f"{folder}/hatari.cfg") as f:
        base = f.read().splitlines()
    for name, changes in PROFILES.items():
        with open(f"{folder}/{name}.cfg", "w") as f:
            f.write(build(base, changes))
        print(f"created {folder}/{name}.cfg")


if __name__ == "__main__":
    main()
