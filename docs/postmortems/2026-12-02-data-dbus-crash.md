## Summary
After adding an XFS filesystem on sdb, data01 was rebooted to test fstab.
dbus-broker crashed during boot, so NetworkManager never started and SSH
from the Mac failed. A full power off and cold boot fixed it.

## Root cause
dbus-broker died with SIGILL (signal 4, illegal instruction): the CPU was
asked to run bytes that aren't a valid instruction. Garbage return addresses
in the core dump stack trace suggest memory corruption at that moment.
A cold boot fixed it and no config changed, so the likely cause is a
VirtualBox/Apple Silicon glitch, not a package or config fault.
rpm -V dbus-broker systemd-libs: <no output (all files match the package database)

## Why one failure looked like a network problem
NetworkManager, logind and systemctl all depend on D-Bus. With D-Bus down,
NetworkManager failed with "dependency" and the NICs were never brought up.
The symptom (network down) was two layers above the cause (D-Bus crash).

## Lessons
- Check service status and journals before changing config.
- Follow "Dependency failed" down the chain to the first error.
- Tell a one-off glitch from a config fault: same config, clean cold boot, works.
