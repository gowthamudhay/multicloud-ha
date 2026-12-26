# Multi-Cloud High Availability (AWS + Azure)

An active-active web service running on AWS and Azure. Route 53 health checks remove a failed cloud from DNS.

```mermaid
flowchart TD
  U[Users] --> R[Route 53: weighted 50/50 + health checks]
  R --> A[AWS Application Load Balancer]
  R --> Z[Azure Standard Load Balancer]
  A --> A1[Auto Scaling Group: 2 AZs]
  Z --> Z1[VM Scale Set: 2 zones]
```

## Structure

| Path | Purpose |
|---|---|
| `app/` | Python app (no dependencies) and tests |
| `terraform/` | Infrastructure for both clouds and DNS |
| `scripts/` | Failover test |
| `.github/workflows/` | CI and manual deployment |

## Prerequisites

- Terraform 1.10+, AWS CLI, Azure CLI
- A domain with a Route 53 public hosted zone
- An S3 bucket (versioning on) for Terraform state
- An RSA SSH public key

## Deploy from your machine

```bash
aws configure
az login
cd terraform
cp terraform.tfvars.example terraform.tfvars   # edit
cp backend.hcl.example backend.hcl             # edit
terraform init -backend-config=backend.hcl
terraform apply
```

## Deploy with GitHub Actions

Set up OIDC trust for this repository in AWS (IAM role) and Azure (app registration with a federated credential for the `production` environment). Then add:

- Secrets: `AWS_ROLE_ARN`, `AZURE_CLIENT_ID`, `AZURE_TENANT_ID`, `AZURE_SUBSCRIPTION_ID`, `TF_STATE_BUCKET`
- Variables: `SSH_PUBLIC_KEY`, `HOSTED_ZONE_ID`, `RECORD_NAME`

Run **Actions → Deploy** with `plan`, then `apply`.

## Test failover

```bash
./scripts/failover-test.sh http://app.example.com
```

In another terminal, take AWS down:

```bash
aws autoscaling update-auto-scaling-group --auto-scaling-group-name mcha-asg \
  --min-size 0 --desired-capacity 0 --region eu-west-2
```

Responses should move to `"cloud": "azure"` after the health check fails and cached DNS expires. Run `terraform apply` again to restore AWS.

## Limitations

- HTTP only. Add TLS before real use.
- The app is stateless. Database replication across clouds is not included.
- Route 53 is the single DNS provider for both clouds.

## Cost

Load balancers, VMs, public IPs and health checks are billed. Run `terraform destroy` when finished.
