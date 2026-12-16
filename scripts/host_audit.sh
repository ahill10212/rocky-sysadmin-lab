#!/usr/bin/env bash
# host_audit.sh - basic health audit for lab hosts
# Exit codes: 0 = OK, 1 = WARN, 2 = CRIT
set -uo pipefail

status=0
warn() { echo "WARN: $*"; if (( status < 1 )); then status=1; fi; }
crit() { echo "CRIT: $*"; status=2; }
ok()   { echo "OK:   $*"; }

# 1. Root filesystem usage
use=$(df --output=pcent / | tail -1 | tr -dc '0-9')
if (( use >= 90 )); then crit "/ at ${use}%"
elif (( use >= 80 )); then warn "/ at ${use}%"
else ok "/ at ${use}%"; fi

# 2. SELinux mode
mode=$(getenforce)
if [[ $mode == Enforcing ]]; then ok "SELinux $mode" 
else crit "SELinux $mode"; fi

# 3. firewalld running
if systemctl is-active --quiet firewalld; then ok "firewalld active" 
else crit "firewalld not active"; fi

# 4. Failed systemd units
failed=$(systemctl --failed --no-legend | wc -l)
if (( failed == 0 )); then ok "no failed units" 
else warn "${failed} failed unit(s)"; fi 

exit "$status"
