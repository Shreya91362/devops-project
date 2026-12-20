# Server Health Monitor — DevOps Mini Project

## Project Overview

The Server Health Monitor is a Flask-based web application deployed on an Ubuntu virtual machine using production-oriented DevOps practices.

The project demonstrates Linux server administration, application deployment, networking, security, shell scripting, infrastructure automation, monitoring and Git-based version control.

**Developed by:** Shreya Kirdat  
**Course:** DevOps 1 — STDE202  
**University:** Vijaybhoomi University

## 1. Project Objectives

- Deploy a Python web application on a Linux server.
- Configure Gunicorn as a production application server.
- Implement Nginx as a reverse proxy.
- Secure the server using SSH keys and UFW.
- Monitor server resources and application availability.
- Automate server configuration using shell scripting.
- Implement Git branching, pull requests and conflict resolution.

## 2. Technology Stack

| Technology | Purpose |
|---|---|
| Ubuntu 24.04 | Server operating system |
| VirtualBox | Virtualization |
| Python | Application programming |
| Flask | Web application framework |
| Gunicorn | WSGI application server |
| Nginx | Reverse proxy |
| systemd | Service management |
| UFW | Firewall management |
| OpenSSH | Secure remote access |
| Bash | Automation and monitoring |
| Cron | Scheduled monitoring |
| psutil | System resource monitoring |
| Git and GitHub | Version control |

## 3. System Architecture

```mermaid
flowchart TD
    A[Windows Host Browser] -->|HTTP Port 8080| B[VirtualBox NAT Port Forwarding]
    B -->|Guest Port 80| C[UFW Firewall]
    C --> D[Nginx Reverse Proxy]
    D -->|127.0.0.1:8000| E[Gunicorn]
    E --> F[Flask Application]
    F --> G[CPU RAM Disk and Uptime]
    H[systemd] -->|Manages| E
    I[Cron] -->|Every 5 minutes| J[Monitoring Script]
    J -->|Health Check| D
    J --> K[Monitoring Log]
    L[Windows SSH Client] -->|Host Port 2222| B
    B -->|Guest Port 22| M[SSH Server]
```

## 4. Repository Structure

```text
devops-project/
├── app/
│   ├── app.py
│   ├── requirements.txt
│   └── templates/
│       └── index.html
├── configs/
│   ├── .env.example
│   ├── nginx.conf
│   ├── webapp.service
│   ├── ssh-hardening.conf
│   └── webapp-monitor.cron
├── scripts/
│   ├── setup.sh
│   └── monitor.sh
├── docs/
│   ├── security.md
│   ├── troubleshooting.md
│   ├── monitoring.md
│   ├── automation.md
│   ├── deployment-summary.md
│   └── merge-conflict.md
├── .gitignore
└── README.md
```

## 5. Installation and Deployment

### Prerequisites

- Ubuntu 24.04 virtual machine
- Internet connectivity
- Administrative privileges
- Git
- VirtualBox for the demonstrated host and guest configuration

### Clone the Repository

```bash
git clone https://github.com/Shreya91362/devops-project.git
cd devops-project
```

### Run Automated Setup

```bash
chmod +x scripts/setup.sh
sudo bash scripts/setup.sh
```

The setup script installs required packages, configures the application, creates a dedicated service account, configures Gunicorn and Nginx, enables firewall rules and schedules monitoring.

SSH key configuration and hardening must be completed separately after verifying key-based authentication.

## 6. Application Access

From the Ubuntu virtual machine:

```text
http://127.0.0.1
```

From the Windows host using VirtualBox port forwarding:

```text
http://127.0.0.1:8080
```

Application health endpoint:

```bash
curl -i http://127.0.0.1/health
```

Expected response:

```json
{
  "application": "Server Health Monitor",
  "status": "healthy"
}
```

## 7. Networking Configuration

