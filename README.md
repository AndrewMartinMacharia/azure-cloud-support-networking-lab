# Azure Cloud Support & Networking Lab

**Portfolio project | Microsoft Azure, Linux, network security, incident response, and application health checks**  
**Hands-on lab:** November 18 to December 6, 2026 | **Region:** Canada Central  
**Focus:** Junior Cloud Support, Application Support, Technical Support, and Network Analyst skills

## Project overview

Designed and operated a small, **private Azure application environment** consisting of two Linux virtual machines in separate subnets. The project explored a practical support question: **when a user cannot reach an internal application, is the cause networking, security policy, the application process, or Azure infrastructure?**

I built the environment, validated the intended network rules, investigated application failures using Linux and Azure tools, and implemented a Bash-based HTTP health check. I then deliberately stopped the application, observed the failure from the client, restored the service, and verified recovery.

> **Scope:** This was a learning lab, not a production deployment. The HTTP service used Python's development server. Health checks were run **manually**, not on an automated schedule. Azure Action Group email delivery remains **unverified**.

## Architecture


```mermaid
flowchart LR
    Admin["Administrator"]
    Bastion["Azure Bastion Developer"]

    subgraph Azure["Azure Canada Central"]
        subgraph VNet["vnet-cloudsupport-01 (10.20.0.0/16)"]
            subgraph ClientSubnet["snet-client (10.20.2.0/24)"]
                Client["vm-client-01 (10.20.2.4)"]
            end
            subgraph AppSubnet["snet-app (10.20.1.0/24)"]
                NSG["nsg-app (TCP 8080 rules)"]
                App["vm-app-01 (10.20.1.4:8080)"]
            end
        end
    end

    Admin --> Bastion
    Bastion -.-> Client
    Bastion -.-> App
    Client -->|"HTTP 8080"| App
    NSG -.-> App
```


- **Virtual network:** `10.20.0.0/16`, with separate `snet-client` (`10.20.2.0/24`) and `snet-app` (`10.20.1.0/24`) subnets.
- **Compute:** Two Ubuntu Server 24.04 ARM64 VMs, `Standard_B2pts_v2`, using **private IP addresses only**. SSH administration used **Azure Bastion Developer**.
- **Security:** The application subnet's NSG permits TCP/8080 from the client subnet at priority **200** and denies other sources on that port at priority **300**. A separate NIC-level NSG was also evaluated.
- **Application:** Python HTTP server bound to `10.20.1.4:8080`. The client accessed it using `curl` over the private network.

See [architecture decisions](docs/architecture.md) and [network policy validation](docs/network-security.md).

## What I verified

| Area | Observed result | Evidence boundary |
|---|---|---|
| End-to-end client request | Client VM received **HTTP 200** and the expected application message | Successful test at the time of execution |
| Allowed subnet flow | Network Watcher reported **Allow** for `10.20.2.4 → 10.20.1.4:8080` | NSG diagnostics separately showed the custom subnet allow rule |
| Denied source | IP flow verify reported **Deny** for hypothetical source `10.20.3.10` | Policy simulation only; no third VM tested live |
| Restart-related outage | Client received **Connection refused**; App VM had no listener on port 8080 | Diagnosed and resolved in NET-004 |
| Application health script | Printed `HEALTHY` with exit code **0** after checking HTTP status and response content | Manually executed from the Client VM |
| Controlled outage | After stopping Python, the client script printed `UNHEALTHY` on connection failure | Failure-path exit code not separately captured |
| Recovery | After restarting Python, client script again printed `HEALTHY`, exit code **0** | Recovery verified from another subnet |
| Azure Resource Health alert | Alert rule enabled and linked to subscribed email Action Group | Two notification tests returned `Unknown`; no test email arrived |

## Troubleshooting highlights

**NET-004: Connection refused after VM restart.** The private HTTP endpoint was unavailable after deallocation and startup. Instead of assuming an NSG fault, I checked the App VM's listeners (`ss`) and processes (`pgrep`). The Python server was not running. I relaunched it with `nohup` bound to the private IP, then verified HTTP 200 locally and from the Client VM. This demonstrated that `nohup` survives SSH disconnection but does **not** establish a boot-time service. [Read incident report](docs/incident-net-004.md).

