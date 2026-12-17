# rocky-sysadmin-lab

A rebuildable Rocky Linux 9.9 (aarch64) lab, built by hand first and then automated with Ansible.
Every change is backed by saved evidence, runbooks and postmortems in this repo.

**Tag:** `v1.0-rocky-baseline` · **CI:** ShellCheck, yamllint, ansible-lint (GitHub Actions)

## Lab

| Host      | IP             | Role                                                  |
|-----------|----------------|-------------------------------------------------------|
| control01 | 192.168.56.10  | Ansible control node, Git, CI tooling                 |
| web01     | 192.168.56.11  | Rootless Podman app behind HAProxy                    |
| data01    | 192.168.56.13  | LVM/XFS storage, systemd timer, backups               |
| infra01   | 192.168.56.14  | Prometheus + node_exporter monitoring                 |

VirtualBox on Apple Silicon, NAT plus host-only network. SELinux enforcing on every node.

## What's covered

| Phase | Topic | Evidence |
|-------|-------|----------|
| 1 | Storage: LVM, XFS, fstab by UUID, online `lvextend -r`; systemd service + timer disk alert | `data01/`, `docs/runbooks/data-usage-alert.md` |
| 2 | firewalld zones (internal/public split), SELinux labels, security patching | `*/phase2/` |
| 3 | Block one host from an app port with a rich rule, then diagnose | `web01/phase3/`, `docs/runbooks/block-host-from-app-port.md` |
| 4 | Bash and Python tooling with documented exit codes | `scripts/host_audit.sh`, `scripts/log_triage.py`, `scripts/README.md` |
| 5 | Ansible role `os_baseline` (chrony, sshd hardening, user via Vault), second run `changed=0` | `ansible/`, `docs/phase5-os_baseline-run2.txt` |
| 6 | Rootless Podman via Quadlet, HAProxy on :80, survives reboot | `web01/phase6/` |
| 7 | Prometheus + test alert, backup and verified restore, rolling patch playbook | `ansible/monitoring.yml`, `ansible/patch.yml`, `data01/phase7/`, `docs/runbooks/patching.md` |
| Sec | Gitleaks (no leaks), Trivy repo + image scans | `docs/security/` |

## Troubleshooting write-ups

Real failures, written up with timeline, cause, fix and prevention:

- `docs/postmortems/2026-12-02-data01-dbus-crash.md`: network down after reboot, D-Bus crash
- `docs/postmortems/2026-12-03-clock-drift.md`: clock drift on all VMs, fixed with chrony
- `docs/postmortems/2026-12-08-web01-app-stopped.md`: app killed by a closed terminal

## Run it

From control01:

    cd ansible
    ansible-playbook site.yml        # baseline: chrony, sshd hardening, users
    ansible-playbook monitoring.yml  # node_exporter + Prometheus
    ansible-playbook patch.yml       # rolling security patching, one host at a time

Vault password lives in `~/.vault_pass` on control01 and never in Git.

## Rules I kept

- SELinux enforcing everywhere, no FIPS.
- No secrets in Git (checked with Gitleaks).
- Every change done by hand once, then automated.
- One branch and PR per phase.
