# Task I2 Diagram — People Access Model (ap-south-1 / IAM)

- [IAM Groups / Roles (No direct user policies)]
  - Group: bootcamp-i2-developers -> Read/write on non-prod; explicit DENY on write/stop/terminate when aws:ResourceTag/Env == prod
  - Group: bootcamp-i2-finance -> Billing & Budgets read/manage; explicit DENY on ec2:DescribeInstances (and non-billing compute)
  - Group: bootcamp-i2-auditors -> Read-only config/inventory; explicit DENY on s3:GetObject (no customer data)
  - Group: bootcamp-i2-devops-contractor -> Infrastructure build/manage scoped to Project=bootcamp / Env=lab

- [Global Guardrail]
  - Explicit DENY when aws:MultiFactorAuthAge does not exist (no access without MFA in console or CLI)
