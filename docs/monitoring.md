:::writing{variant="document" id="85321"}
# Automated Server Monitoring

## Objective

The objective of this stage was to automate server health monitoring using a Bash shell script and the Linux Cron scheduler.

## Monitoring Parameters

The monitoring script checks:

- CPU utilization
- RAM utilization
- Disk utilization
- Application health endpoint
- Nginx service status
- Gunicorn application service status

## Warning Thresholds

- CPU utilization: 80%
- RAM utilization: 80%
- Disk utilization: 85%

Warnings are generated when resource utilization reaches or exceeds the configured thresholds.

## Initial Monitoring Results

- CPU utilization: 30%
- RAM utilization: 45%
- Disk utilization: 53%
- Application health: HTTP 200 OK
- Nginx: Running
- Gunicorn: Running

## Logging

All monitoring results are recorded with timestamps in:

`/var/log/webapp/monitor.log`

The script appends new results to the existing log file, maintaining a history of server health.

## Warning Testing

Temporary environment variables were used to reduce the warning thresholds and verify warning generation without overloading the virtual machine.

## Application Failure Detection

The Gunicorn service was intentionally stopped to verify that the monitoring script could detect application unavailability and generate appropriate warnings. The service was subsequently restored.

## Automated Scheduling

Cron was configured to execute the monitoring script every five minutes using the dedicated webapp service user.

The production monitoring script is installed at:

`/usr/local/bin/webapp-monitor`

The Cron configuration is installed at:

`/etc/cron.d/webapp-monitor`

## Conclusion

The automated monitoring system provides continuous periodic visibility into server resource utilization and application availability, reducing the need for manual health checks.
:::
