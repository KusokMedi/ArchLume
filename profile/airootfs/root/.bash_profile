#
# ~/.bash_profile - ArchLume install ISO
#

[[ -f ~/.bashrc ]] && . ~/.bashrc

# Start graphical installer session only on tty1
if [[ -z "$DISPLAY" && "$(tty)" == "/dev/tty1" ]]; then
    # Ensure locale is generated (first boot on ISO)
    if ! locale -a 2>/dev/null | grep -qi 'en_US.utf8'; then
        if command -v locale-gen >/dev/null 2>&1; then
            locale-gen >/dev/null 2>&1 || true
        fi
    fi
    exec startx -- -keeptty
fi
