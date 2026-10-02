#!/usr/bin/env /usr/bin/python3
"""
fix-displaylink-layout.py
==========================

PROBLEM THIS SOLVES
--------------------
On GNOME/Wayland, with a Dell Universal Dock D6000 (DisplayLink, chipset
USB ID 17e9:6006) driving two external monitors via the evdi kernel driver:
every time the dock is unplugged/replugged (or the laptop resumes from
suspend with the dock attached), the DisplayLink/evdi virtual GPU driver
re-enumerates its virtual connectors (DVI-I-1, DVI-I-2, ...) in a
NON-DETERMINISTIC order. Which physical monitor gets which connector name
is effectively random across reconnects.

GNOME's own saved-layout mechanism (~/.config/monitors.xml) matches a saved
configuration using BOTH the connector name AND the monitor's vendor/
product/serial. Because the connector name isn't stable for this dock,
monitors.xml accumulates many near-duplicate saved configs over time, and
on any given reconnect GNOME may match an old/incomplete/"disabled" one
instead of your current intended layout -- causing externals to silently
stay blank (connected at the kernel/evdi level, EDID read successfully,
but never mode-set/enabled by Mutter) even though nothing is actually
broken in the driver or USB stack. A full reboot "fixes" it only by luck
of a different enumeration order matching a working saved config.

Diagnosed 2026-10-02 on a Dell laptop (Meteor Lake, Intel Arc + NVIDIA RTX
2000 Ada hybrid graphics) running Fedora + GNOME on Wayland. Root cause was
confirmed by comparing `monitors.xml` saved configurations against the live
`org.gnome.Mutter.DisplayConfig.GetCurrentState` D-Bus response, which
showed Mutter had a saved "eDP-1 only, DVI-I-1/DVI-I-2 serials explicitly
disabled" configuration matching the exact serials of the two externals.

THE FIX
-------
This script talks to Mutter directly over D-Bus
(org.gnome.Mutter.DisplayConfig), reads the CURRENT monitor state, and
matches monitors by their stable (vendor, product, serial) EDID identity
-- NOT by connector name. It then calls ApplyMonitorsConfig with your
known-good layout, resolving whatever connector name each monitor
currently has. This sidesteps monitors.xml's connector-name matching
entirely, so the non-deterministic DVI-I-N assignment no longer matters.

If the expected monitors aren't currently connected (e.g. you're on a
different dock, such as a non-DisplayLink one-screen dock), the script
detects they're missing and does nothing -- safe to trigger unconditionally.

REQUIREMENTS
------------
- Must run with a GLib/PyGObject-enabled Python. On Fedora/GNOME systems
  this is normally the SYSTEM python3 (/usr/bin/python3), NOT an
  asdf/pyenv/venv shim -- those usually don't have the `gi` module.
  Verify with: /usr/bin/python3 -c "import gi; print('ok')"
  If missing, install the distro's PyGObject package
  (e.g. `python3-gobject` on Fedora, `python3-gi` on Debian/Ubuntu).

HOW TO SET THIS UP ON A NEW MACHINE
------------------------------------
1. Update the LAYOUT dict below with your actual monitor identities
   (vendor, product, serial -- get these from the GetCurrentState D-Bus
   call below, or from `edid-decode /sys/class/drm/cardN-*/edid`) and your
   desired x/y/scale/transform/primary per monitor.

   To inspect current state:
     gdbus call --session \\
       --dest org.gnome.Mutter.DisplayConfig \\
       --object-path /org/gnome/Mutter/DisplayConfig \\
       --method org.gnome.Mutter.DisplayConfig.GetCurrentState

2. Install this script, e.g.:
     mkdir -p ~/.local/bin
     cp fix-displaylink-layout.py ~/.local/bin/
     chmod +x ~/.local/bin/fix-displaylink-layout.py

3. Test manually first:
     /usr/bin/python3 ~/.local/bin/fix-displaylink-layout.py

4. Create a systemd --user service so it can be triggered on demand
   (~/.config/systemd/user/fix-displaylink-layout.service):

     [Unit]
     Description=Reapply known-good monitor layout for Dell D6000 DisplayLink dock
     After=graphical-session.target

     [Service]
     Type=oneshot
     ExecStartPre=/usr/bin/sleep 4
     ExecStart=/usr/bin/python3 %h/.local/bin/fix-displaylink-layout.py

   Then: systemctl --user daemon-reload
         systemctl --user start fix-displaylink-layout.service   # test

5. Automate it on dock connect with a udev rule (needs root). Find your
   dock's USB vendor:product ID via `lsusb` (look for "DisplayLink"), then
   create /etc/udev/rules.d/99-displaylink-layout-fix.rules:

     ACTION=="add", SUBSYSTEM=="usb", ATTR{idVendor}=="17e9", ATTR{idProduct}=="6006", \\
       RUN+="/bin/su <your-username> -c 'XDG_RUNTIME_DIR=/run/user/<your-uid> /usr/bin/systemctl --user start fix-displaylink-layout.service'"

   Replace <your-username>/<your-uid> (find uid via `id -u`). Then:
     sudo udevadm control --reload-rules

6. Unplug/replug the dock to verify the layout auto-corrects.

Original incident/diagnosis context preserved in opencode session history,
2026-10-02.
"""
import sys

