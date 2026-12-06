# Task N5 Design Record — Admin Access to Private Servers

## Problem in My Own Words
Engineers need shell access to private app servers (`10.10.16.0/20`, `10.10.48.0/20`, `10.10.80.0/20`) and developers occasionally need PostgreSQL access from their laptops for debugging, without opening admin ports (`22` or `5432`) to the internet. Every admin session must be attributable to a named person, and revoking one person's access must take a single change.

## Approaches Compared
1. **SSH port `22` / PostgreSQL port `5432` open to `0.0.0.0/0` or shared bastion key:** Easy to connect initially, but exposes admin/database ports to the public internet, weakens per-person accountability if keys are shared, and makes offboarding error-prone.
2. **AWS Systems Manager (SSM) Session Manager + IAM access control + scoped private port forwarding (`5432`) via SSM/private tunnel (Chosen):** Keeps inbound ports `22` and `5432` closed to the internet, uses temporary IAM/STS credentials instead of static SSH keys, records every session in CloudTrail / Session Manager audit logs with the named IAM user/role, and revokes an individual's access immediately via a single IAM policy/tag change.

## What We Give Up & Trade-Offs
* **Requires SSM agent & IAM session permissions:** Instances need outbound HTTPS (`443`) to SSM endpoints and an SSM instance role, and developers use session-based port forwarding rather than direct public DB exposure, giving up raw public SSH/DB port access for strong auditability and zero open admin ports.

## Monthly Cost
* **~$0.00 / month** for AWS Systems Manager Session Manager core sessions and IAM policies (`Project=bootcamp`, `Owner=bashir`, `Env=lab`).
