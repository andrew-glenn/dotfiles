xrdb -load ${HOME}/.Xresources

# Identify the desktop so xdg-desktop-portal selects the GTK backend. Without
# this, Electron apps (Signal, etc.) get no working file-save dialog or portal
# pop-ups. Export into the D-Bus/systemd activation env too.
export XDG_CURRENT_DESKTOP=i3
export XDG_SESSION_DESKTOP=i3
dbus-update-activation-environment --systemd DISPLAY XAUTHORITY XDG_CURRENT_DESKTOP XDG_SESSION_DESKTOP 2>/dev/null

exec /usr/bin/i3
