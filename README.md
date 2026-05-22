# APPLaunch for PicoCalc / ZeroCalc

This fork adapts **M5CardputerZero APPLaunch** to run on a **PicoCalc with Raspberry Pi Zero 2 W**, also referred to here as **ZeroCalc**.

It is based on the original M5CardputerZero APPLaunch project and modified for the PicoCalc display, keyboard and framebuffer setup.

> This is an experimental community build.  
> It is not an official M5Stack or ClockworkPi release.

---

## Tested Hardware

This build was tested with:

- ClockworkPi PicoCalc
- Raspberry Pi Zero 2 W
- Michael Mayer PicoCalc / Pi Zero adapter PCB
- Raspberry Pi OS Trixie arm64
- PicoCalc keyboard driver from `ironat/picocalc_trixie`
- PicoCalc display via `panel-mipi-dbi-spi`

Tested runtime setup:

```text
Display framebuffer: /dev/fb1
Display driver:      panel-mipi-dbid
Keyboard device:     /dev/input/event0
Keyboard driver:     picocalc_kbd
Architecture:        arm64 / aarch64
```

---

## What This Fork Changes

The original APPLaunch is made for the M5Cardputer Zero.

This fork modifies it for PicoCalc / ZeroCalc.

Main changes:

- Replaced framebuffer detection from `fb_st7789v` to `panel-mipi-dbid`
- Enabled the Linux HAL build path for native ZeroCalc builds
- Added a ZeroCalc launcher wrapper
- Added Debian package build files
- Added a udev rule for the PicoCalc keyboard path expected by APPLaunch
- Adjusted APPLaunch asset installation path
- Added terminal-console hide/restore handling while APPLaunch is running

---

## Requirements

Before installing this package, your ZeroCalc base system must already be working.

You need:

- Raspberry Pi OS Trixie arm64
- Working PicoCalc display
- Working PicoCalc keyboard driver
- `/dev/fb1` available
- `/dev/input/event0` as PicoCalc keyboard input device

A working PicoCalc display should show something like:

```bash
cat /proc/fb
```

Expected example:

```text
0 vc4drmfb
1 panel-mipi-dbid
```

or at least:

```text
1 panel-mipi-dbid
```

The PicoCalc keyboard should appear with:

```bash
grep -n -A8 -B2 "picocalc\|kbd\|keyboard" /proc/bus/input/devices
```

Expected example:

```text
Name="picocalc_kbd"
Handlers=sysrq kbd mouse0 event0
```

---

## Base PicoCalc Setup

This APPLaunch build assumes that the PicoCalc display and keyboard were already set up using the PicoCalc Trixie work.

Typical base setup:

```bash
cd ~
git clone https://github.com/ironat/picocalc_trixie
cd ~/picocalc_trixie
```

For arm64 / 64-bit systems, remove `kernel-package` from the keyboard setup script before running it:

```bash
cp setup_keyboard.sh setup_keyboard.sh.bak
sed -i 's/kernel-package//g' setup_keyboard.sh
chmod +x setup_keyboard.sh
sudo ./setup_keyboard.sh
```

After reboot:

```bash
lsmod | grep picocalc
dmesg | grep -i "picocalc\|kbd\|i2c"
```

Expected:

```text
picocalc_kbd
input: picocalc_kbd
```

---

## Display Configuration

The PicoCalc display should be configured using `panel-mipi-dbi-spi`.

Example `/boot/firmware/config.txt` display block:

```ini
dtparam=spi=on
dtoverlay=mipi-dbi-spi,spi0-0,speed=70000000
dtparam=compatible=picomipi\0panel-mipi-dbi-spi
dtparam=width=320,height=320,width-mm=43,height-mm=43
dtparam=reset-gpio=25,dc-gpio=24
dtparam=backlight-gpio=18
dtparam=clock-frequency=50
dtparam=write-only
```

If the display is unstable, lower the SPI speed:

```ini
dtoverlay=mipi-dbi-spi,spi0-0,speed=50000000
```

or:

