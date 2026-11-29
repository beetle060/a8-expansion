#!/bin/bash
# Start Hatari with the profile named in /h/.system/flags/hatari
# (empty or unknown profile -> hatari.cfg, as in the original BeePi)
p=$(tr -dc 'a-zA-Z0-9_-' < /h/.system/flags/hatari 2>/dev/null | tr 'A-Z' 'a-z')
cfg=/h/.system/hatari/$p.cfg
if [ -z "$p" ] || [ ! -f "$cfg" ]; then
	cfg=/h/.system/hatari/hatari.cfg
fi
exec hatari -c "$cfg"
