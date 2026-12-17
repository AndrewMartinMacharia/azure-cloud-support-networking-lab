# Publishing, security, and cleanup checklist

## Repository release

- [ ] Review README and technical docs for factual accuracy.
- [ ] Review and redact screenshots before placing any files in `evidence/`.
- [ ] Ensure no credentials, SSH private keys, personal email addresses, subscription IDs, tenant IDs, or tokens appear in files or Git history.
- [ ] Verify all Markdown links and GitHub Mermaid diagrams render correctly.
- [ ] Upload the repository to a GitHub account and confirm it opens publicly as intended.
- [ ] Add the repository URL to the appropriate technical-support/cloud resume version only after publication.
- [ ] Keep the full, unredacted engineering journal private.

## Technical limitations to retain in public claims

- [ ] No live negative-source connection attempt was performed.
- [ ] Health-check script is manually executed, **not** continuously scheduled.
- [ ] Failure-side exit code was not separately captured, although the output identified failure.
- [ ] Resource Health email Action Group test was `Unknown` twice, and **no notification email** arrived.
- [ ] Python's temporary `nohup` process was not made reboot-persistent.

## Azure billing and resource cleanup

- [x] Both VMs user-confirmed **Stopped (deallocated)** at end of lab practical.
- [ ] Before reported Free Trial expiry **December 18, 2026**, review actual Cost Management charges, retained disks, and all resources in `rg-cloudsupport-lab-cc-01`.
- [ ] Preserve any Azure configuration data or evidence you need.
- [ ] Delete the lab resource group if no longer needed and if ready for the destructive action.
- [ ] Verify resources are removed and check subsequent costs.

**Reminder:** Budget alerts do not automatically cap costs. Deallocation does not necessarily remove storage and other charges. No cleanup action has been performed by this document.

## Evidence preparation update (December 13, 2026)

- [x] Selected screenshots showing NSG configuration, IP flow verification, HTTP 200, deliberate application failure, recovery, and Azure alert status.
- [x] Included cropped screenshots that do not display personal email addresses, subscription/tenant IDs, OTP values, or keys.
- [x] Distinguished hypothetical Network Watcher policy simulations from observed cross-subnet HTTP requests.
- [x] Noted that `UNHEALTHY` was observed but its nonzero exit code was not separately captured.
- [x] Excluded the personal engineering journal from the public repository.
- [ ] Owner performs final human privacy review of all 12 images.
- [ ] Owner creates GitHub repository and publishes only after review.
- [ ] Owner confirms Azure resource deletion/billing status before trial expiry (reported December 18, 2026). Both VMs were user-confirmed deallocated, but associated resources may remain billable.
