# Server Setup Automation

## 1. Objective

The objective of the automation script is to simplify server configuration and application deployment by reducing manual intervention and ensuring consistent configuration across repeated executions.

## 2. Automation Script

Script location: `scripts/setup.sh`

Execution command:

```bash
sudo bash scripts/setup.sh
```

The script performs the following operations:

- Installs required system packages.
- Creates a dedicated webapp service user.
- Creates application, configuration and logging directories.
- Deploys the Flask application.
- Creates and configures a Python virtual environment.
- Installs Python dependencies.
- Configures environment variables.
- Configures Gunicorn using systemd.
- Configures Nginx as a reverse proxy.
- Configures UFW firewall rules.
- Installs the monitoring script.
- Schedules monitoring through Cron.
- Verifies service availability and application health.

## 3. Error Handling

The script uses `set -euo pipefail` to detect command failures, undefined variables and pipeline errors.

An error trap reports the line number when an unexpected failure occurs.

Timestamped messages are displayed throughout execution to simplify troubleshooting.

## 4. Package Manager Lock Issue

During the initial execution, the script failed because the Ubuntu package manager was locked by an unattended upgrade process.

The error message was:

```text
Could not get lock /var/lib/dpkg/lock-frontend.
It is held by process 9262 (unattended-upgr).
```

The process was investigated using the ps, pstree and fuser commands.

The investigation identified an unattended-upgrade process operating in download-only mode. It was holding both package manager locks for an extended period.

Graceful termination was attempted using SIGTERM. After the process continued holding the locks, forced termination was used as a last resort following process verification.

Package manager recovery and verification commands were recommended before restarting the setup script.

A package manager lock timeout of 300 seconds was added to the package installation command to improve handling of temporary lock contention.

```bash
apt-get -o DPkg::Lock::Timeout=300 install -y
```

The subsequent setup execution completed successfully.

## 5. Successful Execution

Date: 20 December 2026

First successful execution:

- Start time: 18:10:03
- Completion time: 18:11:37
- Execution duration: 94 seconds
- Exit code: 0
- Application health: HTTP 200 OK

Second successful execution:

- Start time: 18:20:38
- Completion time: 18:21:49
- Execution duration: 71 seconds
- Exit code: 0
- Application health: HTTP 200 OK

## 6. Idempotency Testing

The setup script was executed repeatedly to verify that existing configurations were preserved.

| Parameter | Before | After | Result |
|---|---|---|---|
| Service user UID | 997 | 997 | Passed |
| Service user GID | 984 | 984 | Passed |
| Environment checksum | Original | Unchanged | Passed |
| Monitoring log lines | 264 | 272 | Passed |
| Firewall rules | 6 | 6 | Passed |
| Application health | HTTP 200 | HTTP 200 | Passed |
| Service status | Active | Active | Passed |

The results demonstrate repeatability on the existing Ubuntu virtual machine.

## 7. Monitoring Results

During the second successful execution, the monitoring script reported:

- CPU utilization: 42%
- RAM utilization: 48%
- Disk utilization: 53%
- Application health: HTTP 200
- Nginx status: Running
- Webapp status: Running

Cron automatically executes the monitoring script every five minutes under the dedicated webapp service account.

## 8. Limitations and Security Considerations

The automation script was successfully tested on an existing Ubuntu virtual machine. Deployment on a completely fresh virtual machine has not yet been independently verified.

SSH key verification and password authentication hardening are performed separately to prevent accidental remote access lockout.

The script restarts application services, which may cause a brief interruption during redeployment.

The script installs required dependencies but does not perform a complete operating system upgrade.

HTTPS traffic is permitted by the firewall, but TLS certificate configuration is outside the current deployment.

## 9. Conclusion

The automation script successfully configures and deploys the server application while reducing manual configuration effort. Repeatability testing confirmed that existing environment variables, service accounts, firewall rules and monitoring logs were preserved.

The implementation demonstrates practical DevOps principles, including infrastructure automation, repeatable deployment, service management, monitoring and error handling.