```ini
dtoverlay=mipi-dbi-spi,spi0-0,speed=32000000
```

The console framebuffer mapping should normally be:

```text
fbcon=map:1 fbcon=font:MINI4x6
```

in:

```text
/boot/firmware/cmdline.txt
```

---

## Install From Release Package

Download the Debian package from the GitHub release:

```text
applaunch-zerocalc_0.1-1_arm64.deb
```

Install it with:

```bash
sudo apt install ./applaunch-zerocalc_0.1-1_arm64.deb
```

Start APPLaunch with:

```bash
sudo applaunch
```

---

## What The Debian Package Installs

The package installs:

```text
/usr/share/APPLaunch/bin/M5CardputerZero-APPLaunch
/usr/share/APPLaunch/share/
/usr/local/bin/applaunch
/etc/udev/rules.d/99-zerocalc-picocalc-kbd.rules
```

The wrapper command is:

```bash
sudo applaunch
```

---

## Why A Wrapper Is Needed

APPLaunch was originally written for the M5Cardputer Zero.

On the PicoCalc / ZeroCalc, two extra steps are needed:

1. The Linux terminal console must be hidden while APPLaunch draws directly to the framebuffer.
2. The PicoCalc keyboard input path must match the path expected by APPLaunch.

The wrapper handles this automatically.

It hides the Linux framebuffer console before APPLaunch starts and restores it when APPLaunch exits.

It also logs APPLaunch output to:

```text
/tmp/applaunch-zerocalc.log
```

---

## Keyboard udev Rule

The original APPLaunch expects this input path:

```text
/dev/input/by-path/platform-3f804000.i2c-event
```

On the PicoCalc, the keyboard is usually:

```text
/dev/input/event0
```

The package installs this udev rule:

```text
/etc/udev/rules.d/99-zerocalc-picocalc-kbd.rules
```

Rule content:

```udev
SUBSYSTEM=="input", ATTRS{name}=="picocalc_kbd", KERNEL=="event*", SYMLINK+="input/by-path/platform-3f804000.i2c-event"
```

This creates the expected input symlink automatically.

Check it with:

```bash
ls -l /dev/input/by-path/platform-3f804000.i2c-event
```

Expected example:

```text
/dev/input/by-path/platform-3f804000.i2c-event -> ../event0
```

If it is missing, reload udev:

```bash
sudo udevadm control --reload-rules
sudo udevadm trigger --subsystem-match=input
```

---

## Start APPLaunch

Run:

```bash
sudo applaunch
```

Exit with:

```text
CTRL + C
```

After exit, the normal terminal should be restored.

If the terminal is not restored, run:

```bash
sudo sh -c 'echo 1 > /sys/class/vtconsole/vtcon1/bind'
reset
```

---

## Logs

APPLaunch output is written to:

```text
/tmp/applaunch-zerocalc.log
```

Show the log with:

```bash
cat /tmp/applaunch-zerocalc.log
```

---

## Build From Source

Install required packages:

```bash
sudo apt update
sudo apt install -y \
  git python3 python3-pip scons build-essential cmake pkg-config \
  libffi-dev libsdl2-dev \
  libinput-dev libxkbcommon-dev \
  libfreetype6-dev libjpeg-dev \
  libdrm-dev libgbm-dev libegl1-mesa-dev libgles2-mesa-dev \
  libudev-dev libcamera-dev
```

Install Python packages:

```bash
pip3 install --break-system-packages parse requests tqdm setuptools-rust paramiko scp
```

Clone this fork:

```bash
git clone --recursive https://github.com/onimahoni/M5CardputerZero-Launcher.git
cd M5CardputerZero-Launcher
git checkout zerocalc
```

If already cloned:

```bash
git submodule update --init --recursive
```

Build APPLaunch:

```bash
cd projects/APPLaunch
scons -j1
```

On a Raspberry Pi Zero 2 W, building may need more swap.

If the compiler is killed with an error like:

```text
g++: fatal error: Killed signal terminated program cc1plus
```

increase swap:

