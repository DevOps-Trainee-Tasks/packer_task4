# Task 2 Packer Images

This repository builds two AWS AMIs with Packer:

- **bastion** — Prometheus, Grafana, dashboards, and alerting configuration.
- **llm** — Ollama, a downloaded LLM model, and Node Exporter.

## Requirements

- Packer
- AWS credentials with permissions to create EC2 AMIs
- An email address for Grafana alerts

## Build locally

Run the commands from the repository root.

### Bastion AMI

Set the required alert email, then initialize, validate, and build the image:

```bash
export PKR_VAR_alert_email="you@example.com"

cd bastion
packer init .
packer validate .
packer build .
```

### LLM AMI

Return to the repository root if you are still in `bastion`, then run:

```bash
cd llm
packer init .
packer validate .
packer build .
```

If you are already in the `bastion` directory, use `cd ../llm` instead of `cd llm`.

Packer prints the new AMI ID when the build finishes. The AMI names follow these patterns:

- `task2-bastion-<timestamp>`
- `task2-llm-<timestamp>`

The default AWS region, source AMI, instance type, and software versions are defined in each directory's `variables.pkr.hcl`.

## Build with GitHub Actions

The workflow runs when a pull request targeting `main` changes files in `bastion/` or `llm/`. It builds only the image whose directory changed. If both directories change, it builds both images.

Configure these repository variables under **Settings → Secrets and variables → Actions → Variables**:

- `AWS_ROLE_ARN` — ARN of the IAM role used through GitHub OIDC.
- `ALERT_EMAIL` — email address for Grafana alerts.

The IAM role's trust policy must allow the repository's `pull_request` OIDC subject. The workflow runs builds only for pull requests originating from this repository.
