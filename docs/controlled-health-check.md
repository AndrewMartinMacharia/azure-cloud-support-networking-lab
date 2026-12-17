# Controlled application outage: detection and recovery

**Date:** December 6, 2026  
**Scope:** Manual test of a Bash HTTP health-check script against the private lab application.  
**Status:** Healthy baseline, failure detection, and recovery all observed.

## Detection logic

The script in [`../scripts/check-app-health.sh`](../scripts/check-app-health.sh):

1. Requests `http://10.20.1.4:8080/` with 3-second connection and 8-second overall timeouts.
2. Requires `curl` to exit successfully.
3. Requires HTTP status **200**.
4. Requires an exact line of expected application content.
5. Prints `HEALTHY` or `UNHEALTHY` and returns an appropriate process exit status.

## Recorded observations

| Stage | Action | What was observed |
|---|---|---|
| Healthy baseline | Run script from `vm-client-01` | `HEALTHY: HTTP 200 and expected application content`; exit `0` |
| Introduce failure | Stop Python process on `vm-app-01` using `pkill` | `ss` confirmed no listener on TCP/8080 |
| Failure detection | Run script from Client VM | `curl: (7) Failed to connect ...`; `UNHEALTHY: HTTP request could not complete` |
| Service recovery | Relaunch Python on the App VM, bound to `10.20.1.4:8080` | `ss` showed listener restored |
| Recovery verification | Run script again from Client VM | `HEALTHY: HTTP 200 and expected application content`; exit `0` |

**Accuracy note:** The failure output was captured, but an independent `echo "$?"` immediately following that failed script run was **not** captured. The script is written to return `1` for this case, but that specific exit code is not claimed as observed evidence.

## What it demonstrates

The VM can remain running while its application is unavailable. Testing from another subnet offers an end-user-like view that a local VM uptime check cannot provide. It also tests an actual HTTP response, rather than merely the ability to connect to TCP/8080.

## What it does not demonstrate

This is **manual, point-in-time checking**. There is no cron/systemd schedule, centrally monitored history, missed-heartbeat mechanism, production alerting, service-level objective, or verified email-delivery integration. If the Client VM is deallocated, its local script cannot execute.
