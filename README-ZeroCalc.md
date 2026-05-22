# APPLaunch for ZeroCalc / PicoCalc

This fork adapts M5CardputerZero APPLaunch for ZeroCalc.

Tested hardware:

- Raspberry Pi Zero 2 W
- PicoCalc
- Michael Mayer PCB
- Raspberry Pi OS Trixie arm64

## Main changes

- Replaced fb_st7789v framebuffer detection with panel-mipi-dbid
- Enabled Linux HAL build path for native ZeroCalc builds
- Added ZeroCalc launcher wrapper
- Added Debian package build files
- Adjusted APPLaunch assets for /usr/share/APPLaunch
- Added keyboard event symlink handling for PicoCalc keyboard

## Requirements

A working ZeroCalc base setup is required first:

- PicoCalc display working via panel-mipi-dbi-spi
- PicoCalc keyboard driver working
- arm64 system
- /dev/fb1 available
- /dev/input/event0 is the PicoCalc keyboard

## Install from release package

Download:

applaunch-zerocalc_0.1-1_arm64.deb

Install:

sudo apt install ./applaunch-zerocalc_0.1-1_arm64.deb

Start:

sudo applaunch

## Known issues

- This build is experimental.
- It is designed for /dev/fb1.
- The wrapper assumes the PicoCalc keyboard is /dev/input/event0.
- Some icons may still need cleanup.
- Audio is not fully adapted yet.

## Credits

Based on M5CardputerZero APPLaunch.

Adapted for PicoCalc / ZeroCalc.
