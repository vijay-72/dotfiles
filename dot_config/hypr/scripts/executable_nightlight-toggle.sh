#!/usr/bin/env bash
if systemctl --user is-active --quiet hyprsunset.service || pgrep -u "$UID" -x hyprsunset >/dev/null; then
    hyprctl hyprsunset identity >/dev/null 2>&1 || true
    systemctl --user stop hyprsunset.service >/dev/null 2>&1 || pkill -u "$UID" -x hyprsunset || exit 1
    msg="Night filter OFF until next toggle or login"
else
    systemctl --user start hyprsunset.service || exit 1
    msg="Night filter ON, following schedule"
fi

if command -v notify-send >/dev/null 2>&1; then
    notify-send -t 1500 -a hyprsunset "hyprsunset" "$msg"
fi
