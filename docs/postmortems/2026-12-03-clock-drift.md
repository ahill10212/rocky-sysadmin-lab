# Postmortem: clock drift on all lab VMs (2026-12-03)

## Summary
On 2026-12-03, the system clocks on all three lab VMs were wrong: data01 was
about 16.5 hours slow, and web01 and control01 were about 3 days behind (Nov 30).
chronyd was running on every host but would not correct offsets that large.
All hosts were stepped back into sync, and chrony was reconfigured to prevent a repeat.

## Impact
- Wrong log and journal timestamps on all three hosts
- Wrong Git commit dates on control01 since Nov 30
- Risk of TLS certificate errors and misleading Ansible facts

## Detection
Detected during the Phase 1 users test on data01. `ls -l /data` showed
`test-dana` timestamped Dec 2 19:24, while the real date was Dec 3.
`chronyc tracking` confirmed data01's clock was 59620 s (about 16.5 h) slow.
`ansible rocky -m command -a "timedatectl"`, plus `timedatectl` on control01,
found web01 and control01 about 3 days behind.

## Timeline (EST, approximate)
- 12:01 Wrong timestamp noticed on /data/test-dana (data01)
- 12:05 data01: `chronyc makestep`; offset 59620 s -> 0
- 12:23 data01: `System clock synchronized: yes`; `rtcsync` confirmed in chrony.conf
- 12:28 Fleet check: web01 and control01 found about 3 days behind
- 12:30 web01 (Ansible) and control01 (by hand): `chronyc makestep`
- 13:05 `makestep 1.0 -1` pushed to web01/data01 with Ansible; second run `changed: false`
- 13:06 control01 updated by hand; chronyd restarted on all hosts
- 13:13 All three hosts: `System clock synchronized: yes`

## Root cause
The VMs were paused or restored from saved state, so the guest clocks froze
while real time moved on. chrony's default `makestep 1.0 3` only allows a
clock step during the first 3 updates after start. After that it slews, and
slewing hours or days would take far too long. chronyd logged the problem
(`System clock wrong by 45412 sec`, falsetickers, no majority) but did not step.

## Contributing factors
- VirtualBox on Apple Silicon has no Guest Additions to resync guest time.
- The virtual RTC ignores writes: right after `hwclock --systohc`,
  `hwclock --show` read about 20 h ahead. It also runs about 2x fast.
  The RTC cannot be trusted on this platform.
- "chronyd active" was taken as "time is correct". Running is not synced.

## Resolution
`chronyc makestep` on each host, then verified with `timedatectl` and
`chronyc tracking`.

## Prevention
- Set `makestep 1.0 -1` (step at any time if off by more than 1 s) on all hosts.
  Pushed with Ansible `lineinfile`: dry run (`--check --diff`), apply, then a
  second run showing `SUCCESS` / `changed: false`. chronyd restarted to load it.
  Suitable for a lab; production would usually keep the default.
- Shut VMs down cleanly (`sudo systemctl poweroff`); avoid save state and pausing.
- Take snapshots with VMs powered off.
- TODO: move the chrony setting into the os_baseline role (template + handler).

## Lessons
- Check `timedatectl` early on any VM, especially after a restore.
- A daemon reads its config only at start, so a config change needs a restart (or reload).
- Fix the cause across the fleet, not just the one host where it was noticed.
