# BeePi 8-bit Expansion Pack

An add-on for **[BeePi](https://sites.google.com/site/beebox68k/beepi)** by
**Philippe Noble**, the Raspberry Pi distribution from
**[BeeBox68k](https://sites.google.com/site/beebox68k/home)** that turns a Pi into
an Atari ST / STE / TT / Falcon with ARAnyM and Hatari.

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
- **`beepi-switch`:** switch emulators from Linux or via SSH. ARAnyM and Hatari
  are never killed without `--force`, to protect FreeMiNT disk images.
- **Raspberry Pi 4/400 fixes under X11:** focus, renderer, page flipping and
  mouse pointer settings that let Altirra and Hatari run at full speed.

> **Made for BeePi only.** The scripts rely on BeePi's layout (`/h/.system`,
> its flag files and start scripts). Using them on any other system is at your
> own risk.

## Status

| Hardware | BeePi image | Status |
|---|---|---|
| Raspberry Pi 400 | BeePi 3 for RPi 3/4/400 (32-bit, X11) | **tested** on real hardware |
| Raspberry Pi 5 | BeePi 3.2 for RPi 5 (64-bit, console) | *test pending* |
| Raspberry Pi 3 | BeePi 3 for RPi 3/4/400 | *untested* – less RAM, Altirra build may not fit |

All tests were carried out by **beetle060** on his own hardware.

GPIO buttons for Atari-style cases are a separate project:
[atapi-stx](https://github.com/beetle060/atapi-stx). With both installed,
holding the MENU button returns to ARAnyM.

## Installation

The Pi needs internet access. On the BeePi (e.g. via SSH as user `pi`):

```bash
git clone https://github.com/beetle060/beepi-8bit.git
cd beepi-8bit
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

**Licence of this pack:** to be agreed with Philippe Noble, as `startemu.sh`
and the Hatari profiles are derived from BeePi. Until then: all rights to
BeePi's original parts remain with Philippe Noble.

## Authors

- **beetle060** – idea, testing on real hardware
- **Claude** (Anthropic) – co-author of the scripts, installer and documentation
- Based on **BeePi** by **Philippe Noble** –
  <https://sites.google.com/site/beebox68k/home>
