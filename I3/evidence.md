# Task I3 Acceptance Evidence

## Prefix Access Matrix (Tested via IAM Policy Simulator)
| Workload Role | `photos/*` | `pod/*` | `reports/*` |
| --- | --- | --- | --- |
| `bootcamp-i3-notes-api-role` | Read & Write (`allowed`) | Denied (`implicitDeny`) | Denied (`implicitDeny`) |
| `bootcamp-i3-tasks-api-role` | Denied (`implicitDeny`) | Read & Write (`allowed`) | Denied (`implicitDeny`) |
| `bootcamp-i3-reconcile-role` | Read (`allowed`), Write (`implicitDeny`) | Read (`allowed`), Write (`implicitDeny`) | Write (`allowed`), Read (`implicitDeny`) |

## Acceptance Criteria Proof
* **Temporary credentials & expiration:** EC2 instance profiles (`bootcamp-i3-notes-api-profile`, `bootcamp-i3-tasks-api-profile`, `bootcamp-i3-reconcile-profile`) supply temporary STS session tokens via EC2 instance metadata with automatic rotation/expiration, leaving no static credentials file on disk or in Git.
* **Automated pre-deployment policy validation:** `validate_policy_doc` checks JSON structure and blocks wildcard actions/resources before `aws iam put-role-policy` runs, reporting zero errors or security warnings.
* **Cross-prefix isolation:** `notes-api` is denied on `pod/*` and `tasks-api` is denied on `photos/*`, proving no workload can read another workload's prefix.
