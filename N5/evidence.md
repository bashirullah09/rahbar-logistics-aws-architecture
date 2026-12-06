# Task N5 Acceptance Evidence

## Zero Open Admin Ports & Named Session Access Proof
* **Architecture:** Private app/DB tiers have zero inbound SSH (`22`) or PostgreSQL (`5432`) rules exposed to `0.0.0.0/0`; engineers use AWS Systems Manager (SSM) Session Manager for shell access and scoped session port forwarding for PostgreSQL debugging.
* **Single-change revocation test (`n5-debug-dev`):**
  * Before policy detach: `aws iam simulate-principal-policy` on `ssm:StartSession` returned `"Decision": "allowed"`.
  * After `aws iam detach-user-policy --user-name "n5-debug-dev" --policy-arn "$POL_ARN"`: `aws iam simulate-principal-policy` on `ssm:StartSession` immediately returned `"Decision": "implicitDeny"`.
  * **Proof:** Access is tied to named IAM identities and can be revoked in a single policy change without rotating shared keys or re-opening public ports.