```bash
sudo dphys-swapfile swapoff
sudo sed -i 's/^CONF_SWAPSIZE=.*/CONF_SWAPSIZE=2048/' /etc/dphys-swapfile
sudo dphys-swapfile setup
sudo dphys-swapfile swapon
free -h
```

Then continue:

```bash
scons -j1
```

The resulting binary should be:

```text
projects/APPLaunch/dist/M5CardputerZero-APPLaunch
```

---

## Build The Debian Package

After building APPLaunch, build the package:

```bash
cd ~/M5CardputerZero-Launcher
./packaging/zerocalc/build_deb.sh
```

The package will be created here:

```text
packaging/zerocalc/applaunch-zerocalc_0.1-1_arm64.deb
```

Install locally:

```bash
sudo apt install ./packaging/zerocalc/applaunch-zerocalc_0.1-1_arm64.deb
```

Start:

```bash
sudo applaunch
```

---

## Package Name

Package:

```text
applaunch-zerocalc
```

Debian file:

```text
applaunch-zerocalc_0.1-1_arm64.deb
```

Command:

```text
applaunch
```

---

## Uninstall

Remove the package:

```bash
sudo apt remove applaunch-zerocalc
```

Optional cleanup:

```bash
sudo rm -rf /usr/share/APPLaunch
sudo rm -f /usr/local/bin/applaunch
sudo rm -f /etc/udev/rules.d/99-zerocalc-picocalc-kbd.rules
sudo udevadm control --reload-rules
sudo udevadm trigger --subsystem-match=input
```

---

## Known Issues

- This is experimental.
- It is designed for `/dev/fb1`.
- It assumes the PicoCalc keyboard driver is working.
- Some icons may still need cleanup.
- Audio is not fully adapted.
- It is not designed for 32-bit Raspberry Pi OS.
- It is not a general desktop environment.
- It is not an official M5Stack or ClockworkPi build.

---

## Troubleshooting

### APPLaunch says `fb_st7789v not found`

This means the original Cardputer Zero framebuffer detection is still active.

This fork should use:

```text
panel-mipi-dbid
```

Check:

```bash
strings /usr/share/APPLaunch/bin/M5CardputerZero-APPLaunch | grep -i "fb_st7789v\|panel-mipi"
```

Expected:

```text
panel-mipi-dbid
```

---

### Keyboard does not work

Check the PicoCalc keyboard driver:

```bash
grep -n -A8 -B2 "picocalc\|kbd\|keyboard" /proc/bus/input/devices
```

Check the udev symlink:

```bash
ls -l /dev/input/by-path/platform-3f804000.i2c-event
```

Reload udev:

```bash
sudo udevadm control --reload-rules
sudo udevadm trigger --subsystem-match=input
```

---

### Terminal text overlays the graphics

Start APPLaunch only through the wrapper:

```bash
sudo applaunch
```

Do not start the binary directly unless debugging.

If needed, manually hide the terminal console:

```bash
sudo sh -c 'echo 0 > /sys/class/vtconsole/vtcon1/bind'
```

Restore:

```bash
sudo sh -c 'echo 1 > /sys/class/vtconsole/vtcon1/bind'
```

---

### Display remains black

Check framebuffer:

```bash
cat /proc/fb
ls -l /dev/fb*
```

Check backlight:

```bash
cat /sys/class/backlight/backlight_gpio/brightness
```

Enable display/backlight:

```bash
echo 0 | sudo tee /sys/class/graphics/fb1/blank
echo 1 | sudo tee /sys/class/backlight/backlight_gpio/brightness
```

---

## Credits

Based on:

- M5CardputerZero APPLaunch
- CardputerZero / M5CardputerZero-Launcher project
- PicoCalc community work
- ironat/picocalc_trixie
- Michael Mayer PicoCalc / Pi Zero adapter PCB work

Adapted for PicoCalc / ZeroCalc.

---

## Disclaimer

This project is experimental.

Use it at your own risk.

This is not an official M5Stack, ClockworkPi or Raspberry Pi release.
