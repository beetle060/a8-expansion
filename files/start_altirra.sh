#!/bin/bash
# Start AltirraSDL. Settings: /root/.config/altirra/settings.ini
# Fullscreen etc. are set once in Altirra's own menu and remembered.

# Under X11 (BeePi for RPi 3/4) Openbox does not focus the new window, and
# SDL3 ignores mouse clicks into an unfocused window -> activate it.
if [ -n "$DISPLAY" ] && command -v xdotool >/dev/null; then
	(
		for i in $(seq 1 40); do
			w=$(xdotool search --name '^AltirraSDL' 2>/dev/null | head -1)
			if [ -n "$w" ]; then
				sleep 1
				xdotool windowactivate "$w" 2>/dev/null
				break
			fi
			sleep 0.5
		done
	) &
fi
# startemu runs from rc.local without HOME - Altirra would then keep its
# settings in /tmp/altirra (wiped at boot) and show the setup wizard again
[ -z "$HOME" ] || [ "$HOME" = / ] && export HOME=/root
export SDL_MOUSE_FOCUS_CLICKTHROUGH=1
# preferred SDL_Renderer driver (falls back to software if unavailable)
export SDL_RENDER_DRIVER=${SDL_RENDER_DRIVER:-opengles2}
# Pi 3/4 under X11: SDL_GPU on Vulkan (v3dv) only reaches ~15 fps, the plain
# SDL_Renderer gives full 50 fps (no screen effects). Pi 5 console keeps default.
[ -n "$DISPLAY" ] && export ALTIRRA_DISPLAY_BACKEND=${ALTIRRA_DISPLAY_BACKEND:-sdlrenderer}
exec /usr/local/bin/altirra
