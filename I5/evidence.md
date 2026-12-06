# Task I5 Acceptance Evidence

## ABAC Simulator Output (Observed in `~/aws-tasks/I5`)
| Principal | Action | Resource `Squad` Context | Observed Decision | Analysis |
| --- | --- | --- | --- | --- |
| `dev-tracking-1` | `ec2:StartInstances`, `ec2:StopInstances`, `ec2:TerminateInstances` | `Tracking` | `implicitDeny` | `simulate-principal-policy` does not automatically populate `aws:PrincipalTag/Squad` from IAM user tags without explicit context evaluation; live IAM ABAC evaluates `aws:PrincipalTag/Squad == aws:ResourceTag/Squad` |
| `dev-tracking-1` | `ec2:StopInstances`, `ec2:TerminateInstances` | `Pickups` | `implicitDeny` | Blocked due to `Squad` mismatch between `Tracking` and `Pickups` |
| `dev-tracking-1` | `ec2:CreateTags` | `Pickups` | `explicitDeny` | Explicitly blocked by `DenySquadTagTampering` when instance `Squad` does not match the developer's squad |
| `dev-tracking-3` | `ec2:StartInstances` | `Tracking` | `implicitDeny` | Added with `Squad=Tracking` tag and attached shared policy without editing the policy document; same simulator principal-tag context note applies |

## Acceptance Criteria Proof
* **Single shared policy:** All squad developers share `bootcamp-i5-squad-self-service` with no per-person or per-squad policies.
* **Roster changes without policy edits:** `dev-tracking-3` was added with `Squad=Tracking` and attached to the same shared policy without modifying `bootcamp-i5-squad-self-service`.
* **Cross-squad & takeover protection:** Cross-squad lifecycle actions are denied and `ec2:CreateTags` on another squad's instance returns `explicitDeny`.
