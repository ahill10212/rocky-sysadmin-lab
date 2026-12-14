# Runbook: block one host from the app port (web01:8080)

## Objective
Allow 192.168.56.0/24 to reach the app on web01:8080, except infra01 (.14).

## Change (web01)
firewall-cmd --zone=internal --add-rich-rule='rule family="ipv4" source address="192.168.56.14/32" port port="8080" protocol="tcp" drop'
Test, then: firewall-cmd --runtime-to-permanent
Drop/reject rich rules are evaluated before accept rules, so the /24 accept stays.

## Verify
curl -s -m 5 http://192.168.56.11:8080; echo "exit=$?"
- control01: "hello from web01", exit=0
- infra01: exit=28

## Diagnose: read the curl exit code
| exit | meaning | points to |
|------|---------|-----------|
| 0 | got a response | working |
| 7 | connection refused (active reply) | service not listening; check `ss -tlnp` |
| 28 | timeout (no reply) | firewall drop or network path |

## Seen during the test
Exit 7 from a node: `ss -tlnp | grep 8080` was empty. server.log showed
"Keyboard interrupt": the app was running in the foreground and got Ctrl+C.
Fix: `nohup python3 -m http.server 8080 > server.log 2>&1 &`. It does not survive a reboot.

## Rollback
firewall-cmd --permanent --zone=internal --remove-rich-rule='<same rule>' && firewall-cmd --reload

Evidence: web01/phase3/block-test.txt
