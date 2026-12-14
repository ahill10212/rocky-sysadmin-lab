# Postmortem: web01 test app stopped during Phase 3 block test (2026-12-08)

## Summary
During the infra01 block test, a second node got curl exit 7 (connection
refused) from web01:8080. The firewall was not the cause: the app was not running.

## Timeline (America/New_York)
- 16:01 Baseline: infra01 and control01 both get "hello from web01", exit 0.
- 16:05 Runtime drop rule added for 192.168.56.14 -> 8080.
- 16:13 infra01 exit 28 (expected). Second test exit 7 (unexpected).
- 16:16 web01 `ss -tlnp | grep 8080` empty: nothing listening.
- 16:24 Restart attempt looked "hung"; Ctrl+C pressed.
- 16:25 server.log: "Serving HTTP on 0.0.0.0 port 8080" then "Keyboard interrupt".
- 16:29 Restarted with nohup + &; ss shows python3 on 8080; control01 exit 0.

## Cause
The app (python3 -m http.server) ran in the foreground of an SSH session.
A foreground process is tied to its terminal: Ctrl+C (SIGINT) or closing
the session (SIGHUP) kills it. The "hang" on restart was the server running
normally in the foreground, because the trailing & was missing.

## Fix
cd ~/app && nohup python3 -m http.server 8080 > ~/app/server.log 2>&1 &

## Prevention
- Read the curl exit code first: 7 = service not listening, 28 = firewall/network.
- Check `ss -tlnp` before blaming the firewall.
- Long-running services belong in systemd or containers (Phase 6), not a shell.
  nohup does not survive a reboot.