import gi
gi.require_version("Gio", "2.0")
from gi.repository import Gio, GLib

BUS_DEST = "org.gnome.Mutter.DisplayConfig"
BUS_PATH = "/org/gnome/Mutter/DisplayConfig"
BUS_IFACE = "org.gnome.Mutter.DisplayConfig"

# Desired layout, keyed by stable monitor identity (vendor, product, serial).
# x, y, scale, transform (0=normal, 1=90deg/left, 2=180deg, 3=270deg/right),
# primary.
LAYOUT = {
    ("DEL", "DELL P2417H", "CW6Y781R64YB"): dict(x=0, y=0, scale=1.0, transform=1, primary=False),
    ("DEL", "DELL P2417H", "5N99G6BP28KB"): dict(x=1080, y=360, scale=1.0, transform=0, primary=True),
    ("AUO", "0x31a6", "0x00000000"): dict(x=3000, y=360, scale=1.0, transform=0, primary=False),
}

METHOD_PERSISTENT = 2


def get_proxy():
    return Gio.DBusProxy.new_for_bus_sync(
        Gio.BusType.SESSION, Gio.DBusProxyFlags.NONE, None,
        BUS_DEST, BUS_PATH, BUS_IFACE, None,
    )


def main():
    proxy = get_proxy()
    result = proxy.call_sync("GetCurrentState", None, Gio.DBusCallFlags.NONE, -1, None)
    serial, monitors, _logical, _props = result.unpack()

    present = {}
    for mon in monitors:
        connector, vendor, product, mon_serial = mon[0]
        modes = mon[1]
        present[(vendor, product, mon_serial)] = (connector, modes)

    missing = [key for key in LAYOUT if key not in present]
    if missing:
        print(f"Not all expected monitors present, skipping. Missing: {missing}")
        return 0

    logical_monitors = []
    for key, cfg in LAYOUT.items():
        connector, modes = present[key]
        preferred_mode_id = None
        for mode in modes:
            mode_id = mode[0]
            props = mode[-1]
            if props.get("is-preferred"):
                preferred_mode_id = mode_id
                break
        if preferred_mode_id is None and modes:
            preferred_mode_id = modes[0][0]
        if preferred_mode_id is None:
            print(f"No modes available for {key} (connector {connector}), skipping.", file=sys.stderr)
            return 1

        logical_monitors.append(
            (cfg["x"], cfg["y"], cfg["scale"], cfg["transform"], cfg["primary"],
             [(connector, preferred_mode_id, {})])
        )

    params = GLib.Variant(
        "(uua(iiduba(ssa{sv}))a{sv})",
        (serial, METHOD_PERSISTENT, logical_monitors, {}),
    )

    proxy.call_sync("ApplyMonitorsConfig", params, Gio.DBusCallFlags.NONE, -1, None)
    print("Applied known-good DisplayLink dock layout.")
    return 0


if __name__ == "__main__":
    try:
        sys.exit(main())
    except GLib.Error as e:
        print(f"ApplyMonitorsConfig failed: {e}", file=sys.stderr)
        sys.exit(1)
