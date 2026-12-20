:::writing{variant="document" id="76382"}
# Troubleshooting and Service Recovery

## 1. Objective

The objective of this activity was to simulate an application failure and demonstrate a systematic troubleshooting and recovery process.

## 2. Initial Condition

Before introducing the failure, both Nginx and Gunicorn were running successfully. The application was accessible through the browser, and the health endpoint returned HTTP 200 OK.

## 3. Simulated Failure

The application service was intentionally stopped using:

`sudo systemctl stop webapp`

This simulated backend application unavailability while keeping the Nginx reverse proxy operational.

## 4. Observed Problem

After stopping the service, the website returned a 502 Bad Gateway error. The health endpoint also returned HTTP status code 502.

## 5. Diagnostic Process

The following commands were used to investigate the issue:

- `systemctl status nginx` — Checked whether Nginx was running.
- `systemctl status webapp` — Checked the backend application status.
- `ss -ltnp` — Examined listening network ports.
- `curl` — Tested HTTP responses and backend connectivity.
- `tail` — Examined Nginx error logs.
- `journalctl` — Examined systemd service logs.

## 6. Root Cause

The Gunicorn application service was intentionally stopped. As a result, no application was listening on port 8000. Nginx could not establish a connection with the upstream application server and returned a 502 Bad Gateway error.

## 7. Resolution

The application service was started using:

`sudo systemctl start webapp`

The service status and listening ports were verified again.

## 8. Recovery Verification

After restoring the service, the health endpoint returned HTTP 200 OK, and the monitoring dashboard became accessible again.

## 9. Lessons Learned

This activity demonstrated the importance of checking service status, network ports and application logs before attempting to fix a problem. It also highlighted the importance of monitoring application availability to identify failures quickly.

## 10. Evidence

Add actual terminal outputs, timestamps and screenshots showing the application before failure, during failure and after recovery.
:::
