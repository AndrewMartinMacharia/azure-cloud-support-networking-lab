# Monitoring and alert verification

## Monitoring signals reviewed

| Signal | What was checked | Limitation |
|---|---|---|
| Azure Activity Log | VM start and deallocation operations | Does not establish application response health |
| CPU metric | Recorded CPU observations and gaps | Low CPU does not imply HTTP success |
| VM Availability metric | Available and missing/unknown intervals | Missing points are not evidence of a platform outage by themselves |
| Resource Health | Customer-initiated allocation and deallocation events | Does not prove Python process status |
| HTTP probe from Client VM | Application response code and content | Manual; no continuous history |

The reviewed November 28–29 Resource Health evidence identified **customer-initiated** VM operations. No Azure platform incident was established from these observations.

## Configured Azure alert

| Field | Verified state |
|---|---|
| Alert name | `alert-vm-app-platform-unavailable` |
| Target | `vm-app-01` |
| Signal | Resource Health |
| Current status filter | Unavailable |
| Reason filter | Platform initiated |
| Alert rule | Enabled |
| Action Group | `ag-cloudsupport-email` |
| Recipient | Verified by learner; Azure UI showed `Subscribed` |
| Notification delivery | **Unverified** |

Two Action Group notification tests produced **Unknown** with an error about the test not completing. No test email was received. Therefore **configured** does not mean **proven to deliver**. This remains an open issue, not a confirmed root cause.

## Private application health checking

The application is bound to an internal private IP. A client VM performed the direct HTTP test and ran a Bash script to examine the status code and response body. The script was executed manually in healthy, deliberately failed, and recovered conditions. It is not registered as an Azure alert, not scheduled, and not proof of continuous monitoring.

## Proposed improvements

- Investigate Azure Action Group test delivery through official Azure support with timestamps and redacted screenshots, if continuing the lab.
- Evaluate a scheduled check, centralized logs, and alerts if there is a cost-justified reason to extend this learning project.
- Monitor the monitoring host itself, including missing observations when the Client VM is stopped.
- Add automatic server restart separately, e.g., with `systemd`.
