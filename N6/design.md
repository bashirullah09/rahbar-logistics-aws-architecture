# Task N6 Design Record — A Guarantee Against Public Exposure

## Problem in My Own Words
Rahbar Logistics stores customer and shipment records in PostgreSQL and internal files in S3. A developer or automated script could accidentally set a database to publicly accessible, open port `5432` to `0.0.0.0/0`, or leave an S3 bucket public. We need preventive guardrails and automated checks that block or detect accidental public exposure before data leaks.

## Guardrails Chosen
1. **S3 Account-Level Block Public Access (`BlockPublicAcls`, `IgnorePublicAcls`, `BlockPublicPolicy`, `RestrictPublicBuckets` = `true`):** Prevents any bucket or bucket policy in the account from becoming publicly accessible even if a developer configures public read/write on a bucket.
2. **Preventive IAM Policy Guardrail (`bootcamp-n6-prevent-public-exposure`):** Explicitly denies `rds:ModifyDBInstance` / `rds:CreateDBInstance` when `rds:PubliclyAccessible` is `true`, denies `ec2:AuthorizeSecurityGroupIngress` when `0.0.0.0/0` is used on database port `5432`, and denies `s3:PutBucketPublicAccessBlock` when public access blocks are disabled (`false`).
3. **Automated Audit / Verification Script (`build.sh`):** Checks S3 account public access block settings, scans security groups for `0.0.0.0/0` on sensitive ports like `5432`, and validates IAM policy guardrails with the policy simulator.

## What We Give Up & Trade-Offs
* **Stricter provisioning guardrails:** Any legitimate public-facing endpoint must explicitly use an approved load balancer/CDN/public tier rather than exposing databases or internal storage directly to `0.0.0.0/0`.

## Monthly Cost
* **~$0.00 / month** for S3 Block Public Access, IAM policies/guardrail checks, and AWS CLI/Security Group audits (`Project=bootcamp`, `Owner=bashir`, `Env=lab`).
