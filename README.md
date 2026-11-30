# A8 Expansion Pack

An independent add-on that brings the **Atari 8-bit computers (400/800/XL/XE)**
to a Raspberry Pi running the **BeePi** distribution.

> **Not part of BeePi – no support from Philippe Noble.**
> BeePi is the work of **Philippe Noble**
> ([BeeBox68k](https://sites.google.com/site/beebox68k/home),
> [BeePi](https://sites.google.com/site/beebox68k/beepi)) and emulates the
> Atari ST / STE / TT / Falcon. This pack is installed **on top of** BeePi and
> reuses its Linux distribution and scripts with his kind permission – many
> thanks, Philippe! It is not endorsed or supported by him, so please do **not**
> contact him about it.
>
> Questions and bug reports: **xbeetle@gmail.com** or a GitHub issue in this
> repository.

The pack keeps BeePi's design – ARAnyM as the home system, emulators chosen by
flag files – and extends it with:

- **Atari 8-bit emulators:** [Atari800](https://github.com/atari800/atari800) and
  [AltirraSDL](https://github.com/ilmenit/AltirraSDL), started from the ARAnyM
  desktop with `GO-8BIT.PRG`. When the 8-bit emulator ends, ARAnyM comes back.
- **Hatari machine profiles:** STE (4 MB), TT030 and Falcon030, generated from
  the BeePi's own `hatari.cfg`.
- **A safer `startemu`:** quitting a guest emulator returns to ARAnyM instead of
  restarting it in a loop; a crash guard drops to the Linux console instead of
  restarting forever.
- **`emu-switch`:** switch emulators from Linux or via SSH. ARAnyM and Hatari
  are never killed without `--force`, to protect FreeMiNT disk images.
- **Raspberry Pi 4/400 fixes under X11:** focus, renderer, page flipping and
  mouse pointer settings that let Altirra and Hatari run at full speed.

> **Made for BeePi only.** The scripts rely on BeePi's layout (`/h/.system`,
> its flag files and start scripts). Using them on any other system is at your
> own risk. A future BeePi release may change these scripts – check this
> repository for an updated pack before installing it on a new BeePi version.

## Status

| Hardware | BeePi image | Status |
|---|---|---|
| Raspberry Pi 400 | BeePi 3 for RPi 3/4/400 (32-bit, X11) | **tested** on real hardware |
| Raspberry Pi 5 | BeePi 3.2 for RPi 5 (64-bit, console) | *test pending* |
| Raspberry Pi 3 | BeePi 3 for RPi 3/4/400 | *untested* – less RAM, Altirra build may not fit |

All tests were carried out by **beetle060** on his own hardware.

GPIO buttons for Atari ST-style cases are a separate project:
[ST-styled-WedgeCase_Pi_DK68](https://github.com/beetle060/ST-styled-WedgeCase_Pi_DK68)
(gpiokeys). With both installed, holding the MENU button returns to ARAnyM.

## Installation

The Pi needs internet access. On the BeePi (e.g. via SSH as user `pi`):

```bash
git clone https://github.com/beetle060/a8-expansion.git
cd a8-expansion
sudo ./install.sh                 # everything, including Altirra
sudo ./install.sh --no-altirra    # without Altirra (Altirra takes ~1 hour to build on a Pi 4)
sudo reboot
```

Update later with `git pull` and run `sudo ./install.sh` again.
Undo with `sudo ./uninstall.sh` – BeePi's original files are backed up to
`/h/.system/backup-ext-<date>/` before anything is replaced.

The full manual (in German) is in [LIESMICH.txt](LIESMICH.txt).

## Third-party software and licences

This repository contains **no third-party binaries**. The installer downloads
the **unmodified upstream source code** of the following programs at fixed,
tested commits and builds it on the Pi:

| Program | Licence | Source | Commit |
|---|---|---|---|
| Atari800 | GPL-2.0 | <https://github.com/atari800/atari800> | `98cc2dc` |
| AltirraSDL (port of Altirra by Avery Lee) | GPL-2.0 | <https://github.com/ilmenit/AltirraSDL> | `1d2cdc8` |

Only the build is adjusted: Atari800's `configure.ac` is built without
`-Werror`, and AltirraSDL is configured without MP4 recording and with
`libatomic` on 32-bit ARM. The program sources themselves are not changed.

Atari800 and Altirra use their built-in AltirraOS ROMs unless you provide
your own Atari ROM images. No Atari ROMs, TOS images or disk images are
included here. The installer creates an empty folder `H:\Atari-8.bit`
(`Games`, `Demos`, `Cartridges`, `System`) for your own ATRs, XEXs and ROMs –
reachable from the ARAnyM desktop.

`GO-8BIT.PRG` is our own GFA-BASIC program; its source is included
(`atari/go-8bit.gfa`, `atari/go-8bit.lst`).

**BeePi's scripts:** `startemu.sh` and the Hatari profiles are derived from
BeePi; Philippe Noble kindly allowed their reuse with acknowledgement of his
original work. The name "BeePi" and the BeePi logo belong to him and are not
used for this pack.

## Authors

- **beetle060** (xbeetle@gmail.com) – idea, testing on real hardware
- **Claude** (Anthropic) – co-author of the scripts, installer and documentation
- Built on top of **BeePi** by **Philippe Noble** –
  <https://sites.google.com/site/beebox68k/home> (original work, used with permission)
