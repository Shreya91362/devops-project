:::writing{variant="document" id="62841"}
# Networking and Security

## SSH Hardening

- Configured OpenSSH for remote server administration.
- Generated an Ed25519 SSH key pair.
- Configured public key authentication.
- Disabled password and keyboard-interactive authentication.
- Disabled direct root login.

## Firewall Configuration

The UFW firewall uses a default deny incoming policy and a default allow outgoing policy.

Allowed incoming TCP ports:

- 22: SSH
- 80: HTTP
- 443: HTTPS

Gunicorn listens internally on 127.0.0.1:8000.

## VirtualBox Networking

NAT port forwarding is configured as follows:

- Host port 2222 to guest port 22.
- Host port 8080 to guest port 80.

## Network Verification

- curl: [Record HTTP response]
- ss: [Record listening ports]
- ping: [Record connectivity result]
- dig: [Record DNS resolution result]
- SSH key authentication: [Record result]
- Password authentication rejection: [Record result]

## Security Limitations

The application currently uses HTTP. Port 443 is permitted by the firewall, but TLS certificates and HTTPS are not configured.
:::