| Service | Host Port | Guest Port |
|---|---|---|
| SSH | 2222 | 22 |
| HTTP | 8080 | 80 |
| Gunicorn | Not exposed | 8000 (loopback only) |

Gunicorn listens on 127.0.0.1:8000. Nginx receives incoming HTTP requests and forwards them to Gunicorn.

## 8. Security Implementation

- Dedicated non-login webapp service account.
- Restricted application and configuration file permissions.
- SSH key-based authentication.
- SSH password authentication and root login hardening.
- UFW firewall with default-deny incoming policy.
- Restricted backend application access.
- Environment-based application configuration.
- Sensitive files excluded using .gitignore.

The firewall permits ports 22, 80 and 443. HTTPS is permitted but TLS certificate configuration has not been implemented.

## 9. Monitoring and Automation

The monitoring script checks:

- CPU utilization
- RAM utilization
- Disk utilization
- Application health endpoint
- Nginx service status
- Webapp service status

Default warning thresholds:

| Resource | Threshold |
|---|---|
| CPU | 80% |
| RAM | 80% |
| Disk | 85% |

Execute monitoring manually:

```bash
sudo -u webapp /usr/local/bin/webapp-monitor
```

View monitoring logs:

```bash
sudo tail -n 20 /var/log/webapp/monitor.log
```

Cron executes the monitoring script automatically every five minutes.

## 10. Service Management

Check service availability:

```bash
systemctl is-active webapp nginx cron ssh
```

Check application service status:

```bash
sudo systemctl status webapp
```

Restart the application:

```bash
sudo systemctl restart webapp
```

Validate Nginx configuration:

```bash
sudo nginx -t
```

Check listening ports:

```bash
sudo ss -ltnp
```

## 11. Troubleshooting

A deliberate backend failure was introduced by stopping the webapp service.

Nginx returned HTTP 502 Bad Gateway because the Gunicorn backend was unavailable.

The issue was diagnosed using systemctl, curl, ss, Nginx error logs and journalctl.

The application was restored by restarting the webapp service and verifying an HTTP 200 response.

A package manager lock issue encountered during automation testing was also investigated and resolved.

## 12. Automation Testing

The setup script was successfully executed twice on the existing Ubuntu virtual machine.

| Test | Result |
|---|---|
| First successful execution | 94 seconds |
| Second successful execution | 71 seconds |
| Setup exit code | 0 |
| Application health | HTTP 200 |
| Service account preserved | Passed |
| Environment configuration preserved | Passed |
| Monitoring logs preserved | Passed |
| Duplicate firewall rules | None |
| Required services active | Passed |

Repeated execution demonstrated idempotency for the tested configurations.

## 13. Git Workflow

The project uses feature branches for application development, deployment, security, troubleshooting, monitoring, automation and documentation.

Changes were committed and integrated through GitHub pull requests.

A deliberate merge conflict was created by modifying the same documentation line in separate branches. The conflict was manually resolved while preserving relevant information from both branches.

## 14. Detailed Documentation

- [Security Configuration](docs/security.md)
- [Troubleshooting](docs/troubleshooting.md)
- [Monitoring and Cron](docs/monitoring.md)
- [Server Setup Automation](docs/automation.md)
- [Deployment Summary](docs/deployment-summary.md)
- [Git Merge Conflict](docs/merge-conflict.md)

## 15. Limitations

- Fresh-VM deployment has not yet been independently verified.
- TLS certificates and HTTPS termination are not configured.
- Redeployment may briefly interrupt application availability.
- SSH hardening requires separate key verification.
- Automated setup does not perform a complete operating system upgrade.

## 16. Conclusion

The project demonstrates the deployment and management of a web application using practical DevOps principles.

Linux administration, networking, security, reverse proxy configuration, service management, monitoring, automation and version control were integrated into a functional server deployment.

Successful testing demonstrated application availability, repeatable configuration, automated monitoring and effective troubleshooting.
