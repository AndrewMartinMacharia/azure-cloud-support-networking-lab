# Architecture and design decisions

## Problem and objectives

Build a minimal Azure environment to investigate internal application reachability while avoiding public VM IP addresses. Separate the roles of **requesting client**, **application server**, and **network security policy** so that a failed HTTP request can be investigated systematically.

## Deployed components

| Component | Configuration | Lab purpose |
|---|---|---|
| Azure region | Canada Central | Single-region lab |
| Resource group | `rg-cloudsupport-lab-cc-01` | Group lab resources for management and cleanup |
| VNet | `vnet-cloudsupport-01`, `10.20.0.0/16` | Private network |
| Client subnet | `snet-client`, `10.20.2.0/24` | HTTP requester/health checker |
| App subnet | `snet-app`, `10.20.1.0/24` | HTTP server and restricted inbound traffic |
| Client VM | `vm-client-01`, `10.20.2.4` | Executes `curl` and Bash check |
| App VM | `vm-app-01`, `10.20.1.4` | Python HTTP server on TCP/8080 |
| VM OS/size | Ubuntu 24.04 LTS ARM64, `Standard_B2pts_v2` | Linux administration and cost control |
| Administrative access | Azure Bastion Developer, SSH keys | No VM public IPs |
| App subnet NSG | `nsg-app` | Priority-based TCP/8080 allow/deny |
| App NIC NSG | `vm-app-01-nsg` on `vm-app-0196` | Additional evaluated security boundary |
| Resource Health rule | `alert-vm-app-platform-unavailable` | Platform-initiated VM unavailability signal |
| Action Group | `ag-cloudsupport-email` | Configured email notification, delivery unverified |

## Verified application path

1. `vm-client-01` initiates an HTTP request from the client subnet to `10.20.1.4:8080`.
2. App subnet policy allows source `10.20.2.0/24` on TCP/8080 under `Allow-Client-App-8080` (priority 200).
3. The NIC-level NSG's default VNet allow rule also permits the inspected connection; NSG diagnostics independently showed both evaluations.
4. The Python server listens on the App VM's **private IP**, accepts the request, and returns HTTP 200 and `Azure Cloud Support Lab - Application Server Online`.

```mermaid
sequenceDiagram
    participant Client as vm-client-01 (10.20.2.4)
    participant Subnet as nsg-app (snet-app)
    participant NIC as vm-app-01-nsg
    participant App as vm-app-01 (10.20.1.4:8080)
    Client->>Subnet: HTTP request to TCP/8080
    Note over Subnet: Priority 200 allow matches
    Subnet->>NIC: Evaluated inbound flow
    Note over NIC: Default AllowVnetInBound matches
    NIC->>App: Deliver TCP connection
    App-->>Client: HTTP 200 + expected content
```

The diagram depicts the logical policy evaluations and tested application path. It does **not** imply packet capture or proof of an internal Azure processing sequence.

## Design tradeoffs

**Two subnets rather than one:** Clear separation between client and application traffic, with CIDR-based application rules. The project did not need peering, VPN, or additional VNets.

**Private VMs and Bastion:** No VM public IP address was assigned. Bastion was used for interactive administration, not as an HTTP proxy for the health check.

**Linux test service:** `python3 -m http.server` offered a lightweight test endpoint; it is not production hardened. It required manual restart after VM deallocation/restart, which led to incident NET-004.

**Monitoring distinction:** Azure Resource Health reports Azure-side health, whereas the private HTTP endpoint was checked from another VM using `curl`. The two checks answer different questions.

**Cost controls:** Used a Free Trial subscription, budget alerts, small VM size, and manual VM deallocation. A budget alert is not a cost cap. Stopping compute does not necessarily stop storage or other service charges. VMs were user-confirmed deallocated after the December 6 lab. Final resource cleanup is pending.

## Evidence limitations

No live HTTP test was executed from an unauthorized third subnet. The denied source was simulated using Network Watcher. The HTTP checks were manual and snapshot-based; no uptime percentage or response-time SLA was measured. The alert's email delivery remains unverified.
