# Troubleshooting and Operational Incidents

## Incident 001: Azure Resource Manager connectivity failure

### Symptoms

Terraform initialization and validation succeeded, but planning
stalled while attempting to populate the Azure resource provider cache.

Both IPv4 and IPv6 HTTPS connections to management.azure.com timed out.

### Investigation

- Verified local routing.
- Verified DNS using pfSense, Cloudflare and Google resolvers.
- Confirmed Microsoft authentication endpoints remained reachable.
- Confirmed GitHub and Google connectivity.
- Reproduced the failure from another LAN host.
- Confirmed Azure Resource Manager responded over cellular networking.
- Inspected pfSense firewall logs.
- Identified Snort-generated firewall blocks.

### Root cause

Snort legacy blocking mode blocked the Azure Resource Manager
endpoint addresses following SSL preprocessor alerts.

Observed alert:

    GID:SID 137:1
    (spp_ssl) Invalid Client HELLO after Server HELLO Detected

Observed blocked destinations:

    4.150.240.10
    2603:1030:a0b::10

The evidence was consistent with a false-positive intrusion
detection event affecting legitimate Azure API traffic.

### Resolution

Remediated the Snort blocking condition and removed the affected
endpoint addresses from the blocked-host table.

Verified repeated IPv4 and IPv6 HTTPS requests.

HTTP 400 with MissingApiVersionParameter was expected for an
unauthenticated request to the Azure Resource Manager root endpoint.

Authenticated Azure CLI requests subsequently succeeded.

Terraform provisioning was resumed and completed successfully.

### Lessons learned

- Successful authentication does not guarantee management API connectivity.
- Terraform failures can originate outside Terraform itself.
- DNS resolution does not establish TCP connectivity.
- Compare results across hosts and independent networks.
- Inspect firewall and IDS logs before modifying application code.
- Prefer narrowly scoped IDS remediation over disabling protection.
- Cloud endpoint addresses can change; do not treat observed IPs
  as permanent service definitions.
