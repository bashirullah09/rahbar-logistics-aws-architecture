# Task N6 Acceptance Evidence

## Guardrails Against Accidental Public Exposure Proof
* **S3 Account-Level Block Public Access:** Enabled (`BlockPublicAcls=true`, `IgnorePublicAcls=true`, `BlockPublicPolicy=true`, `RestrictPublicBuckets=true`) on account `169676386227`, verified via `aws s3control get-public-access-block`.
* **IAM Guardrail Policy (`bootcamp-n6-prevent-public-exposure`):** Explicitly denies `rds:CreateDBInstance` / `rds:ModifyDBInstance` when `rds:PubliclyAccessible` is `true`, blocks `ec2:AuthorizeSecurityGroupIngress` on port `5432` from `0.0.0.0/0`, and blocks disabling S3 public access blocks.
* **Security Group & Policy Simulator Verification:** Audited security groups in `ap-south-1` and verified via `aws iam simulate-principal-policy` that creating a publicly accessible DB instance is denied.
