#!/bin/bash
# Start Atari800 fullscreen. Settings: /h/.system/atari800/atari800.cfg
# Built-in AltirraOS ROMs are used if no original ROMs are configured.
mkdir -p /h/.system/atari800
# SDL 1.2 would switch the screen to its own (60 Hz) mode for fullscreen;
# keep the desktop mode instead (e.g. the 49.86 Hz PAL mode from autostart)
export SDL_VIDEO_X11_XRANDR=0 SDL_VIDEO_X11_VIDMODE=0
# SDL 1.2 build on purpose: it is faster on the Pi 4 than the SDL2 build
# (which reached only ~73 % speed); VSync is not available with it under X11.
exec atari800 -config /h/.system/atari800/atari800.cfg -fullscreen