**Controlled application failure and recovery.** I stopped only the Python HTTP process while the VM stayed running, then used the Client VM health-check script to identify the failure. Restarting the server restored the correct response. This demonstrated why VM availability and application availability are different signals. [Read experiment](docs/controlled-health-check.md).

## Application health-check script

The [`scripts/check-app-health.sh`](scripts/check-app-health.sh) script requests the private URL with bounded timeouts, verifies that `curl` completed, requires HTTP **200**, and compares the response against the expected page text. It prints `HEALTHY` or `UNHEALTHY` and returns a process exit status. This script was tested manually, while both VMs were running; it is **not a continuously running monitoring service**.

```text
HEALTHY: HTTP 200 and expected application content
Exit code: 0
```

## Monitoring and operational findings

I reviewed Azure Activity Log, CPU and VM Availability metrics, Resource Health, and Service Health context. Deliberate VM start/deallocation operations explained observed gaps without enough evidence to claim a platform incident.

I configured a **Resource Health** alert for platform-initiated VM unavailability and associated an email Action Group. The recipient was verified and marked `Subscribed`, but **two Action Group tests returned `Unknown` and no test email was received**. I therefore do not claim that end-to-end email notifications work. [Monitoring notes](docs/monitoring.md).

## Evidence gallery

Below are representative **cropped screenshots from the lab**, linked to the detailed evidence guide. They document snapshots and controlled tests, not continuous monitoring.

| Network security | Application availability | Monitoring limitations |
|---|---|---|
| [NSG allow/deny rules](evidence/01-nsg-inbound-rules.png) | [HTTP 200 from Client VM](evidence/05-cross-subnet-http-200.png) | [Resource Health alert enabled](evidence/11-resource-health-alert-enabled.png) |
| [Denied flow simulation](evidence/03-network-watcher-deny-test.png) | [Unhealthy response on stopped server](evidence/08-health-check-unhealthy.png) | [Notification test inconclusive](evidence/12-action-group-test-unknown.png) |
| [Allowed flow simulation](evidence/02-network-watcher-allow-test.png) | [Recovered: exit code 0](evidence/10-health-check-recovered.png) | [Evidence boundaries and privacy review](evidence/README.md) |

**Evidence note:** The original controlled-failure output shows `UNHEALTHY`, but the nonzero exit code was not separately captured at that stage. Do not describe that particular exit code as screenshot-verified.

## Skills demonstrated

Azure VNet/subnets and NSGs, Azure Bastion, Network Watcher IP flow verify and NSG diagnostics, Linux processes and listening sockets, HTTP/TCP troubleshooting, Bash scripting, incident investigation, monitoring-signal interpretation, and cost-conscious resource management.

## Limitations and next steps

- The application runs on a development HTTP server; automatic reboot recovery via `systemd` was **not** implemented.
- The Bash health check was **not** scheduled, centrally collected, or connected to an alert-delivery mechanism.
- Unauthorized-source denial was evaluated by Network Watcher, not by deploying a third VM.
- Email notification delivery for the Azure alert remains unverified.
- Both VMs were confirmed **Stopped (deallocated)** after the December 6 exercise. Other retained resources can still incur charges. Final cleanup/billing review remains pending before the reported **December 18, 2026** trial expiration.

## Repository guide

| File | Purpose |
|---|---|
| [Architecture](docs/architecture.md) | Inventory, topology, and design decisions |
| [Network security](docs/network-security.md) | NSG rules and diagnostic validation |
| [NET-004 incident](docs/incident-net-004.md) | Investigation and fix of the restart outage |
| [Controlled health check](docs/controlled-health-check.md) | Healthy → unhealthy → recovered experiment |
| [Monitoring](docs/monitoring.md) | Azure signals, alert rule, and unresolved notification issue |
| [Health-check script](scripts/check-app-health.sh) | Bash source used in the lab |
| [Evidence guide](evidence/README.md) | Cropped, reviewed lab screenshots and verification notes |
| [Publication and cleanup](docs/publishing-checklist.md) | Privacy and Azure cost checklist |

**Security:** This repository intentionally excludes SSH private keys, credentials, access tokens, subscription IDs, and personal contact information. Private IP addresses are illustrative addresses from my own lab. The underlying engineering journal is not included because it has not been reviewed for public distribution.
