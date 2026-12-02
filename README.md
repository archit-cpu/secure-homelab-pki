# Secure Homelab — Automated PKI & TLS Security Monitoring

An infrastructure security project implementing private Public Key
Infrastructure (PKI), automated TLS certificate lifecycle management,
continuous HTTPS monitoring, and security incident detection.

## Project Overview

This project demonstrates practical cybersecurity, DevSecOps,
Linux administration, container security, and infrastructure automation
within a virtualized homelab environment.

## Technology Stack

- Ubuntu Server 24.04 LTS
- VMware Workstation
- Docker and Docker Compose
- Smallstep CA
- Nginx Reverse Proxy
- Grafana
- Prometheus
- Blackbox Exporter
- Portainer
- OpenSSL
- Bash and systemd

## Key Features

- Private root and intermediate Certificate Authority
- Wildcard TLS certificate for *.homelab.test
- Trusted HTTPS access across three applications
- Seven-day certificate validity policy
- Automated renewal within 48 hours of expiration
- Hourly certificate expiration checks
- Certificate chain validation
- Automated Nginx reload
- Certificate deployment rollback mechanism
- Six-panel Grafana security monitoring dashboard
- Three security alert rules
- Controlled security incident simulations
- SSH tunneling and loopback-bound service ports

## Architecture

```mermaid
flowchart TD
    U[Windows Client] -->|SSH Tunnel / HTTPS| N[Nginx Reverse Proxy]
    N --> W[Web Application]
    N --> G[Grafana]
    N --> P[Portainer]
    CA[Smallstep Private CA] -->|TLS Certificate| N
    S[Systemd Renewal Service] --> CA
    S -->|Certificate Deployment| N
    B[Blackbox Exporter] -->|HTTPS Probes| N
    M[Prometheus] -->|Collect Metrics| B
    G -->|Query Metrics| M
    G --> A[Security Alert Rules]
```

## Certificate Lifecycle

| Configuration | Value |
|---|---|
| Certificate lifetime | 7 days |
| Renewal threshold | 48 hours |
| Renewal check interval | 1 hour |
| Certificate algorithm | ECDSA P-256 |
| Certificate type | Wildcard TLS |
| Supported TLS versions | TLS 1.2 and TLS 1.3 |

## Security Monitoring

The Grafana dashboard monitors:

1. Endpoint availability
2. Healthy HTTPS endpoints
3. Unhealthy endpoints
4. Remaining certificate lifetime
5. Certificate expiration timeline
6. HTTPS probe duration

## Security Alert Rules

- TLS Certificate Expiring
- HTTPS Endpoint Down
- Monitoring Data Missing

## Testing and Validation

| Security Test | Result |
|---|---|
| Private CA health check | Passed |
| Certificate chain validation | Passed |
| HTTPS endpoint connectivity | Passed |
| Application outage detection | Passed |
| Incident recovery detection | Passed |
| Certificate expiration alert simulation | Passed |
| Monitoring data failure simulation | Passed |
| Automated certificate renewal test | Passed |
| Nginx configuration validation | Passed |
| Monitoring recovery | Passed |

## Observed Results

- 3 monitored HTTPS endpoints
- 100% endpoint health during final validation
- Application outage detected successfully
- Availability reduced to 67% during simulated outage
- Successful recovery after application restoration
- Successful scripted certificate renewal and Nginx reload

## Security Considerations

Private keys, CA secrets, certificates, credentials,
backup files and persistent application data are excluded
from version control.

This project is intended for a controlled laboratory environment,
not direct production deployment.

## Setup Requirements

The Docker Compose configurations require a locally initialized
Smallstep CA, generated TLS certificates, Docker volumes,
and local hostname configuration.

Sensitive runtime files must be generated locally.

## Future Improvements

- SMTP email notification delivery
- Automated secret management
- Mutual TLS authentication
- CI/CD security scanning
- Centralized security logging
- Infrastructure as Code
- Extended unattended renewal testing

## Author

Archit Sawant

Cybersecurity | Infrastructure Security | DevSecOps
