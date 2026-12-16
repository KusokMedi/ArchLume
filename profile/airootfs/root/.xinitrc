#!/bin/sh

# Load X resources if present
[ -f ~/.Xresources ] && xrdb -merge ~/.Xresources

# Set a plain background
if command -v xsetroot >/dev/null 2>&1; then
    xsetroot -solid '#1e1e2e'
fi

# Start Openbox session (autostarts Calamares via Openbox autostart)
exec openbox-session
