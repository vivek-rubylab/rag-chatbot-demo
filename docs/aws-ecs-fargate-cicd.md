# AWS ECS/Fargate CI/CD

This is the deliberately small deployment path for `rag-chatbot-demo`:

- GitHub Actions runs CI.
- A successful CI run on `main` triggers `.github/workflows/deploy.yml`.
- The deploy workflow assumes an AWS role through GitHub OIDC.
- Docker image is built once, tagged with the Git SHA, and pushed to ECR.
- A one-off ECS task runs `bin/rails db:migrate`.
- The ECS service is updated to the new task definition.

## Cost Guardrails

This setup avoids NAT Gateways and uses a small Fargate task plus a small RDS instance. It still creates resources that may cost money, especially the Application Load Balancer and RDS. Destroy the stack when finished:

```bash
cd infra/terraform
terraform destroy
```

## Prerequisites

Install:

- Terraform 1.6+
- AWS CLI v2
- Docker, if you want to build locally

Authenticate your shell to a trial AWS account:

```bash
aws sts get-caller-identity
```

## Bootstrap AWS Infrastructure

Create a local Terraform variables file:

```bash
cd infra/terraform
cp terraform.tfvars.example terraform.tfvars
```

Edit `terraform.tfvars`:

```hcl
github_repository = "YOUR_GITHUB_OWNER/rag-chatbot-demo"
aws_region        = "eu-west-2"
```

Optionally restrict the ALB to your IP:

```hcl
allowed_http_cidr_blocks = ["YOUR_PUBLIC_IP/32"]
```

If AWS rejects the GitHub OIDC provider thumbprint during setup, check the current GitHub Actions OIDC thumbprint and set:

```hcl
github_oidc_thumbprint = "CURRENT_SHA1_THUMBPRINT"
```

Apply:

```bash
terraform init
terraform plan -out deploy.tfplan
terraform apply deploy.tfplan
```

## Configure GitHub Repository Variables

Print the values:

```bash
terraform output -json github_actions_variables
```

Add each key/value as a GitHub repository variable under:

`Settings -> Environments -> production -> Environment variables`

Required variables:

- `AWS_REGION`
- `AWS_ROLE_ARN`
- `ECR_REPOSITORY`
- `ECS_CLUSTER`
- `ECS_SERVICE`
- `ECS_TASK_FAMILY`
- `ECS_TASK_CPU`
- `ECS_TASK_MEMORY`
- `ECS_TASK_EXECUTION_ROLE_ARN`
- `ECS_TASK_ROLE_ARN`
- `ECS_SUBNET_IDS`
- `ECS_SECURITY_GROUP_ID`
- `ECS_LOG_GROUP`
- `DB_HOST`
- `DB_USERNAME`
- `DB_PASSWORD_SECRET_VALUE_FROM`
- `SECRET_KEY_BASE_SECRET_VALUE_FROM`
- `OPENAI_API_KEY_SECRET_VALUE_FROM`

No static AWS access keys are needed.

Because these variables live under the `production` environment, the deploy workflow declares:

```yaml
environment: production
```

The Terraform OIDC trust policy is also scoped to that GitHub environment.

## First Deployment

Push to `main`, or run the `Deploy` workflow manually from GitHub Actions.

The normal flow is:

1. `CI` passes on `main`.
2. `Deploy` builds and pushes the image.
3. `Deploy` runs migrations as a one-off ECS task.
4. `Deploy` updates the ECS service and waits until stable.

Get the app URL:

```bash
terraform output app_url
```

## Runtime Notes

The first version runs Solid Queue inside Puma with:

```text
SOLID_QUEUE_IN_PUMA=1
```

That keeps the trial deployment to one Fargate service. When traffic or job volume grows, split a dedicated worker service using the same image and a different command.

The ECS task sets:

```text
RUN_DB_PREPARE=0
```

This prevents every web task from running `db:prepare`. Migrations are owned by the deploy workflow instead.

## LLM Provider Keys

Terraform creates a Secrets Manager placeholder for `OPENAI_API_KEY`, but it does not put the actual key into Terraform state.

Set the secret value from your terminal:

```bash
read -s OPENAI_API_KEY
aws secretsmanager put-secret-value \
  --secret-id rag-chatbot-demo/openai-api-key \
  --secret-string "$OPENAI_API_KEY"
unset OPENAI_API_KEY
```

The ECS task injects the key from Secrets Manager at runtime. Do not store the raw API key in GitHub variables, workflow inputs, `.env`, or Terraform files.

## Rollback

Images are tagged by Git SHA. To roll back, re-run the deploy workflow for a known-good commit or manually update the ECS service to a previous task definition revision.
