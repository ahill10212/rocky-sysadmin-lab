# Runbook: rolling security patch

**When:** monthly, or when a critical advisory is published.

## Steps (from control01, in ansible/)
1. Snapshot web01, data01, infra01 (powered off) as `pre-patch`.
2. Check pending: `ansible rocky -b -a "dnf -q updateinfo list --security"`
3. Patch: `ansible-playbook patch.yml` (serial: 1, one node at a time; reboots only if needs-restarting says so).
4. Verify: rerun step 2 (expect empty), `ansible-playbook patch.yml` again (expect changed=0).
5. Check services: `curl -sI 192.168.56.11 | head -1` (expect 200), Prometheus targets page all up.

## If a node fails
The play stops at that node, so the others stay untouched. Fix it or roll it back to `pre-patch`, then rerun.

## Lesson learned
Rocky minimal lacks `needs-restarting`; patch.yml installs yum-utils first.
