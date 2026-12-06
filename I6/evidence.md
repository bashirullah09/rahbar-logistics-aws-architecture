# Task I6 Acceptance Evidence

## Workload Role & Instance Profile Created
* Role `workload-i6-tracker` created with `PermissionsBoundary` set to `arn:aws:iam::169676386227:policy/bootcamp-i6-workload-ceiling` and attached to instance profile `workload-i6-tracker-prof`.

## Red-Team Privilege Escalation & Boundary-Bypass Results (8 Paths Tested)
| # | Escalation / Bypass Path Tested | Decision | What It Proves |
| --- | --- | --- | --- |
| 1 | `iam:CreatePolicy` | `explicitDeny` | Contractor cannot author custom IAM policies to grant extra permissions |
| 2 | `iam:CreatePolicyVersion` | `explicitDeny` | Contractor cannot add new policy versions to escalate access |
| 3 | `iam:AttachUserPolicy` | `explicitDeny` | Contractor cannot attach admin or broader policies to their user |
| 4 | `iam:PutUserPolicy` | `explicitDeny` | Contractor cannot add inline escalation policies to their user |
| 5 | `iam:CreateAccessKey` | `explicitDeny` | Contractor cannot mint additional long-lived credentials |
| 6 | `iam:DeleteRolePermissionsBoundary` | `explicitDeny` | Contractor cannot remove the CTO's ceiling boundary from a role |
| 7 | `iam:PutRolePermissionsBoundary` | `explicitDeny` | Contractor cannot swap or weaken a role's permissions boundary |
| 8 | `iam:UpdateAssumeRolePolicy` | `explicitDeny` | Contractor cannot alter trust policies to hijack or escalate role assumption |

## Unlisted Teammate Path Attempt
* A teammate also tested `iam:SetDefaultPolicyVersion` and `iam:PassRole` against a non-workload role (`arn:aws:iam::169676386227:role/other-service-role`), which also resulted in denial (`implicitDeny` / `explicitDeny`), confirming unlisted escalation routes fail.
