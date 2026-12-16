# scripts

## host_audit.sh
Read-only health audit. Prints one line per check: OK, WARN or CRIT.

Checks: / usage (WARN >=80%, CRIT >=90%), SELinux Enforcing,
firewalld active, no failed systemd units.

| exit | meaning |
|------|---------|
| 0 | all checks OK |
| 1 | at least one WARN, no CRIT |
| 2 | at least one CRIT |

Run on all lab hosts from control01:
    cd ansible && ansible rocky -b -m script -a ../scripts/host_audit.sh
Ansible shows the exit code as "rc" and marks the host FAILED if rc is not 0.

Lesson: a typo on one check line ("command not found") still gave exit 0,
because a broken check never set status. Read the output, not only the exit code.

## log_triage.py
Counts lines matching error|fail|denied|critical (case-insensitive) and shows
the top 5 messages. Reads FILE, or stdin if no FILE is given.

| exit | meaning |
|------|---------|
| 0 | no matching lines |
| 1 | matching lines found |
| 2 | input error (e.g. file not found) |

Example: sudo journalctl -b --no-pager | ./scripts/log_triage.py
A match is not an incident: VM boot noise (NUMA, ACPI _OSC) is expected.
