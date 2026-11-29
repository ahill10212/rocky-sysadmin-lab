| Host | IP | OS | SELinux | Firewall | Disk layout | Time sync |
|---|---|---|---|---|---|---|
| control01 | 192.168.56.10 | Rocky 9.9 aarch64 | Enforcing | public: ssh | LVM root + swap | chrony synced |
| web01 | 192.168.56.11 | Rocky 9.9 aarch64 | Enforcing | public: ssh | CIS-style separate LVs | chrony synced |

- No failed systemd units on either host. FIPS off on web01.
- Ansible: user `ansible` on web01, key auth, NOPASSWD sudo. `ansible rocky -m ping` succeeds.
- Finding: web01 sshd `AllowUsers` blocked `ansible` until it was added.
