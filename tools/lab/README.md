# The Hyperion lab

A systemd-nspawn container that runs the released Ryoku desktop without a screen, so an item can be
measured, tried and photographed away from a desktop someone is using. It installs Ryoku from the Arch
testing repository, which is what users run, and starts the shipped `ryoku-shell.service` (the daemon
and its `qs -c shell`) in niri, on headless weston, on the real GPU at 1920x1080.

It is for Store maintainers. Contributors never measure: a missing measurement is only pending in
their pull request, and the lab measures the version before it goes stable. You need an Arch or
Ryoku host with `arch-install-scripts`, an AMD or Intel GPU and 10 GB free in `/var/lib`. Run every
command as root from a Store checkout.

## Use it

```sh
sudo tools/lab/lab build                             # once, and again to update Ryoku; about 2 minutes
sudo tools/lab/lab boot                              # serves this checkout; or: lab boot /path/to/checkout
sudo tools/lab/lab desktop                           # start the desktop, or restart it

sudo tools/lab/lab install caelestia                 # install from the booted checkout
sudo tools/lab/lab select caelestia                  # switch the desktop to it
sudo tools/lab/lab shot caelestia                    # /var/lib/ryoku-lab/captures/caelestia.png
sudo tools/lab/lab log                               # the shell log

sudo tools/lab/lab measure caelestia                 # about 6 minutes an item
sudo tools/lab/lab stop
```

The checkout is mounted live and read-only at `/store`. After an edit, run `python3 tools/build.py` and
then `lab install ID` again. To serve another checkout, stop and boot with its path.

`lab user COMMAND...` runs anything in the desktop session, for example
`lab user niri msg windows`, `lab user ryoku-shell barstyle orpheus` or
`lab user journalctl --user -u ryoku-shell`.

`LAB_GPU=/dev/dri/renderDN` picks another GPU.

## Measuring

`lab measure` removes every other Store item, installs the one named and runs `tools/measure.py` on it,
once per item. The shell reads an index of everything installed, so what else is installed changes the
result: with Iris merely installed, every shell takes about 70 MB more, Orpheus included, and the item
measured straight after Iris gains about 45 MB on top. Records made in mixed batches carry that error.

`measure.py` selects an item with `ryoku-shell barstyle`. For an item with a standalone bar (QS Bar, Tansu,
Gokko) that is the bar alone; `lab select` shows the complete subshell, which costs more.

Records land in `/var/lib/ryoku-lab/captures/measurements/`. Copy them to `measurements/`, never edit them.

## What it leaves out

- No network inside the booted lab. Weather, lyrics and online search stay empty.
- No Bluetooth, Wi-Fi, sound card, or wallpaper at first. The battery shown is the host's.
- niri only. Items that require Hyprland cannot be measured here yet.

## Where things are

The container is `/var/lib/ryoku-lab/root` and its user is `tester`. It has its own packages, keyring,
home and user IDs. From the host it gets one GPU render node, the checkout (read-only) and the captures
folder. Nothing in it starts at boot, and the host's packages, services and network are left alone.

`sudo tools/lab/lab remove` stops it and deletes `/var/lib/ryoku-lab`. Nothing else stays on the host.
