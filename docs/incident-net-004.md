# Incident NET-004: Connection refused after VM restart

**Date:** November 29, 2026  
**Environment:** Private Azure Linux application lab  
**Impact:** Test application unavailable to the internal Client VM; no production users  
**Status:** Resolved and client-side recovery verified

## Symptom

An HTTP request from `vm-client-01` to `http://10.20.1.4:8080/` failed with **Connection refused** after the VM had been deallocated and started again.

## Investigation and observations

1. Reproduced the failed request from `vm-client-01`.
2. Connected to `vm-app-01` via Bastion to inspect the application host.
3. `ss -lnt | grep ':8080'` returned no listener on TCP/8080.
4. `pgrep -af '[p]ython3 -m http.server'` showed no running Python HTTP server process.
5. The server had originally been launched manually using `nohup`, not installed as a boot-time service.

## Diagnosis

The stopped service, rather than an observed NSG denial, explained the connection refusal. `nohup` can let a background process survive SSH-session termination; it does **not** configure automatic startup after VM deallocation and restart.

## Remediation

On `vm-app-01`:

```bash
mkdir -p ~/cloudsupport-logs
nohup python3 -m http.server 8080 --bind 10.20.1.4 \
  --directory "$HOME/cloudsupport-app" \
  >> "$HOME/cloudsupport-logs/server-private.log" 2>&1 < /dev/null &
```

Then confirmed the listener with `ss -lnt | grep ':8080'`.

## Verification and outcome

- Local App VM HTTP request: **200 OK**, expected application text.
- Remote Client VM request: **200 OK**, expected application text.
- No NSG rules, routes, or public IPs needed modification.

## Preventive action proposed, not implemented

Configure a supervised service with a `systemd` unit or use production-appropriate hosting to restore the application after reboot. Do not interpret the manual restart as a permanent fix to boot-time availability.
