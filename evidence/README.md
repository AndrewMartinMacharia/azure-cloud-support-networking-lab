# Screenshot evidence and verification boundaries

These images were collected from the Azure Cloud Support & Networking Lab, November 2026 to December 2026. They are **cropped copies of user-provided terminal or Azure Portal screenshots**, not reconstructed or simulated imagery. The screenshots were selected to avoid exposing email addresses, tenant/subscription identifiers, access tokens, SSH keys, and verification codes. Cropping preserves the original evidence in the visible portions.

| Image | Observed evidence | What it does **not** establish |
|---|---|---|
| [01: NSG inbound rules](01-nsg-inbound-rules.png) | `nsg-app` priority 200 allows TCP/8080 from `10.20.2.0/24`, priority 300 denies other sources to the app subnet | Live traffic from an unauthorized subnet |
| [02: Allowed flow simulation](02-network-watcher-allow-test.png) | Network Watcher IP flow verify returns **Access allowed** for the simulated Client VM to App VM flow | A successful HTTP application response |
| [03: Denied flow simulation](03-network-watcher-deny-test.png) | Network Watcher IP flow verify returns **Access denied** for hypothetical `10.20.3.10` to TCP/8080 | A third VM actually attempted that connection |
| [04: NET-004 no listener](04-net004-no-app-listener.png) | App VM's Linux listener list does not contain port 8080 | The precise cause of all possible network failures |
| [05: Cross-subnet HTTP 200](05-cross-subnet-http-200.png) | Client VM receives HTTP 200 and the expected application text | Continuous uptime |
| [06: Healthy script result](06-health-check-healthy.png) | Manually run Bash script prints HEALTHY and exit code 0 | Automated recurring checks |
| [07: Controlled server stop](07-controlled-server-stopped.png) | Python HTTP process terminated; no listener on 8080 | An Azure-side outage |
| [08: Unhealthy script result](08-health-check-unhealthy.png) | Client's check encounters connection refusal and prints UNHEALTHY | An independently captured nonzero process exit code (not captured in this screenshot) |
| [09: Server restored](09-server-restored-listener.png) | Python server restarted and port 8080 listening on the App VM | Long-term process persistence across restarts |
| [10: Recovered script result](10-health-check-recovered.png) | Client script returns HEALTHY again with exit code 0 | Automated remediation |
| [11: Resource Health alert rule](11-resource-health-alert-enabled.png) | `alert-vm-app-platform-unavailable` displayed as Enabled | Successful email notification delivery |
| [12: Action Group test error](12-action-group-test-unknown.png) | Test reports Unknown and could not complete | A definitive root cause of test failure |

## Publication safety review

- **Images reviewed:** All 12 selected crops visually inspected or derived from inspected source images. Portal screenshots with visible subscription identifiers or personal email addresses were excluded. The email-verification screenshot containing an OTP prompt was excluded entirely.
- **Generic VM username:** `azureuser` appears in terminal evidence. This is the VM's generic Linux account name, not a personal name or password.
- **Private IPs:** `10.20.1.4` and `10.20.2.4` are RFC 1918 private addresses used to describe this lab topology. They are not Internet-routable credentials.
- **Proof boundaries:** An Azure Portal screenshot is evidence of what the portal displayed when captured, not a live audit or an assurance that settings still exist.
- **Do not upload:** Raw personal engineering journal, SSH private keys, `.pem` files, sign-in codes, billing details, or uncropped portal exports.

**Final human review required before public publication:** Inspect all evidence images once more for personal information. Decide whether the generic account names and exact private address ranges are appropriate for your public portfolio. If an image is reused elsewhere, repeat the privacy review on that copy.
