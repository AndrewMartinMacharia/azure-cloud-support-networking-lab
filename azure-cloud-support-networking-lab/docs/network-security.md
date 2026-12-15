# Network security policy and diagnostics

## Application subnet rules

The NSG `nsg-app` is associated with `snet-app` (`10.20.1.0/24`). Two custom inbound rules were verified:

| Priority | Rule | Source | Destination | Protocol / destination port | Action |
|---:|---|---|---|---|---|
| 200 | `Allow-Client-App-8080` | `10.20.2.0/24` | `10.20.1.0/24` | TCP / 8080 | Allow |
| 300 | `Deny-Other-App-8080` | Any | `10.20.1.0/24` | TCP / 8080 | Deny |

Azure evaluates NSG rules in priority order for a matching flow, with lower numbers taking precedence. The deny rule targets **TCP/8080**, not every service on the VM. The custom allow precedes the broader deny.

## Diagnostic results

- Network Watcher IP flow verify returned **Allow** for simulated inbound TCP from `10.20.2.4` to `10.20.1.4:8080`, displaying `AllowVnetInBound` in the result.
- IP flow verify returned **Deny** for hypothetical `10.20.3.10 → 10.20.1.4:8080` and attributed it to `Deny-Other-App-8080`.
- NSG diagnostics further showed **`Allow-Client-App-8080` matched at the subnet** and **default `AllowVnetInBound` matched at the NIC NSG** for the authorized source. Azure Virtual Network Manager evaluation also reported Allow for that case.
- A **real** HTTP request from `vm-client-01` to the App VM returned 200 and the expected content.

The difference between the rule name displayed by IP flow verify and the per-NSG diagnostics is recorded without asserting unverified internal selection details.

## Interpretation and limitations

A permitted NSG flow does not prove an application is listening. This was demonstrated when the HTTP client received `Connection refused` while the server process was stopped. No live unauthorized-source VM or HTTP request was deployed; the deny was validated **only as a policy evaluation**.
