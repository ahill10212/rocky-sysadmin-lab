# Runbook: /data usage alert (data01)

## What this alert means
Every 15 minutes, `data-usage-check.timer` runs a check of the /data
filesystem on data01. At 80% usage or more, it logs
`WARNING: /data at N% (threshold 80%)` with the tag `data-usage`, exits 1,
and systemd marks `data-usage-check.service` as failed.
Known limitation: logs only, no notification yet (planned for Phase 7 monitoring).

## How to confirm (on data01)
- `journalctl -t data-usage -n 10 --no-pager`: recent WARNING lines, and when they started
- `systemctl --failed`: `data-usage-check.service` is listed
- `df -h /data`: Use% is 80 or higher. If it's lower, space was already freed; go to Verify.

## Find what is using the space
- `sudo du -xah /data | sort -h | tail -20`: the 20 biggest files and directories
- If df shows full but du doesn't add up: `sudo lsof +L1 /data` lists deleted files
  still held open by a process. Restart that process to free the space.

## Fix
1. Files not needed: delete or move them (check with the owner first). Then Verify.
2. Files needed: check the pool with `sudo vgs vg_data`
   - VFree > 0: `sudo lvextend -r -l +100%FREE /dev/vg_data/lv_data`
   - VFree = 0: snapshot, attach a new disk in VirtualBox, confirm its name with `lsblk`, then:
     `sudo pvcreate /dev/sdX`
     `sudo vgextend vg_data /dev/sdX`
     `sudo lvextend -r -l +100%FREE /dev/vg_data/lv_data`
3. XFS can grow but never shrink. Add only what is needed.

## Verify
- `df -h /data`: Use% below 80
- `sudo systemctl start data-usage-check.service`
- `journalctl -t data-usage -n 3 --no-pager`: newest line is `OK: /data at N%`
- `systemctl --failed`: service no longer listed

## Reference
- Script: /usr/local/bin/data-usage-check.sh
- Units: /etc/systemd/system/data-usage-check.{service,timer}
- Tested 2026-12-02: filled to 85% with fallocate, WARNING fired, fixed with lvextend, OK returned.
