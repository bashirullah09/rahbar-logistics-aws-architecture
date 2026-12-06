# Task I2 Acceptance Evidence

## Tested Access Matrix (Role / User x Action, with MFA unless noted)
| Identity (Group) | Action | Context | Result |
| --- | --- | --- | --- |
| `dev-test` (`bootcamp-i2-developers`) | `ec2:DescribeInstances` | No MFA context | `explicitDeny` |
| `dev-test` (`bootcamp-i2-developers`) | `ec2:StopInstances` | MFA + `Env=prod` | `explicitDeny` |
| `dev-test` (`bootcamp-i2-developers`) | `ec2:StopInstances` | MFA + `Env=dev` | `allowed` |
| `dev-test` (`bootcamp-i2-developers`) | `ec2:RunInstances` | MFA + `Env=staging` | `allowed` |
| `auditor-test` (`bootcamp-i2-auditors`) | `s3:ListAllMyBuckets` | MFA | `allowed` |
| `auditor-test` (`bootcamp-i2-auditors`) | `s3:GetObject` | MFA | `explicitDeny` |
| `auditor-test` (`bootcamp-i2-auditors`) | `iam:ListUsers` | MFA | `allowed` |
| `finance-test` (`bootcamp-i2-finance`) | `budgets:ViewBudget` | MFA | `allowed` |
| `finance-test` (`bootcamp-i2-finance`) | `ce:GetCostAndUsage` | MFA | `allowed` |
| `finance-test` (`bootcamp-i2-finance`) | `ec2:DescribeInstances` | MFA | `explicitDeny` |
| `contractor-test` (`bootcamp-i2-devops-contractor`) | `ec2:RunInstances` | MFA | `allowed` |
| `contractor-test` (`bootcamp-i2-devops-contractor`) | `s3:GetObject` | MFA | `implicitDeny` |

## Acceptance Criteria Proof

### 1. User with long-term access keys and no MFA session is denied
* **Command:** `aws iam simulate-principal-policy --policy-source-arn arn:aws:iam::169676386227:user/dev-test --action-names ec2:DescribeInstances ...`
  * **Output:** `[{"Action": "ec2:DescribeInstances", "Decision": "explicitDeny"}]`
  * **Proof:** Requests lacking an active MFA session (`aws:MultiFactorAuthAge`) are explicitly denied by the MFA guard policy.

### 2. Auditor can list buckets and read configurations, but cannot download an object
* **Command:** `aws iam simulate-principal-policy --policy-source-arn arn:aws:iam::169676386227:user/auditor-test --action-names s3:ListAllMyBuckets s3:GetObject ...`
  * **Output:** `s3:ListAllMyBuckets` -> `allowed`, `s3:GetObject` -> `explicitDeny`
  * **Proof:** Auditors can list buckets and inspect configuration metadata while being explicitly blocked from reading object data (`s3:GetObject`).

### 3. Finance manager can view billing/budgets, but cannot list EC2 instances
* **Command:** `aws iam simulate-principal-policy --policy-source-arn arn:aws:iam::169676386227:user/finance-test --action-names budgets:ViewBudget ec2:DescribeInstances ...`
  * **Output:** `budgets:ViewBudget` -> `allowed`, `ec2:DescribeInstances` -> `explicitDeny`
  * **Proof:** Finance access is scoped to billing and budget visibility and explicitly denied from listing EC2 instances.

### 4. Developer cannot stop an instance tagged `Env=prod`
* **Command:** `aws iam simulate-principal-policy --policy-source-arn arn:aws:iam::169676386227:user/dev-test --action-names ec2:StopInstances ... Env=prod`
  * **Output:** `[{"Action": "ec2:StopInstances", "Decision": "explicitDeny"}]`
  * **Proof:** Even with a valid MFA session, developers are explicitly denied from stopping instances tagged `Env=prod`.
