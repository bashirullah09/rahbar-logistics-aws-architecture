# Task I6 Design Record — A Delegated Admin Who Can't Escalate

## Problem in My Own Words
The DevOps contractor for Rahbar Logistics needs to create and update IAM roles for workloads and attach them to EC2 instances or ECS/container tasks independently, without asking the CTO every time. At the same time, the contractor must never be able to escalate their own privileges or create/modify a role whose effective permissions exceed the CTO-approved permission boundary ceiling.

## Options Considered
1. **Give the contractor broad `iam:*` and `ec2:*` / `ecs:*` permissions:** Fast for the contractor, but allows privilege escalation (attaching admin policies to a role or user, creating roles with wildcard/admin access, or modifying existing privileged roles).
2. **Scoped IAM permissions + mandatory `iam:PermissionsBoundary` enforcement on role creation/modification + no IAM policy/user/group admin rights (Chosen):** Allows the contractor to create/update roles and pass them to EC2/ECS only when a fixed CTO-approved permissions boundary (`bootcamp-i6-workload-ceiling`) is attached and cannot be detached or replaced by the contractor, while blocking `iam:CreatePolicy`, `iam:PutRolePolicy` outside allowed boundary, `iam:AttachUserPolicy`, `iam:CreateAccessKey`, and `iam:PassRole` on non-workload roles.

## What We Give Up & Trade-Offs
* **Speed vs. strict guardrails:** The contractor cannot create arbitrary unmanaged IAM policies or attach roles without the approved boundary, so any workload needing a broader permission requires CTO review of the ceiling/boundary first.
* **Remaining risks:** Even with a permissions boundary, overly broad services *inside* the boundary (for example, allowing broad S3 or EC2 actions inside the ceiling) could still be abused by a workload if the boundary is too wide; also, any existing privileged role outside the boundary must stay protected from `iam:UpdateAssumeRolePolicy` or `iam:PutRolePolicy`.

## Monthly Cost
* **~$0.00 / month** for IAM users, roles, policies, and permissions boundaries (`Project=bootcamp`, `Owner=bashir`, `Env=lab`).
